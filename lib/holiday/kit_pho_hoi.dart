import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';

/// Phố Hội đêm hoa đăng: đèn lồng lụa, giàn hoa giấy, thiếu nữ áo dài, Chùa
/// Cầu cùng dãy nhà phố vàng bên sông Hoài.
class PhoHoiKit extends HolidayKit {
  const PhoHoiKit();

  @override
  String get id => 'phohoi';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    for (final (tone, weight, max) in const [(1, 4, .95), (2, 2, .85)])
      KitDrop(
        const Size(20, 22),
        (c, dark) => _bract(c..translate(0, 8), 16, _papers[tone]),
        weight: weight,
        max: max,
      ),
    KitDrop(
      const Size(30, 30),
      (c, dark) => _trio(c, Offset.zero, 13, 0, _papers[1]),
      weight: 3,
      flip: false,
      max: .9,
    ),
    const KitDrop(Size(14, 14), _lightSpeck, weight: 2, flip: false),
  ];

  @override
  List<KitDrop> get drops => _drops;

  // ---------------------------------------------------------- dây mép trên

  static final _hangs = [
    KitHang(
      const Size(30, 30),
      (c, dark) => _halo(c, Offset.zero, 14, _candle, dark ? .55 : .32),
      at: const [(.12, 6, 1), (.37, 6, 1), (.63, 6, 1), (.88, 6, 1)],
      swing: 0,
      centered: true,
      blink: true,
    ),
    for (final (x, shape, size, color) in const [
      (.12, _Shape.round, Size(10, 9.5), _crimson),
      (.37, _Shape.garlic, Size(9, 10), _saffron),
      (.63, _Shape.pumpkin, Size(11.5, 8), _turquoise),
      (.88, _Shape.diamond, Size(9, 10.5), _magenta),
    ])
      KitHang(
        const Size(18, 18),
        (c, dark) => _hanging(c, shape, size, color, drop: 1.2, tassel: 6),
        at: [(x, 0, 1)],
      ),
    KitHang(
      const Size(24, 16),
      (c, dark) => _bougainvillea(c, 4, 3.8, _puffs('-4 0 3.2, 4 1 3.2')),
      at: const [(.01, 3, 1), (.25, 1.5, .8), (.5, 1, 1), (.755, 1.5, .8)],
      swing: .05,
      centered: true,
    ),
  ];

  @override
  List<KitHang> get hangs => _hangs;

  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x668D6E63) : const Color(0x997A5548);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('pho', _townSize, _town, x: .03, lift: 26, maxWidth: .92),
    KitScene(
      'ghe',
      _riverSize,
      _river,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .86,
      lightAlpha: .92,
    ),
  ];
  static const _strip = KitStrip(_waterSize, _water, flow: 6);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- giàn đèn lồng

  @override
  void prop(Canvas c, double v, double k) {
    for (final (i, lantern) in _heroLanterns.indexed) {
      final (shape, color, (w, h), (x, y), (drop, tassel), sway) = lantern;
      final (amp, cycles, phase) = sway;
      final swing = _wave(v, cycles, phase) * amp;
      // tua trễ hơn thân đèn 1 nhịp nhỏ
      final lag = _wave(v, cycles, phase - .14) * amp * 1.8 - swing;
      // bán kính quầng sáng = nửa bề ngang ảnh
      final reach = math.max(w, h) * .66, mid = drop + h / 2;
      _at(c, Offset(x, y), rot: swing, () {
        final body = Rect.fromLTRB(-reach, 0, reach, mid + reach);
        _stamp(c, 'phohoi.lantern$i', body, k, (c) {
          _hanging(c, shape, Size(w, h), color, drop: drop, glow: .66);
        });
        final light = .20 + .16 * _wave(v, 3, i * .29);
        _breathe(c, Offset(0, mid), reach * .85, light);
        c.translate(0, drop + h);
        c.rotate(lag);
        final fringe = Rect.fromLTRB(-5, 0, 5, tassel + 1);
        _stamp(c, 'phohoi.tassel$i', fringe, k, (c) {
          _tassel(c, tassel, color);
        });
      });
    }
    stampProp(c, 'phohoi.frame', 120, k, _frame);
  }

  // ---------------------------------------------------------- thiếu nữ áo dài

  @override
  double get companionWidth => 64;

  @override
  void companion(Canvas c, double v, double k) {
    // vải, tóc bay: phần trên y = top giữ nguyên, càng xuống càng lệch
    void part(
      String name,
      void Function(Canvas) paint,
      Rect area, {
      double top = 0,
      double skew = 0,
    }) {
      c.save();
      c.translate(0, top);
      c.skew(-skew, 0);
      c.translate(0, -top);
      _stamp(c, 'phohoi.lady.$name', area, k, paint);
      c.restore();
    }

    double wind(double base, double lag) => base + .035 * _wave(v, 2, -lag);
    const front = Rect.fromLTRB(3, 60, 29, 110);
    const back = Rect.fromLTRB(12, 58, 39, 113);
    const hair = Rect.fromLTRB(15, 27, 36, 77);
    part('front', _ladyFront, front, top: 60, skew: wind(.035, 0));
    part('body', _ladyBody, const Rect.fromLTRB(2, 35, 56, 120));
    part('back', _ladyBack, back, top: 60, skew: wind(.015, .12));
    part('hair', _ladyHair, hair, top: 32, skew: wind(.01, .2));
    part('hat', _ladyHat, const Rect.fromLTRB(7, 13, 44, 36));
    _at(c, _stickTip, rot: _wave(v, 3, .1) * .09, () {
      c.translate(-_stickTip.dx, -_stickTip.dy);
      part('lantern', _ladyLantern, const Rect.fromLTRB(43, 36, 64, 67));
      final light = .20 + .16 * _wave(v, 3, .4);
      _breathe(c, _stickTip + const Offset(0, 11.5), 8.5, light);
    });
  }
}

// ============================================================
// MÀU + CÔNG CỤ NHỎ
// ============================================================

const _crimson = Color(0xFFE02A34);
const _saffron = Color(0xFFF7A21B);
const _jade = Color(0xFF17A673);
const _purple = Color(0xFF8B45DB);
const _turquoise = Color(0xFF10AECB);
const _magenta = Color(0xFFE23F9E);
const _gold = Color(0xFFFFD777);
const _candle = Color(0xFFFFB347);
const _palette = [_crimson, _saffron, _jade, _magenta, _turquoise, _purple];

double _wave(double v, int cycles, double phase) =>
    math.sin(2 * math.pi * (v * cycles + phase));

double _lerp(double a, double b, double t) => a + (b - a) * t;

Offset _polar(double angle, double d) =>
    Offset(math.cos(angle), math.sin(angle)) * d;

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

extension on Color {
  Color thin(double alpha) => withValues(alpha: alpha);
}

/// Cùng sắc, đổi độ sáng: [by] > 0 sáng lên, < 0 sẫm xuống.
Color _tint(Color color, double by) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness + by).clamp(0, 1)).toColor();
}

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Tô chuyển màu trong khung [r]: dọc, hoặc ngang nếu [across].
Paint _shade(
  Rect r,
  List<Color> colors, {
  List<double>? stops,
  bool across = false,
}) => Paint()
  ..shader = LinearGradient(
    begin: across ? Alignment.centerLeft : Alignment.topCenter,
    end: across ? Alignment.centerRight : Alignment.bottomCenter,
    colors: colors,
    stops: stops,
  ).createShader(r);

/// Tô toả tròn quanh gốc toạ độ.
Paint _radial(double r, List<Color> colors, List<double> stops) => Paint()
  ..shader = RadialGradient(
    colors: colors,
    stops: stops,
  ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));

