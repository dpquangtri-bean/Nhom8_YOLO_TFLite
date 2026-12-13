import 'package:flutter/material.dart';

/// Mức độ đông của tiệm, suy ra từ số người camera nhìn thấy.
enum CrowdLevel { empty, normal, busy }

CrowdLevel crowdLevelOf(int count) {
  if (count == 0) return CrowdLevel.empty;
  if (count <= 3) return CrowdLevel.normal;
  return CrowdLevel.busy;
}

/// Bảng đếm khách: ý tưởng tích hợp vào app đặt lịch cắt tóc.
/// App đặt lịch có thể gửi số này lên server để khách xem tiệm đang đông hay vắng.
class PeopleCounterPanel extends StatelessWidget {
  const PeopleCounterPanel({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final level = crowdLevelOf(count);
    final (String text, Color color, IconData icon) = switch (level) {
      CrowdLevel.empty => ('Tiệm đang vắng', Colors.green, Icons.event_available),
      CrowdLevel.normal => ('Bình thường', Colors.orange, Icons.schedule),
      CrowdLevel.busy => ('Tiệm đang đông', Colors.red, Icons.warning_amber),
    };

    return Card(
      color: Colors.black.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color,
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        text,
                        style: TextStyle(
                          color: color,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Số khách camera nhìn thấy',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
