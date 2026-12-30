import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ca làm việc (lịch nghỉ của Ca B khác ở vài ngày).
enum WorkShift {
  dayA('Hành chính & Ca A'),
  b('Ca B');

  const WorkShift(this.label);
  final String label;
}

/// Loại ngày nghỉ trong thông báo lịch làm việc.
enum DayKind {
  publicHoliday('Nghỉ lễ', 'Nghỉ lễ hưởng lương'),
  compensation('Hưởng lương', 'Nghỉ bù Tết hưởng lương'),
  company('Không trừ phép', 'Nghỉ công ty hưởng lương, không trừ phép'),
  annualLeave('Trừ phép năm', 'Nghỉ công ty trừ vào phép năm'),

  /// Nghỉ hằng tuần: không tính vào tổng số ngày nghỉ trong năm.
  weekly('Nghỉ hằng tuần', 'Nghỉ hằng tuần');

  const DayKind(this.label, this.description);
  final String label;
  final String description;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Số ngày từ [a] đến [b] (dùng UTC → không lệch khi đổi giờ mùa hè).
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// 1 dòng trong bảng "Lịch nghỉ Lễ, nghỉ Công ty và nghỉ bù".
@immutable
class DayOff {
  final DateTime from;
  final DateTime to;
  final String name;
  final DayKind _kind;

  /// Ca B nghỉ theo loại khác (null = giống Hành chính & Ca A).
  final DayKind? _kindB;

  const DayOff(
    this.from,
    this.name,
    this._kind, {
    DateTime? to,
    DayKind? shiftB,
  }) : to = to ?? from,
       _kindB = shiftB;

  DayKind kind(WorkShift s) => s == WorkShift.b ? (_kindB ?? _kind) : _kind;
  int get days => daysBetween(from, to) + 1;
  bool contains(DateTime d) =>
      daysBetween(from, d) >= 0 && daysBetween(d, to) >= 0;
}

/// Kỳ nghỉ = các [DayOff] liền ngày nhau (vd. 04/02 → 11/02).
@immutable
class WorkBreak {
  final List<DayOff> items;
  const WorkBreak(this.items);

  DateTime get start => items.first.from;
  DateTime get end => items.last.to;
  int get days => daysBetween(start, end) + 1;

  /// Tên ngày lễ trong kỳ nghỉ; không có ngày lễ → tên dòng đầu.
  String get title => items
      .firstWhere(
        (e) => e.kind(WorkShift.dayA) == DayKind.publicHoliday,
        orElse: () => items.first,
      )
      .name;
}

/// Kỳ nghỉ đang diễn ra ([ongoing], [days] = số ngày nghỉ còn lại, tính cả
/// hôm nay) hoặc sắp tới ([days] = số ngày phải chờ).
typedef NextBreak = ({WorkBreak brk, int days, bool ongoing});

/// Lịch làm việc 1 năm.
class WorkYear {
  final int year;

  /// Số + ngày thông báo (hiện dưới tiêu đề lịch).
  final String source;

  /// Xếp theo ngày tăng dần.
  final List<DayOff> items;

  WorkYear({required this.year, required this.source, required this.items});

  DayOff? on(DateTime d) {
    for (final e in items) {
      if (e.contains(d)) return e;
    }
    return null;
  }

  Iterable<DayOff> inMonth(int month) =>
      items.where((e) => e.from.month <= month && e.to.month >= month);

  /// Số ngày nghỉ theo loại (không tính nghỉ hằng tuần).
  Map<DayKind, int> summary(WorkShift s) {
    final out = {
      for (final k in DayKind.values)
        if (k != DayKind.weekly) k: 0,
    };
    for (final e in items) {
      final k = e.kind(s);
      if (k != DayKind.weekly) out[k] = out[k]! + e.days;
    }
    return out;
  }

  /// Số ngày nghỉ còn lại tính từ [today] (kể cả hôm nay, không tính nghỉ
  /// hằng tuần).
  int remaining(WorkShift s, DateTime today) {
    var n = 0;
    for (final e in items) {
      if (e.kind(s) == DayKind.weekly) continue;
      n += (daysBetween(today, e.to) + 1).clamp(0, e.days);
    }
    return n;
  }

  /// Tổng số ngày trong năm (365 / 366).
  int get length => daysBetween(DateTime(year), DateTime(year + 1));

  /// Số ngày đã qua, không tính [today] (trước năm = 0, sau năm = [length]).
  int elapsed(DateTime today) =>
      daysBetween(DateTime(year), today).clamp(0, length);