/// Đổ màu chuyển vào hình [shape].
void _pour(
  Canvas c,
  Path shape,
  List<Color> colors, {
  List<double>? stops,
  bool across = false,
}) => c.drawPath(
  shape,
  _shade(shape.getBounds(), colors, stops: stops, across: across),
);

/// Vẽ trong hệ toạ độ riêng: dời gốc tới [p], xoay [rot], phóng [k] lần.
void _at(
  Canvas c,
  Offset p,
  VoidCallback draw, {
  double rot = 0,
  double k = 1,
}) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  c.scale(k);
  draw();
  c.restore();
}

/// Vẽ gọn trong khuôn [shape], phần tràn ra ngoài bị cắt.
void _inside(Canvas c, Path shape, VoidCallback draw) {
  c.save();
  c.clipPath(shape);
  draw();
  c.restore();
}

/// Đường vẽ viết gọn kiểu SVG: M, L, Q, C, Z với toạ độ tuyệt đối.
Path _path(String d) {
  final p = Path();
  for (final m in RegExp('([MLQCZ])([^MLQCZ]*)').allMatches(d)) {
    final n = [
      for (final s in m[2]!.split(' '))
        if (s.isNotEmpty) double.parse(s),
    ];
    switch (m[1]) {
      case 'M':
        p.moveTo(n[0], n[1]);
      case 'L':
        p.lineTo(n[0], n[1]);
      case 'Q':
        p.quadraticBezierTo(n[0], n[1], n[2], n[3]);
      case 'C':
        p.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      case _:
        p.close();
    }
  }
  return p;
}

Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);
Path _polyline(List<Offset> points) => Path()..addPolygon(points, false);

/// Dán ảnh vẽ sẵn chỉ vừa khung [area]: phóng khung đó thành ảnh cao 120 của
/// [stampProp] rồi thu lại → không tốn công tô vùng trống.
void _stamp(
  Canvas c,
  String key,
  Rect area,
  double k,
  void Function(Canvas) paint,
) {
  final fit = area.height / 120;
  _at(c, area.topLeft, k: fit, () {
    stampProp(c, key, area.width / fit, k * fit, (c) {
      c.scale(1 / fit);
      paint(c..translate(-area.left, -area.top));
    });
  });
}

/// Quầng sáng tròn tan dần, tâm [p].
void _halo(Canvas c, Offset p, double r, Color color, double alpha) {
  final fade = [
    for (final a in const [1, .36, 0]) color.thin(alpha * a),
  ];
  final light = _radial(r, fade, const [0, .5, 1]);
  _at(c, p, () => c.drawCircle(Offset.zero, r, light));
}

/// Bóng đổ mềm trên mặt đất y = 118.
void _groundShadow(Canvas c, double cx, double w) => c.drawOval(
  Rect.fromCenter(center: Offset(cx, 116.4), width: w, height: 4.2),
  blurPaint(Colors.black.thin(.40), 1.5),
);

/// Ánh nến dùng chung cho mọi đèn: gradient tạo 1 lần, mỗi khung chỉ đổi độ
/// đậm và cỡ.
final _breath = _radial(
  1,
  const [Color(0xFFFFF8E0), Color(0x70FFE9B0), Color(0x00FFC46B)],
  const [0, .45, 1],
);

void _breathe(Canvas c, Offset p, double r, double alpha) =>
    _at(c, p, k: r, () {
      _breath.color = Colors.white.thin(alpha);
      c.drawCircle(Offset.zero, 1, _breath);
    });

/// Làm mờ dần về 0 (trong saveLayer): [dir] = hướng mờ, [from] = chỗ bắt đầu.
void _fade(Canvas c, Size size, Alignment dir, double from) {
  final area = Offset.zero & size;
  c.drawRect(
    area,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        begin: -dir,
        end: dir,
        colors: const [Colors.black, Colors.black, Colors.transparent],
        stops: [0, from, 1],
      ).createShader(area),
  );
}

// ============================================================
// ĐÈN LỒNG
// ============================================================

/// Dáng đèn Hội An; [neck] = độ rộng ở miệng đèn so với chỗ phình nhất.
enum _Shape {
  round(.30),
  garlic(.22), // củ tỏi: phình trên, thon dưới
  diamond(.16), // trái trám
  tube(.78), // ống trụ
  pumpkin(.24); // bí dẹt

  const _Shape(this.neck);
  final double neck;

  /// Nửa bề ngang (0..1) tại độ cao [t] (0 = miệng trên, 1 = đáy).
  double at(double t) {
    final e = (2 * t - 1).abs();
    final arc = math.sin(math.pi * math.pow(t, .68)).abs();
    final bulge = switch (this) {
      round => math.sqrt(1 - e * e),
      garlic => math.pow(arc, .5 + .8 * t),
      diamond => 1 - math.pow(e, 1.22),
      tube => 1 - math.pow(e, 9),
      pumpkin => math.pow(1 - math.pow(e, 2.3), .62),
    };
    return neck + (1 - neck) * bulge;
  }
}

/// Đèn lồng lụa cỡ [size] (kể cả 2 nắp), gốc toạ độ = giữa mép trên.
void _lantern(Canvas c, _Shape s, Size size, Color color) {
  final half = size.width / 2, h = size.height;
  final cap = math.max(1.0, h * .075);
  final top = cap * .8, low = h - top;
  final deep = _tint(color, -.24), w = math.max(.35, size.width * .022);
  // gân đứng của thân đèn: f = -1 (mép trái) .. 1 (mép phải)
  List<Offset> rib(double f) => [
    for (var i = 0; i <= 28; i++)
      Offset(f * half * s.at(i / 28), _lerp(top, low, i / 28)),
  ];

  final body = _polygon([...rib(-1), ...rib(1).reversed]);
  final skin = [_tint(color, -.10), color, _tint(color, -.17)];
  _pour(c, body, skin, across: true, stops: const [0, .4, 1]);
  c.save();
  c.clipPath(body);
  // nến bên trong hắt sáng qua lụa
  final warm = color.r > .8 && color.b < .3;
  final bright = _mix(_tint(color, .15), _candle, warm ? .30 : .04);
  final flame = [
    _mix(_tint(color, .32), const Color(0xFFFFF4C8), .62),
    _mix(bright, const Color(0xFFFFE2A0), .20),
    bright.thin(0),
  ];
  c.save();
  c.translate(0, _lerp(top, low, .52));
  c.scale(half * .98, h * .52);
  c.drawCircle(Offset.zero, 1, _radial(1, flame, const [0, .46, 1]));
  c.restore();
  // nan tre: nét sẫm kèm nét sáng bên cạnh cho nổi múi
  final dim = _stroke(deep.thin(.60), w);
  final lit = _stroke(Colors.white.thin(.22), w * .8);
  final ribs = size.width < 14
      ? const [-.55, .0, .55]
      : const [-.88, -.58, -.2, .2, .58, .88];
  for (final f in ribs) {
    c.drawPath(_polyline(rib(f)), dim);
    c.drawPath(_polyline(rib(f)).shift(Offset(w, 0)), lit);
  }
  if (s == _Shape.tube) {
    for (final y in [_lerp(top, low, .13), _lerp(top, low, .87)]) {
      c.drawLine(Offset(-half, y), Offset(half, y), _stroke(_gold, w * 2));
    }
  }
  // vệt sáng trên vai đèn
  c.drawPath(
    _polyline(rib(-.74).sublist(5, 13)),
    _stroke(Colors.white.thin(.55), w * 2.2),
  );
  c.restore();
  c.drawPath(body, _stroke(deep.thin(.55), w * .9));

  // nắp gỗ thếp vàng trên, dưới
  const brass = [Color(0xFFC98A2B), Color(0xFFFFE7A3), Color(0xFF9A5F1B)];
  final a = half * s.neck * .72, b = half * s.neck * 1.18;
  for (final (y0, y1) in [(0.0, cap), (h, h - cap)]) {
    final lid = [Offset(-a, y0), Offset(a, y0), Offset(b, y1), Offset(-b, y1)];
    _pour(c, _polygon(lid), brass, across: true);
    final rim = _stroke(const Color(0xFF7A4312), w * .8);
    c.drawLine(Offset(-b, y1), Offset(b, y1), rim);
  }
}

