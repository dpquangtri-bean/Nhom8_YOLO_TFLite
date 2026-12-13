import 'package:flutter/material.dart';

import 'screens/detect_screen.dart';
import 'screens/home_screen.dart';
import 'screens/video_seat_screen.dart';

void main() => runApp(const YoloDemoApp());

/// Điểm khởi đầu ứng dụng: khai báo theme và Named Routes (Bài 3).
class YoloDemoApp extends StatelessWidget {
  const YoloDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NHOM8 HAIR STUDIO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/detect': (context) => const DetectScreen(),
        '/video-seat': (context) => const VideoSeatScreen(),
      },
    );
  }
}
