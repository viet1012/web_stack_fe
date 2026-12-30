import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'holiday_clock.dart';

/// Số ngẫu nhiên 0..1 cố định theo (a, b).
double _hash(int a, [int b = 0]) {
  final s = math.sin(a * 127.1 + (b % 10007) * 311.7 + 17.3) * 43758.5453;
  return s - s.floorToDouble();
}

double _smooth(double e0, double e1, double x) {
  final k = ((x - e0) / (e1 - e0)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

/// Kiểu nổ của 1 quả pháo hoa.
enum _Burst {
  /// Cầu tròn, hạt chấm, cuối đời nhấp nháy.
  peony,

  /// Hoa cúc: hạt kéo đuôi dài.
  chrysanthemum,

  /// Vòng tròn đều.
  ring,

  /// Liễu rủ: đuôi vàng dài, rơi chậm.
  willow,

  /// Cọ: ít tia to, đuôi vàng dày.
  palm,

  /// 2 lớp 2 màu (vỏ ngoài + lõi).
  dual,
}

/// Pháo hoa nền (theme "Pháo hoa"):
/// - Quả pháo bay lên từ chân trang kèm vệt lửa + tia lửa rơi, lên tới nửa
///   trên thì chớp sáng (nền tối: hắt sáng cả vùng trời) và nổ thành 1 trong
///   [_Burst]. Hạt bung chậm dần (lực cản), rơi theo trọng lực; có quả đổi
///   màu khi tàn, có quả rắc kim tuyến lấp lánh.
/// - Mỗi [_textPeriod] giây có 1 quả lớn nổ thành chữ "IT PRO" (chấm 5x7,
///   màu cầu vồng chạy), giữ ~2s rồi rơi tắt. Pháo thường tạm ngưng quanh lúc
///   đó cho chữ dễ đọc.
///
/// Không giữ trạng thái: mọi thứ tính lại từ [HolidayClock.seconds] + hash →
/// tạm dừng / vẽ lại không nhảy hình. Máy chậm ([HolidayClock.lite]) → ít
/// hạt. Nền tối: hạt cộng sáng (BlendMode.plus) → chỗ chồng nhau rực hơn.
class FireworksPainter extends CustomPainter {
  final bool dark;
  FireworksPainter({required this.dark, required bool run})
    : super(repaint: run ? HolidayClock.fast : null);

  static const _palette = [
    Color(0xFFFFD54F), // vàng
    Color(0xFFFF6E9C), // hồng
    Color(0xFF64FFDA), // ngọc
    Color(0xFF82B1FF), // xanh
    Color(0xFFFFAB40), // cam
    Color(0xFFEA80FC), // tím
    Color(0xFFFF5252), // đỏ
    Color(0xFFB9F6CA), // lá non
  ];
  static const _gold = Color(0xFFFFC36B);

  /// Giây giữa 2 lượt bắn (có lượt bỏ trống, có lệch giờ).
  static const _slot = .9;

  /// Số lượt nhìn lại: đủ phủ quả sống lâu nhất (~5.4s).
  static const _lookBack = 7;

  /// Mép trên vùng nổ (px).
  static const _top = 56.0;

  // Quả chữ "IT PRO".
  static const _textPeriod = 15.0;
  static const _textOffset = 4.0;
  static const _textLaunch = 1.3;
  static const _textFly = .75;
  static const _textHold = 2.9;
  static const _textLife = 4.6;

  static final List<Offset> _textDots = _layout('IT PRO');
  static final double _textHalf = _textDots.fold(
    0.0,
    (m, d) => math.max(m, d.dx.abs()),
  );

  BlendMode get _blend => dark ? BlendMode.plus : BlendMode.srcOver;

  @override
  void paint(Canvas c, Size size) => paintAt(c, size, HolidayClock.seconds);

  /// Vẽ khung hình tại giây [t] của đồng hồ hiệu ứng.
  void paintAt(Canvas c, Size size, double t) {
    if (size.isEmpty) return;
    final k = dark ? 1.0 : .85;
    final scale = (size.width / 1100).clamp(.6, 1.1);
    final band = math.max(90.0, math.min(size.height * .42, 360.0) - _top);

    final now = (t / _slot).floor();
    for (var s = now - _lookBack; s <= now; s++) {
      if (_hash(s, 1) < .22) continue; // khoảng lặng ngẫu nhiên
      final start = s * _slot + _hash(s, 2) * _slot * .6;
      final launch = 1.0 + .45 * _hash(s, 3);
      if (_nearText(start + launch)) continue;
      final kind = _kindOf(_hash(s, 4));
      final life = switch (kind) {
        _Burst.willow => 3.4,
        _Burst.palm => 2.8,
        _ => 2.3,
      };
      final age = t - start;
      if (age < 0 || age > launch + life) continue;

      final x0 = size.width * (.08 + .84 * _hash(s, 5));
      final x1 = (x0 + (_hash(s, 6) - .5) * size.width * .12).clamp(
        size.width * .05,
        size.width * .95,
      );
      final from = Offset(x0, size.height + 8);
      final apex = Offset(x1, _top + band * _hash(s, 7));
      if (age < launch) {
        _rocket(c, s, from, apex, age / launch, t, k);
      } else {
        _burst(
          c,
          s,
          kind,
          apex,
          age - launch,
          life,
          (52 + 58 * _hash(s, 10)) * scale,
          _palette[(_hash(s, 8) * _palette.length).floor()],
          _palette[(_hash(s, 9) * _palette.length).floor()],
          t,
          k,
        );
      }
    }

    _textShow(c, size, t, k, scale, band);
  }

  static _Burst _kindOf(double h) => switch (h) {
    < .26 => _Burst.peony,
    < .48 => _Burst.chrysanthemum,
    < .60 => _Burst.ring,
    < .74 => _Burst.willow,
    < .86 => _Burst.palm,
    _ => _Burst.dual,
  };

  /// Pháo thường nổ quanh lúc chữ "IT PRO" đang hiện → bỏ, cho chữ dễ đọc.
  static bool _nearText(double burstAt) {
    const first = _textOffset + _textLaunch;
    final n = ((burstAt - first) / _textPeriod).round();
    final d = burstAt - (first + n * _textPeriod);
    return d > -1.2 && d < _textHold;
  }

  /// Vị trí quả pháo khi bay lên (u = 0..1): chậm dần về đỉnh, hơi lắc ngang.
  static Offset _climb(Offset from, Offset apex, double u, int s) {
    final p = 1 - (1 - u) * (1 - u);
    return Offset(
      from.dx + (apex.dx - from.dx) * p + math.sin(u * 9 + s) * 1.4,
      from.dy + (apex.dy - from.dy) * p,
    );
  }

  void _rocket(
    Canvas c,
    int s,
    Offset from,
    Offset apex,
    double u,
    double t,
    double k, {
    double head = 1,
  }) {
    final tip = _climb(from, apex, u, s);

    // Vệt lửa: 8 đoạn nhỏ dần, mờ dần về phía đuôi.
    final trail = Paint()
      ..strokeCap = StrokeCap.round
      ..blendMode = _blend;
    var prev = tip;
    for (var j = 1; j <= 8; j++) {
      final p = _climb(from, apex, math.max(0, u - j * .025), s);
      final q = 1 - j / 9;
      trail
        ..color = _gold.withValues(alpha: .55 * q * k)
        ..strokeWidth = (2.2 * q + .4) * head;
      c.drawLine(prev, p, trail);
      prev = p;
    }

    // Tia lửa rơi lại phía sau, nhấp nháy.
    final tick = (t * 16).floor();
    final sparks = <Offset>[];
    for (var j = 0; j < 6; j++) {
      if (_hash(s * 31 + j, tick) < .4) continue;
      final p = _climb(from, apex, math.max(0, u - .03 - j * .03), s);
      sparks.add(
        p +
            Offset(
              (_hash(s + j, tick + 1) - .5) * 8,
              j * 2 + _hash(s, tick + j) * 4,
            ),
      );
    }
    c.drawPoints(
      ui.PointMode.points,
      sparks,
      Paint()
        ..color = _gold.withValues(alpha: .7 * k)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..blendMode = _blend,
    );

    // Đầu quả pháo: quầng + lõi sáng.
    c.drawCircle(
      tip,
      5 * head,
      Paint()
        ..color = _gold.withValues(alpha: .22 * k)
        ..blendMode = _blend,
    );
    c.drawCircle(
      tip,
      1.9 * head,
      Paint()
        ..color = (dark ? const Color(0xFFFFF8E1) : _gold).withValues(alpha: k),
    );
  }

  /// Chớp sáng lúc nổ; nền tối thêm quầng hắt sáng rộng.
  void _flash(
    Canvas c,
    Offset center,
    double age,
    double radius,
    Color color,
    double k,
  ) {
    if (dark && age < .7) {
      final q = 1 - age / .7;
      final r = radius * 3.2;
      c.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: .09 * q),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }
    if (age < .28) {
      final q = 1 - age / .28;
      final r = radius * (.35 + .4 * (1 - q));
      c.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: (dark ? .55 : .35) * q * k),
              color.withValues(alpha: .25 * q * k),
              color.withValues(alpha: 0),
            ],
            stops: const [0, .35, 1],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }
  }

  void _burst(
    Canvas c,
    int s,
    _Burst kind,
    Offset center,
    double age,
    double life,
    double radius,
    Color color,
    Color color2,
    double t,
    double k,
  ) {
    final f = age / life;
    _flash(c, center, age, radius, color, k);
    switch (kind) {
      case _Burst.dual:
        _shell(c, s, kind, center, age, f, radius, color, 34, 0, t, k);
        _shell(c, s, kind, center, age, f, radius * .55, color2, 22, 500, t, k);
      case _Burst.willow || _Burst.palm:
        final palm = kind == _Burst.palm;
        _shell(
          c,
          s,
          kind,
          center,
          age,
          f,
          radius * (palm ? .9 : 1),
          _gold,
          palm ? 14 : 44,
          0,
          t,
          k,
        );
      default:
        _shell(
          c,
          s,
          kind,
          center,
          age,
          f,
          radius,
          color,
          switch (kind) {
            _Burst.peony => 56,
            _Burst.chrysanthemum => 48,
            _ => 40,
          },
          0,
          t,
          k,
          to: _hash(s, 13) < .45 ? color2 : null,
        );
    }
    if (f > .4 &&
        kind != _Burst.ring &&
        kind != _Burst.chrysanthemum &&
        _hash(s, 12) < .55) {
      _glitter(c, s, center, age, f, radius, t, k);
    }
  }

  /// 1 lớp hạt: [n] hạt bung từ [center], [salt] tách hash giữa các lớp.
  /// [to] → hạt đổi dần sang màu này khi tàn.
  void _shell(
    Canvas c,
    int s,
    _Burst kind,
    Offset center,
    double age,
    double f,
    double radius,
    Color color,
    int n,
    int salt,
    double t,
    double k, {
    Color? to,
  }) {
    if (HolidayClock.lite) n = (n * .6).round();
    final willow = kind == _Burst.willow;
    final palm = kind == _Burst.palm;
    final ring = kind == _Burst.ring;
    final spin = _hash(s, 11 + salt) * math.pi * 2;
    final drag = willow
        ? 2.4
        : palm
        ? 2.6
        : 3.4;
    final gravity = willow
        ? 30.0
        : palm
        ? 26.0
        : 22.0;
    final trailAge = switch (kind) {
      _Burst.chrysanthemum => .26,
      _Burst.willow => .6,
      _Burst.palm => .38,
      _Burst.ring => .08,
      _ => .1,
    };
    final fade = math.pow(1 - f, willow || palm ? .9 : 1.5).toDouble() * k;
    final twinkle = f > .5 && (kind == _Burst.peony || kind == _Burst.dual);
    final tick = (t * 14).floor();

    // Bung nhanh rồi chậm dần (lực cản), rơi dần tới vận tốc tới hạn.
    Offset at(Offset dir, double sp, double a) =>
        center +
        dir * (radius * sp * (1 - math.exp(-drag * a))) +
        Offset(0, gravity * a * a / (1 + .6 * a));

    final tails = Path();
    final bright = <Offset>[];
    final dim = <Offset>[];
    for (var i = 0; i < n; i++) {
      final a =
          spin +
          i * 2 * math.pi / n +
          (ring ? 0 : (_hash(s * 97 + i, 200 + salt) - .5) * .2);
      final h = _hash(s * 89 + i, 300 + salt);
      final sp = ring
          ? 1.0
          : palm
          ? .8 + .2 * h
          : .3 + .7 * math.sqrt(h);
      final dir = Offset(math.cos(a), math.sin(a));
      final head = at(dir, sp, age);
      final tail = at(dir, sp, math.max(0, age - trailAge));
      tails
        ..moveTo(tail.dx, tail.dy)
        ..lineTo(head.dx, head.dy);
      (twinkle && _hash(s * 131 + i + salt, tick) < .45 ? dim : bright).add(
        head,
      );
    }

    final base = to == null
        ? color
        : Color.lerp(color, to, _smooth(.3, .7, f))!;
    c.drawPath(
      tails,
      Paint()
        ..color = base.withValues(alpha: (willow || palm ? .55 : .45) * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = willow
            ? 1.0
            : palm
            ? 2.2
            : 1.3
        ..strokeCap = StrokeCap.round
        ..blendMode = _blend,
    );
    final headColor = dark
        ? Color.lerp(base, Colors.white, f < .2 ? .7 : .35)!
        : base;
    final dot = Paint()
      ..strokeCap = StrokeCap.round
      ..blendMode = _blend;
    // Quầng mờ quanh hạt (rẻ hơn blur), rồi lõi hạt.
    c.drawPoints(
      ui.PointMode.points,
      bright,
      dot
        ..color = base.withValues(alpha: .16 * fade)
        ..strokeWidth = palm ? 8.0 : 6.5,
    );
    c.drawPoints(
      ui.PointMode.points,
      bright,
      dot
        ..color = headColor.withValues(alpha: fade)
        ..strokeWidth = willow
            ? 1.8
            : palm
            ? 3.2
            : 2.4,
    );
    if (dim.isNotEmpty) {
      c.drawPoints(
        ui.PointMode.points,
        dim,
        dot
          ..color = headColor.withValues(alpha: .25 * fade)
          ..strokeWidth = 1.6,
      );
    }
  }

  /// Kim tuyến: chấm nhỏ lóe lên rồi tắt ngẫu nhiên trong vùng nổ lúc tàn.
  void _glitter(
    Canvas c,
    int s,
    Offset center,
    double age,
    double f,
    double radius,
    double t,
    double k,
  ) {
    final tick = (t * 18).floor();
    final n = HolidayClock.lite ? 14 : 26;
    final pts = <Offset>[];
    for (var i = 0; i < n; i++) {
      if (_hash(s * 53 + i, tick) > .38) continue;
      final a = _hash(s * 41 + i, 400) * math.pi * 2;
      final d =
          radius *
          (.35 + .75 * _hash(s * 43 + i, 401)) *
          (1 - math.exp(-3.4 * age));
      pts.add(
        center +
            Offset(math.cos(a), math.sin(a)) * d +
            Offset(0, 22 * age * age / (1 + .6 * age) + 6),
      );
    }
    c.drawPoints(
      ui.PointMode.points,
      pts,
      Paint()
        ..color = (dark ? const Color(0xFFFFF3D6) : _gold).withValues(
          alpha: math.min(1.0, (1 - f) * 1.8) * k,
        )
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..blendMode = _blend,
    );
  }

  // ---------------- chữ "IT PRO" ----------------

  /// Chấm 5x7 của [text] (đơn vị ô), tâm chữ ở (0, 0).
  static List<Offset> _layout(String text) {
    const glyphs = {
      'I': ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '#####'],
      'T': ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '..#..'],
      'P': ['####.', '#...#', '#...#', '####.', '#....', '#....', '#....'],
      'R': ['####.', '#...#', '#...#', '####.', '#.#..', '#..#.', '#...#'],
      'O': ['.###.', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
    };
    final dots = <Offset>[];
    var x = 0.0;
    for (final ch in text.split('')) {
      final g = glyphs[ch];
      if (g == null) {
        x += 3; // khoảng trắng
        continue;
      }
      for (var r = 0; r < g.length; r++) {
        for (var col = 0; col < g[r].length; col++) {
          if (g[r][col] == '#') dots.add(Offset(x + col, r.toDouble()));
        }
      }
      x += 6;
    }
    final cx = (x - 2) / 2; // bỏ khoảng cách sau chữ cuối
    return [for (final d in dots) d - Offset(cx, 3)];
  }

  void _textShow(
    Canvas c,
    Size size,
    double t,
    double k,
    double scale,
    double band,
  ) {
    final cycle = ((t - _textOffset) / _textPeriod).floor();
    final age = t - (cycle * _textPeriod + _textOffset);
    if (age < 0 || age > _textLaunch + _textLife) return;
    final cell = (7.5 * scale).clamp(5.0, 8.5);
    final half = _textHalf * cell + 20;
    final x = (size.width * (.5 + (_hash(cycle, 50) - .5) * .3))
        .clamp(half, math.max(half, size.width - half))
        .toDouble();
    final apex = Offset(x, math.max(_top + 4 * cell, _top + band * .3));
    if (age < _textLaunch) {
      final from = Offset(x + (_hash(cycle, 51) - .5) * 60, size.height + 8);
      _rocket(c, cycle * 7 + 3, from, apex, age / _textLaunch, t, k, head: 1.5);
    } else {
      _text(c, cycle, apex, age - _textLaunch, cell, t, k);
    }
  }

  /// Hạt bay từ tâm ra đúng chỗ thành chữ, giữ (lấp lánh, màu cầu vồng chạy)
  /// rồi rơi tắt. Kèm vòng vàng bao quanh.
  void _text(
    Canvas c,
    int cycle,
    Offset center,
    double age,
    double cell,
    double t,
    double k,
  ) {
    final w = _textHalf * cell;
    _flash(c, center, age, w * .8, _gold, k);
    if (age < 2.4) {
      _shell(
        c,
        cycle * 7 + 5,
        _Burst.ring,
        center,
        age,
        age / 2.4,
        w * 1.3,
        _gold,
        48,
        900,
        t,
        k,
      );
    }

    final fall = math.max(0.0, age - _textHold);
    final fade =
        (age < _textHold
            ? 1.0
            : math
                  .pow(math.max(0.0, 1 - fall / (_textLife - _textHold)), 1.3)
                  .toDouble()) *
        k;
    if (fade <= 0) return;
    double ease(double a) =>
        a >= _textFly ? 1.0 : 1 - math.pow(1 - a / _textFly, 3).toDouble();
    final e = ease(age);
    final eTail = ease(math.max(0.0, age - .12));
    final flying = age < _textFly;
    final tick = (t * 12).floor();

    const bins = 12;
    final groups = List.generate(bins, (_) => <Offset>[]);
    final sparkle = <Offset>[];
    final tails = Path();
    for (var i = 0; i < _textDots.length; i++) {
      final d = _textDots[i] * cell;
      final drop = Offset(
        (_hash(i, 61) - .5) * 18 * fall,
        30 * fall * fall + _hash(i, 62) * 10 * fall,
      );
      final shimmer = Offset(0, math.sin(t * 3 + i * .7) * .6);
      final head = center + d * e + drop + shimmer;
      if (flying) {
        final tail = center + d * eTail;
        tails
          ..moveTo(tail.dx, tail.dy)
          ..lineTo(head.dx, head.dy);
      }
      if (!flying && _hash(i * 7 + cycle, tick) < .12) {
        sparkle.add(head);
        continue;
      }
      final hue = (_textDots[i].dx / (2 * _textHalf) + .5) * 300 + t * 70;
      groups[(hue / (360 / bins)).floor() % bins].add(head);
    }

    if (flying) {
      c.drawPath(
        tails,
        Paint()
          ..color = _gold.withValues(alpha: .5 * k)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round
          ..blendMode = _blend,
      );
    }
    final dot = Paint()
      ..strokeCap = StrokeCap.round
      ..blendMode = _blend;
    for (var b = 0; b < bins; b++) {
      if (groups[b].isEmpty) continue;
      final color = HSVColor.fromAHSV(
        1,
        (b + .5) * 360 / bins,
        dark ? .5 : .85,
        dark ? 1 : .92,
      ).toColor();
      c.drawPoints(
        ui.PointMode.points,
        groups[b],
        dot
          ..color = color.withValues(alpha: .22 * fade)
          ..strokeWidth = cell * 1.3,
      );
      c.drawPoints(
        ui.PointMode.points,
        groups[b],
        dot
          ..color = color.withValues(alpha: fade)
          ..strokeWidth = math.max(2.4, cell * .55),
      );
    }
    if (sparkle.isNotEmpty) {
      c.drawPoints(
        ui.PointMode.points,
        sparkle,
        dot
          ..color = (dark ? Colors.white : _gold).withValues(alpha: fade)
          ..strokeWidth = math.max(1.6, cell * .32),
      );
    }
  }

  @override
  bool shouldRepaint(covariant FireworksPainter old) => old.dark != dark;
}