/// Tua rua lụa dài [len], gốc toạ độ = đầu dây.
void _tassel(Canvas c, double len, Color color) {
  final u = math.sqrt(len * 16) / 16, deep = _tint(color, -.15);
  c.drawLine(Offset.zero, Offset(0, len * .3), _stroke(_gold, u * .7));
  c.drawCircle(Offset(0, len * .18), u * 1.3, _fill(_gold));
  for (var i = -3; i <= 3; i++) {
    c.drawPath(
      Path()
        ..moveTo(i * u * .28, len * .36)
        ..quadraticBezierTo(i * u * .62, len * .55, i * u * .68, len * .96),
      _stroke(i.isEven ? color : deep, u * .88),
    );
  }
  final knot = Rect.fromCircle(center: Offset(0, len * .35), radius: u * 1.5);
  c.drawOval(knot, _shade(knot, [_tint(color, .2), deep]));
  final y = knot.bottom + u * .3;
  c.drawLine(Offset(-u * 1.3, y), Offset(u * 1.3, y), _stroke(_gold, u * .8));
}

/// Đèn trọn bộ treo tại gốc toạ độ: dây [drop], quầng sáng [glow], tua.
void _hanging(
  Canvas c,
  _Shape shape,
  Size size,
  Color color, {
  double drop = 0,
  double tassel = 0,
  double glow = 0,
}) {
  final h = size.height;
  if (glow > 0) {
    final center = Offset(0, drop + h / 2);
    _halo(c, center, size.longestSide * glow, _mix(color, _candle, .5), .46);
  }
  c.save();
  if (drop > 0) c.drawLine(Offset.zero, Offset(0, drop), _stroke(_gold, .7));
  c.translate(0, drop);
  _lantern(c, shape, size, color);
  c.translate(0, h);
  if (tassel > 0) _tassel(c, tassel, color);
  c.restore();
}

// ============================================================
// HOA GIẤY + HẠT RƠI
// ============================================================

/// 3 sắc hoa giấy, mỗi sắc: gốc cánh, giữa, mép. Sẫm → sáng.
const _papers = [
  [Color(0xFF7A0F4B), Color(0xFFB01E72), Color(0xFFC93A88)],
  [Color(0xFFB3186F), Color(0xFFDE3D9A), Color(0xFFF06DB6)],
  [Color(0xFFD63C97), Color(0xFFF57CBE), Color(0xFFFFB5DC)],
];

/// 1 cánh giấy (lá bắc) dài [r], cuống tại gốc toạ độ, mũi nhọn hướng lên.
void _bract(Canvas c, double r, List<Color> tone) =>
    _at(c, Offset.zero, k: r / 10, () {
      final shape = _path(
        'M0 0 C-3 -.4 -7 -2.8 -5.4 -6 C-4.4 -8 -1.2 -8.2 0 -10.4 '
        'C1.2 -8.2 4.4 -8 5.4 -6 C7 -2.8 3 -.4 0 0 Z',
      );
      final vein = _path(
        r < 6
            ? 'M0 -1.2 L0 -8.8'
            : 'M0 -1.2 L0 -8.8 M-3.6 -5 Q-2.2 -3.2 0 -2.6 Q2.2 -3.2 3.6 -5 '
                  'M-2.8 -7.2 Q-1.8 -5.4 0 -4.8 Q1.8 -5.4 2.8 -7.2',
      );
      c.drawPath(shape, _radial(10, tone, const [.05, .5, 1]));
      c.drawPath(shape, _stroke(tone[0].thin(.4), .35));
      c.drawPath(vein, _stroke(Colors.white.thin(.34), .35));
    });

/// Chùm 3 cánh giấy ôm nhị trắng nhỏ.
void _trio(Canvas c, Offset p, double r, double rot, List<Color> tone) {
  final tip = Offset(0, -r * .26);
  for (var i = 0; i < 6; i++) {
    _at(c, p, rot: rot + i * 2 * math.pi / 3, () {
      if (i < 3) return _bract(c, r, tone);
      c.drawLine(Offset.zero, tip, _stroke(const Color(0xFFF8D9A0), r * .08));
      c.drawCircle(tip, r * .12, _fill(const Color(0xFFFFF8E1)));
    });
  }
}

void _leaf(Canvas c, Offset p, double r, double rot, Color color) =>
    _at(c, p, rot: rot, k: r / 10, () {
      final blade = _path('M0 0 C-7 -4 -4 -11 0 -15 C4 -11 7 -4 0 0 Z');
      c.drawPath(blade, _fill(color));
      c.drawPath(_path('M0 -1 L0 -12'), _stroke(Colors.white.thin(.25), .8));
    });

typedef _Puff = (double x, double y, double r);

/// Đọc cụm hoa viết gọn: 'x y r, x y r…'.
List<_Puff> _puffs(String text) {
  final n = [...text.split(RegExp('[ ,]+')).map(double.parse)];
  return [for (var i = 0; i < n.length; i += 3) (n[i], n[i + 1], n[i + 2])];
}

/// Khóm hoa giấy cỡ [size] phủ lên các cụm [puffs] (x, y, bán kính): lá ở rìa,
/// hoa sẫm phía sau, hoa sáng phía trước. Bán kính âm = cụm chỉ có lá.
void _bougainvillea(Canvas c, int seed, double size, List<_Puff> puffs) {
  final rnd = math.Random(seed);
  const greens = [Color(0xFF2C7A48), Color(0xFF4C9A54), Color(0xFF7DBB62)];
  for (final (x, y, r) in puffs) {
    final n = math.max(4, (r.abs() / size * 5).round());
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n + rnd.nextDouble() * .9;
      final d = math.max(.8, r * (.5 + rnd.nextDouble() * .3));
      _leaf(
        c,
        Offset(x, y) + _polar(a, d),
        size * (.62 + rnd.nextDouble() * .38),
        a + math.pi / 2 + (rnd.nextDouble() - .5) * 1.2,
        greens[rnd.nextInt(3)],
      );
    }
  }
  for (final (layer, tone) in _papers.indexed) {
    for (final (x, y, r) in puffs) {
      if (r < 0) continue;
      final n = math.max(1, (r / size * (2.4 - layer * .65)).round());
      for (var i = 0; i < n; i++) {
        final a = rnd.nextDouble() * 6.3;
        final at = _polar(a, math.sqrt(rnd.nextDouble()) * r * .86);
        _trio(
          c,
          at + Offset(x - layer * r * .10, y - layer * r * .14),
          size * (.80 + rnd.nextDouble() * .34),
          rnd.nextDouble() * 6,
          tone,
        );
      }
    }
  }
}

/// Đốm sáng ấm của hoa đăng.
void _lightSpeck(Canvas c, bool dark) {
  final color = dark ? const Color(0xFFFFC25A) : const Color(0xFFF08A1C);
  _halo(c, Offset.zero, 6.5, color, dark ? .6 : .42);
  c.drawCircle(Offset.zero, 1.7, _fill(_tint(color, dark ? .2 : .1)));
}

// ============================================================
// VẬT CHÍNH: GIÀN ĐÈN LỒNG (120 x 120)
// ============================================================

