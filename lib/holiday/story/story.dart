import '../holiday_kit.dart';
import '../vn_holiday.dart';
import 'christmas.dart';
import 'culture_day.dart';
import 'hung_kings.dart';
import 'mid_autumn.dart';
import 'national_day.dart';
import 'new_year.dart';
import 'remembrance_day.dart';
import 'reunification.dart';
import 'tet.dart';
import 'vn_womens_day.dart';
import 'womens_day.dart';

/// Câu chuyện của dịp lễ [occasion], kể sau tranh bìa của [theme]. null = theme
/// chỉ có tranh nền riêng, đứng nguyên không đổi trang.
///
/// 2 dịp Tết có nhiều theme, mỗi theme là 1 tranh nền → chỉ "Giao thừa" kể
/// chuyện. Các dịp khác: theme nào cũng kể.
///
/// Thêm ngày lễ mới: viết 1 file `story/<tên>.dart` rồi thêm 1 nhánh ở đây.
HolidayStory? storyOf(VnHoliday occasion, HolidayTheme theme) =>
    switch (occasion) {
      VnHoliday.tet ||
      VnHoliday.newYear when theme != HolidayTheme.giaoThua => null,
      VnHoliday.tet => tetStory,
      VnHoliday.newYear => newYearStory,
      VnHoliday.midAutumn => midAutumnStory,
      VnHoliday.hungKings => hungKingsStory,
      VnHoliday.reunification => reunificationStory,
      VnHoliday.nationalDay => nationalDayStory,
      VnHoliday.remembranceDay => remembranceDayStory,
      VnHoliday.cultureDay => cultureDayStory,
      VnHoliday.womensDay => womensDayStory,
      VnHoliday.vnWomensDay => vnWomensDayStory,
      VnHoliday.christmas => christmasStory,
    };
