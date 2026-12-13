# YOLO & TENSORFLOW LITE TRÊN FLUTTER

## Ứng dụng AI trong NHOM8 HAIR STUDIO

**Tài liệu hướng dẫn** · Môn Lập trình trên thiết bị di động · Giảng viên: **Nguyễn Mạnh Hùng** · **Nhóm 08**

| Họ tên | MSSV |
|---|---|
| Đinh Phạm Quang Trí | 24820100056 |
| Nguyễn Bảo Khánh | 2380614601 |
| Nguyễn Đức Trường | 2380614167 |

---

## Nội dung

- Chương 1. Nhận diện vật thể
- Chương 2. YOLO
- Chương 3. TensorFlow Lite
- Chương 4. Đưa YOLO vào Flutter bằng gói pub.dev
- Chương 5. AI SEAT: ghế trống theo thời gian thực
- Chương 6. Cài đặt và chạy app
- Chương 7. Các bước demo
- Phụ lục. Xử lý lỗi thường gặp
- Nguồn tham khảo

---

## Chương 1. Nhận diện vật thể

**Nhận diện vật thể** (Object Detection) là việc máy tính nhìn một bức ảnh và tìm ra các vật có trong ảnh. Với mỗi vật, máy cho biết 3 thông tin:

| Thông tin | Ví dụ |
|---|---|
| **Tên vật thể** | người, ghế, cốc, điện thoại |
| **Vị trí** | một khung chữ nhật bao quanh vật |
| **Độ tin cậy** | 0.92, nghĩa là máy chắc chắn 92% |

Nhận diện vật thể khác với **phân loại ảnh**. Phân loại ảnh chỉ gán 1 nhãn cho cả bức ảnh. Nhận diện vật thể tìm được **nhiều vật** cùng lúc và biết **vị trí từng vật**.

## Chương 2. YOLO

**YOLO** là viết tắt của *You Only Look Once*, nghĩa là "chỉ nhìn một lần". Mô hình chỉ cần chạy một lần trên mỗi ảnh, nên rất nhanh và dùng được với camera.

YOLO làm việc theo 4 bước:

1. **Thu nhỏ ảnh** về kích thước cố định 640 × 640.
2. **Dự đoán**: chạy mô hình một lần, được hàng nghìn khung có thể chứa vật.
3. **Lọc ngưỡng**: bỏ các khung có độ tin cậy thấp. App của nhóm dùng ngưỡng **0.4** (40%).
4. **Bỏ khung trùng (NMS)**: nhiều khung cùng đè lên một vật thì chỉ giữ khung tốt nhất.

Nhóm dùng mô hình **YOLO26n** của hãng Ultralytics. Mô hình đã được huấn luyện sẵn với **80 loại vật thể** (bộ dữ liệu COCO). Chữ **n** là *nano*, phiên bản nhỏ nhất, phù hợp với điện thoại.

## Chương 3. TensorFlow Lite

Mô hình YOLO gốc là file **`.pt`**. File này lớn và cần máy tính mạnh. Để chạy trên điện thoại, mô hình được chuyển sang file **`.tflite`** của **TensorFlow Lite** (nay Google gọi là **LiteRT**).

```
File .pt  →  chuyển sang .tflite  →  nhúng vào app  →  chạy trên điện thoại
```

File của nhóm là `yolo26n.tflite`, chỉ nặng **2,8 MB** và được nhúng sẵn trong app. Chạy AI ngay trên điện thoại có 4 lợi ích:

| Lợi ích | Ý nghĩa |
|---|---|
| **Nhanh** | Không phải chờ gửi ảnh qua mạng |
| **Riêng tư** | Ảnh của khách không rời khỏi điện thoại |
| **Offline** | Chạy được khi không có Internet |
| **Nhẹ** | Chỉ vài MB |

## Chương 4. Đưa YOLO vào Flutter bằng gói pub.dev

### 4.1. Các gói sử dụng

Theo yêu cầu của môn học, mọi thư viện đều lấy từ trang **pub.dev**.

| Gói | Công dụng trong app |
|---|---|
| **ultralytics_yolo** 0.8.2 | Chạy mô hình YOLO. `YOLOView` nhận diện qua camera, `YOLO.predict` nhận diện từng ảnh |
| **image_picker** | Chọn video trong máy |
| **video_player** | Đọc độ dài video |
| **fc_native_video_thumbnail** | Cắt khung hình từ video |
| **path_provider** | Lấy thư mục tạm |

