import 'package:ultralytics_yolo/ultralytics_yolo.dart';

/// Hai chế độ của màn hình nhận diện.
enum DetectMode {
  /// Nhận diện tất cả 80 loại vật thể của bộ dữ liệu COCO.
  allObjects,

  /// Chỉ đếm người: ý tưởng áp dụng cho app đặt lịch cắt tóc
  /// (camera trong tiệm đếm số khách đang chờ).
  peopleCounter,

  /// AI SEAT qua camera: nhận diện người + ghế, báo ghế trống và khách chờ.
  seatCamera,
}

/// Cấu hình mô hình dùng trong app.
class AppConfig {
  AppConfig._();

  /// false: dùng mô hình chính thức (plugin tự tải về lần đầu, cần Internet).
  /// true : dùng file .tflite tự export đặt trong assets/models/ (chạy offline).
  static const bool useBundledModel = true;

  /// Đường dẫn file mô hình tự export (xem tools/export_model.py).
  static const String bundledModelPath = 'assets/models/yolo26n.tflite';

  /// Ngưỡng độ tin cậy mặc định: chỉ hiện vật thể có confidence >= 40%.
  static const double defaultConfidence = 0.4;

  /// Dùng GPU để tăng tốc. Máy ảo Android thường lỗi hoặc treo với GPU
  /// nên để false. Khi chạy trên điện thoại thật có thể đổi thành true.
  static const bool useGpu = false;

  /// Video mẫu nhúng sẵn cho AI SEAT (tự chép vào, không đưa lên GitHub).
  static const String demoVideoAsset = 'assets/videos/demo.mp4';

  /// Độ dài dùng khi không đọc được độ dài video (video mẫu dài khoảng 12 giây).
  static const int fallbackVideoMs = 12000;

  /// AI SEAT – chế độ video: cứ 500 ms lấy 1 khung hình để phân tích.
  static const int videoStepMs = 500;

  /// YOLO.defaultOfficialModel() ?? 'yolo26n': đúng cách viết trong Quick Start
  /// trên https://pub.dev/packages/ultralytics_yolo
  static String get modelPath => useBundledModel
      ? bundledModelPath
      : (YOLO.defaultOfficialModel() ?? 'yolo26n');
}
