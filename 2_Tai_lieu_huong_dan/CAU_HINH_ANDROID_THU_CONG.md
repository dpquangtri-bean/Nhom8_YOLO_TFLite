# CẤU HÌNH ANDROID THỦ CÔNG

Thông thường, file **`setup_windows.bat`** đã tự cấu hình Android. Chỉ làm theo hướng dẫn này khi `setup_windows.bat` báo lỗi ở bước **[2/3]**.

Cần sửa 2 file:

| File | Nội dung sửa |
|---|---|
| `android/app/build.gradle.kts` | Phiên bản Android tối thiểu, tắt thu gọn code |
| `android/app/src/main/AndroidManifest.xml` | Quyền camera, tên app |

---

## Bước 1. Sửa file `build.gradle.kts`

Mở file `android/app/build.gradle.kts`.

**1a. Phiên bản Android tối thiểu.** Trong khối `defaultConfig`, đặt `minSdk` bằng **24**. Gói `ultralytics_yolo` chỉ chạy từ Android 7.0 (API 24) trở lên.

```kotlin
defaultConfig {
    minSdk = 24
}
```

**1b. Tắt thu gọn code.** Trong khối `release`, thêm 2 dòng cuối. Nếu không tắt, công cụ R8 sẽ xoá nhầm một phần code và app bản release mở ra là tắt ngay.

```kotlin
release {
    signingConfig = signingConfigs.getByName("debug")
    isMinifyEnabled = false
    isShrinkResources = false
}
```

## Bước 2. Sửa file `AndroidManifest.xml`

Mở file `android/app/src/main/AndroidManifest.xml`.

**2a. Quyền camera.** Thêm dòng sau ngay dưới thẻ `<manifest ...>`. Thiếu dòng này, app không mở được camera.

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

**2b. Tên app.** Trong thẻ `<application ...>`, sửa `android:label` như sau. Đây là tên hiện dưới icon app.

```xml
android:label="NHOM8 HAIR STUDIO"
```

## Bước 3. Chạy lại app

Mở Terminal trong thư mục dự án và gõ lần lượt:

```
flutter clean
flutter pub get
flutter run --release
```

## Kết quả đúng

| Kiểm tra | Kết quả |
|---|---|
| Mở app | App không tự tắt |
| Bấm **"1. Nhận diện mọi vật thể"** | Thấy hình từ camera |
| Tên dưới icon app | **NHOM8 HAIR STUDIO** |
