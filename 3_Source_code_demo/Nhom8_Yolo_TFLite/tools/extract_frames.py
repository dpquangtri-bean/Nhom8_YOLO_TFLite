"""
Cắt video thành các khung hình JPG (mỗi 0,5 giây một khung) để app phân tích
trên máy ảo. Máy ảo Android thường không giải mã được video H.264 nên phải cắt
sẵn trên máy tính.

Cách dùng (chạy trong thư mục gốc project):
    pip install opencv-python
    python tools/extract_frames.py

Kết quả: assets/frames/frame_000.jpg, frame_001.jpg, ...
Sau đó chạy lại: flutter run --release
"""
import os
import sys

import cv2

SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join("assets", "videos", "demo.mp4")
OUT = os.path.join("assets", "frames")
STEP_SECONDS = 0.5   # giống AppConfig.videoStepMs = 500
MAX_SIDE = 640       # thu nhỏ để YOLO chạy nhanh

if not os.path.exists(SRC):
    sys.exit(f"Không tìm thấy video: {SRC}")

os.makedirs(OUT, exist_ok=True)
for f in os.listdir(OUT):
    if f.endswith(".jpg"):
        os.remove(os.path.join(OUT, f))

cap = cv2.VideoCapture(SRC)
fps = cap.get(cv2.CAP_PROP_FPS) or 24
step = max(1, int(round(fps * STEP_SECONDS)))

i = saved = 0
while True:
    ok, frame = cap.read()
    if not ok:
        break
    if i % step == 0:
        h, w = frame.shape[:2]
        scale = MAX_SIDE / max(h, w)
        if scale < 1:
            frame = cv2.resize(frame, (int(w * scale), int(h * scale)), interpolation=cv2.INTER_AREA)
        cv2.imwrite(os.path.join(OUT, f"frame_{saved:03d}.jpg"), frame, [cv2.IMWRITE_JPEG_QUALITY, 85])
        saved += 1
    i += 1
cap.release()
print(f"Đã cắt {saved} khung hình vào {OUT}")
