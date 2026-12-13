import 'package:flutter/material.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';

import '../utils/app_config.dart';
import '../utils/seat_logic.dart';
import '../widgets/people_counter_panel.dart';
import '../widgets/seat_panel.dart';
import '../widgets/stats_panel.dart';

/// Màn hình camera nhận diện vật thể thời gian thực.
///
/// Viết theo Quick Start của gói ultralytics_yolo trên pub.dev:
/// https://pub.dev/packages/ultralytics_yolo
///
/// Luồng xử lý: Camera -> khung hình -> mô hình YOLO (.tflite) chạy trên máy
/// -> danh sách YOLOResult -> onResult -> setState -> cập nhật giao diện.
class DetectScreen extends StatefulWidget {
  const DetectScreen({super.key});

  @override
  State<DetectScreen> createState() => _DetectScreenState();
}

class _DetectScreenState extends State<DetectScreen> {
  final YOLOViewController _controller = YOLOViewController();

  List<YOLOResult> _results = const [];
  double _confidence = AppConfig.defaultConfidence;
  /// true khi đã nhận được kết quả đầu tiên từ camera.
  bool _modelReady = false;

  /// Trạng thái tải mô hình (tách riêng để biết lỗi do mạng hay do camera).
  bool _modelLoaded = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _preloadModel();
  }

  /// Tải trước mô hình bằng YOLO.loadModel() (trả về Future<bool>).
  /// Mô hình nhúng sẵn trong assets (useBundledModel = true) nên không cần Internet.
  Future<void> _preloadModel() async {
    final yolo = YOLO(
      modelPath: AppConfig.modelPath,
      task: YOLOTask.detect,
      useGpu: AppConfig.useGpu,
    );
    try {
      final ok = await yolo.loadModel().timeout(const Duration(minutes: 3));
      if (!mounted) return;
      setState(() {
        _modelLoaded = ok;
        if (!ok) _loadError = 'loadModel() trả về false';
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = '$e');
    } finally {
      try {
        await yolo.dispose();
      } catch (_) {}
    }
  }
  DateTime _lastUiUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  /// Mỗi khung hình camera trả về một danh sách kết quả (có thể ~30 lần/giây).
  /// Chỉ cập nhật giao diện tối đa 5 lần/giây để app mượt hơn.
  /// Đã gửi ngưỡng xuống phần native của YOLOView hay chưa.
  bool _thresholdSynced = false;

  void _onResult(List<YOLOResult> results) {
    // Tham số confidenceThreshold của YOLOView chưa chắc được áp dụng ngay
    // (camera hiện cả khung 28% dù ngưỡng 40%). Vì vậy khi có kết quả đầu tiên,
    // gửi lại ngưỡng qua controller cho chắc.
    if (!_thresholdSynced) {
      _thresholdSynced = true;
      _controller.setConfidenceThreshold(_confidence);
    }
    // Lọc thêm ở phía Dart: bảng thống kê chỉ đếm vật thể >= ngưỡng.
    results = results.where((r) => r.confidence >= _confidence).toList();

    final now = DateTime.now();
    if (now.difference(_lastUiUpdate).inMilliseconds < 200) return;
    _lastUiUpdate = now;
    if (!mounted) return;
    setState(() {
      _results = results;
      _modelReady = true;
    });
  }

  Future<void> _changeConfidence(double value) async {
    await _controller.setConfidenceThreshold(value);
  }

  @override
  Widget build(BuildContext context) {
    final mode = ModalRoute.of(context)?.settings.arguments as DetectMode? ??
        DetectMode.allObjects;
    final isPeopleMode = mode == DetectMode.peopleCounter;
    final isSeatMode = mode == DetectMode.seatCamera;
    final peopleCount =
        _results.where((r) => r.className == 'person').length;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSeatMode
            ? 'AI SEAT – Camera'
            : isPeopleMode
                ? 'Đếm khách tại tiệm'
                : 'Nhận diện vật thể'),
        actions: [
          IconButton(
            tooltip: 'Đổi camera trước/sau',
            icon: const Icon(Icons.cameraswitch),
            onPressed: () async {
              await _controller.switchCamera();
              // Đổi camera xong thì áp lại ngưỡng
              await _controller.setConfidenceThreshold(_confidence);
            },
          ),
        ],
      ),
      // Stack + Positioned (Bài 4): xếp các bảng thông tin đè lên camera
      body: Stack(
        children: [
          Positioned.fill(
            child: YOLOView(
              modelPath: AppConfig.modelPath,
              task: YOLOTask.detect,
              controller: _controller,
              confidenceThreshold: AppConfig.defaultConfidence,
              useGpu: AppConfig.useGpu,
              onResult: _onResult,
            ),
          ),

          // Trạng thái: đang tải mô hình / lỗi tải / chờ camera
          if (!_modelReady)
            Center(
              child: Card(
                color: _loadError != null ? Colors.red.shade50 : null,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_loadError == null) const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(
                        _loadError != null
                            ? 'Không tải được mô hình YOLO'
                            : _modelLoaded
                                ? 'Đã tải mô hình. Đang chờ hình từ camera...'
                                : 'Đang nạp mô hình YOLO...',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _loadError != null
                            ? (AppConfig.useBundledModel
                                ? 'Kiểm tra file assets/models/yolo26n.tflite.\n$_loadError'
                                : 'Kiểm tra Internet (Wi‑Fi trường có thể chặn).\n$_loadError')
                            : _modelLoaded
                                ? 'Nếu chờ lâu: kiểm tra camera của máy ảo (Webcam0 / iVCam).'
                                : (AppConfig.useBundledModel
                                    ? 'Mô hình nhúng sẵn trong app, không cần Internet.'
                                    : 'Lần đầu cần Internet để tải mô hình.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Bảng thông tin phía trên
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: isSeatMode
                ? SeatPanel(status: computeSeatStatus(_results))
                : isPeopleMode
                    ? PeopleCounterPanel(count: peopleCount)
                    : StatsPanel(results: _results),
          ),

          // Thanh chỉnh ngưỡng độ tin cậy phía dưới
          Positioned(
            left: 12,
            right: 12,
            bottom: 24,
            child: Card(
              color: Colors.black.withValues(alpha: 0.6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.tune, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Ngưỡng ${(_confidence * 100).round()}%',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Expanded(
                      child: Slider(
                        value: _confidence,
                        min: 0.1,
                        max: 0.9,
                        divisions: 16,
                        onChanged: (v) => setState(() => _confidence = v),
                        onChangeEnd: _changeConfidence,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
