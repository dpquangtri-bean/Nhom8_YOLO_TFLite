import 'package:flutter/material.dart';

import '../utils/app_config.dart';

/// Màn hình chính: giới thiệu và chọn chế độ nhận diện.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, DetectMode mode) {
    // Named route kèm tham số (arguments) – Bài 3: Navigating & Routing
    Navigator.pushNamed(context, '/detect', arguments: mode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('NHOM8 HAIR STUDIO – AI')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nhận diện vật thể thời gian thực',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    const Text(
                      'Mô hình YOLO (định dạng TensorFlow Lite) chạy trực tiếp '
                      'trên điện thoại, không cần Internet, không gửi ảnh lên server. '
                      'Nhận diện 80 loại vật thể của bộ dữ liệu COCO.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Bước 1 của demo: chứng minh YOLO + TFLite chạy thời gian thực, offline
            _ModeCard(
              icon: Icons.center_focus_strong,
              title: '1. Nhận diện mọi vật thể',
              subtitle: 'Camera thời gian thực: khung bao, tên lớp, độ tin cậy',
              onTap: () => _open(context, DetectMode.allObjects),
            ),
            const SizedBox(height: 12),
            // Bước 2 của demo: ứng dụng vào app đặt lịch cắt tóc
            _ModeCard(
              icon: Icons.event_seat,
              title: '2. AI SEAT – Phân tích video',
              subtitle: 'Tiệm cắt tóc: ghế trống, ghế đang phục vụ, khách chờ',
              onTap: () => Navigator.pushNamed(context, '/video-seat'),
            ),
            // Hai chế độ "Đếm khách" (DetectMode.peopleCounter) và
            // "AI SEAT – Camera" (DetectMode.seatCamera) vẫn còn trong code
            // (detect_screen.dart) nhưng ẩn khỏi trang chủ cho gọn khi demo.
            const SizedBox(height: 24),
            Text(
              'Mô hình YOLO26n (.tflite) đã nhúng sẵn trong app, '
              'chạy offline, không cần Internet.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.primaryContainer,
          child: Icon(icon, color: color.onPrimaryContainer),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
