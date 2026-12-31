import 'dart:ui' show FrameTiming;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_stack/holiday/holiday_clock.dart';
import 'package:web_stack/holiday/holiday_quality.dart';
import 'package:web_stack/holiday/vn_holiday.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('mốc ngày lễ: năm mới dương lịch và Tết 2027', () {
    VnHoliday? on(int y, int m, int d) =>
        VnHolidayCalendar.holidayOn(DateTime(y, m, d));
    expect(on(2026, 12, 27), VnHoliday.christmas);
    expect(on(2026, 12, 28), VnHoliday.newYear);
    expect(on(2027, 1, 3), VnHoliday.newYear);
    expect(on(2027, 1, 4), isNull);
    expect(on(2027, 1, 30), VnHoliday.tet); // 23 tháng Chạp
    expect(on(2027, 2, 6), VnHoliday.tet); // mùng 1
    expect(on(2027, 2, 15), VnHoliday.tet); // mùng 10
    expect(on(2027, 2, 16), isNull);
  });

  test('khoảng ngày của dịp lễ và dịp kế tiếp', () {
    HolidayPeriod p(VnHoliday h, DateTime from, DateTime to) =>
        (holiday: h, from: from, to: to);
    final newYear = p(
      VnHoliday.newYear,
      DateTime(2026, 12, 28),
      DateTime(2027, 1, 3),
    );
    final tet = p(VnHoliday.tet, DateTime(2027, 1, 30), DateTime(2027, 2, 15));

    expect(
      VnHolidayCalendar.periodOf(VnHoliday.newYear, DateTime(2027, 1, 2)),
      newYear,
    );
    // Xem trước dịp chưa tới → lần sắp tới.
    expect(
      VnHolidayCalendar.periodOf(VnHoliday.tet, DateTime(2026, 12, 29)),
      tet,
    );
    expect(VnHolidayCalendar.after(DateTime(2026, 12, 27)), newYear);
    expect(VnHolidayCalendar.after(DateTime(2027, 1, 3)), tet);
    expect(VnHolidayCalendar.after(DateTime(2027, 1, 10)), tet);
    expect(
      VnHolidayCalendar.after(DateTime(2027, 2, 15))!.holiday,
      VnHoliday.womensDay,
    );
    // Ngày nào cũng tìm được đủ mọi dịp (kể cả năm âm lịch nhuận).
    for (final h in VnHoliday.values) {
      for (var y = 2026; y < 2030; y++) {
        expect(VnHolidayCalendar.periodOf(h, DateTime(y, 6, 1)), isNotNull);
      }
    }
    expect(VnHoliday.tet.chipLabel(DateTime(2027, 1, 30)), 'Tết Đinh Mùi');
  });

  test('27/7 và 24/11: đúng 2 ngày, đúng theme', () {
    VnHoliday? on(int m, int d) =>
        VnHolidayCalendar.holidayOn(DateTime(2027, m, d));
    for (final (h, m, d, theme) in const [
      (VnHoliday.remembranceDay, 7, 27, HolidayTheme.triAn),
      (VnHoliday.cultureDay, 11, 24, HolidayTheme.diSan),
    ]) {
      expect([for (var i = -2; i <= 1; i++) on(m, d + i)], [null, h, h, null]);
      expect(h.themes, [theme]);
    }
  });

  test('năm in trên vật trang trí', () {
    int year(int y, int m, int d) =>
        VnHolidayCalendar.newYearOf(DateTime(y, m, d));
    expect(year(2026, 12, 29), 2027);
    expect(year(2027, 1, 2), 2027);
    expect(year(2027, 2, 10), 2027);
  });

  test('theme theo từng ngày lễ, nhớ lựa chọn riêng từng dịp', () async {
    SharedPreferences.setMockInitialValues({
      'holiday_effects_off': true,
      // Theme không thuộc dịp này → bỏ qua.
      'holiday_theme.newYear': 'midAutumn',
    });
    HolidayTheme? shown(VnHoliday? h) {
      HolidayController.holiday.value = h;
      return HolidayController.activeScene?.theme;
    }

    await HolidayController.load();
    expect(shown(VnHoliday.newYear), isNull); // đang tắt
    await HolidayController.setEffects(true);

    // Chưa chọn: theme đầu tiên của dịp; ngày thường không trang trí.
    for (final h in VnHoliday.values) {
      expect(shown(h), h.themes.first);
    }
    expect(shown(null), isNull);

    // Chọn khi đang tắt → bật lại; chỉ áp dụng cho dịp đang diễn ra.
    HolidayController.holiday.value = VnHoliday.newYear;
    await HolidayController.setEffects(false);
    await HolidayController.setTheme(HolidayTheme.fireworks);
    expect(shown(VnHoliday.newYear), HolidayTheme.fireworks);
    expect(HolidayController.scene!.label, 'Happy New Year');
    expect(shown(VnHoliday.tet), HolidayTheme.xuanMui);

    // Nhớ sau khi mở lại trang.
    HolidayController.picks.value = const {};
    await HolidayController.load();
    expect(shown(VnHoliday.newYear), HolidayTheme.fireworks);
    expect(shown(VnHoliday.tet), HolidayTheme.xuanMui);
  });

  test('tắt riêng hình nền, nhớ sau khi mở lại trang', () async {
    SharedPreferences.setMockInitialValues({});
    await HolidayController.load();
    HolidayController.holiday.value = VnHoliday.tet;
    expect(HolidayController.backdrop.value, isTrue);

    await HolidayController.setBackdrop(false);
    expect(HolidayController.activeScene, isNotNull); // trang trí khác vẫn còn
    HolidayController.backdrop.value = true;
    await HolidayController.load();
    expect(HolidayController.backdrop.value, isFalse);
    await HolidayController.setBackdrop(true);
  });

  test('bộ hình riêng đúng quy ước', () {
    final ids = <String>{};
    for (final kit in HolidayTheme.values.map((t) => t.kit).nonNulls) {
      expect(ids.add(kit.id), isTrue, reason: 'trùng id ${kit.id}');
      // Dựng 1 lần, không tạo lại mỗi khung hình.
      expect(identical(kit.drops, kit.drops), isTrue);
      expect(identical(kit.hangs, kit.hangs), isTrue);
      expect(identical(kit.scenes, kit.scenes), isTrue);
      // Vật chính + bạn đồng hành vừa thẻ sidebar.
      expect(120 + kit.companionWidth, lessThanOrEqualTo(200));
    }
    for (final h in VnHoliday.values) {
      expect(h.themes.toSet().length, h.themes.length);
    }
  });

  group('đo máy chậm', () {
    /// Chạy [seconds] giây, mỗi giây [fps] khung lên màn, mỗi khung bận [ms].
    /// Trả về (kết luận, giây thứ mấy).
    (Slowness, double)? run(
      SlowMeter m, {
      required double fps,
      required int ms,
      int period = 33,
      int from = 1000000,
      int seconds = 30,
      bool Function(double sec)? hitch,
    }) {
      var owed = 0.0;
      for (var t = 0; t < seconds * 1000; t += period) {
        final bad = hitch?.call(t / 1000) ?? false;
        owed += (bad ? 2 : fps) * period / 1000;
        if (owed >= 1) {
          owed--;
          m.frame();
          m.work(Duration(milliseconds: bad ? 200 : ms));
        }
        final v = m.tick(from + t, period: period);
        if (v != null) return (v, t / 1000);
      }
      return null;
    }

    test('máy khoẻ → không giảm', () {
      expect(run(SlowMeter(), fps: 30, ms: 5), isNull);
      expect(run(SlowMeter(), fps: 24, ms: 12), isNull);
      expect(run(SlowMeter(), fps: 15, ms: 20, period: 66), isNull);
    });

    test('rớt khung hoặc vẽ quá lâu nhiều giây liền → giảm', () {
      final (dropped, at) = run(SlowMeter(), fps: 16, ms: 5)!;
      expect(dropped, Slowness.slow);
      expect(at, inInclusiveRange(9, 12)); // 4 s đầu bỏ qua + 3 đợt 2 s
      expect(run(SlowMeter(), fps: 30, ms: 22)!.$1, Slowness.slow);
      // Màn 60 Hz: chậm hơn 30 khung/giây là rớt đúng xuống 20 (nhẹ: 10).
      expect(run(SlowMeter(), fps: 20, ms: 5)!.$1, Slowness.slow);
      expect(run(SlowMeter(), fps: 10, ms: 5, period: 66)!.$1, Slowness.slow);
      expect(run(SlowMeter(), fps: 15, ms: 40, period: 66)!.$1, Slowness.slow);
    });

    test('quá tệ → kết luận nhanh hơn, cho đứng yên luôn', () {
      final (v, at) = run(SlowMeter(), fps: 7, ms: 60)!;
      expect(v, Slowness.severe);
      expect(at, lessThan(9));
    });

    test('khựng 1 lúc rồi hết → không tính', () {
      expect(
        run(
          SlowMeter(),
          fps: 30,
          ms: 5,
          seconds: 60,
          hitch: (s) => s % 10 < 1.5,
        ),
        isNull,
      );
      // Máy hơi chậm + 1 lần khựng → chỉ giảm bớt, không đứng yên luôn.
      expect(
        run(SlowMeter(), fps: 18, ms: 5, hitch: (s) => s > 6 && s < 7.2)!.$1,
        Slowness.slow,
      );
    });

    test('cửa sổ bị che, máy ngủ → không tính', () {
      expect(run(SlowMeter(), fps: 0, ms: 0), isNull);
      final m = SlowMeter();
      // 2 đợt kém, ngủ 1 tiếng, lại 2 đợt kém → chưa đủ 3 đợt liền.
      expect(run(m, fps: 16, ms: 5, seconds: 9), isNull);
      expect(run(m, fps: 16, ms: 5, seconds: 9, from: 5000000), isNull);
    });
  });

  testWidgets('máy chậm: giảm 2 nấc, nhớ trong ngày, đổi ý được', (t) async {
    SharedPreferences.setMockInitialValues({});
    HolidayQuality.measure = true;
    addTearDown(() {
      HolidayQuality.measure = false;
      HolidayClock.onTick = HolidayClock.onRunning = null;
    });
    await HolidayController.load();
    expect(HolidayQuality.motion.value, HolidayMotion.full);

    var now = 0;
    Future<void> slowFor(int seconds) async {
      for (final end = now + seconds * 1000; now < end;) {
        now += HolidayClock.period;
        HolidayClock.onTick!(now);
        // 1 khung lên màn cho mỗi 2 nhịp = rớt 1 nửa.
        if (now ~/ HolidayClock.period % 2 == 0) {
          t.binding.scheduleFrame();
          await t.pump();
        }
      }
    }

    await slowFor(12);
    expect(HolidayQuality.motion.value, HolidayMotion.lite);
    expect(HolidayClock.period, 66);
    await slowFor(12);
    expect(HolidayQuality.motion.value, HolidayMotion.still);
    expect(HolidayClock.lite, isFalse);

    // Mở lại trang trong ngày: vẫn giữ mức đã giảm.
    HolidayQuality.motion.value = HolidayMotion.full;
    await HolidayController.load();
    expect(HolidayQuality.motion.value, HolidayMotion.still);

    // "Vẫn chạy đầy đủ" → không tự giảm nữa, kể cả sau khi mở lại.
    await HolidayQuality.setAuto(false);
    expect(HolidayQuality.motion.value, HolidayMotion.full);
    await HolidayController.load();
    await slowFor(20);
    expect(HolidayQuality.motion.value, HolidayMotion.full);
    await HolidayQuality.setAuto(true);
    await slowFor(12);
    expect(HolidayQuality.motion.value, HolidayMotion.lite);
    await HolidayQuality.setAuto(true);

    // Hôm sau: thử lại mức đầy đủ.
    SharedPreferences.setMockInitialValues({
      'holiday_motion': 'still@2026-01-01',
    });
    await HolidayController.load();
    expect(HolidayQuality.motion.value, HolidayMotion.full);
  });

  testWidgets('tính cả lúc CanvasKit vẽ (giữa build và raster)', (t) async {
    SharedPreferences.setMockInitialValues({});
    HolidayQuality.measure = true;
    addTearDown(() {
      HolidayQuality.measure = false;
      HolidayClock.onTick = HolidayClock.onRunning = null;
      HolidayQuality.motion.value = HolidayMotion.full;
      HolidayClock.lite = false;
    });
    await HolidayController.load();
    HolidayClock.onRunning!(true);
    // Đủ 30 khung/giây nhưng mỗi khung chiếm 25 ms của trình duyệt.
    for (var now = 0; now < 12000; now += 33) {
      HolidayClock.onTick!(now);
      t.binding.scheduleFrame();
      await t.pump();
      final us = now * 1000;
      t.binding.platformDispatcher.onReportTimings!([
        FrameTiming(
          vsyncStart: us,
          buildStart: us,
          buildFinish: us + 1000,
          rasterStart: us + 24900,
          rasterFinish: us + 25000,
          rasterFinishWallTime: us + 25000,
        ),
      ]);
    }
    HolidayClock.onRunning!(false);
    expect(HolidayQuality.motion.value, HolidayMotion.lite);
  });

  test('nhịp hiệu ứng chỉ chạy khi có người nghe', () async {
    expect(HolidayClock.running, isFalse);
    var fast = 0, slow = 0;
    void onFast() => fast++;
    void onSlow() => slow++;
    HolidayClock.fast.addListener(onFast);
    HolidayClock.slow.addListener(onSlow);
    expect(HolidayClock.running, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(fast, inInclusiveRange(5, 17)); // không vượt ~30 lần/giây
    expect(slow, lessThanOrEqualTo(fast ~/ 2 + 1));

    HolidayClock.fast.removeListener(onFast);
    expect(HolidayClock.running, isTrue);
    HolidayClock.slow.removeListener(onSlow);
    expect(HolidayClock.running, isFalse);

    // Dừng → thời gian hiệu ứng đứng yên (chạy lại không bị nhảy).
    final t = HolidayClock.seconds;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(HolidayClock.seconds, t);
  });

  testWidgets('đồng hồ hiệu ứng đi theo mốc vsync của khung hình', (t) async {
    void noop() {}
    HolidayClock.fast.addListener(noop);
    final seen = <double>[];
    Future<void> frame(int ms) async {
      t.binding.scheduleFrameCallback((_) => seen.add(HolidayClock.seconds));
      await t.pump(Duration(milliseconds: ms));
    }

    await frame(0);
    await frame(33);
    await frame(50);
    await frame(5000); // tab ẩn lâu → chỉ tính 0.1 s
    expect(seen[1] - seen[0], closeTo(.033, 1e-6));
    expect(seen[2] - seen[1], closeTo(.050, 1e-6));
    expect(seen[3] - seen[2], closeTo(.1, 1e-6));
    // Đọc trong cùng 1 khung → cùng 1 giá trị.
    t.binding.scheduleFrameCallback((_) {
      expect(HolidayClock.seconds, HolidayClock.seconds);
    });
    await t.pump(const Duration(milliseconds: 16));
    HolidayClock.fast.removeListener(noop);
    expect(HolidayClock.running, isFalse);
  });

  testWidgets('app đang vẽ (cuộn, hover…) → trang trí nhường, hết bận chạy '
      'tiếp', (t) async {
    final realNow = HolidayClock.debugNow;
    HolidayClock.debugNow = () => t.binding.clock.now().millisecondsSinceEpoch;
    addTearDown(() {
      HolidayClock.debugNow = realNow;
      HolidayClock.resetYield();
    });
    HolidayClock.resetYield();
    var fired = 0;
    void onFast() => fired++;
    HolidayClock.fast.addListener(onFast);
    Future<void> appFrames(int n) async {
      for (var i = 0; i < n; i++) {
        t.binding.scheduleFrame();
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    // 1 lần cập nhật lẻ (đồng hồ mỗi giây) không tính là bận.
    await appFrames(1);
    expect(HolidayClock.yielding, isFalse);

    await appFrames(10); // app vẽ liên tục 60 khung/giây
    expect(HolidayClock.yielding, isTrue);
    fired = 0;
    await appFrames(30);
    expect(fired, 0, reason: 'đang nhường thì không giành khung hình');

    await t.pump(const Duration(milliseconds: 1500));
    expect(HolidayClock.yielding, isFalse);
    expect(fired, greaterThan(0));

    HolidayClock.fast.removeListener(onFast);
    HolidayClock.resetYield();
  });
}