/// Dáng, màu, cỡ đèn (w, h), chỗ buộc trên xà (x, y), độ dài dây và tua, biên
/// độ đung đưa (rad), số nhịp / vòng 12 s, lệch pha. Xếp từ sau ra trước: hàng
/// dưới treo dây dài, hàng trên che chân dây.
typedef _Hung = (
  _Shape shape,
  Color color,
  (double w, double h) size,
  (double x, double y) at,
  (double drop, double tassel) length,
  (double amp, int cycles, double phase) sway,
);
const _heroLanterns = <_Hung>[
  (.pumpkin, _turquoise, (20, 17), (26.6, 12), (61, 15), (.026, 3, .1)),
  (.tube, _purple, (17, 28), (46.4, 9), (57, 16), (.026, 2, .55)),
  (.pumpkin, _magenta, (33, 23), (74, 9), (58, 17), (.028, 2, .3)),
  (.garlic, _saffron, (27, 30), (30, 11), (10, 17), (.048, 3, .62)),
  (.diamond, _jade, (27, 34), (92, 12), (9, 17), (.048, 3, .36)),
  (.round, _crimson, (36, 33), (61, 9), (6, 18), (.04, 2, 0)),
];

const _oak = [Color(0xFFB9784A), Color(0xFF85502F), Color(0xFF4C2817)];

/// Giàn gỗ: chân đá, 2 cột, con sơn đỡ xà cong 2 đầu vểnh như mái đình; hoa
/// giấy phủ góc trái và chân cột.
void _frame(Canvas c) {
  _groundShadow(c, 60, 108);
  final braces = _path('M14 40 Q15 26 28 14 M106 40 Q105 26 92 14');
  c.drawPath(braces, _stroke(_oak[2], 3));
  c.drawPath(braces, _stroke(_oak[1], 1.8));
  for (final x in const [13.0, 107.0]) {
    final post = Rect.fromLTRB(x - 2.4, 17, x + 2.4, 112);
    c.drawRect(post, _shade(post, _oak, across: true));
    // chân tảng đá
    for (final (w, y0, y1) in const [
      (4.6, 109.5, 113.5),
      (6.6, 113.0, 118.0),
    ]) {
      final r = Rect.fromLTRB(x - w, y0, x + w, y1);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1.1)),
        _shade(r, const [Color(0xFFCFC4B8), Color(0xFF7E746E)]),
      );
    }
  }
  final beam = _path(
    'M3.4 17.6 Q8 21.4 16 16.4 Q36 8.4 60 8.4 Q84 8.4 104 16.4 '
    'Q112 21.4 116.6 17.6',
  );
  c.drawPath(beam, _stroke(_oak[2], 5.4));
  c.drawPath(beam, _stroke(_oak[1], 3.8));
  final shine = _stroke(const Color(0xFFC98A58), 1.1);
  c.drawPath(beam.shift(const Offset(0, -1.2)), shine);

  const vine =
      '9 50 -3, 9 43 3.2, 9.5 34 4.6, 12 24 6.4, 20 15 6.8, 32 10.5 4.6';
  const foot = '109 84 -3, 110 90 3.2, 110.5 98 4.2, 108 106 5.6, 99 111.5 4.4';
  _bougainvillea(c, 11, 4.1, _puffs('$vine, 42 8 2.4, 48 7.5 -2'));
  _bougainvillea(c, 5, 4, _puffs('103 17 3.6, 110 21 3.2'));
  _bougainvillea(c, 8, 4.1, _puffs('$foot, 91 113.5 2.6'));
  _bougainvillea(c, 21, 4, _puffs('9 110 3.8, 17 113 3.2'));
}

// ============================================================
// BẠN ĐỒNG HÀNH: THIẾU NỮ ÁO DÀI NHÌN TỪ SAU LƯNG (64 x 120)
// ============================================================

/// Đầu que treo đèn.
const _stickTip = Offset(53.5, 37.5);

const _dress = [Color(0xFFF2555A), Color(0xFFD3202F), Color(0xFF8A0E27)];

/// Tà trước, bay nhẹ phía sau chân.
void _ladyFront(Canvas c) {
  final flap = _path(
    'M18.5 62 C14.5 76 10.5 92 4.5 104 Q10 109.5 18 107 L26 66 Z',
  );
  final cloth = [_tint(_dress[1], -.06), _dress[2]];
  _pour(c, flap, cloth, across: true);
}

/// Bóng đất, quần lụa trắng, thân áo và 2 tay.
void _ladyBody(Canvas c) {
  _groundShadow(c, 25.5, 36);
  // gót guốc
  for (final x in const [19.0, 32.0]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 116.8), width: 6, height: 2.4),
      _fill(const Color(0xFF6D3B22)),
    );
  }
  const silk = [Color(0xFFFFFFFF), Color(0xFFEDEFF7), Color(0xFFBFC6DA)];
  for (final d in const [
    'M18.5 61 C16.5 66 15.9 72 15.1 82 C14.3 96 13 106 11.2 115.6 '
        'Q18 118 25.1 116.2 L26.5 62 Z',
    'M32.5 61 C34.5 66 35.1 72 35.9 82 C36.7 96 38 106 39.8 115.6 '
        'Q33 118 25.9 116.2 L24.5 62 Z',
  ]) {
    _pour(c, _path(d), silk, across: true);
  }
  // que đèn + tay
  final stick = _stroke(const Color(0xFF9A6840), 1.3);
  c.drawLine(const Offset(42.8, 57.6), _stickTip, stick);
  _sleeve(c, 'M16.8 43.6 Q9.6 55 11.9 66.6', 'M11.9 66.6 L12.7 70.4');
  _sleeve(c, 'M34.2 43.6 Q38 60 43.2 54.6', 'M43.2 54.6 L45.9 52');
  // thân áo ôm eo
  final torso = _path(
    'M21.5 36 C20.5 39.4 17.1 39.2 15.1 42.6 C15.1 49 19.1 54 19.1 59.5 '
    'Q18.9 62 18.4 64 L25.5 72 L32.6 64 Q32.1 62 31.9 59.5 '
    'C31.9 54 35.9 49 35.9 42.6 C33.9 39.2 30.5 39.4 29.5 36 Z',
  );
  _pour(c, torso, _dress, across: true);
}

/// Tay áo dài bó theo đường [arm] và bàn tay.
void _sleeve(Canvas c, String arm, String hand) {
  final path = _path(arm);
  c.drawPath(_path(hand), _stroke(const Color(0xFFF3C6A2), 2.3));
  c.drawPath(path, _stroke(_dress[2], 4.8));
  c.drawPath(path, _stroke(_dress[1], 3.9));
  final shine = _stroke(_dress[0].thin(.7), 1);
  c.drawPath(path.shift(const Offset(-.8, 0)), shine);
}

/// Tà sau dài quá gối, thêu hoa vàng.
void _ladyBack(Canvas c) {
  final flap = _path(
    'M19.1 59 C18.5 64 17.1 68 16.5 76 C15.9 88 15.5 98 13.9 108 '
    'C18.5 111.6 23.5 108.6 28 110.6 C31.5 112 34.5 111 36.7 108.6 '
    'C35.5 98 35.1 88 34.5 76 C33.9 68 32.5 64 31.9 59 Z',
  );
  final cloth = [_tint(_dress[1], .05), ..._dress];
  _pour(c, flap, cloth, across: true);
  final folds = _path(
    'M23 68 Q23 90 20 109 M27 68 Q27 90 26.5 109 M30 68 Q30 90 32.5 110',
  );
  c.drawPath(folds, _stroke(_dress[2].thin(.45), .9));
  // cành hoa thêu ở gấu áo
  final twig = _path('M17.8 107 C20.5 100 27.5 103 29.5 92');
  c.drawPath(twig, _stroke(_gold.thin(.85), .6));
  for (final (x, y, r) in const [
    (20.0, 103.0, 2.2),
    (26.0, 100.4, 2.6),
    (29.8, 92.0, 2.0),
    (31.6, 104.5, 2.0),
  ]) {
    paintBloom(c, Offset(x, y), r, x, Bloom.mai);
  }
}