Trên pub.dev còn có gói **tflite_flutter** của tensorflow.org. Gói này chạy được mọi file `.tflite`, nhưng lập trình viên phải tự viết phần xử lý ảnh và lọc khung. Nhóm chọn **ultralytics_yolo** vì gói này đã làm sẵn các phần đó.

### 4.2. Cách app nhận diện qua camera

App làm theo hướng dẫn *Quick Start* trên trang pub.dev của gói ultralytics_yolo:

1. Widget **`YOLOView`** mở camera và lấy khung hình liên tục.
2. Mô hình `.tflite` chạy trong phần mã Android, nên giao diện không bị giật.
3. Hàm **`onResult`** trả kết quả về Dart: tên vật, độ tin cậy và khung bao.

```dart
YOLOView(
  modelPath: 'assets/models/yolo26n.tflite',
  task: YOLOTask.detect,
  confidenceThreshold: 0.4,
  onResult: (results) => setState(() => _results = results),
)
```

### 4.3. Hai chức năng của app

Trang chủ app **NHOM8 HAIR STUDIO** có 2 chức năng:

1. **Nhận diện mọi vật thể**: camera thời gian thực, có thanh chỉnh ngưỡng.
2. **AI SEAT – Phân tích video**: tính ghế trống và khách chờ (Chương 5).

Mã nguồn chính:

| File | Nội dung |
|---|---|
| `lib/screens/home_screen.dart` | Trang chủ |
| `lib/screens/detect_screen.dart` | Camera nhận diện |
| `lib/screens/video_seat_screen.dart` | AI SEAT phân tích video |
| `lib/utils/seat_logic.dart` | Thuật toán AI SEAT |

## Chương 5. AI SEAT: ghế trống theo thời gian thực

### 5.1. Ý tưởng

App đặt lịch cắt tóc thường chỉ biết các lịch hẹn trước. App không biết trong tiệm đang có bao nhiêu khách vãng lai, nên khách đến nơi vẫn phải ngồi chờ.

**AI SEAT** là tính năng mới của nhóm. Camera trong tiệm dùng YOLO nhận diện **người** và **ghế**. Hai loại này có sẵn trong 80 loại của mô hình, nên không cần huấn luyện thêm.

### 5.2. Cách tính

| Kết quả | Cách tính |
|---|---|
| **Ghế đang phục vụ** | Có một người che từ 30% diện tích ghế trở lên |
| **Ghế trống** | Các ghế còn lại |
| **Khách chờ** | Số người − số người đang ngồi ghế − số thợ |

App chỉ gửi **các con số** lên máy chủ, ví dụ `{chairs: 2, free: 1, waiting: 0}`. App **không gửi hình ảnh**.

### 5.3. Hai lỗi khi chạy thử

Khi thử trên video tiệm cắt tóc thật, AI bị đánh lừa 2 lần:

1. **Tấm gương**: bóng người thợ trong gương bị đếm là người thật.
2. **Áo choàng**: áo choàng che kín ghế, YOLO không thấy ghế, nên khách đang cắt bị tính là khách chờ.

Kết quả sai: **3 người, 2 khách chờ**.

### 5.4. Cách khắc phục: vùng ghế cố định

Camera trong tiệm được gắn cố định và ghế không di chuyển. Vì vậy chủ tiệm chỉ cần **khoanh vị trí từng ghế và vùng gương một lần**. Sau đó:

- Người nằm trong vùng gương được **bỏ qua**.
- Người chiếm từ 30% vùng ghế trở lên thì ghế đó **đang phục vụ**, kể cả khi ghế bị che.

Kết quả đúng: **2 người, 1 ghế đang phục vụ, 1 ghế trống, 0 khách chờ**.

Trong app có công tắc **"Dùng vùng ghế cố định"** để so sánh kết quả trước và sau.

## Chương 6. Cài đặt và chạy app

### 6.1. Môi trường của nhóm

| Thành phần | Nhóm dùng |
|---|---|
| Máy tính | Windows 11 |
| Phần mềm viết code | VS Code, có cài extension Flutter |
| Thiết bị chạy app | Máy ảo Android **Pixel 7** (RAM 4 GB) |
| Camera | iPhone nối với máy tính qua phần mềm **iVCam** |
| Internet | Không cần khi chạy app |

### 6.2. Chạy app lần đầu

