import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'vn_lunar_calendar.dart';

/// Kiểu hạt rơi / bay trên màn hình.
enum HolidayParticles {
  /// Tuyết rơi (Noel).
  snow,

  /// Hoa mai vàng + hoa đào hồng (Tết).
  blossoms,

  /// Giấy kim tuyến nhiều màu (Tết dương lịch).
  confetti,

  /// Lồng đèn bay lên (Trung thu).
  lanterns,

  /// Sao vàng + giấy đỏ (lễ quốc gia).
  stars,

  /// Cánh hoa hồng (8/3, 20/10).
  petals,
}

/// Dây trang trí mảnh chạy dọc mép trên vùng nội dung.
enum HolidayGarland {
  /// Bóng đèn nhấp nháy (Noel, năm mới).
  bulbs,

  /// Lồng đèn đỏ / cam mini (Tết, Trung thu).
  lanterns,

  /// Cờ đuôi nheo đỏ – vàng (lễ quốc gia).
  flags,

  none,
}

/// Các ngày lễ Việt Nam (+ Noel) có giao diện riêng.
///
/// Thêm ngày lễ mới: thêm 1 giá trị ở đây + 1 nhánh trong
/// [VnHolidayCalendar._match]. Màu / hạt / dây trang trí đọc từ enum này.
enum VnHoliday {
  tet(
    label: 'Chúc Mừng Năm Mới',
    greeting: 'An khang thịnh vượng, vạn sự như ý!',
    primary: Color(0xFFE53935),
    secondary: Color(0xFFFFC940),
    icon: LucideIcons.flower2,
    particles: HolidayParticles.blossoms,
    garland: HolidayGarland.lanterns,
  ),
  midAutumn(
    label: 'Tết Trung Thu',
    greeting: 'Trăng tròn đoàn viên, Trung thu an vui!',
    primary: Color(0xFFFF8F00),
    secondary: Color(0xFFFFD54F),
    icon: LucideIcons.moonStar,
    particles: HolidayParticles.lanterns,
    garland: HolidayGarland.lanterns,
  ),
  hungKings(
    label: 'Giỗ Tổ Hùng Vương',
    greeting: 'Uống nước nhớ nguồn — Giỗ Tổ Hùng Vương 10/3.',
    primary: Color(0xFFE53935),
    secondary: Color(0xFFFFD600),
    icon: LucideIcons.landmark,
    particles: HolidayParticles.stars,
    garland: HolidayGarland.flags,
  ),
  reunification(
    label: 'Mừng 30/4 – 1/5',
    greeting: 'Mừng ngày Thống nhất & Quốc tế Lao động!',
    primary: Color(0xFFE53935),
    secondary: Color(0xFFFFD600),
    icon: LucideIcons.flag,
    particles: HolidayParticles.stars,
    garland: HolidayGarland.flags,
  ),
  nationalDay(
    label: 'Quốc Khánh 2/9',
    greeting: 'Mừng Quốc khánh nước CHXHCN Việt Nam!',
    primary: Color(0xFFE53935),
    secondary: Color(0xFFFFD600),
    icon: LucideIcons.flag,
    particles: HolidayParticles.stars,
    garland: HolidayGarland.flags,
  ),
  womensDay(
    label: 'Quốc tế Phụ nữ 8/3',
    greeting: 'Chúc chị em luôn rạng rỡ và hạnh phúc!',
    primary: Color(0xFFEC407A),
    secondary: Color(0xFFF8BBD0),
    icon: LucideIcons.flower,
    particles: HolidayParticles.petals,
    garland: HolidayGarland.none,
  ),
  vnWomensDay(
    label: 'Phụ nữ Việt Nam 20/10',
    greeting: 'Chúc chị em ngày 20/10 thật nhiều niềm vui!',
    primary: Color(0xFFEC407A),
    secondary: Color(0xFFF8BBD0),
    icon: LucideIcons.flower,
    particles: HolidayParticles.petals,
    garland: HolidayGarland.none,
  ),
  newYear(
    label: 'Happy New Year',
    greeting: 'Chúc mừng năm mới — một năm thật nhiều thành công!',
    primary: Color(0xFFFFB300),
    secondary: Color(0xFF38BDF8),
    icon: LucideIcons.partyPopper,
    particles: HolidayParticles.confetti,
    garland: HolidayGarland.bulbs,
  ),
  christmas(
    label: 'Merry Christmas',
    greeting: 'Giáng sinh an lành và ấm áp!',
    primary: Color(0xFFE53935),
    secondary: Color(0xFF43A047),
    icon: LucideIcons.snowflake,
    particles: HolidayParticles.snow,
    garland: HolidayGarland.bulbs,
  );