/// Tóc đen dài ngang eo, cài 1 bông hoa giấy.
void _ladyHair(Canvas c) {
  final hair = _path(
    'M19.3 27 C17.6 34 17 41 18.4 48 C19.4 55 18.6 61 20.4 67 '
    'Q21 70 22 72 Q22.6 70.6 22.8 69.4 Q23.6 72.6 25 75 '
    'Q25.8 72.4 26 70 Q27 71.6 28 72.4 C30 66 31 58 32.2 50 '
    'C33.6 42 33.2 34 31.7 27 Z',
  );
  const ink = [
    Color(0xFF17101B),
    Color(0xFF54415A),
    Color(0xFF221824),
    Color(0xFF17101B),
  ];
  _pour(c, hair, ink, stops: const [.16, .32, .5, 1]);
  final strands = _path(
    'M21.4 34 C20 46 22.4 56 22.4 68 M25 34 C24.4 46 25.6 58 25 72 '
    'M29.4 34 C30 46 28 58 27.6 69',
  );
  c.drawPath(strands, _stroke(const Color(0x6B8F7A94), .6));
  _trio(c, const Offset(30.8, 37.5), 2.7, .4, _papers[2]);
}

/// Nón lá.
void _ladyHat(Canvas c) {
  c.translate(25.5, 31);
  c.rotate(-.07);
  const palm = [Color(0xFFFFF6DC), Color(0xFFF1DAA6), Color(0xFFB58C4F)];
  final cane = _stroke(const Color(0xFFA67B3D).thin(.6), .5);
  final cone = _path('M0 -15.5 Q8 -8 16.5 -.4 Q0 6.4 -16.5 -.4 Q-8 -8 0 -15.5');
  _pour(c, cone, palm, across: true);
  _inside(c, cone, () {
    // vành nan + nếp lá
    for (final t in const [.32, .52, .72, .9]) {
      final at = Offset(0, -15.5 + 14.6 * t);
      final ring = Rect.fromCenter(center: at, width: 33 * t, height: 7 * t);
      c.drawArc(ring, 0, math.pi, false, cane);
    }
    for (var i = -4; i <= 4; i++) {
      final foot = Offset(i * 4.0, 4), crease = Colors.white.thin(.28);
      c.drawLine(const Offset(0, -15.5), foot, _stroke(crease, .4));
    }
  });
  c.drawPath(cone, cane);
}

void _ladyLantern(Canvas c) {
  c.translate(_stickTip.dx, _stickTip.dy);
  const size = Size(13, 13);
  _hanging(c, _Shape.round, size, _saffron, drop: 5, tassel: 9.5, glow: .8);
}

// ============================================================
// PHONG CẢNH TRÁI: CHÙA CẦU + NHÀ PHỐ VEN SÔNG
// ============================================================

/// Màu phố: chập tối lên đèn (nền tối) hoặc chiều vàng nhạt (nền sáng).
enum _Ink {
  sky(0xFFD9603C, 0xFFFFC58A),
  wallTop(0xFF8A5A22, 0xFFFAE0A0),
  wallLow(0xFFE3A43C, 0xFFF2C265),
  roofTop(0xFF553A3C, 0xFFC98B6E),
  roofLow(0xFF8B5444, 0xFFAE6B52),
  tile(0xFF38252A, 0xFF8E5140),
  moss(0xFF64804F, 0xFF93AD72),
  wood(0xFF472A1F, 0xFF8D5F43),
  oak(0xFF8A5736, 0xFFBC8A62),
  room(0xFFFFC55A, 0xFFFFE3A0),
  plaster(0xFFB66E5A, 0xFFE8AC94),
  stone(0xFF7C6D66, 0xFFDDD0C0),
  stoneLow(0xFF3A3A48, 0xFFB3A698),
  trim(0xFFE6D0B0, 0xFFFFF6E4),
  shutter(0xFF34756E, 0xFF79B5AA),
  tree(0xFF24453C, 0xFFA6C6AE);

  const _Ink(this.dusk, this.day);
  final int dusk, day;
}

typedef _Inks = Color Function(_Ink);

const _townSize = Size(820, 300);

/// Mặt đường trước dãy phố.
const _street = 246.0;

void _town(Canvas c, bool dark) {
  Color k(_Ink i) => Color(dark ? i.dusk : i.day);
  c.saveLayer(Offset.zero & _townSize, Paint());

  // ráng chiều sau mái nhà
  _at(c, const Offset(400, 210), () {
    c.scale(2.7, 1);
    _halo(c, Offset.zero, 150, k(.sky), dark ? .20 : .5);
  });

  for (final (x, h) in const [(34.0, 128.0), (376.0, 158.0), (398.0, 118.0)]) {
    _areca(c, x, h, k(.tree));
  }
  _house(c, k, 52, 96, 116, 2, k(.wood));
  _house(c, k, 264, 92, 104, 2, k(.shutter));
  _house(c, k, 148, 116, 142, 3, k(.shutter));
  _quay(c, k, 0, 440);
  _quay(c, k, 756, 820);
  _coveredBridge(c, k);
  _lanternString(c, const Offset(272, 108), const Offset(432, 146), 34, 6, 1);
  final balcony = _puffs('150 186 5, 152 176 7, 163 170 8, 176 174 6');
  _bougainvillea(c, 3, 5, balcony);

  _fade(c, _townSize, Alignment.bottomCenter, .84);
  _fade(c, _townSize, Alignment.centerLeft, .95);
  _fade(c, _townSize, Alignment.centerRight, .955);
  c.restore();
}

/// Cây cau mảnh phía sau mái, cao [h].
void _areca(Canvas c, double x, double h, Color color) {
  final top = Offset(x + 4, _street - h);
  c.drawPath(
    _path('M$x $_street Q${x - 2} ${_street - h / 2} ${top.dx} ${top.dy}'),
    _stroke(color, 2.8),
  );
  // tàu lá cong, lá chét rủ xuống
  for (final (angle, len) in const [
    (-3.0, 27.0),
    (-2.5, 31.0),
    (-1.95, 27.0),
    (-1.2, 27.0),
    (-.65, 31.0),
    (-.15, 27.0),
  ]) {
    final way = _polar(angle, len);
    final bend = top + Offset(way.dx * .55, way.dy * .95);
    final tip = top + Offset(way.dx, way.dy * .6 + 14);
    var from = top;
    for (var i = 1; i <= 9; i++) {
      final p = _onCurve(top, bend, tip, i / 9);
      final droop = 9 * math.sin(math.pi * (.15 + i * .09));
      c.drawLine(from, p, _stroke(color, 1.6));
      c.drawLine(p, p + Offset(way.dx.sign * 2.4, droop), _stroke(color, 1.3));
      from = p;
    }
  }
}

/// Điểm [t] trên đường cong bậc 2 a → b uốn theo [m].
Offset _onCurve(Offset a, Offset m, Offset b, double t) =>
    Offset.lerp(Offset.lerp(a, m, t), Offset.lerp(m, b, t), t)!;

