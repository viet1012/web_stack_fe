import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'holiday_kit.dart';
import 'holiday_quality.dart';
import 'kit_di_san.dart';
import 'kit_giao_thua.dart';
import 'kit_lang_que.dart';
import 'kit_lang_tuyet.dart';
import 'kit_mua_lan.dart';
import 'kit_pho_hoi.dart';
import 'kit_ruoc_den.dart';
import 'kit_tri_an.dart';
import 'kit_vuon_hoa.dart';
import 'kit_xuan_mui.dart';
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

  /// Cánh anh đào + vụn vàng (năm mới kiểu Nhật).
  sakura,
}

/// Dây trang trí mảnh chạy dọc mép trên vùng nội dung.
enum HolidayGarland {
  /// Bóng đèn nhấp nháy (Noel, năm mới).
  bulbs,

  /// Lồng đèn cam mini (Trung thu).
  lanterns,

  /// Cành mai, đào kết hoa + lồng đèn (Tết).
  blossoms,

  /// Dây thừng shimenawa, giấy shide, hoa mơ, đèn chochin (kiểu Nhật).
  shimenawa,

  /// Cờ đuôi nheo đỏ – vàng (lễ quốc gia).
  flags,

  none,
}

/// Theme trang trí: màu, hạt rơi, dây trên mép, phong cảnh, vật ở sidebar.
///
/// Mỗi [VnHoliday] có danh sách theme riêng ([VnHoliday.themes]).
enum HolidayTheme {
  /// Mặt trời mọc đầu năm sau núi Phú Sĩ.
  japan(
    label: 'Bình minh',
    primary: Color(0xFFDB5C8A),
    secondary: Color(0xFFF2B8C6),
    icon: LucideIcons.mountainSnow,
    particles: HolidayParticles.sakura,
    garland: HolidayGarland.shimenawa,
  ),
  maiDao(
    label: 'Mai đào',
    primary: Color(0xFFE0568F),
    secondary: Color(0xFFFFC940),
    icon: LucideIcons.flower2,
    particles: HolidayParticles.blossoms,
    garland: HolidayGarland.blossoms,
  ),
  muaLan(
    label: 'Múa lân',
    primary: Color(0xFFE25A7D),
    secondary: Color(0xFFFFB627),
    icon: LucideIcons.drum,
    kit: MuaLanKit(),
  ),
  phoHoi(
    label: 'Phố hội',
    primary: Color(0xFFE07A1F),
    secondary: Color(0xFFD6409F),
    icon: LucideIcons.lampCeiling,
    kit: PhoHoiKit(),
  ),
  langQue(
    label: 'Làng quê',
    primary: Color(0xFF3F9142),
    secondary: Color(0xFFF2A65A),
    icon: LucideIcons.wheat,
    kit: LangQueKit(),
  ),
  triAn(
    label: 'Tri ân',
    primary: Color(0xFFD08F3C),
    secondary: Color(0xFFE88AA8),
    icon: LucideIcons.flame,
    kit: TriAnKit(),
  ),
  diSan(
    label: 'Di sản',
    primary: Color(0xFF1F9388),
    secondary: Color(0xFFE0A94E),
    icon: LucideIcons.landmark,
    kit: DiSanKit(),
  ),
  xuanMui(
    label: 'Năm Mùi',
    primary: Color(0xFFE59A1F),
    secondary: Color(0xFFE0568F),
    icon: LucideIcons.sprout,
    kit: XuanMuiKit(),
  ),
  giaoThua(
    label: 'Giao thừa',
    primary: Color(0xFF7C6FF0),
    secondary: Color(0xFFF5B83D),
    icon: LucideIcons.alarmClock,
    kit: GiaoThuaKit(),
  ),
  ruocDen(
    label: 'Rước đèn',
    primary: Color(0xFFE8892B),
    secondary: Color(0xFF4FA3C7),
    icon: LucideIcons.star,
    kit: RuocDenKit(),
  ),
  langTuyet(
    label: 'Làng tuyết',
    primary: Color(0xFF3B8FD9),
    secondary: Color(0xFFE6B450),
    icon: LucideIcons.treePine,
    kit: LangTuyetKit(),
  ),
  vuonHoa(
    label: 'Vườn hoa',
    primary: Color(0xFFD45FA6),
    secondary: Color(0xFFF6C344),
    icon: LucideIcons.heart,
    kit: VuonHoaKit(),
  ),
  fireworks(
    label: 'Pháo hoa',
    primary: Color(0xFFFFB300),
    secondary: Color(0xFF38BDF8),
    icon: LucideIcons.partyPopper,
    particles: HolidayParticles.confetti,
    garland: HolidayGarland.bulbs,
  ),
  midAutumn(
    label: 'Trung thu',
    primary: Color(0xFFFF8F00),
    secondary: Color(0xFFFFD54F),
    icon: LucideIcons.moonStar,
    particles: HolidayParticles.lanterns,
    garland: HolidayGarland.lanterns,
  ),
  national(
    label: 'Quốc lễ',
    primary: Color(0xFFF2A81D),
    secondary: Color(0xFFF0718F),
    icon: LucideIcons.flag,
    particles: HolidayParticles.stars,
    garland: HolidayGarland.flags,
  ),
  roses(
    label: 'Hoa hồng',
    primary: Color(0xFFEC407A),
    secondary: Color(0xFFF8BBD0),
    icon: LucideIcons.flower,
    particles: HolidayParticles.petals,
    garland: HolidayGarland.none,
  ),
  christmas(
    label: 'Giáng sinh',
    primary: Color(0xFF2E9E63),
    secondary: Color(0xFFF0718F),
    icon: LucideIcons.snowflake,
    particles: HolidayParticles.snow,
    garland: HolidayGarland.bulbs,
  );