  const VnHoliday({
    required this.label,
    required this.greeting,
    required this.primary,
    required this.secondary,
    required this.icon,
    required this.particles,
    required this.garland,
  });

  /// Nhãn ngắn trên chip header.
  final String label;

  /// Lời chúc (tooltip của chip).
  final String greeting;

  final Color primary;
  final Color secondary;
  final IconData icon;
  final HolidayParticles particles;
  final HolidayGarland garland;

  /// Nhãn hiển thị: Tết → "Tết Đinh Mùi" (Tết 2027), còn lại [label].
  String chipLabel([DateTime? now]) => this == VnHoliday.tet
      ? 'Tết ${LunarDate.canChi(VnHolidayCalendar.tetLunarYear(now ?? DateTime.now()))}'
      : label;

  /// "tet" / "christmas" → enum; "off" / "none" → [VnHolidayCalendar.off];
  /// không khớp → null (= theo lịch).
  static Object? parse(String? raw) {
    final key = (raw ?? '').trim().toLowerCase();
    if (key.isEmpty) return null;
    if (key == 'off' || key == 'none') return VnHolidayCalendar.off;
    for (final h in values) {
      if (h.name.toLowerCase() == key) return h;
    }
    return null;
  }
}

/// Chọn ngày lễ đang diễn ra theo lịch (dương + âm).
///
/// Cửa sổ hiển thị (gồm cả 2 đầu):
/// - Tết Nguyên Đán: 23 tháng Chạp → mùng 10 tháng Giêng (AL)
/// - Trung thu: 10/8 → 15/8 (AL)
/// - Giỗ Tổ Hùng Vương: 9/3 → 10/3 (AL)
/// - 30/4 – 1/5: 28/4 → 1/5
/// - Quốc khánh: 31/8 → 2/9
/// - 8/3: 7/3 → 8/3; 20/10: 19/10 → 20/10
/// - Noel: 1/12 → 27/12; Tết dương lịch: 28/12 → 3/1
///
/// Trùng nhau thì ưu tiên theo thứ tự trong [VnHoliday] (Tết trước).
///
/// Xem trước 1 ngày lễ bất kỳ (không cần đổi giờ máy):
/// - Web: thêm `?holiday=tet` vào URL (`?holiday=off` để tắt).
/// - Build: `--dart-define=HOLIDAY=midAutumn`.
abstract final class VnHolidayCalendar {
  /// Giá trị override "tắt trang trí".
  static const Object off = _Off();

  /// Test / debug: ép ngày lễ (VnHoliday) hoặc [off]; null = theo lịch.
  static Object? debugOverride;

  static const String _define = String.fromEnvironment('HOLIDAY');

  static Object? _urlOverride() {
    try {
      return VnHoliday.parse(Uri.base.queryParameters['holiday']);
    } catch (_) {
      return null;
    }
  }

  static DateTime? _cachedDay;
  static VnHoliday? _cachedHoliday;

