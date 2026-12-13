# NHOM8 HAIR STUDIO – Mã nguồn app demo

App Flutter dùng YOLO và TensorFlow Lite của **Nhóm 08**. Hướng dẫn đầy đủ nằm trong file [HUONG_DAN.md](../../2_Tai_lieu_huong_dan/HUONG_DAN.md).

## Cách chạy

1. Đặt thư mục ở đường dẫn **không dấu, không khoảng trắng, không ký tự `&`**, ví dụ `D:\StudioProjects\Nhom8_Yolo_TFLite`.
2. Bấm đúp `setup_windows.bat`, chờ chữ **XONG**.
3. Mở thư mục bằng VS Code, chọn **Start Pixel 7** ở góc dưới bên phải.
4. Gõ trong Terminal:
   ```
   flutter run --release
   ```

## Các file chính

| File | Nội dung |
|---|---|
| `lib/screens/home_screen.dart` | Trang chủ, 2 chức năng |
| `lib/screens/detect_screen.dart` | Nhận diện vật thể qua camera (`YOLOView`) |
| `lib/screens/video_seat_screen.dart` | AI SEAT phân tích video (`YOLO.predict`) |
| `lib/utils/seat_logic.dart` | Thuật toán AI SEAT và vùng ghế cố định |
| `assets/models/yolo26n.tflite` | Mô hình YOLO26n nhúng sẵn, chạy offline |
| `assets/frames/` | 16 khung hình cắt từ video demo |

## Gói pub.dev

`ultralytics_yolo`, `image_picker`, `video_player`, `fc_native_video_thumbnail`, `path_provider`.
