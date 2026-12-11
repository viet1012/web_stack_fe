import 'dart:math' as math;

/// Ngay am lich Viet Nam (mui gio +7).
class LunarDate {
  final int day;
  final int month;
  final int year;

  /// Thang nhuan (vd. "thang 6 nhuan").
  final bool leap;

  const LunarDate(this.day, this.month, this.year, {this.leap = false});

  /// Ten nam can chi, vd. 2026 -> "Bính Ngọ".
  static String canChi(int lunarYear) {
    const can = ['Giáp', 'Ất', 'Bính', 'Đinh', 'Mậu', 'Kỷ', 'Canh', 'Tân', 'Nhâm', 'Quý'];
    const chi = ['Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', 'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi'];
    return '${can[(lunarYear + 6) % 10]} ${chi[(lunarYear + 8) % 12]}';
  }

  @override
  bool operator ==(Object other) =>
      other is LunarDate &&
      other.day == day &&
      other.month == month &&
      other.year == year &&
      other.leap == leap;

  @override
  int get hashCode => Object.hash(day, month, year, leap);

  @override
  String toString() => '$day/$month${leap ? 'N' : ''}/$year (AL)';
}

/// Doi duong lich -> am lich Viet Nam (thuat toan thien van cua Ho Ngoc Duc,
/// mui gio +7). Khong can goi API / package ngoai: chay offline tren TV.
abstract final class VnLunarCalendar {
  static const double _tz = 7.0;

  static LunarDate fromSolar(DateTime date) {
    final dayNumber = _jdFromDate(date.day, date.month, date.year);
    final k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
    var monthStart = _newMoonDay(k + 1);
    if (monthStart > dayNumber) monthStart = _newMoonDay(k);

    var a11 = _lunarMonth11(date.year);
    var b11 = a11;
    int lunarYear;
    if (a11 >= monthStart) {
      lunarYear = date.year;
      a11 = _lunarMonth11(date.year - 1);
    } else {
      lunarYear = date.year + 1;
      b11 = _lunarMonth11(date.year + 1);
    }

    final lunarDay = dayNumber - monthStart + 1;
    final diff = ((monthStart - a11) / 29).floor();
    var leap = false;
    var lunarMonth = diff + 11;
    if (b11 - a11 > 365) {
      final leapMonthDiff = _leapMonthOffset(a11);
      if (diff >= leapMonthDiff) {
        lunarMonth = diff + 10;
        if (diff == leapMonthDiff) leap = true;
      }
    }
    if (lunarMonth > 12) lunarMonth -= 12;
    if (lunarMonth >= 11 && diff < 4) lunarYear -= 1;

    return LunarDate(lunarDay, lunarMonth, lunarYear, leap: leap);
  }

  // ------------------------------------------------------------ helpers

  static int _jdFromDate(int dd, int mm, int yy) {
    final a = (14 - mm) ~/ 12;
    final y = yy + 4800 - a;
    final m = mm + 12 * a - 3;
    var jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
    if (jd < 2299161) {
      jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - 32083;
    }
    return jd;
  }

  /// Thoi diem trung (new moon) thu [k] tinh tu 1/1/1900 (Julian day).
  static double _newMoon(int k) {
    final t = k / 1236.85;
    final t2 = t * t;
    final t3 = t2 * t;
    const dr = math.pi / 180;
    var jd1 = 2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
    jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
    final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
    var c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) + 0.0021 * math.sin(2 * dr * m);
    c1 = c1 - 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
    c1 = c1 - 0.0004 * math.sin(dr * 3 * mpr);
    c1 = c1 + 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
    c1 = c1 - 0.0074 * math.sin(dr * (m - mpr)) + 0.0004 * math.sin(dr * (2 * f + m));
    c1 = c1 - 0.0004 * math.sin(dr * (2 * f - m)) - 0.0006 * math.sin(dr * (2 * f + mpr));
    c1 = c1 + 0.0010 * math.sin(dr * (2 * f - mpr)) + 0.0005 * math.sin(dr * (2 * mpr + m));
    final double deltaT;
    if (t < -11) {
      deltaT = 0.001 + 0.000839 * t + 0.0002261 * t2 - 0.00000845 * t3 - 0.000000081 * t * t3;
    } else {
      deltaT = -0.000278 + 0.000265 * t + 0.000262 * t2;
    }
    return jd1 + c1 - deltaT;
  }

  static int _newMoonDay(int k) => (_newMoon(k) + 0.5 + _tz / 24).floor();

  /// Kinh do mat troi (radian, 0..2pi) tai Julian day [jdn].
  static double _sunLongitudeAt(double jdn) {
    final t = (jdn - 2451545.0) / 36525;
    final t2 = t * t;
    const dr = math.pi / 180;
    final m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
    var dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
    dl += (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) + 0.000290 * math.sin(dr * 3 * m);
    var l = (l0 + dl) * dr;
    l -= math.pi * 2 * (l / (math.pi * 2)).floor();
    return l;
  }

  /// Cung hoang dao (0..11) cua mat troi luc dau ngay [dayNumber].
  static int _sunLongitude(int dayNumber) =>
      (_sunLongitudeAt(dayNumber - 0.5 - _tz / 24) / math.pi * 6).floor();

  /// Ngay bat dau thang 11 am lich cua nam [yy].
  static int _lunarMonth11(int yy) {
    final off = _jdFromDate(31, 12, yy) - 2415021;
    final k = (off / 29.530588853).floor();
    var nm = _newMoonDay(k);
    if (_sunLongitude(nm) >= 9) nm = _newMoonDay(k - 1);
    return nm;
  }

  static int _leapMonthOffset(int a11) {
    final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    var i = 1;
    var arc = _sunLongitude(_newMoonDay(k + i));
    int last;
    do {
      last = arc;
      i++;
      arc = _sunLongitude(_newMoonDay(k + i));
    } while (arc != last && i < 14);
    return i - 1;
  }
}