/// Mái ngói âm dương trải từ [l] tới [r], nóc thụt vào [inset] mỗi bên, 2 đầu
/// cong lên [curl]; [hump] = độ vồng giữa nóc.
void _tileRoof(
  Canvas c,
  _Inks k,
  double l,
  double r,
  double top,
  double eave, {
  required double inset,
  double curl = 5,
  double hump = 0,
}) {
  double lift(double u) {
    final e = (2 * u - 1).abs();
    return curl * math.pow(e, 5) + hump * (1 - e * e);
  }

  Offset ridge(double u) =>
      Offset(_lerp(l + inset, r - inset, u), top - lift(u));
  Offset edge(double u) => Offset(_lerp(l, r, u), eave - lift(u));
  final steps = [for (var i = 0; i <= 24; i++) i / 24];
  final shape = _polygon([...steps.map(ridge), ...steps.reversed.map(edge)]);
  // bóng mái đổ xuống tường
  final shadow = _fill(k(.wood).thin(.35));
  c.drawPath(shape.shift(Offset(0, (eave - top) * .14)), shadow);
  _pour(c, shape, [k(.roofTop), k(.roofLow)]);

  c.save();
  c.clipPath(shape);
  final rows = math.max(4, ((r - l) / 6.4).round());
  final groove = _stroke(k(.tile).thin(.60), 1.5);
  final shine = _stroke(k(.trim).thin(.14), 1);
  const side = Offset(1.8, 0);
  for (var i = 0; i <= rows; i++) {
    final a = ridge(i / rows), b = edge(i / rows);
    c.drawLine(a, b, groove);
    c.drawLine(a + side, b + side, shine);
  }
  // rêu loang
  final rnd = math.Random((l * 7 + top).round());
  for (var i = 0; i < (r - l) / 16; i++) {
    final x = _lerp(l, r, rnd.nextDouble());
    final y = _lerp(top, eave, rnd.nextDouble());
    final w = 10 + rnd.nextDouble() * 16, h = 3 + rnd.nextDouble() * 4;
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      _fill(k(.moss).thin(.30)),
    );
  }
  c.restore();

  // đầu ngói tròn dọc diềm
  for (var i = 0; i <= rows; i++) {
    c.drawCircle(edge(i / rows), 1.7, _fill(k(.roofLow)));
    c.drawCircle(edge(i / rows), .8, _fill(k(.tile)));
  }
  final spine = _polyline([...steps.map(ridge)]);
  c.drawPath(spine, _stroke(k(.tile), 4.6));
  final lime = _stroke(k(.trim).thin(.8), 1.5);
  c.drawPath(spine.shift(const Offset(0, -.9)), lime);
}

/// Nhà phố 2 tầng tường vàng, mặt tiền từ [x] rộng [w], [windows] cửa sổ.
void _house(
  Canvas c,
  _Inks k,
  double x,
  double w,
  double height,
  int windows,
  Color shutter,
) {
  final wall = Rect.fromLTWH(x, _street - height, w, height);
  final mid = _street - height * .52, r = wall.right;
  final wood = _fill(k(.wood)), rail = _fill(k(.oak));
  final light = [_mix(k(.room), Colors.white, .4), k(.room)];
  c.drawRect(wall, _shade(wall, [k(.wallTop), k(.wallLow)]));
  final corner = Rect.fromLTRB(r - 6, wall.top, r, wall.bottom);
  c.drawRect(corner, _fill(k(.wood).thin(.22)));

  // tầng trên: cửa sổ sáng đèn, cánh chớp mở
  final step = (w - 12) / windows;
  final slat = _stroke(k(.wood).thin(.45), .8);
  for (var i = 0; i < windows; i++) {
    final cx = x + 6 + step * (i + .5);
    final win = Rect.fromLTRB(cx - 7, wall.top + 16, cx + 7, mid - 6);
    final bar = Offset(win.left, win.top + 8);
    c.drawRect(win.inflate(1.6), wood);
    c.drawRect(win, _shade(win, light));
    c.drawLine(win.topCenter, win.bottomCenter, _stroke(k(.wood), 1.2));
    c.drawLine(bar, bar + const Offset(14, 0), _stroke(k(.wood), 1));
    for (final sx in [win.left - 9.5, win.right + 1.8]) {
      final leaf = Rect.fromLTRB(sx, win.top - 1, sx + 7.7, win.bottom + 1);
      c.drawRect(leaf, _fill(shutter));
      for (var y = leaf.top + 3; y < leaf.bottom - 2; y += 3.4) {
        c.drawLine(Offset(sx + 1.4, y), Offset(sx + 6.3, y), slat);
      }
    }
  }
  // ban công gỗ
  for (var bx = x + 2; bx < r - 1; bx += 5.2) {
    c.drawRect(Rect.fromLTWH(bx, mid - 15, 1.8, 14), rail);
  }
  c.drawRect(Rect.fromLTRB(x - 3, mid - 17, r + 3, mid - 14.4), rail);
  c.drawRect(Rect.fromLTRB(x - 3, mid - 3, r + 3, mid), wood);

  // tầng trệt: cửa bức bàn, gian giữa mở sáng
  final door = Rect.fromLTRB(x + 9, mid + 17, r - 9, _street);
  final leafW = door.width / 6;
  c.drawRect(door.inflate(1.5), wood);
  for (var i = 0; i < 6; i++) {
    final left = door.left + leafW * i + .7;
    final leaf = Rect.fromLTRB(left, door.top + 1, left + leafW - 1.4, _street);
    if (i == 2 || i == 3) {
      c.drawRect(leaf, _shade(leaf, light));
    } else {
      c.drawRect(leaf, _shade(leaf, [_mix(k(.oak), k(.wood), .35), k(.wood)]));
      final panel = _stroke(k(.oak).thin(.7), .8);
      c.drawRect(leaf.deflate(2.2), panel);
    }
  }

  _tileRoof(c, k, x - 8, r + 8, mid, mid + 14, inset: 8, curl: 3);
  final top = wall.top;
  _tileRoof(c, k, x - 11, r + 11, top - 27, top + 8, inset: 16, curl: 6);
  // đôi đèn trước hiên
  for (final (i, lx) in [x + 14, r - 14].indexed) {
    _sceneLantern(c, Offset(lx, mid + 15), 13, x ~/ 48 + i * 2);
  }
}

/// Đèn nhỏ có quầng sáng cho tranh, cao [h], treo tại [p]; [n] chọn dáng, màu.
void _sceneLantern(Canvas c, Offset p, double h, int n) {
  final shape = _Shape.values[(n * 2) % _Shape.values.length];
  final size = Size(h * .88, h), color = _palette[n % _palette.length];
  _at(c, p, () {
    _hanging(c, shape, size, color, tassel: h * .6, glow: 1.35);
  });
}

/// Dây [count] đèn lồng võng [sag] từ [a] tới [b], màu bắt đầu từ [first].
void _lanternString(
  Canvas c,
  Offset a,
  Offset b,
  double sag,
  int count,
  int first,
) {
  final low = Offset.lerp(a, b, .5)! + Offset(0, sag);
  c.drawPath(
    _path('M${a.dx} ${a.dy} Q${low.dx} ${low.dy} ${b.dx} ${b.dy}'),
    _stroke(const Color(0xFF7A5A48), 1),
  );
  for (var i = 0; i < count; i++) {
    final at = _onCurve(a, low, b, (i + .5) / count);
    _sceneLantern(c, at, 13, first + i);
  }
}

/// Mạch đá so le trong khung [r].
void _masonry(Canvas c, Rect r, double brick, Color color) {
  final joint = _stroke(color.thin(.55), 1);
  var odd = false;
  for (var y = r.top + 8; y < r.bottom; y += 8, odd = !odd) {
    c.drawLine(Offset(r.left, y), Offset(r.right, y), joint);
    for (var x = r.left + (odd ? brick * .7 : 6); x < r.right; x += brick) {
      c.drawLine(Offset(x, y - 8), Offset(x, y), joint);
    }
  }
}

