"""
Export mô hình YOLO sang TensorFlow Lite (LiteRT) để nhúng vào app Flutter.

Chỉ cần khi muốn app chạy OFFLINE hoặc dùng mô hình tự huấn luyện.
Mặc định app dùng mô hình chính thức 'yolo26n' do plugin tự tải.

Cách dùng:
    pip install -U ultralytics        # cần ultralytics >= 8.4.142
    python export_model.py

Sau khi chạy xong:
    1. Copy file .tflite vừa tạo vào demo_app/assets/models/yolo26n.tflite
    2. Trong demo_app/lib/utils/app_config.dart đặt useBundledModel = true
"""

from ultralytics import YOLO

# yolo26n = bản "nano": nhỏ nhất, nhanh nhất, phù hợp điện thoại.
model = YOLO("yolo26n.pt")  # tự tải trọng số đã huấn luyện trên COCO (80 lớp)

# format="litert" = TensorFlow Lite. imgsz=640 là kích thước ảnh đầu vào.
path = model.export(format="litert", nms=None, imgsz=640)
print("Đã export:", path)
