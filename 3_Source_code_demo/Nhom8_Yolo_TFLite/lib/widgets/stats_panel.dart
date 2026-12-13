import 'package:flutter/material.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';

import '../utils/labels_vi.dart';

/// Thống kê số lượng từng loại vật thể trong khung hình hiện tại.
class StatsPanel extends StatelessWidget {
  const StatsPanel({super.key, required this.results});

  final List<YOLOResult> results;

  @override
  Widget build(BuildContext context) {
    // Gom nhóm theo tên lớp: {'person': 2, 'cup': 1, ...} (Map – Bài 2)
    final counts = <String, int>{};
    for (final r in results) {
      counts[r.className] = (counts[r.className] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      color: Colors.black.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Phát hiện ${results.length} vật thể',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (entries.isNotEmpty) const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in entries)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${labelVi(e.key)}: ${e.value}'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
