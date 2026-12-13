import 'package:flutter/material.dart';

import '../utils/seat_logic.dart';

/// Bảng kết quả AI SEAT: ghế trống, đang phục vụ, khách chờ.
class SeatPanel extends StatelessWidget {
  const SeatPanel({super.key, required this.status});

  final SeatStatus status;

  @override
  Widget build(BuildContext context) {
    final String message;
    final Color color;
    if (status.chairs == 0) {
      message = 'Chưa thấy ghế nào';
      color = Colors.grey;
    } else if (status.free > 0) {
      message = 'Còn ${status.free}/${status.chairs} ghế trống';
      color = Colors.green;
    } else if (status.waiting == 0) {
      message = 'Hết ghế trống, chưa có khách chờ';
      color = Colors.orange;
    } else {
      message = 'Hết ghế, ${status.waiting} khách đang chờ';
      color = Colors.red;
    }

    return Card(
      color: Colors.black.withValues(alpha: 0.7),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.event_seat, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _chip('Ghế trống', status.free, Colors.green),
                _chip('Đang phục vụ', status.seated, Colors.red),
                _chip('Khách chờ', status.waiting, Colors.orange),
                _chip('Người', status.people, Colors.blue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, int value, Color color) => Chip(
        visualDensity: VisualDensity.compact,
        avatar: CircleAvatar(backgroundColor: color, radius: 6),
        label: Text('$label: $value'),
      );
}

/// Vẽ khung lên ảnh: ghế trống (xanh lá), ghế bận (đỏ), người (xanh dương).
/// Toạ độ trong [status] là pixel của ảnh gốc có kích thước [imageSize].
class SeatPainter extends CustomPainter {
  SeatPainter(this.status, this.imageSize);

  final SeatStatus status;
  final Size imageSize;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / imageSize.width;
    final sy = size.height / imageSize.height;
    Rect scale(Rect r) =>
        Rect.fromLTRB(r.left * sx, r.top * sy, r.right * sx, r.bottom * sy);

    void draw(List<Rect> rects, Color color, String label) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      for (final r in rects) {
        final s = scale(r);
        canvas.drawRect(s, paint);
        final tp = TextPainter(
          text: TextSpan(
            text: ' $label ',
            style: TextStyle(
                color: Colors.white,
                backgroundColor: color,
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(s.left, (s.top - tp.height).clamp(0, size.height)));
      }
    }

    // Vùng bỏ qua (gương): khung xám, nền mờ
    for (final z in status.ignoreZones) {
      final s = scale(z);
      canvas.drawRect(s, Paint()..color = Colors.grey.withValues(alpha: 0.35));
      canvas.drawRect(
          s,
          Paint()
            ..color = Colors.grey
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      final tp = TextPainter(
        text: const TextSpan(
          text: ' Bỏ qua: gương ',
          style: TextStyle(
              color: Colors.white,
              backgroundColor: Colors.grey,
              fontSize: 11,
              fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(s.left, s.bottom - tp.height));
    }

    draw(status.peopleBoxes, Colors.blue, 'Người');
    draw(status.freeChairs, Colors.green, 'Ghế trống');
    draw(status.busyChairs, Colors.red, 'Ghế bận');
  }

  @override
  bool shouldRepaint(SeatPainter old) =>
      old.status != status || old.imageSize != imageSize;
}
