import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'holiday_clock.dart';

/// Mức chuyển động của trang trí ngày lễ.
enum HolidayMotion {
  /// ~30 khung/giây.
  full,

  /// ~15 khung/giây, chip lời chúc không còn vệt sáng.
  lite,

  /// Hình đứng yên, không tốn gì thêm.
  still,
}

/// Tự giảm chuyển động khi máy không theo kịp.
///
/// Chỉ đo lúc trang trí đang chạy ([SlowMeter]). Mức đã giảm được nhớ đến hết
/// ngày trên trình duyệt đó → mở lại trang không bị lag lại từ đầu; hôm sau
/// thử lại mức đầy đủ (biết đâu hôm trước máy chỉ bận việc khác).
///
/// Xem thử: `?holiday=tet&motion=lite` (hoặc `still`).
abstract final class HolidayQuality {
  static final ValueNotifier<HolidayMotion> motion = ValueNotifier(
    HolidayMotion.full,
  );

  /// false = người dùng chọn luôn chạy đầy đủ.
  static final ValueNotifier<bool> auto = ValueNotifier(true);

  static bool get still => motion.value == HolidayMotion.still;

  /// Bản debug (`flutter run`) chậm sẵn nhiều lần → không đo.
  @visibleForTesting
  static bool measure = !kDebugMode;

  static const _motionKey = 'holiday_motion';
  static const _alwaysKey = 'holiday_motion_always';

  static final _meter = SlowMeter();
  static bool _framePending = false;
  static String? _loweredOn;

  static final HolidayMotion? _urlMotion = () {
    try {
      return HolidayMotion.values
          .asNameMap()[Uri.base.queryParameters['motion']];
    } catch (_) {
      return null;
    }
  }();

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  /// [p] null = trình duyệt chặn lưu trữ → vẫn đo, chỉ không nhớ được.
  static void load(SharedPreferences? p) {
    auto.value = !(p?.getBool(_alwaysKey) ?? false);
    // Đã lưu dạng "lite@2027-01-30".
    final saved = (p?.getString(_motionKey) ?? '').split('@');
    final today = saved.length == 2 && saved[1] == _day(DateTime.now());
    _loweredOn = today ? saved[1] : null;
    _apply(
      _urlMotion ??
          (auto.value && today
              ? HolidayMotion.values.asNameMap()[saved[0]]
              : null) ??
          HolidayMotion.full,
    );
    if (!measure || _urlMotion != null) return;
    HolidayClock.onRunning = _onRunning;
    HolidayClock.onTick = _onTick;
    // Vừa nhường cho app → khoảng đứng hình không phải do máy chậm.
    HolidayClock.onResume = settle;
  }

  static void _apply(HolidayMotion m) {
    HolidayClock.lite = m == HolidayMotion.lite;
    motion.value = m;
  }

  /// Vừa đổi theme, tab vừa hiện lại… → bỏ qua vài giây đầu rồi mới chấm.
  static void settle() => _meter.settle();

  /// Sang ngày mới (trang để mở qua đêm) → thử lại mức đầy đủ.
  static void onNewDay() {
    if (_loweredOn == null || _loweredOn == _day(DateTime.now())) return;
    _loweredOn = null;
    _apply(HolidayMotion.full);
  }

  static Future<void> setAuto(bool on) async {
    auto.value = on;
    _loweredOn = null;
    _apply(HolidayMotion.full);
    settle();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_alwaysKey, !on);
      await p.remove(_motionKey);
    } catch (_) {}
  }

  static void _onRunning(bool running) {
    settle();
    final scheduler = SchedulerBinding.instance;
    running
        ? scheduler.addTimingsCallback(_onTimings)
        : scheduler.removeTimingsCallback(_onTimings);
  }

  static void _onTimings(List<FrameTiming> frames) {
    for (final f in frames) {
      // Trên web, phần vẽ thật (CanvasKit) nằm giữa buildFinish và rasterStart
      // → không có trong buildDuration lẫn rasterDuration.
      _meter.work(f.totalSpan);
    }
  }

  static void _onTick(int now) {
    final scheduler = SchedulerBinding.instance;
    // Tab ẩn: trình duyệt cố ý làm chậm timer, không phải do máy.
    final hidden = switch (scheduler.lifecycleState) {
      null || AppLifecycleState.resumed || AppLifecycleState.inactive => false,
      _ => true,
    };
    if (!auto.value || hidden) return settle();

    if (!_framePending) {
      _framePending = true;
      scheduler.addPostFrameCallback((_) {
        _framePending = false;
        _meter.frame();
      });
    }
    final verdict = _meter.tick(now, period: HolidayClock.period);
    if (verdict != null) _lower(verdict);
  }

  static Future<void> _lower(Slowness slow) async {
    final next = slow == Slowness.severe || motion.value == HolidayMotion.lite
        ? HolidayMotion.still
        : HolidayMotion.lite;
    final day = _loweredOn = _day(DateTime.now());
    _apply(next);
    settle();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_motionKey, '${next.name}@$day');
    } catch (_) {}
  }
}

enum Slowness { slow, severe }

/// Máy có theo kịp trang trí không? Chấm từng đợt 2 giây; phải kém 3 đợt
/// **liên tiếp** (hoặc 2 đợt rất tệ) mới kết luận → 1 lần khựng (tải dữ liệu,
/// mở dialog) không tính.
class SlowMeter {
  static const _warmUp = 4000, _window = 2000; // ms

  int? _start;
  int _last = 0, _frames = 0, _timed = 0, _work = 0;

  /// Số đợt kém / rất tệ liên tiếp.
  int _slow = 0, _severe = 0;

  /// Chấm lại từ đầu sau [_warmUp].
  void settle() {
    _start = null;
    _slow = _severe = 0;
  }

  /// 1 khung hình của trang trí đã lên màn.
  void frame() => _frames++;

  /// Thời gian máy bận để dựng + vẽ 1 khung.
  void work(Duration d) {
    _timed++;
    _work += d.inMicroseconds;
  }

  /// Gọi mỗi nhịp đồng hồ, [now] tính bằng ms, [period] = nhịp mong muốn (ms).
  /// Trả về khác null khi kết luận máy chậm.
  Slowness? tick(int now, {required int period}) {
    // Máy ngủ, trình duyệt đóng băng tab → bỏ.
    if (now - _last > 1500) settle();
    _last = now;
    final start = _start ??= now + _warmUp;
    if (now < start) {
      _frames = _timed = _work = 0;
      return null;
    }
    final elapsed = now - start;
    if (elapsed < _window) return null;

    // Phần nhịp thật sự lên màn (1 = đủ) và thời gian bận của mỗi khung.
    final kept = _frames * period / elapsed;
    final busy = _timed == 0 ? 0 : _work / _timed / 1000 / period;
    final shown = _frames > 0;
    _start = now;
    _frames = _timed = _work = 0;
    if (!shown) {
      settle(); // cửa sổ bị che: không có gì được vẽ
      return null;
    }

    // Màn 60 Hz: máy không kịp 30 khung/giây sẽ rớt thẳng xuống 20 (kept
    // ≈ .66) → ngưỡng .72 nằm giữa 2 bậc.
    final severe = kept < .35 || busy > 1;
    final slow = severe || kept < .72 || busy > .5;
    _severe = severe ? _severe + 1 : 0;
    _slow = slow ? _slow + 1 : 0;
    if (_severe >= 2) return Slowness.severe;
    return _slow >= 3 ? Slowness.slow : null;
  }
}