  const HolidayTheme({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.icon,
    this.particles,
    this.garland = HolidayGarland.none,
    this.kit,
  }) : assert((particles == null) != (kit == null));

  final String label;

  /// Màu giao diện của theme (chip, thẻ sidebar, viền khung, quầng sáng), không
  /// phải màu hình vẽ. Tránh đỏ: dễ nhầm với báo lỗi / offline → dùng hồng.
  final Color primary;
  final Color secondary;
  final IconData icon;
  final HolidayParticles? particles;
  final HolidayGarland garland;

  /// Hình vẽ nằm trong file riêng → không dùng [particles], [garland].
  final HolidayKit? kit;

  /// Màu nhấn đủ tương phản trên nền sáng / tối.
  Color accent(bool dark) =>
      dark ? Color.lerp(primary, Colors.white, .28)! : primary;

  /// Tên theme không phân biệt hoa thường; không khớp → null.
  static HolidayTheme? parse(String? raw) {
    final key = raw?.trim().toLowerCase();
    for (final t in values) {
      if (t.name.toLowerCase() == key) return t;
    }
    return null;
  }
}

/// Thứ đang hiện trên trang: dịp lễ (chữ) + theme (hình).
@immutable
class HolidayScene {
  final VnHoliday occasion;
  final HolidayTheme theme;
  const HolidayScene(this.occasion, this.theme);

  String get label => occasion.chipLabel();

  String get greeting => theme == HolidayTheme.japan
      ? 'Akemashite omedetou! Chúc năm mới bình an, may mắn.'
      : occasion.greeting;
}