  /// Ngày lễ hôm nay (đã áp override), null = ngày thường.
  static VnHoliday? current([DateTime? now]) {
    final forced = debugOverride ?? VnHoliday.parse(_define) ?? _urlOverride();
    if (forced is VnHoliday) return forced;
    if (identical(forced, off)) return null;

    final n = now ?? DateTime.now();
    final day = DateTime(n.year, n.month, n.day);
    if (day != _cachedDay) {
      _cachedDay = day;
      _cachedHoliday = holidayOn(day);
    }
    return _cachedHoliday;
  }

  /// Ngày lễ của [date] theo lịch (không áp override).
  static VnHoliday? holidayOn(DateTime date) {
    final lunar = VnLunarCalendar.fromSolar(date);
    for (final h in VnHoliday.values) {
      if (_match(h, date, lunar)) return h;
    }
    return null;
  }

  /// Năm âm lịch của Tết đang diễn ra (đến mùng 10 tháng Giêng) hoặc Tết sắp
  /// tới (mọi ngày khác → năm sau). Vd. 12/2026 (AL tháng 10–11 Bính Ngọ)
  /// → 2027 "Đinh Mùi", để xem trước `?holiday=tet` cũng ra đúng năm.
  static int tetLunarYear(DateTime date) {
    final lunar = VnLunarCalendar.fromSolar(date);
    final inTet = !lunar.leap && lunar.month == 1 && lunar.day <= 10;
    return inTet ? lunar.year : lunar.year + 1;
  }

  static bool _inSolar(DateTime d, (int, int) from, (int, int) to) {
    final v = d.month * 100 + d.day;
    final a = from.$1 * 100 + from.$2;
    final b = to.$1 * 100 + to.$2;
    // cửa sổ vắt qua năm mới (vd. 28/12 → 3/1)
    return a <= b ? v >= a && v <= b : v >= a || v <= b;
  }

  static bool _match(VnHoliday h, DateTime d, LunarDate l) => switch (h) {
    VnHoliday.tet =>
      !l.leap && ((l.month == 12 && l.day >= 23) || (l.month == 1 && l.day <= 10)),
    VnHoliday.midAutumn => !l.leap && l.month == 8 && l.day >= 10 && l.day <= 15,
    VnHoliday.hungKings => !l.leap && l.month == 3 && l.day >= 9 && l.day <= 10,
    VnHoliday.reunification => _inSolar(d, (4, 28), (5, 1)),
    VnHoliday.nationalDay => _inSolar(d, (8, 31), (9, 2)),
    VnHoliday.womensDay => _inSolar(d, (3, 7), (3, 8)),
    VnHoliday.vnWomensDay => _inSolar(d, (10, 19), (10, 20)),
    VnHoliday.newYear => _inSolar(d, (12, 28), (1, 3)),
    VnHoliday.christmas => _inSolar(d, (12, 1), (12, 27)),
  };
}

class _Off {
  const _Off();
}

/// Trạng thái ngày lễ dùng chung cho UI.
///
/// - [holiday]: ngày lễ hiện tại, tự kiểm tra lại mỗi 5 phút (qua nửa đêm
///   khi tab vẫn mở → đổi giao diện mà không cần reload).
/// - [effects]: người dùng bật / tắt hiệu ứng (lưu SharedPreferences).
abstract final class HolidayController {
  static final ValueNotifier<VnHoliday?> holiday = ValueNotifier(
    VnHolidayCalendar.current(),
  );
  static final ValueNotifier<bool> effects = ValueNotifier(true);

  static const _prefKey = 'holiday_effects_off';
  static Timer? _timer;

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      effects.value = !(p.getBool(_prefKey) ?? false);
    } catch (_) {}
    _timer ??= Timer.periodic(
      const Duration(minutes: 5),
      (_) => holiday.value = VnHolidayCalendar.current(),
    );
  }

  static Future<void> toggleEffects() async {
    effects.value = !effects.value;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_prefKey, !effects.value);
    } catch (_) {}
  }
}