**Bước 1.** Đặt thư mục source code ở đường dẫn **không dấu, không khoảng trắng, không ký tự `&`**. Ví dụ:

```
D:\StudioProjects\Nhom8_Yolo_TFLite
```

**Bước 2.** Bấm đúp file **`setup_windows.bat`**. File này tự cấu hình Android và tải các gói. Chờ đến khi hiện chữ **XONG**. Nếu bị lỗi, làm tay theo file `CAU_HINH_ANDROID_THU_CONG.md`.

**Bước 3.** Mở thư mục bằng VS Code. Bấm tên thiết bị ở góc dưới bên phải, chọn **Start Pixel 7**. Chờ máy ảo hiện màn hình chính.

**Bước 4.** Mở Terminal trong VS Code và gõ:

```
flutter run --release
```

Lần đầu build mất 5–30 phút. Muốn dừng app thì bấm phím **q** trong Terminal.

### 6.3. Dùng iPhone làm camera

Máy ảo không có camera thật, nên nhóm dùng iPhone qua phần mềm **iVCam** (nối bằng cáp USB).

**Bước 1.** Tắt máy ảo đang chạy.

**Bước 2.** Tìm tên webcam của iVCam. Kết quả có dòng `e2eSoft iVCam ... webcam1`:

```
emulator -webcam-list
```

**Bước 3.** Mở máy ảo với camera trước là iPhone:

```
emulator -avd Pixel_7 -camera-back virtualscene -camera-front webcam1
```

**Bước 4.** Chạy app, vào **Nhận diện mọi vật thể**, bấm nút **đổi camera** ở góc trên bên phải.

Lệnh `emulator` nằm trong thư mục `%LOCALAPPDATA%\Android\Sdk\emulator\`.

## Chương 7. Các bước demo

**Phần 1 – Nhận diện mọi vật thể**

1. Mở thẻ **"1. Nhận diện mọi vật thể"**, chuyển sang camera iPhone.
2. Quay vào ghế và một bạn đang ngồi trên ghế.
3. Để ngưỡng **40%**: app chỉ hiện những vật chắc chắn.
4. Kéo ngưỡng xuống **25%**: app hiện thêm vật nhưng dễ sai. Sau đó kéo lại 40%.

**Phần 2 – AI SEAT**

1. Mở thẻ **"2. AI SEAT – Phân tích video"**, bấm **"Phân tích khung hình cắt sẵn"**.
2. Chọn **Số thợ đang làm = 1**.
3. **Tắt** công tắc vùng ghế cố định: app báo sai (3 người, 2 khách chờ).
4. **Bật** công tắc: app báo đúng (2 người, 0 khách chờ). Vùng gương được tô xám.
5. Dòng cuối màn hình là các con số gửi lên máy chủ, không có hình ảnh.

## Phụ lục. Xử lý lỗi thường gặp

| Hiện tượng | Cách xử lý |
|---|---|
| App bản release mở ra là tắt | Tắt thu gọn code trong `build.gradle.kts` (xem file cấu hình thủ công) |
| Không tải được mô hình | Dùng file `yolo26n.tflite` nhúng sẵn trong `assets/models/` |
| Phân tích video đứng ở 0 khung hình | Máy ảo không đọc được video, dùng nút **"Phân tích khung hình cắt sẵn"** |
| Máy ảo báo *System UI isn't responding* | Tăng RAM máy ảo lên 4 GB, cắm sạc laptop |
| Lỗi *Target file "release" not found* | Gõ `--release` liền nhau, không có dấu cách |
| VS Code còn gạch đỏ dù code đúng | Bấm **Ctrl + Shift + P**, chọn **Dart: Restart Analysis Server** |

## Nguồn tham khảo

- Gói ultralytics_yolo: https://pub.dev/packages/ultralytics_yolo
- Gói tflite_flutter: https://pub.dev/packages/tflite_flutter
- Tài liệu Ultralytics YOLO: https://docs.ultralytics.com
- TensorFlow Lite (LiteRT): https://ai.google.dev/edge/litert
- Mô hình YOLO26n: https://github.com/ultralytics/yolo-flutter-app/releases (giấy phép AGPL-3.0)
- Video demo *Barber Shop*, tác giả RDNE Stock project, trang Pexels: https://www.pexels.com/video/barber-shop-7697073/ (giấy phép miễn phí). Repo chỉ chứa 16 khung hình cắt ra, không chứa video gốc.
