import 'dart:math';
import 'dart:ui' show Rect, Size;

import 'package:ultralytics_yolo/ultralytics_yolo.dart';

/// "Vùng ghế cố định" của một tiệm.
///
/// Camera trong tiệm gắn cố định, ghế cũng không di chuyển. Vì vậy chủ tiệm
/// chỉ cần khoanh vị trí từng ghế MỘT LẦN, cùng những vùng cần bỏ qua
/// (ví dụ tấm gương: YOLO thấy bóng người trong gương và đếm nhầm là người).
///
/// Toạ độ dạng tỉ lệ 0..1 theo khung hình (0 = mép trái/trên, 1 = mép phải/dưới),
/// nên dùng được cho mọi kích thước ảnh.
class SeatLayout {
  const SeatLayout({
    required this.name,
    required this.chairs,
    this.ignoreZones = const [],
  });

  final String name;

  /// Vị trí các ghế cắt tóc.
  final List<Rect> chairs;

  /// Vùng bỏ qua: người có tâm khung nằm trong vùng này không được đếm.
  final List<Rect> ignoreZones;

  /// Bố trí của cảnh trong video demo: 1 ghế trống bên trái,
  /// 1 ghế đang cắt tóc ở giữa, tấm gương phía sau.
  static const demoShop = SeatLayout(
    name: 'Tiệm demo (2 ghế + 1 gương)',
    chairs: [
      Rect.fromLTRB(0.18, 0.50, 0.42, 0.98), // ghế trống bên trái
      Rect.fromLTRB(0.52, 0.50, 0.82, 1.00), // ghế đang cắt tóc
    ],
    ignoreZones: [
      Rect.fromLTRB(0.33, 0.05, 0.58, 0.45), // tấm gương
    ],
  );
}

/// Kết quả của AI SEAT cho một khung hình.
class SeatStatus {
  const SeatStatus({
    required this.peopleBoxes,
    required this.busyChairs,
    required this.freeChairs,
    required this.barbers,
    this.ignoreZones = const [],
    this.ignoredPeople = 0,
  });

  static const empty = SeatStatus(
      peopleBoxes: [], busyChairs: [], freeChairs: [], barbers: 0);

  final List<Rect> peopleBoxes;
  final List<Rect> busyChairs;
  final List<Rect> freeChairs;

  /// Vùng bỏ qua (đã đổi sang pixel), để vẽ lên ảnh.
  final List<Rect> ignoreZones;

  /// Số "người" bị bỏ qua vì nằm trong vùng gương.
  final int ignoredPeople;

  /// Số thợ đang làm ca (tiệm biết sẵn, lấy từ app đặt lịch).
  final int barbers;

  int get chairs => busyChairs.length + freeChairs.length;
  int get free => freeChairs.length;
  int get seated => busyChairs.length;
  int get people => peopleBoxes.length;

  /// Khách đang chờ = người trong ảnh - người đang ngồi ghế - thợ.
  int get waiting => max(0, people - seated - barbers);

  /// Chỉ những con số này được gửi lên API, không gửi ảnh.
  Map<String, int> toJson() =>
      {'chairs': chairs, 'free': free, 'seated': seated, 'waiting': waiting};
}

/// AI SEAT: từ kết quả YOLO (gói ultralytics_yolo trên pub.dev) suy ra
/// ghế nào đang bận, ghế nào trống và có bao nhiêu khách đang chờ.
///
/// - Chỉ dùng 2 lớp có sẵn của mô hình COCO: 'person' và 'chair'.
/// - YOLOResult.boundingBox có kiểu Rect (pixel), nên dùng được Rect.intersect.
/// - Ghế bận khi phần giao với khung một người >= [overlap] diện tích ghế.
///
/// Hai chế độ:
/// - [layout] = null  : TỰ ĐỘNG, ghế lấy từ YOLO (lớp 'chair').
///   Hạn chế: ghế bị áo choàng che thì YOLO không thấy; bóng trong gương bị
///   đếm là người.
/// - [layout] khác null: VÙNG GHẾ CỐ ĐỊNH, ghế lấy từ bố trí của tiệm, người
///   trong vùng bỏ qua (gương) bị loại. Cần [imageSize] để đổi tỉ lệ sang pixel.
SeatStatus computeSeatStatus(
  List<YOLOResult> results, {
  int barbers = 1,
  double overlap = 0.3,
  SeatLayout? layout,
  Size? imageSize,
}) {
  List<Rect> boxes(String name) => results
      .where((r) => r.className == name)
      .map((r) => r.boundingBox)
      .toList();

  var people = boxes('person');
  List<Rect> chairs;
  var ignore = <Rect>[];
  var ignored = 0;

  if (layout != null && imageSize != null) {
    Rect toPixel(Rect r) => Rect.fromLTRB(
          r.left * imageSize.width,
          r.top * imageSize.height,
          r.right * imageSize.width,
          r.bottom * imageSize.height,
        );
    chairs = layout.chairs.map(toPixel).toList();
    ignore = layout.ignoreZones.map(toPixel).toList();

    final kept = people
        .where((p) => !ignore.any((z) => z.contains(p.center)))
        .toList();
    ignored = people.length - kept.length;
    people = kept;
  } else {
    chairs = boxes('chair');
  }

  bool busy(Rect c) => people.any((p) {
        final o = c.intersect(p);
        return o.width > 0 &&
            o.height > 0 &&
            o.width * o.height >= overlap * c.width * c.height;
      });

  return SeatStatus(
    peopleBoxes: people,
    busyChairs: chairs.where(busy).toList(),
    freeChairs: chairs.where((c) => !busy(c)).toList(),
    barbers: barbers,
    ignoreZones: ignore,
    ignoredPeople: ignored,
  );
}
