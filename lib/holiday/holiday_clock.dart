import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Nhịp chung cho mọi trang trí ngày lễ.
///
/// Dùng 1 [Timer] ~30 lần/giây thay cho `AnimationController`: Ticker bắt
/// engine dựng lại cả trang ở mọi khung hình (60–144 lần/giây) dù hạt rơi chỉ
/// nhích chưa tới 1px. Không còn ai nghe → timer tự tắt.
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
  static int _last = 0;
  static double _seconds = DateTime.now().millisecondsSinceEpoch / 1000 % 86400;

  /// Đồng hồ hiệu ứng (giây). Chỉ chạy khi có hiệu ứng đang chạy → tạm dừng
  /// (mở dialog, ẩn tab) rồi chạy lại thì hạt không nhảy vị trí.
  static double get seconds => _seconds;

  @visibleForTesting
  static bool get running => _timer != null;

  static void _sync() {
    if (_fast.active || _slow.active) {
      if (_timer != null) return;
      _last = DateTime.now().millisecondsSinceEpoch;
      _start();
      onRunning?.call(true);
    } else if (_timer != null) {
      _timer!.cancel();
      _timer = null;
      onRunning?.call(false);
    }
  }

  static void _start() =>
      _timer = Timer.periodic(Duration(milliseconds: period), _tick);

  static void _tick(Timer _) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _seconds += (now - _last).clamp(0, 100) / 1000;
    _last = now;
    _fast.fire();
    _odd = !_odd;
    if (_odd || _lite) _slow.fire();
    onTick?.call(now);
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
