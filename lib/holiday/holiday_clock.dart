import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Nhịp chung cho mọi trang trí ngày lễ.
///
/// Dùng 1 [Timer] ~30 lần/giây thay cho `AnimationController`: Ticker bắt
/// engine dựng lại cả trang ở mọi khung hình (60–144 lần/giây) dù hạt rơi chỉ
/// nhích chưa tới 1px. Không còn ai nghe → timer tự tắt. App đang bận vẽ →
/// nhường hẳn ([yielding]).
abstract final class HolidayClock {
  static final _Beat _fast = _Beat(_sync);
  static final _Beat _slow = _Beat(_sync);

  /// ~30 lần/giây (15 khi [lite]): hạt rơi, dây trang trí, pháo hoa.
  static Listenable get fast => _fast;

  /// ~15 lần/giây, trùng khung với [fast] → không sinh thêm khung hình.
  static Listenable get slow => _slow;

  /// Máy chậm → giảm còn 1 nửa nhịp.
  static bool get lite => _lite;
  static bool _lite = false;
  static set lite(bool v) {
    if (_lite == v) return;
    _lite = v;
    if (_timer == null) return;
    _timer!.cancel();
    _start();
  }

  /// Khoảng cách 2 nhịp (ms).
  static int get period => _lite ? 66 : 33;

  /// Để `HolidayQuality` đo tốc độ máy: mỗi nhịp, và khi bắt đầu / dừng.
  static void Function(int now)? onTick;
  static void Function(bool running)? onRunning;

  static Timer? _timer;
  static bool _odd = false;
  static double _seconds = DateTime.now().millisecondsSinceEpoch / 1000 % 86400;

  /// Mốc khung hình (vsync) lần cuối [seconds] được tính.
  static Duration? _frameAt;

  /// Đồng hồ hiệu ứng (giây). Chỉ chạy khi có hiệu ứng đang chạy → tạm dừng
  /// (mở dialog, ẩn tab) rồi chạy lại thì hạt không nhảy vị trí.
  ///
  /// Đọc trong lúc vẽ → tính theo **mốc vsync của khung hình** chứ không theo
  /// lúc timer nổ: timer nổ lệch 0–16 ms so với lúc ảnh lên màn, lấy giờ timer
  /// thì mỗi khung hạt nhích dài ngắn khác nhau → nhìn giật.
  static double get seconds {
    if (_timer == null) return _seconds;
    final Duration at;
    try {
      final b = SchedulerBinding.instance;
      if (b.schedulerPhase == SchedulerPhase.idle) return _seconds;
      at = b.currentSystemFrameTimeStamp;
    } catch (_) {
      return _seconds; // chưa có binding (kiểm thử thuần Dart)
    }
    final prev = _frameAt;
    if (prev != at) {
      _frameAt = at;
      // Khoảng trống lớn (tab ẩn, máy ngủ) → chỉ tính tối đa 0.1 s.
      if (prev != null) {
        _seconds += ((at - prev).inMicroseconds / 1e6).clamp(0.0, .1);
      }
    }
    return _seconds;
  }

  @visibleForTesting
  static bool get running => _timer != null;

  // ------------------------------------------------------------ nhường UI

  /// App đang bận vẽ việc của nó (cuộn, hover, chuyển trang, spinner tải dữ
  /// liệu, gõ phím…) → trang trí **tạm đứng hình**, không giành khung hình.
  /// Hết bận [_quietMs] ms → chạy tiếp đúng chỗ cũ (không nhảy).
  ///
  /// Trên web, mỗi khung hình phải vẽ lại cả trang trên luồng chính → hạt rơi
  /// chạy song song lúc người dùng thao tác sẽ làm UI khựng; nhường hẳn thì
  /// thao tác luôn mượt như khi tắt trang trí.
  static bool get yielding => _now() < _quietAt;

  /// Báo khi hết nhường (để `HolidayQuality` bỏ qua khoảng vừa đứng hình).
  static VoidCallback? onResume;

  static const _quietMs = 1200;

  /// [_burstFrames] khung của app trong [_burstMs] ms mới tính là bận → 1 lần
  /// cập nhật lẻ (đồng hồ mỗi giây, dữ liệu mới) không làm trang trí khựng.
  static const _burstFrames = 2, _burstMs = 300;