/// Bờ kè đá trước dãy phố.
void _quay(Canvas c, _Inks k, double l, double r) {
  final face = Rect.fromLTRB(l, _street + 4, r, 300);
  c.drawRect(face, _shade(face, [k(.stone), k(.stoneLow)]));
  _masonry(c, face, 32, k(.stoneLow));
  final kerb = Rect.fromLTRB(l, _street - 1, r, _street + 4);
  c.drawRect(kerb, _fill(_mix(k(.stone), k(.trim), .45)));
}

/// Chùa Cầu: móng đá nhiều nhịp vòm, nhà gỗ lợp ngói âm dương vồng nhẹ.
void _coveredBridge(Canvas c, _Inks k) {
  const l = 428.0, r = 768.0, cx = 598.0;
  double deck(double x) => 206 + (x - cx) * (x - cx) / 1806;
  // mặt cầu từ a tới b, dời dọc dy
  List<Offset> span(double a, double b, [double dy = 0]) => [
    for (var x = a; x <= b; x += 4) Offset(x, deck(x) + dy),
  ];
  // ô cửa vòm rộng 2 half, chân cửa bo tròn khuất phía dưới
  RRect vault(double x, double half, double top, double bottom) =>
      RRect.fromLTRBR(x - half, top, x + half, bottom, Radius.circular(half));

  // móng đá khoét vòm
  final arches = Path();
  for (final (dx, half) in const [
    (-122.0, 14.0),
    (-64.0, 21.0),
    (0.0, 23.0),
    (64.0, 21.0),
    (122.0, 14.0),
  ]) {
    arches.addRRect(vault(cx + dx, half, deck(cx + dx) + 13, 340));
  }
  final base = Path.combine(
    PathOperation.difference,
    _polygon([...span(l, r), const Offset(r, 300), const Offset(l, 300)]),
    arches,
  );
  final box = base.getBounds(), deep = k(.stoneLow);
  final hollow = [deep, deep.thin(.1)];
  c.drawPath(arches, _shade(box, hollow, stops: const [.2, .75]));
  c.drawPath(base, _shade(box, [k(.stone), deep]));
  _inside(c, base, () => _masonry(c, box, 24, deep));
  c.drawPath(arches, _stroke(_mix(k(.stone), k(.trim), .4), 2));

  // lòng cầu sáng đèn
  final hall = _polygon([
    const Offset(464, 150),
    const Offset(732, 150),
    ...span(464, 732).reversed,
  ]);
  _pour(c, hall, [
    _mix(k(.room), k(.wood), .55),
    k(.room),
    _mix(k(.room), const Color(0xFFE07A1F), .45),
  ]);
  // lan can con tiện, sàn, cột
  for (var x = 470.0; x < 728; x += 5.6) {
    final foot = Offset(x, deck(x));
    c.drawLine(foot - const Offset(0, 15), foot, _stroke(k(.wood), 1.5));
  }
  for (final (dy, w, ink) in const [
    (-15.5, 2.6, _Ink.oak),
    (-.5, 5.0, _Ink.wood),
    (-1.6, 1.4, _Ink.oak),
  ]) {
    c.drawPath(_polyline(span(458, 738, dy)), _stroke(k(ink), w));
  }
  for (var x = 470.0; x < 730; x += 32) {
    final post = Rect.fromLTRB(x - 2.4, 150, x + 2.4, deck(x));
    c.drawRect(post, _shade(post, [k(.oak), k(.wood)], across: true));
  }

  // 2 đầu cầu tường hồng, cửa vòm
  for (final x in const [450.0, 746.0]) {
    final wall = Rect.fromLTRB(x - 24, 168, x + 24, 248);
    final rose = k(.plaster);
    c.drawRect(wall, _shade(wall, [_mix(rose, k(.wood), .3), rose]));
    final door = vault(x, 10, 190, 262);
    _inside(c, Path()..addRect(wall), () {
      c.drawRRect(door, _shade(door.outerRect, [k(.room), k(.oak)]));
      c.drawRRect(door, _stroke(k(.trim).thin(.85), 2));
    });
    final sill = Rect.fromLTRB(x - 26, 243, x + 26, 250);
    c.drawRect(sill, _fill(_mix(k(.stone), k(.trim), .3)));
    _tileRoof(c, k, x - 38, x + 38, 146, 174, inset: 12, curl: 7);
  }
  _tileRoof(c, k, 464, 732, 124, 164, inset: 24, curl: 10, hump: 9);
  // đĩa men lam gắn dọc nóc
  for (var i = 1; i < 10; i++) {
    final e = i / 5 - 1;
    final p = Offset(cx + 110 * e, 123.4 - 9 * (1 - e * e));
    c.drawCircle(p, 2.3, _fill(k(.trim)));
    c.drawCircle(p, 1.1, _fill(const Color(0xFF3F7FB8)));
  }
  for (final (i, x) in const [518.0, 566.0, 630.0, 678.0].indexed) {
    _sceneLantern(c, Offset(x, 163), 14, i);
  }
}

// ============================================================
// SÔNG HOÀI
// ============================================================

const _waterSize = Size(720, 84);

/// Vệt sáng đèn vỡ trên sóng quanh hoành độ x: các nét ngang ngắn xếp dọc từ
/// [y0] tới [y1], đậm nhất ở trên.
void _glints(
  Canvas c,
  math.Random rnd,
  (double x, double width) at,
  double y0,
  double y1,
  Color color,
  double alpha,
) {
  final (x, width) = at;
  for (var y = y0; y < y1; y += 4.4 + rnd.nextDouble() * 3.4) {
    final a = alpha * (1 - (y - y0) / (y1 - y0) * .8);
    final mid = x + (rnd.nextDouble() - .5) * width * .4;
    final half = width * (.16 + rnd.nextDouble() * .30);
    final paint = _stroke(_mix(color, _candle, .3).thin(a), 2);
    c.drawLine(Offset(mid - half, y), Offset(mid + half, y), paint);
  }
}

/// 1 ô mặt nước: gợn sóng ngắn và vệt sáng đèn lồng, lặp ngang liền mạch.
void _water(Canvas c, bool dark) {
  final area = Offset.zero & _waterSize;
  final depth = dark
      ? const [Color(0xFF12404A), Color(0xFF0B2532)]
      : const [Color(0xFFD3EEEE), Color(0xFFABDCE0)];
  final crest = dark ? const Color(0x4D3C8490) : const Color(0xBFFFFFFF);
  c.saveLayer(area, Paint());
  c.drawRect(area, _shade(area, depth));
  // vẽ 3 bản dời 1 ô để 2 mép khớp nhau
  for (final shift in [-area.width, 0.0, area.width]) {
    final rnd = math.Random(17);
    for (var i = 0; i < 80; i++) {
      final p = Offset(shift + rnd.nextDouble() * area.width, 10 + i * .9);
      final len = 20 + p.dy * .5 * rnd.nextDouble();
      c.drawLine(p, p + Offset(len, 0), _stroke(crest, 1.2));
    }
    for (final (x, y, w, color, a) in const [
      (38.0, 14.0, 20.0, _saffron, .60),
      (84.0, 30.0, 13.0, _crimson, .42),
      (196.0, 18.0, 18.0, _magenta, .55),
      (250.0, 40.0, 15.0, _saffron, .36),
      (338.0, 14.0, 21.0, _turquoise, .50),
      (372.0, 34.0, 13.0, _saffron, .46),
      (478.0, 20.0, 18.0, _crimson, .52),
      (556.0, 36.0, 15.0, _jade, .48),
      (610.0, 16.0, 21.0, _saffron, .56),
      (682.0, 32.0, 15.0, _purple, .46),
    ]) {
      _glints(c, rnd, (shift + x, w), y, 84, color, dark ? a : a * .72);
    }
  }
  _fade(c, _waterSize, Alignment.topCenter, .28);
  c.restore();
}

// ============================================================
// PHONG CẢNH PHẢI: GHE + HOA ĐĂNG + CÀNH HOA GIẤY
// ============================================================

