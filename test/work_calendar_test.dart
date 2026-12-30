import 'package:flutter_test/flutter_test.dart';
import 'package:web_stack/calendar/work_calendar.dart';
import 'package:web_stack/holiday/vn_lunar_calendar.dart';

void main() {
  final y = WorkCalendar.yearFor(DateTime(2027, 6, 1));

  test('tổng số ngày nghỉ khớp bảng 2 của thông báo 43/2026/SPC/AD', () {
    expect(y.summary(WorkShift.dayA), {
      DayKind.publicHoliday: 13,
      DayKind.compensation: 1,
      DayKind.company: 2,
      DayKind.annualLeave: 3,
    });
    expect(y.summary(WorkShift.b), {
      DayKind.publicHoliday: 13,
      DayKind.compensation: 0,
      DayKind.company: 2,
      DayKind.annualLeave: 5,
    });
  });

  test('thứ trong tuần khớp bảng 1 của thông báo', () {
    expect(
      [for (final e in y.items) e.from.weekday],
      [5, 4, 5, 3, 4, 5, 5, 6, 6, 2, 4, 6, 7, 6, 3],
    );
  });

  test('gộp các ngày nghỉ liền nhau thành kỳ nghỉ', () {
    expect(
      [for (final b in y.breaks) (b.title, b.days)],
      [
        ('Tết Dương lịch', 1),
        ('Tết Cổ truyền', 8),
        ('Giỗ Tổ Hùng Vương', 1),
        ('Ngày Chiến thắng', 2),
        ('Nghỉ Công ty', 1),
        ('Ngày Tổ quốc tri ân và Thương binh liệt sĩ', 1),
        ('Quốc khánh', 4),
        ('Nghỉ Công ty', 1),
        ('Ngày Văn hóa', 1),
      ],
    );
  });

  test('kỳ nghỉ kế tiếp: trước, trong, sau kỳ nghỉ và hết lịch', () {
    (String, int, bool)? at(DateTime d) {
      final n = WorkCalendar.next(d);
      return n == null ? null : (n.brk.title, n.days, n.ongoing);
    }

    expect(at(DateTime(2026, 12, 29, 23, 59)), ('Tết Dương lịch', 3, false));
    expect(at(DateTime(2027, 1, 1, 8)), ('Tết Dương lịch', 1, true));
    expect(at(DateTime(2027, 1, 2)), ('Tết Cổ truyền', 33, false));
    expect(at(DateTime(2027, 2, 4)), ('Tết Cổ truyền', 8, true));
    expect(at(DateTime(2027, 2, 11, 23)), ('Tết Cổ truyền', 1, true));
    expect(at(DateTime(2027, 11, 25)), null);
  });

  test('ngày đã qua và ngày nghỉ còn lại', () {
    final y = WorkCalendar.of(2027)!;
    expect(WorkCalendar.of(2026), isNull);
    expect(y.length, 365);

    expect(y.elapsed(DateTime(2026, 12, 29)), 0);
    expect(y.elapsed(DateTime(2027, 1, 1)), 0);
    expect(y.elapsed(DateTime(2027, 12, 31)), 364);
    expect(y.elapsed(DateTime(2028, 1, 5)), 365);

    int left(DateTime d, [WorkShift s = WorkShift.dayA]) => y.remaining(s, d);
    for (final s in WorkShift.values) {
      final total = y.summary(s).values.fold(0, (a, b) => a + b);
      expect(left(DateTime(2026, 12, 29), s), total);
    }
    expect(left(DateTime(2027, 1, 1)), 19);
    expect(left(DateTime(2027, 1, 2)), 18);
    expect(left(DateTime(2027, 2, 6)), 16); // qua 01/01, 04/02, 05/02
    expect(left(DateTime(2027, 11, 24)), 1);
    expect(left(DateTime(2027, 11, 25)), 0);
  });

  test('âm lịch khớp trang lịch (29 Chạp = 05/02, mùng 1 = 06/02)', () {
    expect(
      VnLunarCalendar.fromSolar(DateTime(2027, 2, 5)),
      const LunarDate(29, 12, 2026),
    );
    expect(
      VnLunarCalendar.fromSolar(DateTime(2027, 2, 6)),
      const LunarDate(1, 1, 2027),
    );
    expect(
      VnLunarCalendar.fromSolar(DateTime(2027, 4, 16)),
      const LunarDate(10, 3, 2027),
    );
  });
}
