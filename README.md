# YOLO & TensorFlow Lite trên Flutter: Ứng dụng AI trong NHOM8 HAIR STUDIO

Đề tài thuyết trình môn **Lập trình trên thiết bị di động** - Giảng viên: **Nguyễn Mạnh Hùng** - **Nhóm 08**

| Họ tên | MSSV | Phần trình bày |
|---|---|---|
| Đinh Phạm Quang Trí | 24820100056 | Slide 1–5: Nhận diện vật thể, YOLO, TensorFlow Lite |
| Nguyễn Bảo Khánh | 2380614601 | Slide 6–7: Gói pub.dev, quá trình làm app |
| Nguyễn Đức Trường | 2380614167 | Slide 8–10: AI SEAT và demo |

## Nội dung nộp

| Thư mục | Nội dung |
|---|---|
| [1_Slide_thuyet_trinh](1_Slide_thuyet_trinh/) | Slide thuyết trình 10 trang (PowerPoint và PDF) |
| [2_Tai_lieu_huong_dan](2_Tai_lieu_huong_dan/) | Tài liệu hướng dẫn (Markdown và PDF), cấu hình Android thủ công |
| [3_Source_code_demo](3_Source_code_demo/Nhom8_Yolo_TFLite/) | Mã nguồn app demo NHOM8 HAIR STUDIO |

## Video demo

▶ [Xem video demo app trên Google Drive](https://drive.google.com/file/d/1IO9e6P2bWSm4oJ22gm_c8VdE8JWN9DGi/view?usp=drive_link)

## Giới thiệu ngắn

Nhóm đưa mô hình **YOLO26n** vào app Flutter dưới dạng **TensorFlow Lite**. Mô hình được nhúng sẵn trong app, chạy ngay trên điện thoại, không cần Internet. Mọi thư viện đều lấy từ **pub.dev**.

App có 2 chức năng:

1. **Nhận diện mọi vật thể** qua camera.
2. **AI SEAT**: cho app đặt lịch cắt tóc biết tiệm còn bao nhiêu ghế trống và bao nhiêu khách đang chờ. App chỉ gửi con số, không gửi hình ảnh.

## Chạy app

1. Mở thư mục `3_Source_code_demo/Nhom8_Yolo_TFLite`.
2. Bấm đúp `setup_windows.bat`, chờ chữ **XONG**.
3. Mở máy ảo Android, rồi gõ trong Terminal: `flutter run --release`.

Hướng dẫn đầy đủ: [2_Tai_lieu_huong_dan/HUONG_DAN.md](2_Tai_lieu_huong_dan/HUONG_DAN.md).

## Nguồn

- Mô hình YOLO26n: [Ultralytics](https://github.com/ultralytics/yolo-flutter-app/releases) (giấy phép AGPL-3.0).
- Video demo *Barber Shop*: RDNE Stock project, [Pexels](https://www.pexels.com/video/barber-shop-7697073/) (giấy phép miễn phí). Repo chỉ chứa 16 khung hình cắt ra.
