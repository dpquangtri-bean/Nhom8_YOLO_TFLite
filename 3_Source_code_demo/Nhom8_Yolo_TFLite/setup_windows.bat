@echo off
rem ============================================================
rem  Nhom 8 - YOLO & TensorFlow Lite tren Flutter (AI SEAT)
rem  Chay file nay 1 lan sau khi giai nen (double-click).
rem  Viec no lam:
rem    1. flutter create: tao thu muc android\ (khong ghi de lib\)
rem    2. Sua minSdk = 24 va them quyen CAMERA
rem    3. flutter pub get: tai cac goi tu pub.dev
rem ============================================================
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay lenh flutter. Hay cai Flutter va them vao PATH.
  pause
  exit /b 1
)

echo.
echo [1/3] Tao thu muc android ...
call flutter create --project-name nhom8_yolo_tflite --org com.nhom8 --platforms android .
if errorlevel 1 (
  echo [LOI] flutter create that bai. Xem dong chu do o tren.
  pause
  exit /b 1
)
if exist "test\widget_test.dart" del "test\widget_test.dart"

echo.
echo [2/3] Sua minSdk = 24 va them quyen CAMERA ...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\patch_android.ps1"
if errorlevel 1 (
  echo [LOI] Khong sua duoc file Android. Lam tay theo 2_Tai_lieu_huong_dan\CAU_HINH_ANDROID_THU_CONG.md
  pause
  exit /b 1
)

echo.
echo [3/3] Tai cac goi tu pub.dev ...
call flutter pub get
if errorlevel 1 (
  echo [LOI] flutter pub get that bai. Thu chay: flutter upgrade
  pause
  exit /b 1
)

echo.
echo ============================================================
echo  XONG. Mo thu muc nay bang VS Code, cam dien thoai, roi chay:
echo      flutter run --release
echo ============================================================
pause
