import 'package:flutter/material.dart';

/// Bộ hình của 1 theme trang trí, nằm gọn trong 1 file `kit_*.dart`.
///
/// Chuyển động, gộp sprite, mờ dần, tạm dừng… do `holiday_decor.dart` và
/// `holiday_props.dart` lo; ở đây chỉ mô tả hình. Hình trong [drops], [hangs],
/// [scenes], [strip] chỉ vẽ **1 lần** thành ảnh. Riêng [prop] và [companion]
/// chạy lại mỗi khung (~15 lần/giây) → phần đứng yên phải qua `stampProp`.
abstract class HolidayKit {
  const HolidayKit();

  /// Tiền tố tên ảnh vẽ sẵn, không trùng giữa các bộ.
  String get id;

  // ---------------------------------------------------------- hạt rơi

  List<KitDrop> get drops;

  /// Diện tích (px²) cho 1 hạt: càng lớn càng thưa.
  double get density => 17000;

  // ---------------------------------------------------------- dây mép trên

  /// Đồ treo trên dây, lặp lại theo từng nhịp võng.
  List<KitHang> get hangs;

  /// Bề ngang mong muốn của 1 nhịp (px).
  double get span => 230;

  Color wireColor(bool dark);
  double get wireWidth => .9;

  // ---------------------------------------------------------- phong cảnh

  /// Tranh ở chân trang, sau nội dung.
  List<KitScene> get scenes;

  /// Dải hoạ tiết lặp ngang sát chân trang (sóng nước, ruộng lúa…).
  KitStrip? get strip => null;

  // ---------------------------------------------------------- vật đặc trưng

  /// Vật chính: khung thiết kế 120 x 120, mặt đất y = 118. [v] chạy 0 → 1 mỗi
  /// 12 giây rồi lặp (chuyển động phải khép kín); [k] = px màn hình / 1 đơn vị.
  void prop(Canvas c, double v, double k);

  /// Bề ngang bạn đồng hành (khung thiết kế cao 120).
  double get companionWidth;

  /// Bạn đồng hành đứng bên phải vật chính, cùng quy ước với [prop].
  void companion(Canvas c, double v, double k);
}

/// 1 loại hạt rơi; gốc toạ độ khi vẽ = giữa hình.
class KitDrop {
  final Size size;
  final void Function(Canvas c, bool dark) paint;

  /// Độ thường gặp so với các loại khác.
  final int weight;

  /// Lật 3D khi rơi (cánh hoa, giấy, lá). false = chỉ xoay (bông hoa, đồng xu).
  final bool flip;

  /// Khoảng cỡ ngẫu nhiên.
  final double min, max;
  final double alpha;

  const KitDrop(
    this.size,
    this.paint, {
    this.weight = 1,
    this.flip = true,
    this.min = .55,
    this.max = 1.05,
    this.alpha = .92,
  });
}

/// 1 loại đồ treo trên dây; gốc toạ độ khi vẽ = chỗ treo (giữa mép trên), hoặc
/// giữa hình nếu [centered].
class KitHang {
  final Size size;
  final void Function(Canvas c, bool dark) paint;

  /// Vị trí trong 1 nhịp: (0..1 theo bề ngang, px thêm so với dây, cỡ).
  final List<(double, double, double)> at;

  /// Biên độ đung đưa (rad).
  final double swing;
  final bool centered;

  /// Sáng tối luân phiên (đèn, quầng sáng).
  final bool blink;

  const KitHang(
    this.size,
    this.paint, {
    required this.at,
    this.swing = .12,
    this.centered = false,
    this.blink = false,
  });
}

/// 1 bức tranh ở chân trang, chỉ lộ ra ở khoảng trống của lưới card.
class KitScene {
  final String name;
  final Size size;
  final void Function(Canvas c, bool dark) paint;

  /// 0 = sát trái, 1 = sát phải.
  final double x;

  /// Bề ngang tối đa so với trang (màn hẹp → thu nhỏ theo).
  final double maxWidth;

  /// Cách mép dưới (px).
  final double lift;

  /// Vẽ đè lên [HolidayKit.strip].
  final bool front;

  /// Độ đậm ở nền tối / sáng.
  final double darkAlpha, lightAlpha;

  const KitScene(
    this.name,
    this.size,
    this.paint, {
    this.x = 0,
    this.maxWidth = .9,
    this.lift = 0,
    this.front = false,
    this.darkAlpha = .78,
    this.lightAlpha = .85,
  });
}

/// 1 chương của câu chuyện: lời kể ngắn + 1 bức tranh.
class KitChapter {
  /// Mốc thời gian, vd "23 tháng Chạp".
  final String when;

  /// Việc xảy ra, vd "Tiễn ông Táo về trời".
  final String what;
  final KitScene scene;

  const KitChapter(this.when, this.what, this.scene);

  /// Thời lượng 1 chương và thời gian mờ dần sang chương sau.
  static const seconds = 40.0, fade = 3.0;
}

/// Câu chuyện của 1 ngày lễ. Trang bìa là tranh riêng của theme, rồi lần lượt
/// tới các [chapters], hết lại về bìa. Mỗi trang [KitChapter.seconds] giây, mờ
/// dần sang trang sau, kèm 1 dòng lời kể.
class HolidayStory {
  final List<KitChapter> chapters;

  const HolidayStory(this.chapters);
}

/// 1 ô hoạ tiết lặp ngang liền mạch, sát mép dưới trang.
class KitStrip {
  final Size size;
  final void Function(Canvas c, bool dark) paint;

  /// Trôi ngang liên tục (px/giây): sông nước, mây. 0 = chỉ đung đưa theo
  /// cả cảnh.
  final double flow;

  const KitStrip(this.size, this.paint, {this.flow = 0});
}
