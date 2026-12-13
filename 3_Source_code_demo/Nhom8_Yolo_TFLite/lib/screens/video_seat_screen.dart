import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:image_picker/image_picker.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';
import 'package:video_player/video_player.dart';
import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail.dart';
// FcVideoThumbnailTime và FcVideoThumbnailTimeUnit nằm trong file này (giống ví dụ của gói)
import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail_platform_interface.dart';

import '../utils/app_config.dart';
import '../utils/seat_logic.dart';
import '../widgets/seat_panel.dart';

/// Một khung hình đã phân tích.
class _Frame {
  _Frame(this.timeMs, this.bytes, this.size, this.results);
  final int timeMs;
  final Uint8List bytes;
  final Size size;
  final List<YOLOResult> results;
}

/// AI SEAT – chế độ phân tích video có sẵn (thay cho camera trong tiệm).
///
/// Các gói đều lấy từ pub.dev:
/// - image_picker  : chọn video trong thư viện ảnh của điện thoại
/// - video_player  : đọc độ dài video
/// - fc_native_video_thumbnail: cắt khung hình tại một mốc thời gian
/// - ultralytics_yolo: YOLO.predict nhận diện người và ghế trên từng khung
class VideoSeatScreen extends StatefulWidget {
  const VideoSeatScreen({super.key});

  @override
  State<VideoSeatScreen> createState() => _VideoSeatScreenState();
}

class _VideoSeatScreenState extends State<VideoSeatScreen> {
  final YOLO _yolo = YOLO(
    modelPath: AppConfig.modelPath,
    task: YOLOTask.detect,
    useGpu: AppConfig.useGpu,
  );
  final FcNativeVideoThumbnail _thumbnail = FcNativeVideoThumbnail();
  final List<_Frame> _frames = [];

  bool _analyzing = false;
  double _progress = 0;
  String? _step;
  String? _error;
  String? _videoName;
  int _index = 0;
  int _barbers = 1;

  /// true: khung hình cắt sẵn (đã biết bố trí ghế của tiệm demo).
  bool _fromBundled = false;