  late final List<WorkBreak> breaks = () {
    final groups = <List<DayOff>>[];
    for (final e in items) {
      if (groups.isNotEmpty && daysBetween(groups.last.last.to, e.from) == 1) {
        groups.last.add(e);
      } else {
        groups.add([e]);
      }
    }
    return [for (final g in groups) WorkBreak(g)];
  }();
}

/// Lịch làm việc công ty, nhập từ thông báo hằng năm.
///
/// Có thông báo năm mới → thêm 1 [WorkYear] vào [years]; giao diện tự nhận.
abstract final class WorkCalendar {
  static final List<WorkYear> years = [_y2027];

  /// Lịch của năm [now]; chưa có → năm gần nhất sắp tới, hoặc năm cuối cùng.
  static WorkYear yearFor(DateTime now) =>
      years.firstWhere((y) => y.year >= now.year, orElse: () => years.last);

  /// Lịch đúng năm [year]; null = chưa nhập.
  static WorkYear? of(int year) {
    for (final y in years) {
      if (y.year == year) return y;
    }
    return null;
  }

  /// null = đã qua hết các kỳ nghỉ trong lịch hiện có.
  static NextBreak? next(DateTime now) {
    final today = dateOnly(now);
    for (final y in years) {
      for (final b in y.breaks) {
        if (daysBetween(today, b.end) < 0) continue;
        final wait = daysBetween(today, b.start);
        return wait > 0
            ? (brk: b, days: wait, ongoing: false)
            : (brk: b, days: daysBetween(today, b.end) + 1, ongoing: true);
      }
    }
    return null;
  }

  static final _y2027 = WorkYear(
    year: 2027,
    source: 'Thông báo 43/2026/SPC/AD ngày 15/12/2026',
    items: [
      DayOff(DateTime(2027, 1, 1), 'Tết Dương lịch', DayKind.publicHoliday),
      DayOff(DateTime(2027, 2, 4), 'Nghỉ Công ty', DayKind.company),
      DayOff(
        DateTime(2027, 2, 5),
        to: DateTime(2027, 2, 9),
        'Tết Cổ truyền',
        DayKind.publicHoliday,
      ),
      DayOff(
        DateTime(2027, 2, 10),
        'Nghỉ bù Tết',
        DayKind.compensation,
        shiftB: DayKind.annualLeave,
      ),
      DayOff(DateTime(2027, 2, 11), 'Nghỉ Công ty', DayKind.company),
      DayOff(DateTime(2027, 4, 16), 'Giỗ Tổ Hùng Vương', DayKind.publicHoliday),
      DayOff(DateTime(2027, 4, 30), 'Ngày Chiến thắng', DayKind.publicHoliday),
      DayOff(
        DateTime(2027, 5, 1),
        'Ngày Quốc tế Lao động',
        DayKind.publicHoliday,
      ),
      DayOff(DateTime(2027, 6, 19), 'Nghỉ Công ty', DayKind.annualLeave),
      DayOff(
        DateTime(2027, 7, 27),
        'Ngày Tổ quốc tri ân và Thương binh liệt sĩ',
        DayKind.publicHoliday,
      ),
      DayOff(
        DateTime(2027, 9, 2),
        to: DateTime(2027, 9, 3),
        'Quốc khánh',
        DayKind.publicHoliday,
      ),
      DayOff(DateTime(2027, 9, 4), 'Nghỉ Công ty', DayKind.annualLeave),
      DayOff(
        DateTime(2027, 9, 5),
        'Nghỉ hằng tuần',
        DayKind.weekly,
        shiftB: DayKind.annualLeave,
      ),
      DayOff(DateTime(2027, 10, 23), 'Nghỉ Công ty', DayKind.annualLeave),
      DayOff(DateTime(2027, 11, 24), 'Ngày Văn hóa', DayKind.publicHoliday),
    ],
  );
}

/// Ca đang chọn khi xem lịch (nhớ trong SharedPreferences).
abstract final class WorkShiftController {
  static final shift = ValueNotifier(WorkShift.dayA);
  static const _key = 'workcal.shift';

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      shift.value =
          WorkShift.values.asNameMap()[p.getString(_key)] ?? WorkShift.dayA;
    } catch (_) {}
  }

  static Future<void> set(WorkShift s) async {
    shift.value = s;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, s.name);
    } catch (_) {}
  }
}