  static final _uptime = Stopwatch()..start();

  /// Đồng hồ (ms) để đo lúc bận; kiểm thử thay bằng đồng hồ giả.
  @visibleForTesting
  static int Function() debugNow = _uptimeMs;
  static int _uptimeMs() => _uptime.elapsedMilliseconds;
  static int _now() => debugNow();
  static int _quietAt = 0, _burstAt = -_burstMs, _burst = 0;
  static bool _ours = false, _yielded = false, _hooked = false;

  /// Mỗi khung hình: khung không do nhịp trang trí gây ra = app đang vẽ.
  static void _onFrame(Duration _) {
    if (_ours) {
      _ours = false;
      return;
    }
    if (_timer == null) return;
    final now = _now();
    if (now - _burstAt > _burstMs) {
      _burstAt = now;
      _burst = 0;
    }
    if (++_burst >= _burstFrames) _quietAt = now + _quietMs;
  }

  @visibleForTesting
  static void resetYield() {
    _quietAt = 0;
    _burst = 0;
    _burstAt = -_burstMs;
    _yielded = false;
  }

  static void _sync() {
    if (_fast.active || _slow.active) {
      if (_timer != null) return;
      _frameAt = null;
      if (!_hooked) {
        try {
          SchedulerBinding.instance.addPersistentFrameCallback(_onFrame);
          _hooked = true;
        } catch (_) {}
      }
      _start();
      onRunning?.call(true);
    } else if (_timer != null) {
      _timer!.cancel();
      _timer = null;
      onRunning?.call(false);
    }
  }

  /// Nhịp kế tiếp. Bình thường được hẹn lại từ **đầu khung hình** vừa vẽ
  /// ([_frameStarted]) → nổ ngay trước vsync thứ 2 (60 Hz) / thứ 4 (120 Hz):
  /// khung nào cũng cách đều 33 ms. `Timer.periodic` trôi tự do so với vsync,
  /// lúc cách 1 lúc cách 3 khung → giật. [delay] dài hơn 1 nhịp = phòng khi
  /// không có khung hình nào (tab ẩn, kiểm thử).
  static void _start([int? delay]) =>
      _timer = Timer(Duration(milliseconds: delay ?? period), _tick);

  static void _tick() {
    if (yielding) {
      // Không báo ai, không xin khung hình: chỉ hẹn xem lại sau.
      _yielded = true;
      _start(100);
      return;
    }
    if (_yielded) {
      _yielded = false;
      onResume?.call();
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    _fast.fire();
    _odd = !_odd;
    if (_odd || _lite) _slow.fire();
    onTick?.call(now);
    if (_timer == null) return; // vừa hết người nghe
    try {
      final b = SchedulerBinding.instance;
      // Chỉ bám vào khung hình đã được xin (có hình nào đó cần vẽ lại) — tự
      // xin thêm sẽ bắt cả trang vẽ lại dù không có gì đổi.
      if (b.hasScheduledFrame) {
        _start(period * 2);
        b.scheduleFrameCallback(_frameStarted);
        return;
      }
    } catch (_) {}
    _start();
  }

  static void _frameStarted(Duration _) {
    _ours = true;
    if (_timer == null) return;
    _timer!.cancel();
    // Trừ hao 4 ms: timer trên trình duyệt hay nổ trễ vài ms.
    _start(period - 4);
  }
}

class _Beat extends ChangeNotifier {
  final VoidCallback _changed;
  _Beat(this._changed);

  bool get active => hasListeners;
  void fire() => notifyListeners();

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _changed();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    _changed();
  }
}

/// Animation 0 → 1 lặp mỗi [seconds] giây, chạy theo [HolidayClock.slow].
class HolidayLoop extends Animation<double> {
  final int seconds;
  const HolidayLoop(this.seconds);

  @override
  double get value => HolidayClock.seconds / seconds % 1;

  @override
  AnimationStatus get status => AnimationStatus.forward;

  @override
  void addListener(VoidCallback listener) =>
      HolidayClock.slow.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      HolidayClock.slow.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) {}

  @override
  void removeStatusListener(AnimationStatusListener listener) {}
}