const _riverSize = Size(450, 330);

void _river(Canvas c, bool dark) {
  // bóng ghe và vệt đèn loang trên nước
  final gloom = dark ? const Color(0x8C04141C) : const Color(0x594E8F98);
  c.drawOval(const Rect.fromLTRB(96, 276, 348, 306), blurPaint(gloom, 6));
  final rnd = math.Random(2);
  for (final (x, color) in const [
    (102.0, _crimson),
    (178.0, _saffron),
    (296.0, _jade),
    (342.0, _magenta),
  ]) {
    _glints(c, rnd, (x, 22), 294, 326, color, .62);
  }
  _sampan(c, dark);
  for (final (x, y, r, color) in const [
    (66.0, 268.0, .8, _saffron),
    (398.0, 272.0, .9, _magenta),
    (34.0, 297.0, 1.2, _magenta),
    (128.0, 308.0, 1.3, _saffron),
    (236.0, 314.0, 1.2, _turquoise),
    (328.0, 305.0, 1.4, _magenta),
    (420.0, 306.0, 1.4, _saffron),
  ]) {
    _at(c, Offset(x, y), k: r, () => _riverLamp(c, color, dark));
  }
  _hangingBranch(c);
}

/// Ghe nhỏ có mui tre cong, mắt ghe ở mũi, treo dây đèn từ 2 đầu.
void _sampan(Canvas c, bool dark) {
  final wood = dark
      ? const [Color(0xFF8E5A38), Color(0xFF4A2A1D)]
      : const [Color(0xFFB87B4F), Color(0xFF7B4A31)];
  final rim = dark ? const Color(0xFFC78A56) : const Color(0xFFDDA873);

  // sào treo đèn ở mũi và đuôi
  final poles = _path('M126 270 Q120 212 100 200 M318 268 Q326 214 344 204');
  c.drawPath(poles, _stroke(wood.first, 2.2));
  _canopy(c, dark);

  final hull = _path(
    'M82 248 C128 276 292 278 352 244 C344 266 334 280 318 288 '
    'C272 297 160 297 116 287 C102 278 90 264 82 248 Z',
  );
  final gunwale = _path('M82 248 C128 276 292 278 352 244');
  _pour(c, hull, wood);
  _inside(c, hull, () {
    for (final dy in const [9.0, 17.0]) {
      c.drawPath(gunwale.shift(Offset(0, dy)), _stroke(Colors.black26, 1.1));
    }
  });
  // mắt ghe
  const eye = Rect.fromLTRB(104.5, 268, 119.5, 276);
  c.drawOval(eye, _fill(const Color(0xFFFFF6E4)));
  c.drawCircle(eye.center, 2.9, _fill(const Color(0xFF2A1A18)));
  c.drawPath(gunwale, _stroke(rim, 3));

  _lanternString(c, const Offset(106, 203), const Offset(178, 216), 14, 2, 1);
  _lanternString(c, const Offset(274, 216), const Offset(338, 206), 14, 2, 4);
  _sceneLantern(c, const Offset(100, 200), 20, 0);
  _sceneLantern(c, const Offset(344, 204), 20, 3);
}

/// Mui ghe đan tre hình vòm, miệng mui hắt ánh đèn.
void _canopy(Canvas c, bool dark) {
  final skin = dark
      ? const [Color(0xFFB98A52), Color(0xFF7A5230), Color(0xFF55361F)]
      : const [Color(0xFFE9C68C), Color(0xFFC99A60), Color(0xFFA5764A)];
  final body = _path(
    'M176 216 Q230 208 276 216 C296 222 302 244 303 270 L196 276 Z',
  );
  _pour(c, body, skin);
  _inside(c, body, () {
    final weave = _stroke(skin.last.thin(.55), .8);
    for (var x = 130.0; x < 340; x += 7) {
      c.drawLine(Offset(x, 206), Offset(x + 40, 280), weave);
      c.drawLine(Offset(x + 40, 206), Offset(x, 280), weave);
    }
    final hoop = _path('M176 206 C200 218 204 244 204 280');
    for (final dx in const [30.0, 60.0, 90.0]) {
      c.drawPath(hoop.shift(Offset(dx, 0)), _stroke(skin.last, 2.4));
    }
  });
  const glow = [Color(0xFFFFE6A0), Color(0xFFF0A040), Color(0xFFB45A22)];
  final mouth = _path(
    'M156 272 C156 236 164 216 178 216 C192 216 200 236 200 275 Z',
  );
  _pour(c, mouth, glow);
  // miệng mui phía xa
  c.drawPath(
    _path('M176 273 C176 248 181 236 188 236 C195 236 198 252 198 274 Z'),
    _fill(dark ? const Color(0xFF1C3D48) : const Color(0xFFE6F4F2)),
  );
  c.drawPath(mouth, _stroke(skin.first, 3));
}

/// Hoa đăng: đèn giấy hình hoa thả trên nước, gốc toạ độ = tâm mặt nước.
void _riverLamp(Canvas c, Color color, bool dark) {
  _halo(c, const Offset(0, -5), 26, _candle, dark ? .55 : .42);
  // vệt sáng dưới nước
  final gleam = _mix(color, _candle, .5);
  for (var i = 0; i < 3; i++) {
    final at = Offset(0, 6.2 + i * 3.4);
    c.drawOval(
      Rect.fromCenter(center: at, width: 19 - i * 5, height: 1.7),
      _fill(gleam.thin(.55 - i * .15)),
    );
  }
  final petal = _path(
    'M-1.6 0 C-4.2 -4.2 -2.4 -7.8 0 -10 C2.4 -7.8 4.2 -4.2 1.6 0 Z',
  );
  final edge = _stroke(_tint(color, -.2).thin(.45), .5);
  void ring(List<double> angles, double len, List<Color> tone) {
    for (final a in angles) {
      _at(c, Offset.zero, rot: a, k: len, () {
        _pour(c, petal, tone);
        c.drawPath(petal, edge);
      });
    }
  }

  ring(const [-.95, .95, -.5, .5, 0], 1.28, [_tint(color, .15), gleam]);
  const flame = Rect.fromLTRB(-2.1, -10.2, 2.1, -2.2);
  c.drawOval(flame, _fill(const Color(0xFFFFF6D0)));
  final near = [_tint(color, .27), color];
  ring(const [-1.32, 1.32, -.78, .78, -.27, .27], .98, near);
}

/// Cành hoa giấy vươn xuống từ mép phải.
void _hangingBranch(Canvas c) {
  final rnd = math.Random(9);
  final puffs = <_Puff>[];
  for (final (d, w, n) in const [
    ('M458 78 C400 4 318 24 256 136', 5.0, 11),
    ('M404 40 C384 66 366 92 338 172', 2.6, 7),
    ('M458 112 C440 96 418 122 402 204', 3.4, 6),
    ('M330 50 C318 74 312 88 306 122', 1.8, 3),
  ]) {
    final stem = _path(d);
    c.drawPath(stem, _stroke(const Color(0xFF5B3A2A), w));
    final shine = _stroke(const Color(0xB39A6B4C), w * .3);
    c.drawPath(stem.shift(const Offset(0, -.8)), shine);
    final line = stem.computeMetrics().single;
    for (var i = 1; i <= n; i++) {
      final at = line.getTangentForOffset(line.length * i / n)!.position;
      final leafy = i < n && rnd.nextDouble() < .28;
      puffs.add((
        at.dx + (rnd.nextDouble() - .5) * 14,
        at.dy + (rnd.nextDouble() - .4) * 14,
        leafy ? -8 : (i == n ? 5 : 5 + rnd.nextDouble() * 9),
      ));
    }
  }
  _bougainvillea(c, 6, 9, puffs);
}