  /// Bật "vùng ghế cố định" (chỉ áp dụng cho khung hình cắt sẵn).
  bool _useLayout = true;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Cách 1: chọn video trong thư viện của máy (dùng image_picker).
  Future<void> _pickAndAnalyze() async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null) return;
    await _analyze(file.path, file.name);
  }

  /// Cách 2 (chắc chắn nhất trên máy ảo): phân tích các khung hình JPG đã cắt
  /// sẵn trên máy tính (tools/extract_frames.py) và nhúng vào assets/frames/.
  /// Không cần giải mã video trong máy ảo.
  Future<void> _analyzeBundledFrames() async {
    _timer?.cancel();
    setState(() {
      _analyzing = true;
      _progress = 0;
      _error = null;
      _frames.clear();
      _index = 0;
      _videoName = 'Khung hình cắt sẵn (video tiệm cắt tóc)';
      _fromBundled = true;
    });
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest
          .listAssets()
          .where((a) => a.startsWith('assets/frames/') && a.endsWith('.jpg'))
          .toList()
        ..sort();
      if (assets.isEmpty) {
        throw Exception('Chưa có khung hình. Chạy tools/extract_frames.py rồi build lại.');
      }

      _setStep('Tải mô hình YOLO...');
      await _yolo.loadModel().timeout(const Duration(seconds: 90));

      for (var i = 0; i < assets.length; i++) {
        _setStep('YOLO nhận diện khung ${i + 1}/${assets.length}...');
        final bytes = (await rootBundle.load(assets[i])).buffer.asUint8List();
        final image = await decodeImageFromList(bytes);
        final size = Size(image.width.toDouble(), image.height.toDouble());
        image.dispose();
        final output = await _yolo
            .predict(bytes, confidenceThreshold: AppConfig.defaultConfidence)
            .timeout(const Duration(seconds: 30));
        final detections = (output['detections'] as List? ?? const [])
            .map((d) => YOLOResult.fromMap(d as Map))
            .toList();
        _frames.add(_Frame(i * AppConfig.videoStepMs, bytes, size, detections));
        if (!mounted) return;
        setState(() => _progress = (i + 1) / assets.length);
      }
      _setStep(null);
      _play();
    } catch (e) {
      if (mounted) setState(() => _error = '${_step ?? ''}\n$e');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  Future<void> _analyze(String path, String name) async {
    _timer?.cancel();
    setState(() {
      _analyzing = true;
      _progress = 0;
      _error = null;
      _frames.clear();
      _index = 0;
      _videoName = name;
      _fromBundled = false;
    });

    try {
      // 1. Lấy độ dài video (tối đa 15 giây chờ; lỗi thì dùng độ dài mặc định)
      _setStep('Bước 1/3: đọc độ dài video...');
      int durationMs = AppConfig.fallbackVideoMs;
      try {
        final player = VideoPlayerController.file(File(path));
        await player.initialize().timeout(const Duration(seconds: 15));
        durationMs = player.value.duration.inMilliseconds;
        await player.dispose();
      } catch (e) {
        debugPrint('AI SEAT: không đọc được độ dài video ($e), dùng $durationMs ms');
      }
      if (durationMs <= 0) durationMs = AppConfig.fallbackVideoMs;

      // 2. Tải mô hình YOLO (đã nhúng sẵn trong app)
      _setStep('Bước 2/3: tải mô hình YOLO...');
      await _yolo.loadModel().timeout(const Duration(seconds: 90));

      // 3. Cứ mỗi AppConfig.videoStepMs lấy 1 khung hình và cho YOLO nhận diện
      final total = (durationMs / AppConfig.videoStepMs).ceil();
      var failed = 0;
      for (var t = 0; t < durationMs; t += AppConfig.videoStepMs) {
        final i = t ~/ AppConfig.videoStepMs + 1;
        try {
          _setStep('Bước 3/3: cắt khung hình $i/$total...');
          final bytes = await _thumbnail
              .saveThumbnailToBytes(
                srcFile: path,
                width: 640,
                height: 640,
                quality: 85,
                at: FcVideoThumbnailTime(t, FcVideoThumbnailTimeUnit.milliseconds),
              )
              .timeout(const Duration(seconds: 20));
          if (bytes == null) {
            failed++;
            continue;
          }

          final image = await decodeImageFromList(bytes);
          final size = Size(image.width.toDouble(), image.height.toDouble());
          image.dispose();

          _setStep('Bước 3/3: YOLO nhận diện khung $i/$total...');
          final output = await _yolo
              .predict(bytes, confidenceThreshold: AppConfig.defaultConfidence)
              .timeout(const Duration(seconds: 30));
          final detections = (output['detections'] as List? ?? const [])
              .map((d) => YOLOResult.fromMap(d as Map))
              .toList();

          _frames.add(_Frame(t, bytes, size, detections));
        } catch (e) {
          failed++;
          debugPrint('AI SEAT: lỗi ở khung $i: $e');
          if (failed >= 3 && _frames.isEmpty) rethrow;
        }
        if (!mounted) return;
        setState(() => _progress = i / total);
      }
      if (_frames.isEmpty) {
        throw Exception('Không cắt được khung hình nào từ video.');
      }
      _setStep(null);
      _play();
    } catch (e) {
      if (mounted) setState(() => _error = '${_step ?? ''}\n$e');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  void _setStep(String? step) {
    debugPrint('AI SEAT: ${step ?? 'xong'}');
    if (mounted) setState(() => _step = step);
  }

  void _play() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(milliseconds: AppConfig.videoStepMs),
      (_) {
        if (!mounted || _frames.isEmpty) return;
        setState(() => _index = (_index + 1) % _frames.length);
      },
    );
    setState(() {});
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _timer = null);
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frames.isEmpty ? null : _frames[_index];
    final status = frame == null
        ? SeatStatus.empty
        : computeSeatStatus(
            frame.results,
            barbers: _barbers,
            layout: _fromBundled && _useLayout ? SeatLayout.demoShop : null,
            imageSize: frame.size,
          );

    return Scaffold(
      appBar: AppBar(title: const Text('AI SEAT – Phân tích video')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FilledButton.icon(
            onPressed: _analyzing ? null : _analyzeBundledFrames,
            icon: const Icon(Icons.burst_mode),
            label: const Text('Phân tích khung hình cắt sẵn (máy ảo)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _analyzing ? null : _pickAndAnalyze,
            icon: const Icon(Icons.video_library),
            label: const Text('Chọn video khác trong máy'),
          ),
          if (_videoName != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Video: $_videoName',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          if (_analyzing) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _progress.clamp(0, 1)),
            const SizedBox(height: 4),
            Text(_step ?? 'Đang phân tích...'),
            Text('Đã phân tích ${_frames.length} khung hình',
                style: Theme.of(context).textTheme.bodySmall),
          ],
          if (_error != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Lỗi: $_error'),
              ),
            ),
          if (frame != null) ...[
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: frame.size.width / frame.size.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(frame.bytes, fit: BoxFit.fill, gaplessPlayback: true),
                  CustomPaint(painter: SeatPainter(status, frame.size)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SeatPanel(status: status),
            if (_fromBundled)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dùng vùng ghế cố định'),
                subtitle: Text(_useLayout
                    ? 'Ghế lấy theo bố trí tiệm, bỏ qua gương'
                        '${status.ignoredPeople > 0 ? ' (đã bỏ ${status.ignoredPeople} bóng trong gương)' : ''}'
                    : 'Tự động: ghế lấy từ YOLO (dễ sai khi ghế bị che)'),
                value: _useLayout,
                onChanged: (v) => setState(() => _useLayout = v),
              ),
            Row(
              children: [
                IconButton(
                  icon: Icon(_timer == null ? Icons.play_arrow : Icons.pause),
                  onPressed: _timer == null ? _play : _pause,
                ),
                Text('${(frame.timeMs / 1000).toStringAsFixed(1)} s'),
                Expanded(
                  child: Slider(
                    value: _index.toDouble(),
                    max: (_frames.length - 1).toDouble(),
                    divisions: _frames.length > 1 ? _frames.length - 1 : null,
                    onChanged: (v) {
                      _pause();
                      setState(() => _index = v.round());
                    },
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Text('Số thợ đang làm:  '),
                DropdownButton<int>(
                  value: _barbers,
                  items: [
                    for (var i = 0; i <= 5; i++)
                      DropdownMenuItem(value: i, child: Text('$i')),
                  ],
                  onChanged: (v) => setState(() => _barbers = v ?? 1),
                ),
              ],
            ),
            Text(
              'Gửi lên API (chỉ con số, không gửi ảnh): ${status.toJson()}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