/// Các ngày lễ Việt Nam (+ Noel) có giao diện riêng.
///
/// Thêm ngày lễ mới: thêm 1 giá trị ở đây + 1 nhánh trong
/// [VnHolidayCalendar._match]. Hình ảnh lấy từ [themes].
enum VnHoliday {
  tet(
    label: 'Chúc Mừng Năm Mới',
    greeting: 'An khang thịnh vượng, vạn sự như ý!',
    themes: [
      HolidayTheme.xuanMui,
      HolidayTheme.maiDao,
      HolidayTheme.muaLan,
      HolidayTheme.phoHoi,
      HolidayTheme.langQue,
      HolidayTheme.giaoThua,
      HolidayTheme.japan,
    ],
  ),
  midAutumn(
    label: 'Tết Trung Thu',
    greeting: 'Trăng tròn đoàn viên, Trung thu an vui!',
    themes: [HolidayTheme.midAutumn, HolidayTheme.ruocDen],
  ),
  hungKings(
    label: 'Giỗ Tổ Hùng Vương',
    greeting: 'Uống nước nhớ nguồn — Giỗ Tổ Hùng Vương 10/3.',
    themes: [HolidayTheme.national],
  ),
  reunification(
    label: 'Mừng 30/4 – 1/5',
    greeting: 'Mừng ngày Thống nhất & Quốc tế Lao động!',
    themes: [HolidayTheme.national],
  ),
  nationalDay(
    label: 'Quốc Khánh 2/9',
    greeting: 'Mừng Quốc khánh nước CHXHCN Việt Nam!',
    themes: [HolidayTheme.national],
  ),
  remembranceDay(
    label: 'Tri ân 27/7',
    greeting: 'Đời đời nhớ ơn các Anh hùng Liệt sĩ, thương binh.',
    themes: [HolidayTheme.triAn],
  ),
  cultureDay(
    label: 'Ngày Văn hóa 24/11',
    greeting: 'Gìn giữ bản sắc, tự hào văn hóa Việt Nam!',
    themes: [HolidayTheme.diSan],
  ),
  womensDay(
    label: 'Quốc tế Phụ nữ 8/3',
    greeting: 'Chúc chị em luôn rạng rỡ và hạnh phúc!',
    themes: [HolidayTheme.roses, HolidayTheme.vuonHoa],
  ),
  vnWomensDay(
    label: 'Phụ nữ Việt Nam 20/10',
    greeting: 'Chúc chị em ngày 20/10 thật nhiều niềm vui!',
    themes: [HolidayTheme.roses, HolidayTheme.vuonHoa],
  ),
  newYear(
    label: 'Happy New Year',
    greeting: 'Chúc mừng năm mới — một năm thật nhiều thành công!',
    themes: [
      HolidayTheme.giaoThua,
      HolidayTheme.japan,
      HolidayTheme.xuanMui,
      HolidayTheme.fireworks,
      HolidayTheme.maiDao,
      HolidayTheme.muaLan,
      HolidayTheme.phoHoi,
      HolidayTheme.langQue,
    ],
  ),
  christmas(
    label: 'Merry Christmas',
    greeting: 'Giáng sinh an lành và ấm áp!',
    themes: [HolidayTheme.christmas, HolidayTheme.langTuyet],
  );

  const VnHoliday({
    required this.label,
    required this.greeting,
    required this.themes,
  });

  /// Nhãn ngắn trên chip header.
  final String label;

  /// Lời chúc (tooltip của chip).
  final String greeting;

  /// Các theme chọn được trong dịp này; đầu tiên = mặc định.
  final List<HolidayTheme> themes;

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

/// 1 lần diễn ra của ngày lễ (gồm cả 2 đầu).
typedef HolidayPeriod = ({VnHoliday holiday, DateTime from, DateTime to});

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
/// - Web: thêm `?holiday=tet` vào URL (`?holiday=off` để tắt); chọn theme:
///   `&style=japan` (tên trong [HolidayTheme], phải thuộc dịp đó); nhảy tới
///   chương truyện: `&chapter=3` (2 dịp Tết: kèm `&style=giaoThua`).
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

  /// Năm mới in trên vật trang trí (tháng 12 = năm sau).
  static int newYearOf(DateTime now) =>
      now.month == 12 ? now.year + 1 : now.year;

  /// Khoảng ngày của [h] đang diễn ra hoặc sắp tới, tính từ [now].
  static HolidayPeriod? periodOf(VnHoliday h, DateTime now) =>
      _scan(now, 0, (x) => x == h);

  /// Dịp lễ kế tiếp sau ngày [day] (khác dịp của chính ngày đó).
  static HolidayPeriod? after(DateTime day) {
    final current = holidayOn(DateTime(day.year, day.month, day.day));
    return _scan(day, 1, (x) => x != current);
  }

  static HolidayPeriod? _scan(
    DateTime base,
    int first,
    bool Function(VnHoliday) test,
  ) {
    DateTime at(int i) => DateTime(base.year, base.month, base.day + i);
    // Năm âm lịch nhuận dài 384 ngày.
    for (var i = first; i <= 390; i++) {
      final h = holidayOn(at(i));
      if (h == null || !test(h)) continue;
      var from = i, to = i;
      while (holidayOn(at(from - 1)) == h) {
        from--;
      }
      while (holidayOn(at(to + 1)) == h) {
        to++;
      }
      return (holiday: h, from: at(from), to: at(to));
    }
    return null;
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
      !l.leap &&
          ((l.month == 12 && l.day >= 23) || (l.month == 1 && l.day <= 10)),
    VnHoliday.midAutumn =>
      !l.leap && l.month == 8 && l.day >= 10 && l.day <= 15,
    VnHoliday.hungKings => !l.leap && l.month == 3 && l.day >= 9 && l.day <= 10,
    VnHoliday.reunification => _inSolar(d, (4, 28), (5, 1)),
    VnHoliday.nationalDay => _inSolar(d, (8, 31), (9, 2)),
    VnHoliday.remembranceDay => _inSolar(d, (7, 26), (7, 27)),
    VnHoliday.cultureDay => _inSolar(d, (11, 23), (11, 24)),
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
/// - [backdrop]: hình nền sau các card; tắt → vẫn còn dây, hạt rơi, sidebar.
/// - [picks]: theme người dùng chọn, nhớ riêng từng dịp lễ. Dịp chưa chọn →
///   theme đầu tiên của dịp đó.
abstract final class HolidayController {
  static final ValueNotifier<VnHoliday?> holiday = ValueNotifier(
    VnHolidayCalendar.current(),
  );
  static final ValueNotifier<bool> effects = ValueNotifier(true);
  static final ValueNotifier<bool> backdrop = ValueNotifier(true);
  static final ValueNotifier<Map<VnHoliday, HolidayTheme>> picks =
      ValueNotifier(const {});

  /// Báo khi bất kỳ thứ gì ở trên đổi.
  static final Listenable changes = Listenable.merge([
    holiday,
    effects,
    backdrop,
    picks,
    HolidayQuality.motion,
    HolidayQuality.auto,
  ]);

  /// null = ngày thường.
  static HolidayScene? get scene {
    final h = holiday.value;
    if (h == null) return null;
    final wanted = picks.value[h] ?? _urlTheme;
    return HolidayScene(
      h,
      h.themes.contains(wanted) ? wanted! : h.themes.first,
    );
  }

  /// [scene] khi đang bật hiệu ứng, ngược lại null.
  static HolidayScene? get activeScene => effects.value ? scene : null;

  static final HolidayTheme? _urlTheme = () {
    try {
      return HolidayTheme.parse(Uri.base.queryParameters['style']);
    } catch (_) {
      return null;
    }
  }();

  /// Xem trước câu chuyện từ 1 trang bất kỳ: `?holiday=midAutumn&chapter=3`
  /// (0 = trang bìa). null = theo giờ trong ngày.
  static final int? storyStart = () {
    try {
      return int.tryParse(Uri.base.queryParameters['chapter'] ?? '');
    } catch (_) {
      return null;
    }
  }();

  static const _prefKey = 'holiday_effects_off';
  static const _backdropKey = 'holiday_backdrop_off';
  static String _pickKey(VnHoliday h) => 'holiday_theme.${h.name}';
  static Timer? _timer;

  static Future<void> load() async {
    SharedPreferences? p;
    try {
      p = await SharedPreferences.getInstance();
      effects.value = !(p.getBool(_prefKey) ?? false);
      backdrop.value = !(p.getBool(_backdropKey) ?? false);
      // URL có `style` (xem trước) → bỏ qua theme đã lưu.
      picks.value = {
        if (_urlTheme == null)
          for (final h in VnHoliday.values)
            h: ?HolidayTheme.parse(p.getString(_pickKey(h))),
      };
    } catch (_) {}
    HolidayQuality.load(p);
    if (_timer != null) return;
    changes.addListener(HolidayQuality.settle);
    _timer = Timer.periodic(const Duration(minutes: 5), (_) {
      holiday.value = VnHolidayCalendar.current();
      HolidayQuality.onNewDay();
    });
  }

  static Future<void> toggleEffects() => setEffects(!effects.value);

  static Future<void> setEffects(bool on) async {
    if (effects.value == on) return;
    effects.value = on;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_prefKey, !on);
    } catch (_) {}
  }

  static Future<void> setBackdrop(bool on) async {
    if (backdrop.value == on) return;
    backdrop.value = on;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_backdropKey, !on);
    } catch (_) {}
  }

  /// Chọn theme cho dịp lễ hiện tại (đang tắt hiệu ứng → bật lại).
  static Future<void> setTheme(HolidayTheme theme) async {
    final h = holiday.value;
    if (h == null) return;
    picks.value = {...picks.value, h: theme};
    await setEffects(true);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_pickKey(h), theme.name);
    } catch (_) {}
  }
}
