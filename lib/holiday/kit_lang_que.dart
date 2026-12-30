import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';

/// Tết làng quê Bắc Bộ: nồi bánh chưng đêm giao thừa bên cây nêu; chân trang
/// là cổng làng trong sương sớm, bờ tre và em bé thổi sáo lưng trâu trên ruộng
/// lúa non.
class LangQueKit extends HolidayKit {
  const LangQueKit();

  @override
  String get id => 'langque';

  static final _drops = [
    KitDrop(const Size(30, 13), _leafDrop, weight: 5, min: .6, max: 1),
    KitDrop(const Size(16, 16), _petalDrop, weight: 5),
    KitDrop(
      const Size(24, 24),
      (c, _) => paintBloom(c, Offset.zero, 11, 0, Bloom.dao),
      weight: 2,
      flip: false,
      min: .45,
      max: .8,
    ),
  ];

  static final _hangs = [
    KitHang(
      const Size(34, 16),
      _wireLeaves,
      at: const [(0, 1, 1), (.335, 0, .9), (.665, 0, .95)],
      swing: .05,
      centered: true,
    ),
    KitHang(const Size(20, 20), _miniCake, at: const [(.165, 0, 1)]),
    KitHang(const Size(20, 20), _miniCouplets, at: const [(.42, 0, 1)]),
    KitHang(const Size(24, 20), _miniCarp, at: const [(.58, 0, 1)], swing: .09),
    KitHang(const Size(18, 20), _miniLantern, at: const [(.83, 0, 1)]),
  ];

  static const _scenes = [
    KitScene('village', Size(820, 300), _village, x: .03, lift: 26),
    KitScene(
      'buffalo',
      Size(450, 330),
      _riverbank,
      x: 1,
      maxWidth: .55,
      front: true,
      darkAlpha: 1,
      lightAlpha: 1,
    ),
  ];

  static const _paddy = KitStrip(Size(120, 88), _ricePaddy);

  @override
  List<KitDrop> get drops => _drops;
  @override
  List<KitHang> get hangs => _hangs;
  @override
  double get density => 19000;
  @override
  double get span => 250;
  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _paddy;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0xFFA88B55) : const Color(0xFF96763E);
  @override
  double get wireWidth => 1.2;

  // ---------------------------------------------------------- nồi bánh chưng

  /// Ngọn lửa: (tên, x, cỡ, số nhịp / vòng, pha, chiều lật), sau → trước.
  static const _flames = [
    ('flame', 28.0, .64, 27, .10, 1.0),
    ('flame', 47.0, .68, 31, .70, 1.0),
    ('flame', 38.0, .92, 23, .42, -1.0),
    ('flick', 33.0, .62, 34, .25, 1.0),
    ('flick', 43.0, .50, 29, .90, -1.0),
  ];

  /// Làn hơi: (x lúc bốc lên, pha, chiều lật).
  static const _steams = [
    (28.0, 0.0, 1.0),
    (47.0, .25, -1.0),
    (20.0, .5, -1.0),
    (38.0, .75, 1.0),
  ];

  /// Bề ngang phần ảnh có bếp (nửa trái khung).
  static const _hob = 76.0;

  @override
  void prop(Canvas c, double v, double k) {
    stampProp(c, '$id.stove', 120, k, _stove);
    _steam(c, v, k);
    _lid(c, v, k);

    c.save();
    c.translate(37, 106);
    c.scale(1 + .05 * _wave(v, 19) + .03 * _wave(v, 31, .3));
    c.translate(-37, -106);
    stampProp(c, '$id.glow', _hob, k, _fireGlow);
    c.restore();

    for (final (name, x, s, n, phase, side) in _flames) {
      final h = 1 + .14 * _wave(v, n, phase) + .06 * _wave(v, n + 14, phase);
      c.save();
      c.translate(x, 115);
      c.skew(.12 * _wave(v, n - 13, phase), 0);
      c.scale(side * s * (1.9 - h * .9), s * h);
      c.translate(-17, -118);
      stampProp(c, '$id.$name', 34, k, name == 'flame' ? _flame : _flick);
      c.restore();
    }
    stampProp(c, '$id.hearth', _hob, k, _hearth);
    _embers(c, v);
  }

  /// Nắp vung nảy nhẹ theo từng đợt sôi.
  void _lid(Canvas c, double v, double k) {
    final boil = math.max(0.0, _wave(v, 4, .1));
    final shake = _wave(v, 37) * boil, pivot = shake > 0 ? 9.0 : 65.0;
    c.save();
    c.translate(0, -boil * .5);
    _turn(c, Offset(pivot, 57), -shake * .022);
    stampProp(c, '$id.lid', _hob, k, _potLid);
    c.restore();
  }

  void _steam(Canvas c, double v, double k) {
    const size = Size(30, 44);
    final img = bake('prop.$id.steam', size, bakeScale(k), _steamCurl);
    for (final (x, phase, side) in _steams) {
      final p = (v * 3 + phase) % 1, s = .5 + p * .28;
      c.save();
      c.translate(x + _wave(v, 3, phase + .2) * 2, 52 - p * 15);
      c.scale(side * s, s);
      stamp(
        c,
        img,
        const Rect.fromLTWH(-15, -43, 30, 44),
        opacity: math.pow(math.sin(math.pi * p), .7).toDouble(),
      );
      c.restore();
    }
  }

  void _embers(Canvas c, double v) {
    const young = Color(0xFFFFE082), old = Color(0xFFFF5722);
    final dot = Paint();
    for (var i = 0; i < 6; i++) {
      final p = (v * (4 + i % 3) + i * .37) % 1;
      final x = 26 + i * 4.4 + math.sin(p * 7 + i) * 3.5;
      final glow = math.sin(math.pi * p) * .95;
      dot.color = _mix(young, old, p).withValues(alpha: glow);
      c.drawCircle(Offset(x, 103 - p * (34 + i * 3)), 1 - p * .45, dot);
    }
  }

  // ---------------------------------------------------------------- cây nêu

  @override
  double get companionWidth => 64;

  /// Đồ treo trên ngọn nêu: (tên, chỗ treo, biên độ, pha trễ, hình).
  static const _charms = [
    ('chimes', Offset(29, 9.6), .06, .30, _neuChimes),
    ('carp', Offset(43, 9), .04, .16, _neuCarp),
    ('lantern', Offset(52.8, 13.6), .08, .05, _neuLantern),
  ];

  @override
  void companion(Canvas c, double v, double k) {
    final lean = _wave(v, 2) * .010, bend = _wave(v, 2, -.06) * .028;
    c.save();
    _turn(c, const Offset(15, 117), lean);
    _streamer(c, v);
    stampProp(c, '$id.pole', 32, k, _neuPole);
    _turn(c, const Offset(16, 44), bend);
    stampProp(c, '$id.tip', companionWidth, k, _neuTip);
    for (final (name, at, swing, lag, paint) in _charms) {
      final sway = _wave(v, 2, -lag) * swing + _wave(v, 5, lag) * .02;
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(sway - lean - bend);
      c.translate(-20, 0);
      stampProp(c, '$id.$name', 40, k, paint);
      c.restore();
    }
    c.restore();
    // ụ đất che gốc nêu
    stampProp(c, '$id.foot', companionWidth, k, _neuFoot);
  }

  /// Dải lụa đỏ viền vàng, sóng lan dần xuống đuôi.
  void _streamer(Canvas c, double v) {
    const n = 9, gold = Color(0xFFFFD166);
    Offset at(int i, double side) {
      final t = i / n, w = math.sin(_tau * (v * 5 - t * .9));
      final x = 18.5 + side * 6.6 + (w * 2.8 + 1) * t;
      return Offset(x, 49 + 50 * t + (side - .5) * w * 1.6 * t);
    }

    final left = [for (var i = 0; i <= n; i++) at(i, 0)];
    final right = [for (var i = 0; i <= n; i++) at(i, 1)];
    final notch = at(n, .5).translate(0, -5);
    c.drawPath(
      Path()..addPolygon([...left, notch, ...right.reversed], true),
      _fill(const Color(0xFFD7332B)),
    );
    for (final side in [left, right]) {
      c.drawPath(Path()..addPolygon(side, false), _line(gold, .9));
    }
    for (final i in const [2, 4, 6]) {
      final m = at(i, .5);
      c.drawPath(_diamond(m.dx, m.dy, 1.7, 2.4), _fill(gold));
    }
  }
}

// ============================================================
// NÉT VẼ DÙNG CHUNG
// ============================================================

const _tau = 2 * math.pi;

/// Dao động khép kín: [n] nhịp trọn trong 1 vòng.
double _wave(double v, int n, [double phase = 0]) =>
    math.sin(_tau * (n * v + phase));

void _turn(Canvas c, Offset pivot, double angle) {
  c.translate(pivot.dx, pivot.dy);
  c.rotate(angle);
  c.translate(-pivot.dx, -pivot.dy);
}

/// Vẽ [paint] với gốc toạ độ dời tới ([x], [y]), phóng [s] lần.
void _at(Canvas c, double x, double y, double s, VoidCallback paint) {
  c.save();
  c.translate(x, y);
  c.scale(s);
  paint();
  c.restore();
}

List<Color> _hex(List<int> rgb) => [for (final x in rgb) Color(0xFF000000 | x)];

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
Color _shade(Color a, double t) => _mix(a, Colors.black, t);
Color _white(double alpha) => Colors.white.withValues(alpha: alpha);
Color _black(double alpha) => Colors.black.withValues(alpha: alpha);

Paint _fill(Color color) => Paint()..color = color;

Paint _line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Tô màu trơn (1 màu) hoặc chuyển màu trong khung [r]: trên → dưới, hoặc trái
/// → phải nếu [across].
Paint _tint(
  Rect r,
  List<Color> colors, {
  List<double>? stops,
  bool across = false,
}) {
  if (colors.length == 1) return _fill(colors.single);
  return Paint()
    ..shader = LinearGradient(
      begin: across ? Alignment.centerLeft : Alignment.topCenter,
      end: across ? Alignment.centerRight : Alignment.bottomCenter,
      colors: colors,
      stops: stops,
    ).createShader(r);
}

/// Toả tròn từ giữa khung [r], 3 màu trong → ngoài.
Paint _halo(Rect r, List<Color> colors) => Paint()
  ..shader = RadialGradient(
    colors: colors,
    stops: const [0, .5, 1],
  ).createShader(r);

/// Đường nét viết gọn kiểu SVG (M L Q C Z, toạ độ tuyệt đối).
Path _path(String d) {
  final p = Path();
  for (final m in RegExp('([MLQCZ])([^MLQCZ]*)').allMatches(d)) {
    final n = [
      for (final s in m[2]!.trim().split(RegExp('[ ,]+')))
        if (s.isNotEmpty) double.parse(s),
    ];
    switch (m[1]) {
      case 'M':
        p.moveTo(n[0], n[1]);
      case 'L':
        for (var i = 0; i < n.length; i += 2) {
          p.lineTo(n[i], n[i + 1]);
        }
      case 'Q':
        p.quadraticBezierTo(n[0], n[1], n[2], n[3]);
      case 'C':
        for (var i = 0; i < n.length; i += 6) {
          p.cubicTo(n[i], n[i + 1], n[i + 2], n[i + 3], n[i + 4], n[i + 5]);
        }
      case 'Z':
        p.close();
    }
  }
  return p;
}

/// Mảng màu theo đường nét [d].
void _shape(Canvas c, String d, List<Color> colors, {bool across = false}) {
  final p = _path(d);
  c.drawPath(p, _tint(p.getBounds(), colors, across: across));
}

/// Nét kẻ theo đường [d].
void _ink(Canvas c, String d, Color color, double width) =>
    c.drawPath(_path(d), _line(color, width));

void _seg(
  Canvas c,
  double x0,
  double y0,
  double x1,
  double y1,
  Color color,
  double width,
) => c.drawLine(Offset(x0, y0), Offset(x1, y1), _line(color, width));

/// Khối chữ nhật bo góc [round].
void _box(
  Canvas c,
  Rect r,
  List<Color> colors, {
  double round = 0,
  List<double>? stops,
  bool across = false,
}) => c.drawRRect(
  RRect.fromRectAndRadius(r, Radius.circular(round)),
  _tint(r, colors, stops: stops, across: across),
);

Path _diamond(double x, double y, double w, double h) => Path()
  ..moveTo(x, y - h)
  ..lineTo(x + w, y)
  ..lineTo(x, y + h)
  ..lineTo(x - w, y)
  ..close();

Rect _oval(double x, double y, double w, double h) =>
    Rect.fromCenter(center: Offset(x, y), width: w, height: h);

void _groundShadow(Canvas c, double x, double w) =>
    c.drawOval(_oval(x, 117.5, w, 5.5), blurPaint(_black(.36), 2.3));

/// Lá tre thon dài mọc từ [at] theo hướng [angle].
void _leaf(Canvas c, Offset at, double len, double angle, Color color) {
  final w = len * .15;
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(angle);
  c.drawPath(
    Path()
      ..cubicTo(len * .2, -w, len * .55, -w * .9, len, 0)
      ..cubicTo(len * .55, w * .7, len * .2, w, 0, 0),
    _fill(color),
  );
  _seg(c, len * .08, 0, len * .8, 0, _white(.22), len * .022);
  c.restore();
}

/// Cọng cỏ / lá mạ mảnh, cao [h], ngả ngang [tilt] px.
void _blade(Canvas c, Offset at, double h, double tilt, Color color) {
  final (x, y) = (at.dx, at.dy);
  _ink(
    c,
    'M$x $y Q${x + tilt * .15} ${y - h * .7} ${x + tilt} ${y - h}',
    color,
    .5 + h.abs() * .06,
  );
}

/// [n] + 1 điểm cách đều dọc đường [p], kèm hướng tiếp tuyến.
List<(Offset, double)> _walk(Path p, int n) {
  final m = p.computeMetrics().first;
  return [
    for (var i = 0; i <= n; i++)
      if (m.getTangentForOffset(m.length * i / n) case final t?)
        (t.position, t.vector.direction),
  ];
}

/// Thân tre theo đường [d], thon từ [w0] về [w1]; [colors] = sáng, vừa, tối.
/// Trả về vị trí và hướng của [joints] đốt.
List<(Offset, double)> _bamboo(
  Canvas c,
  String d,
  double w0,
  double w1,
  int joints,
  List<Color> colors,
) {
  const n = 72;
  final pts = _walk(_path(d), n);
  double width(int i) => w0 + (w1 - w0) * i / n;
  Offset side(int i, double k) =>
      Offset.fromDirection(pts[i].$2 + math.pi / 2, width(i) * k);

  // thân tối, mặt sáng dần về phía nắng
  for (final (tone, off, wide) in const [
    (2, 0.0, 1.0),
    (1, .12, .72),
    (0, .24, .26),
  ]) {
    for (var i = 0; i < n; i++) {
      final paint = _line(colors[tone], width(i) * wide), o = side(i, off);
      c.drawLine(pts[i].$1 + o, pts[i + 1].$1 + o, paint);
    }
  }
  final nodes = [
    for (var j = 1; j <= joints; j++) (j * n / (joints + 1)).round(),
  ];
  for (final i in nodes) {
    final (o, dir) = pts[i];
    final half = side(i, .56), rim = o + Offset.fromDirection(dir, w0 * .09);
    c.drawLine(o - half, o + half, _line(colors[2], w0 * .13 + .3));
    c.drawLine(rim - half, rim + half, _line(colors[0], .3));
  }
  return [for (final i in nodes) pts[i]];
}

/// Lá dong: sáng, vừa, tối.
const _dong = [Color(0xFF7CC26C), Color(0xFF3F9142), Color(0xFF256B31)];
const _string = Color(0xFFE23B2E);
const _gold = Color(0xFFFFC940);
const _twine = Color(0xFFB08A4A);

/// Bánh chưng vuông nhìn chếch từ trên: [f] = mặt trước, [back] = hướng lùi
/// của mặt trên. Lạt 2 sợi mỗi chiều vòng xuống mặt trước và hông.
void _cake(Canvas c, Rect f, Offset back) {
  Path face(Offset a, Offset b, Offset d) =>
      Path()..addPolygon([a, b, b + d, a + d], true);
  final tl = f.topLeft, tr = f.topRight, down = Offset(0, f.height);
  for (final (p, colors) in [
    (face(tr, tr + back, down), _hex(const [0x2B6B35, 0x174A22])),
    (face(tl, tr, down), [_dong[1], _dong[2]]),
    (face(tl, tr, back), _hex(const [0x74BD64, 0x52A14E])),
  ]) {
    final paint = _tint(p.getBounds(), colors);
    c.drawPath(p, paint);
    c.drawPath(p, paint..style = PaintingStyle.stroke);
  }
  // nếp gấp lá trên mặt, gân lá phía trước
  c.drawPath(
    Path()..addPolygon([tl, tl + back, f.topCenter + back * .5], true),
    _fill(_white(.13)),
  );
  for (var x = f.left + 2; x < f.right - 3; x += 3.4) {
    _seg(c, x, f.bottom - .6, x + 2.4, f.top + 1.4, _black(.10), .5);
  }
  c.drawLine(tl, tr, _line(_white(.4), .6));

  final red = _line(_string, 1.1), dim = _line(_shade(_string, .3), 1);
  for (final t in const [.31, .69]) {
    final a = Offset.lerp(tl, tr, t)!, e = tr + back * t;
    c.drawLine(e, e + down, dim);
    c.drawLine(a, a + down, red);
    c.drawLine(a, a + back, red);
    c.drawLine(tl + back * t, e, red);
  }
}

/// Cá chép giấy, đầu hướng trái, dài [w], tâm tại gốc toạ độ.
void _carp(Canvas c, double w) {
  const fin = [Color(0xFFFFB03A)], trim = Color(0xFFFFE0A3);
  c.save();
  c.scale(w / 40);
  const tail =
      'M12 0 C16 -4 20 -10 24 -10 C22 -5 21 -2 19 0 '
      'C21 2 22 6 24 10 C19 10 15 4 12 0 Z';
  _shape(c, tail, fin);
  _shape(c, 'M-6 -7 C-2 -13 5 -13 9 -11 C7 -8 6 -6 5 -4 Z', fin);
  _shape(c, 'M-5 6 C-3 11 1 12 4 11 C3 8 3 6 2 5 Z', fin);
  const body =
      'M-19 1 C-15 -6 -6 -9 1 -8 C8 -7 12 -3 15 0 '
      'C11 4 7 7 0 8 C-8 8 -15 6 -19 1 Z';
  _shape(c, body, _hex(const [0xFF7A45, 0xE5322D, 0xFFC46B]));
  const scales =
      'M-9 -6 Q-6 0 -9 6 M-3 -5 Q0 -3 -3 -.6 M3 -5 Q6 -3 3 -.6 '
      'M0 0 Q3 2 0 4.4 M6 -.6 Q9 1.4 6 3.6 M-5 1 Q-2 3 -5 5.4';
  _ink(c, scales, trim, .9);
  c.drawCircle(const Offset(-13, -1.2), 1.9, _fill(Colors.white));
  c.drawCircle(const Offset(-13.3, -1.2), 1, _fill(const Color(0xFF2B1A14)));
  c.restore();
}

/// Đèn lồng đỏ rộng [w], tâm tại gốc toạ độ; tua dài [tassel].
void _lantern(Canvas c, double w, double tassel) {
  final h = w * .86, r = _oval(0, 0, w, h);
  c.drawOval(r, _halo(r, _hex(const [0xFFD27A, 0xF4502F, 0xC3221F])));
  for (final k in const [.34, .74]) {
    c.drawOval(_oval(0, 0, w * k, h), _line(const Color(0x88FFD98A), w * .04));
  }
  for (final x in const [-.1, 0.0, .1]) {
    final y = h / 2 + tassel;
    _seg(c, x * w, h / 2, x * w * 1.5, y, const Color(0xFFFFB03A), w * .07);
  }
  for (final y in [-h / 2, h / 2]) {
    _box(c, _oval(0, y, w * .46, w * .13), const [_gold], round: w * .05);
  }
}

// ============================================================
// NỒI BÁNH CHƯNG (120 x 120)
// ============================================================

const _soot = Color(0xFF1E1613);
const _ember = Color(0xFFFF9A3C);

/// Phần đứng yên phía sau lửa: gạch kê, nồi nhôm ám khói, chồng bánh.
void _stove(Canvas c) {
  _groundShadow(c, 38, 62);
  _groundShadow(c, 95, 38);
  _brick(c, const Rect.fromLTRB(31, 100, 43, 115), .5);
  c.drawOval(_oval(37.5, 114, 35, 10), _fill(const Color(0xFF3A2A25)));
  _pot(c);
  _cake(c, const Rect.fromLTRB(82.5, 107.5, 112, 117.5), const Offset(6, -12));
  _cake(c, const Rect.fromLTRB(81, 96.5, 110.5, 106.5), const Offset(7, -13));
  _cutCake(c);
}

void _brick(Canvas c, Rect r, double shade) {
  final clay = _hex(const [0xD9764F, 0xA5452F]);
  _box(c, r, [for (final x in clay) _shade(x, shade)], round: 1.2);
}

void _pot(Canvas c) {
  const ears = 'M10 66 C3 66 3 77 10 77 M64 66 C71 66 71 77 64 77';
  _ink(c, ears, const Color(0xFF4B535B), 3.2);
  _ink(c, ears, const Color(0xFFB9C3CB), 1.2);
  final body = _path(
    'M10 56 L10 89 C10 97 14 101 22 101 L52 101 C60 101 64 97 64 89 L64 56 Z',
  );
  final r = body.getBounds();
  c.save();
  c.clipPath(body);
  _box(
    c,
    r,
    _hex(const [0x7B858E, 0xE6ECF0, 0xB4BEC6, 0x77818A, 0x4A535B]),
    stops: const [0, .2, .45, .78, 1],
    across: true,
  );
  // muội khói bò từ đáy lên
  Color soot(double a) => _soot.withValues(alpha: a);
  _box(c, r, [soot(0), soot(.3), soot(.95)], stops: const [.25, .55, 1]);
  for (final x in const [14.0, 26.0, 37.0, 48.0, 60.0]) {
    c.drawOval(_oval(x, 88 - x * 7 % 5, 15, 20), blurPaint(soot(.38), 4));
  }
  // ánh lửa hắt lên đáy và 2 góc nồi
  const heat = [Color(0xD9FF8A2B), Color(0x55F4511E), Color(0x00F4511E)];
  final lit = Rect.fromCircle(center: const Offset(37, 104), radius: 28);
  c.drawRect(lit, _halo(lit, heat));
  _seg(c, 10, 64, 64, 64, const Color(0x66353D44), .8);
  _seg(c, 10, 65, 64, 65, _white(.6), .8);
  final rim = [_ember.withValues(alpha: 0), _ember.withValues(alpha: .8)];
  final edge = _tint(r, rim, stops: const [.6, 1]);
  c.drawPath(body, edge..style = PaintingStyle.stroke);
  c.restore();
}

void _potLid(Canvas c) {
  final steel = _hex(const [0x8C969E, 0xF6F9FA, 0xBCC6CD, 0x6A747D]);
  _box(c, const Rect.fromLTRB(35, 43.5, 39, 48), [steel[3]]);
  const dome = 'M9 56 C13 49 24 46.5 37 46.5 C50 46.5 61 49 65 56 Z';
  _shape(c, dome, steel, across: true);
  _ink(c, 'M17 53 C24 49.6 32 49 40 49', _white(.85), 1);
  _box(
    c,
    const Rect.fromLTRB(7, 54.6, 67, 58.6),
    steel,
    round: 2,
    stops: const [0, .22, .55, 1],
    across: true,
  );
  _seg(c, 9, 58.9, 65, 58.9, const Color(0x66222A30), .8);
  // núm gỗ
  final wood = _hex(const [0xC98A57, 0x6D3F22]);
  _box(c, const Rect.fromLTRB(31.5, 40, 42.5, 44.6), wood, round: 2.2);
}

/// Bánh đã bóc cắt đôi trên lá dong: nếp trắng, đỗ vàng, thịt hồng.
void _cutCake(Canvas c) {
  const leaf = 'M61 117 C69 110 84 110 101 115 C92 120 71 120 61 117 Z';
  _shape(c, leaf, _hex(const [0x4FA04C, 0x2A7235]));
  _ink(c, 'M64 116.8 Q80 114.6 97 115.2', _dong[0], .6);
  const top = 'M66 104 L71 97.5 L94 97.5 L90 104 Z';
  const side = 'M90 104 L94 97.5 L94 110 L90 116.5 Z';
  _shape(c, top, _hex(const [0xB9DB82, 0x9CCB66]));
  _shape(c, side, _hex(const [0x82B04C, 0x5F8F38]));
  // vết lạt cắt
  for (final x in const [74.0, 82.0]) {
    _seg(c, x, 104, x + 4.4, 97.7, const Color(0x664E7F2C), .7);
  }
  const f = Rect.fromLTRB(66, 104, 90, 116.8);
  _box(c, f, const [Color(0xFF9AC55E)], round: 1.2);
  _box(c, f.deflate(1.2), const [Color(0xFFFFFCF0)], round: 1.4);
  final r = math.Random(4);
  for (var i = 0; i < 26; i++) {
    final x = 68 + r.nextDouble() * 20, y = 106 + r.nextDouble() * 9;
    c.drawOval(_oval(x, y, 1.6, .8), _fill(const Color(0x40C9B98A)));
  }
  const bean =
      'M68.4 108.6 C70 106.6 74 107.2 78 106.8 C82 106.6 86.4 106.8 87.6 108.8 '
      'L87.6 112.4 C86 114.4 82 113.8 78 114.2 C74 114.4 70 114.2 68.4 112.4 Z';
  const pork =
      'M72.6 109.4 C75 108.2 81 108.6 84 108.8 C85 110 84.4 112 83.4 112.6 '
      'C80 112.4 75 113 72.4 112.4 C71.6 111.4 71.8 110.2 72.6 109.4 Z';
  _shape(c, bean, _hex(const [0xFFD257, 0xEFAE2C]));
  _shape(c, pork, _hex(const [0xDE8171, 0xBF544A]));
  // mỡ xen nạc
  for (final x in const [75.4, 78.6, 81.6]) {
    _seg(c, x + .7, 109.4, x - .7, 112, const Color(0xFFFFE6DA), 1);
  }
}

/// Quầng sáng ấm quanh bếp.
void _fireGlow(Canvas c) {
  const warm = [Color(0x66FFB347), Color(0x24FF7A2E), Color(0x00FF7A2E)];
  final r = Rect.fromCircle(center: const Offset(37, 106), radius: 36);
  c.drawOval(r, _halo(r, warm));
}

/// Ngọn lửa lớn 3 lớp.
void _flame(Canvas c) => _burn(c, const [
  (1.0, [0xEF3A1B, 0xFF7A1F]),
  (.74, [0xFF8A1C, 0xFFB52B]),
  (.46, [0xFFD95E, 0xFFF6CF]),
]);

/// Lưỡi lửa nhỏ sáng rực ở lõi bếp.
void _flick(Canvas c) => _burn(c, const [
  (1.0, [0xFFA51F, 0xFFC93C]),
  (.68, [0xFFDD66, 0xFFFBE3]),
]);

/// Các lớp lửa (cỡ, màu) lồng nhau, gốc ở (17, 118).
void _burn(Canvas c, List<(double, List<int>)> layers) {
  const tongue =
      'M0 0 C-10 0 -14 -8 -12 -17 C-10 -25 -4 -28 -4 -40 C3 -36 5 -29 5 -24 '
      'C7 -26 8 -29 7 -33 C13 -26 15 -17 12 -9 C10 -3 6 0 0 0 Z';
  for (final (s, colors) in layers) {
    _at(c, 17, 118, s, () => _shape(c, tongue, _hex(colors)));
  }
}

/// Phần đứng yên phía trước lửa: 2 viên gạch, củi cháy dở, than hồng.
void _hearth(Canvas c) {
  for (final x in const [13.0, 50.0]) {
    final r = Rect.fromLTWH(x, 100, 11, 17.5);
    _brick(c, r, .10);
    _seg(c, x + 1.5, 101.4, x + 9.5, 101.4, const Color(0x66FFD2A8), .9);
    // phía gần lửa hắt sáng
    final lit = [const Color(0x00FF9A3C), _ember.withValues(alpha: .65)];
    _box(c, r, x < 30 ? lit : lit.reversed.toList(), across: true, round: 1.2);
  }
  _log(c, const Offset(4.5, 115), const Offset(38, 111), 6);
  _log(c, const Offset(60, 115.4), const Offset(33, 114), 5.4);
  for (final (x, r) in const [(27.0, 1.7), (33.0, 1.3), (43.0, 1.6)]) {
    c.drawCircle(Offset(x, 117), r, _fill(const Color(0xFFD9411E)));
    c.drawCircle(Offset(x, 116.7), r * .5, _fill(const Color(0xFFFFC85A)));
  }
}

/// Khúc củi: đầu [a] còn mặt cắt, đầu [b] cháy hồng.
void _log(Canvas c, Offset a, Offset b, double w) {
  final n = Offset.fromDirection((b - a).direction + math.pi / 2, w);
  Offset at(double t, double side) => Offset.lerp(a, b, t)! + n * side;
  c.drawLine(a, b, _line(const Color(0xFF4A2D20), w));
  c.drawLine(at(0, -.2), at(1, -.2), _line(const Color(0xFF7D5238), w * .42));
  c.drawLine(at(.62, 0), b, _line(const Color(0xFF2A1A16), w * .9));
  for (final (t, side) in const [(.66, -.18), (.8, .15), (.9, -.12)]) {
    c.drawLine(at(t, side), at(t + .08, .02), _line(_ember, 1));
  }
  c.save();
  c.translate(a.dx, a.dy);
  c.rotate((b - a).direction);
  final cut = _oval(0, 0, w * .62, w);
  c.drawOval(cut, _fill(const Color(0xFFE3BE8D)));
  c.drawOval(cut.deflate(w * .16), _line(const Color(0xFFB4824F), .6));
  c.restore();
}

/// Làn hơi nước uốn cong, thon 2 đầu (30 x 44).
void _steamCurl(Canvas c) {
  final curl = _path(
    'M13 43 C5 36 5 28 12 22 C18 17 18 11 12 4 C24 8 28 17 21 25 '
    'C15 31 12 35 13 43 Z',
  );
  c.drawPath(curl, blurPaint(const Color(0x66B9C7D3), 3));
  c.drawPath(curl, blurPaint(const Color(0xCCC9D5DF), 1));
}

// ============================================================
// CÂY NÊU (64 x 120)
// ============================================================

const _cane = [Color(0xFFD9EE9B), Color(0xFF8CBF57), Color(0xFF4C7F35)];

void _neuFoot(Canvas c) {
  _groundShadow(c, 19, 26);
  _groundShadow(c, 47, 19);
  const mound = 'M4 118 C7 112 12 110 17 110 C24 110 30 113 34 118 Z';
  _shape(c, mound, _hex(const [0x8A6242, 0x5E4029]));
  for (final (x, tilt, h) in const [
    (6.0, -3.0, 5.0),
    (8.0, -.5, 8.0),
    (10.0, 2.5, 5.5),
    (25.0, -3.0, 6.0),
    (27.5, 0.0, 8.5),
    (30.0, 2.5, 5.5),
  ]) {
    _leaf(c, Offset(x, 117.6), h, Offset(tilt, -h).direction, _dong[1]);
  }
  _at(c, 46, 117.6, 1, () => _rooster(c));
}

/// Gà trống sân nhà, đầu hướng trái; gốc toạ độ giữa 2 chân.
void _rooster(Canvas c) {
  const red = Color(0xFFE0362B), leg = Color(0xFFF2A33A);
  for (final x in const [-1.6, 2.4]) {
    _seg(c, x, -4, x - .4, -.4, leg, 1);
    _seg(c, x - 2.2, 0, x + 1, 0, leg, .8);
  }
  const tail =
      'M4 -12 C6 -21 12 -26 16 -22 C13.6 -21.6 12 -19 11.6 -16 '
      'C14 -18.4 17 -16 15.6 -11.4 C13.6 -13 11 -11 8 -6 Z';
  const body =
      'M-7 -15 C-4 -11 2 -13.6 7 -12 C10.6 -9 7.6 -3.4 1.6 -3 '
      'C-5 -2.8 -9 -8 -7 -15 Z';
  const hackle =
      'M-8.6 -22 C-4.6 -22.6 -4 -17.4 -.4 -13.4 C-2 -8.6 -8 -9 -8.4 -13.4 '
      'C-8.6 -16 -10 -20 -8.6 -22 Z';
  const wing = 'M-1.4 -11 C3 -12.4 7 -9.6 7.4 -6.6 C3.6 -4.6 -1 -6 -1.4 -11 Z';
  const comb =
      'M-10 -22.4 C-11 -25 -9.4 -25.6 -8.8 -24.4 C-8.6 -26.6 -6.8 -26.4 '
      '-6.8 -24.6 C-5.8 -25.8 -4.6 -24.4 -5.6 -22.2 Z';
  _shape(c, tail, _hex(const [0x2F9A78, 0x17493F]));
  _shape(c, body, _hex(const [0xE0703A, 0xA8391F]));
  _shape(c, hackle, _hex(const [0xFFD166, 0xF29A2E]));
  _shape(c, wing, _hex(const [0x8E2F22, 0x5C1C18]));
  _shape(c, comb, const [red]);
  c.drawCircle(const Offset(-8, -21), 2.4, _fill(const Color(0xFFFFC95C)));
  _shape(c, 'M-10 -21.6 L-13 -20.4 L-9.8 -19.8 Z', const [leg]);
  _shape(c, 'M-9.8 -19.6 C-11.2 -17.4 -8.6 -16.6 -8.4 -19 Z', const [red]);
  c.drawCircle(const Offset(-8.4, -21.4), .6, _fill(const Color(0xFF2B1A14)));
}

void _neuPole(Canvas c) =>
    _bamboo(c, 'M15 115 C14.6 92 15 66 16 43', 3.4, 2.8, 6, _cane);

void _neuTip(Canvas c) {
  final nodes = _bamboo(c, 'M16 45 C18 16 33 3 55 15', 2.8, .8, 6, _cane);
  for (final (i, (at, dir)) in nodes.indexed.skip(1)) {
    final side = i.isEven ? -1 : 1, tone = _dong[i.isEven ? 1 : 0];
    _leaf(c, at, 11, dir + side * .5, tone);
    _leaf(c, at, 9, dir + side, _dong[2]);
    _leaf(c, at, 8, dir + side * .1, tone);
  }
  for (final (a, len) in const [(.35, 6.0), (1.0, 11.0), (1.7, 10.0)]) {
    _leaf(c, const Offset(54, 14.5), len, a, _dong[a > 1.5 ? 1 : 0]);
  }
}

void _neuLantern(Canvas c) {
  _seg(c, 20, 0, 20, 12, _twine, .7);
  _at(c, 20, 18.5, 1, () => _lantern(c, 13, 11));
}

void _neuCarp(Canvas c) {
  _seg(c, 20, 0, 20, 51, _twine, .7);
  _at(c, 20.5, 55, 1, () => _carp(c, 25));
}

/// Chuỗi khánh đất nung.
void _neuChimes(Canvas c) {
  const khanh =
      'M0 -1.6 C3.4 -1.6 5.4 1 7 5 C4.4 3.8 2.6 4.4 0 6 '
      'C-2.6 4.4 -4.4 3.8 -7 5 C-5.4 1 -3.4 -1.6 0 -1.6 Z';
  _seg(c, 20, 0, 20, 31, _twine, .7);
  for (final (y, s) in const [(12.0, 1.0), (20.5, .86), (28.0, .72)]) {
    _at(c, 20, y, s, () {
      _shape(c, khanh, _hex(const [0xE08A56, 0xB4552F]));
      _ink(c, 'M-3.6 1.6 Q0 -1.2 3.6 1.6', const Color(0x99FFD9B8), .7);
    });
  }
}

// ============================================================
// HẠT RƠI + DÂY TREO
// ============================================================

void _leafDrop(Canvas c, bool dark) {
  c.scale(1, 1.4);
  _leaf(c, const Offset(-13, 0), 26, 0, _dong[dark ? 0 : 1]);
}

void _petalDrop(Canvas c, bool dark) {
  final path = petalPath(10), box = _oval(0, 0, 20, 20);
  c.translate(0, 5);
  c.drawPath(path, _halo(box, Bloom.dao.petal));
  c.drawPath(path, _line(Bloom.dao.petal.first.withValues(alpha: .3), .5));
}

/// Túm lá tre tươi cài trên dây.
void _wireLeaves(Canvas c, bool dark) {
  for (final (x, len, a, i) in const [
    (0.0, 14.0, .28, 2),
    (0.0, 14.0, 2.88, 1),
    (1.0, 10.0, .85, 1),
    (-1.0, 9.0, 2.35, 0),
    (0.0, 9.0, -.25, 0),
  ]) {
    _leaf(c, Offset(x, 0), len, a, _dong[i]);
  }
}

void _miniCake(Canvas c, bool dark) {
  _seg(c, 0, 0, 0, 5, _string, .9);
  _box(c, _oval(0, 10.5, 11, 11), [_dong[0], _dong[1]], round: 1.2);
  _shape(c, 'M-5 5.5 L5 5.5 L0 10.5 Z', [_white(.16)]);
  for (final d in const [-2.0, 2.0]) {
    _seg(c, d, 5.4, d, 15.6, _string, 1);
    _seg(c, -5.1, 10.5 + d, 5.1, 10.5 + d, _string, 1);
  }
}

/// Đôi câu đối đỏ, nét bút vàng chỉ là hoạ tiết.
void _miniCouplets(Canvas c, bool dark) {
  for (final x in const [-4.2, 4.2]) {
    _seg(c, x, 0, x, 3, _twine, .7);
    _box(c, _oval(x, 10, 5.2, 14), const [Color(0xFFD8342B)]);
    _box(c, _oval(x, 3.2, 6, 1.2), const [_gold]);
    _box(c, _oval(x, 17, 6, 1.2), const [_gold]);
    for (final y in const [7.0, 10.2, 13.4]) {
      _seg(c, x - 1, y + .5, x + 1, y - .5, _gold, 1);
    }
  }
}

void _miniCarp(Canvas c, bool dark) {
  _seg(c, 0, 0, 0, 7, _twine, .7);
  _at(c, -1, 10.5, 1, () => _carp(c, 21));
}

void _miniLantern(Canvas c, bool dark) {
  _seg(c, 0, 0, 0, 4, _twine, .7);
  _at(c, 0, 8.6, 1, () => _lantern(c, 10, 6.5));
}

// ============================================================
// PHONG CẢNH
// ============================================================

/// Bảng màu phong cảnh cho nền tối / nền sáng (sáng → tối trong mỗi nhóm).
class _Tone {
  final bool dark;
  _Tone(this.dark);

  List<Color> _of(List<int> night, List<int> day) => _hex(dark ? night : day);

  late final sun = _of([0xFFC07A, 0xD9754A], [0xFFD29A, 0xFFBE9F]);
  late final hills = _of([0x2E4760, 0x27504F], [0xC3D8E6, 0xB4D8CF]);
  late final leaf = _of(
    [0x6DB363, 0x3F8446, 0x24553A],
    [0x9BD08A, 0x6DB268, 0x4A9156],
  );
  late final tile = _of([0xB4593E, 0x7C3828], [0xE08F6E, 0xB9604A]);
  late final thatch = _of([0xB99556, 0x7A5D33], [0xEBCB8B, 0xC29A59]);
  late final wall = _of([0xCDB88E, 0x93815F], [0xFFF3D9, 0xEBD6AE]);
  late final plaster = _of([0xD2B187, 0x9B7557], [0xF8E2C0, 0xDDB995]);
  late final straw = _of([0xE0B65F, 0x94703A], [0xF6D68A, 0xD0A455]);
  late final hide = _of(
    [0x8792A3, 0x596474, 0x3B4453],
    [0x9AA5B4, 0x6F7A8A, 0x515B6A],
  );
  late final bird = _of([0xEAF0F5, 0xA9B7C4], [0xFFFFFF, 0x8CA1B3]);
  late final door = _of([0xFFC46B, 0xAF7D43], [0xB9855A, 0x8F6242]);
  late final page = _of([0x0D1117, 0x123028], [0xF5F7FA, 0xD6EDE4]);
  late final _solo = _of(
    [0x4E3626, 0xD8402F, 0xF2C25B, 0xE8B48C, 0xA9623B, 0xA79C86],
    [0x8A6246, 0xE2503F, 0xF0B84A, 0xF0BE98, 0xB8703F, 0xB3A68C],
  );
  late final wood = _solo[0], red = _solo[1], gold = _solo[2];
  late final skin = _solo[3], cloth = _solo[4], trunk = _solo[5];

  /// Lối đất, màu trang (vật ở xa ngả về màu này) và màu nước ruộng.
  late final lane = [_mix(plaster[0], leaf[1], .38)];
  late final mist = page[0], water = page[1];
}

/// Tan dần theo [stops] ở đáy tranh, hoặc 2 bên nếu [across].
void _fadeOut(Canvas c, Rect r, List<double> stops, {bool across = false}) {
  const on = Colors.black, off = Color(0x00000000);
  final keep = across ? const [off, on, on, off] : const [on, on, off];
  final paint = _tint(r, keep, stops: stops, across: across);
  c.drawRect(r, paint..blendMode = BlendMode.dstIn);
}

/// Làng trong sương sớm (820 x 300), mặt đất y = 242.
void _village(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300), ground = 242.0;
  final t = _Tone(dark);
  c.saveLayer(area, Paint());
  _sunAndHills(c, t);
  _storks(c, t);
  _kite(c, t);
  _hedge(c, t);

  _at(c, 152, ground, 1, () => _areca(c, t, 150, -10));
  _at(c, 178, ground, 1, () => _areca(c, t, 112, 9));
  _at(c, 384, ground, 1, () => _cottage(c, t, 124, thatched: false));
  _at(c, 464, ground, 1, () => _areca(c, t, 162, 8));
  _at(c, 250, ground, 1, () => _cottage(c, t, 158, thatched: true));
  _peachTree(c, const Offset(338, ground + 4));
  _at(c, 716, ground, 1, () => _haystack(c, t));
  _at(c, 580, ground, 1, () => _gate(c, t));
  _yard(c, t);

  _fadeOut(c, area, const [0, .80, 1]);
  _fadeOut(c, area, const [0, .12, .90, 1], across: true);
  c.restore();
}

void _sunAndHills(Canvas c, _Tone t) {
  const sun = Offset(436, 104);
  final glow = t.sun[0].withValues(alpha: t.dark ? .28 : .45);
  c.drawCircle(sun, 56, blurPaint(glow, 16));
  c.drawCircle(sun, 46, _tint(_oval(436, 104, 92, 92), t.sun));
  for (final (i, d) in const [
    'M0 250 C60 222 100 170 170 160 C238 152 276 184 336 172 '
        'C404 158 446 124 516 128 C596 132 640 182 700 196 '
        'C750 206 790 236 820 250 Z',
    'M20 256 C100 220 196 178 286 180 C370 184 420 206 500 200 '
        'C590 190 620 164 680 166 C730 170 770 214 810 256 Z',
  ].indexed) {
    _shape(c, d, [t.hills[i], _mix(t.hills[i], t.mist, .6)]);
  }
  _fog(c, t, _oval(330, 184, 330, 16));
}

void _storks(Canvas c, _Tone t) {
  const far = 'M-6 0 C-14 -8 -20 -18 -19 -28 C-9 -22 1 -11 4 0 Z';
  const near = 'M-5 0 C-4 -12 6 -22 20 -26 C17 -15 13 -6 8 1 Z';
  final white = [t.bird[0]], edge = _mix(t.bird[0], t.bird[1], .7);
  for (final (x, y, s) in const [
    (296.0, 52.0, .95),
    (250.0, 74.0, .72),
    (342.0, 84.0, .6),
  ]) {
    _at(c, x, y, s, () {
      _shape(c, far, [t.bird[1]]);
      _ink(c, 'M10 0 L25 3', t.bird[1], 1.1);
      _ink(c, 'M-12 0 C-18 -3 -20 1 -25 -1', edge, 2.6);
      _ink(c, 'M-26 -1 L-33 1', t.gold, 1.3);
      _shape(c, 'M-15 0 C-8 -4 6 -4 13 1 C6 5 -8 4 -15 0 Z', white);
      _shape(c, near, white);
      _ink(c, near, edge, .9);
    });
  }
}

/// Diều cánh cong có đuôi lụa.
void _kite(Canvas c, _Tone t) {
  final cord = t.bird[1].withValues(alpha: .5);
  _ink(c, 'M662 58 C676 110 716 160 760 214', cord, .8);
  c.save();
  c.translate(656, 46);
  c.rotate(-.24);
  _ink(c, 'M-3 2 C-1 16 -12 22 -6 36 C-3 44 -9 50 -7 58', t.red, 2);
  _ink(c, 'M3 2 C6 14 -2 22 3 33 C6 40 1 46 3 52', t.gold, 1.8);
  const sail =
      'M-36 6 C-26 -11 -10 -17 0 -17 C10 -17 26 -11 36 6 '
      'C24 0 10 4 0 4 C-10 4 -24 0 -36 6 Z';
  _shape(c, sail, [t.gold, t.red]);
  const ribs =
      'M0 -17 L0 6 M-13 -14 L-9 3 M13 -14 L9 3 '
      'M-25 -7 L-21 2 M25 -7 L21 2';
  _ink(c, ribs, _shade(t.red, .3).withValues(alpha: .55), 1);
  _ink(c, 'M-30 0 C-20 -8 -8 -9 0 -9 C8 -9 20 -8 30 0', _white(.45), 1.2);
  c.restore();
}

/// Luỹ tre sau làng thấp dần về 2 đầu, sương vắt ngang.
void _hedge(Canvas c, _Tone t) {
  final r = math.Random(7);
  for (final (fade, base) in const [(.40, 192.0), (.16, 208.0)]) {
    final color = _fill(_mix(t.leaf[2], t.mist, fade));
    for (var x = 30.0; x < 800; x += 13) {
      final edge = 1 - math.min(1.0, math.min(x - 20, 810 - x) / 130);
      final wave = 7 * math.sin(x * .023) - r.nextDouble() * 12;
      final top = base + wave + edge * edge * 60 + 12;
      c.drawCircle(Offset(x, top), 11 + r.nextDouble() * 8, color);
      c.drawRect(Rect.fromLTRB(x - 9, top, x + 9, 262), color);
    }
  }
  _fog(c, t, _oval(210, 220, 300, 22));
  _fog(c, t, _oval(640, 224, 330, 22));
}

/// Dải sương mỏng.
void _fog(Canvas c, _Tone t, Rect r) {
  final pale = _mix(t.hills[0], Colors.white, t.dark ? .3 : .85);
  c.drawOval(r, blurPaint(pale.withValues(alpha: t.dark ? .34 : .7), 9));
}

/// Cây cau cao [h], ngọn lệch [lean], tàu lá cong xoè; gốc toạ độ = gốc cây.
void _areca(Canvas c, _Tone t, double h, double lean) {
  final trunk = _path('M0 0 Q0 ${-h * .6} $lean ${-h}'), top = Offset(lean, -h);
  final ring = _line(_shade(t.trunk, .45), .8);
  c.drawPath(trunk, _line(_shade(t.trunk, .35), 4.6));
  c.drawPath(trunk, _line(t.trunk, 2.6));
  for (final (p, _) in _walk(trunk, h ~/ 7)) {
    c.drawLine(p.translate(-2, 0), p.translate(2, 0), ring);
  }
  for (var i = 0; i < 7; i++) {
    final nut = top + Offset(-4.5 + i * 1.5, 13 + (i % 3) * 2.2);
    c.drawCircle(nut, 1.7, _fill(t.gold));
  }
  c.drawLine(top, top.translate(0, 10), _line(t.leaf[1], 5));
  // từng cặp tàu lá 2 bên, thấp → cao
  for (final (x, y, tone) in const [
    (34.0, 3.0, 1),
    (36.0, -16.0, 0),
    (26.0, -28.0, 1),
    (8.5, -32.0, 0),
  ]) {
    _frond(c, t, top, -x, y, t.leaf[tone]);
    _frond(c, t, top, x, y, t.leaf[tone]);
  }
}

/// 1 tàu lá cau từ [o] vươn ra ([x], [y]) rồi rủ xuống, lá chét 2 bên.
void _frond(Canvas c, _Tone t, Offset o, double x, double y, Color color) {
  final d = 'M0 0 Q${x * .5} ${y * 1.05 - 5} $x ${y * .7 + 11}';
  final rib = _path(d).shift(o), leaflet = _line(color, 1.2);
  for (final (i, (p, dir)) in _walk(rib, 14).indexed.skip(1)) {
    final len = 9.5 * math.sin(math.pi * (.16 + i / 14 * .74));
    for (final side in const [-.7, .7]) {
      final out = Offset.fromDirection(dir + side, len);
      c.drawLine(p, p + out.translate(0, len * .3), leaflet);
    }
  }
  c.drawPath(rib, _line(t.leaf[2], 1.2));
}

/// Mái ngói: nóc rộng [ridge], diềm rộng [eave] (nửa bề ngang), từ [y0] lên
/// [y1]; [flare] = độ cong đầu đao.
void _tiledRoof(
  Canvas c,
  _Tone t,
  double eave,
  double ridge,
  double y0,
  double y1,
  double flare,
) {
  final k = ridge + (eave - ridge) * .42, waist = y0 - (y0 - y1) * .22;
  final tip = y0 - flare, low = y0 + 1, knee = eave * .72;
  final brim = 'Q$knee $low 0 $low Q${-knee} $low ${-eave} $tip';
  final roof = _path(
    'M${-ridge} $y1 L$ridge $y1 Q$k $waist $eave $tip $brim '
    'Q${-k} $waist ${-ridge} $y1 Z',
  );
  c.drawPath(roof, _tint(roof.getBounds(), t.tile));
  c.save();
  c.clipPath(roof);
  for (var i = -12; i <= 12; i++) {
    _seg(c, ridge * i / 12, y1, eave * i / 12, y0 + 2, _black(.16), .9);
  }
  for (var y = y1 + 6; y < y0; y += 6) {
    _seg(c, -eave, y, eave, y, _white(.14), .8);
  }
  c.restore();
  final trim = _mix(t.tile[0], t.plaster[0], .55);
  _ink(c, 'M$eave $tip $brim', trim, 1.6);
  _seg(c, -ridge, y1, ridge, y1, trim, 3);
}

/// Nhà 3 gian rộng [w], mái rạ hoặc mái ngói; gốc toạ độ giữa thềm.
void _cottage(Canvas c, _Tone t, double w, {required bool thatched}) {
  final half = w * .42;
  _box(c, Rect.fromLTRB(-half, -34, half, 0), t.wall.reversed.toList());
  _box(c, Rect.fromLTRB(-half, -34, half, -24), [_black(.36), _black(0)]);

  void opening(Rect r, int bars) {
    _box(c, r, t.door);
    for (var i = 0; i <= bars; i++) {
      final x = r.left + r.width * i / bars;
      _seg(c, x, r.top, x, r.bottom, t.wood, 1.2);
    }
  }

  // cửa bức bàn ở giữa, cửa sổ chấn song và câu đối đỏ 2 bên
  opening(Rect.fromLTRB(-w * .09, -27, w * .09, 0), 2);
  for (final s in const [-1.0, 1.0]) {
    opening(_oval(s * w * .28, -17, w * .12, 13), 4);
    _box(c, _oval(s * (w * .09 + 5.5), -15, 4.4, 19), [t.red]);
    _seg(c, s * w * .17, -34, s * w * .17, 0, t.wood, 2.4);
    _seg(c, s * half, -34, s * half, 0, t.wood, 2.4);
  }
  _box(c, Rect.fromLTRB(-half - 5, -2, half + 5, 3), [_shade(t.trunk, .15)]);
  if (thatched) {
    _thatch(c, t, w * .54, w * .36);
  } else {
    _tiledRoof(c, t, w * .52, w * .43, -31, -66, 1);
  }
}

/// [n] sợi rơm rải theo độ xoè [half] của mái, từ [y0] xuống [y1].
void _strands(
  Canvas c,
  int n,
  double y0,
  double y1,
  double Function(double y) half,
) {
  final r = math.Random(n);
  for (var i = 0; i < n; i++) {
    final x = r.nextDouble() * 2 - 1, y = y0 + r.nextDouble() * (y1 - y0);
    final low = y + 7 + r.nextDouble() * 5;
    final color = r.nextBool() ? _white(.13) : _black(.13);
    _seg(c, x * half(y), y, x * half(low), low, color, 1);
  }
}

void _thatch(Canvas c, _Tone t, double eave, double ridge) {
  final fringe = StringBuffer();
  for (var i = 1; i <= 34; i++) {
    final x = eave - eave * 2 * i / 34;
    fringe.write('L$x ${i.isOdd ? -25 - i % 3 * .7 : -29} ');
  }
  final roof = _path(
    'M${-ridge} -74 Q0 -78 $ridge -74 Q${ridge + 12} -56 $eave -30 $fringe'
    'Q${-ridge - 12} -56 ${-ridge} -74 Z',
  );
  c.drawPath(roof, _tint(roof.getBounds(), t.thatch));
  c.save();
  c.clipPath(roof);
  _strands(c, 150, -74, -30, (y) => ridge + (eave - ridge) * (y + 74) / 44);
  c.restore();
  // nẹp nóc
  final top = _shade(t.thatch[1], .1);
  _ink(c, 'M${-ridge - 1} -73 Q0 -78 ${ridge + 1} -73', top, 4);
}

void _peachTree(Canvas c, Offset base) {
  for (final (angle, len, seed) in const [
    (-2.15, 50.0, 5),
    (-1.0, 52.0, 12),
    (-1.75, 66.0, 8),
    (-1.4, 74.0, 3),
  ]) {
    paintBranch(
      c,
      from: base,
      angle: angle,
      length: len,
      width: 4,
      seed: seed,
      bloom: Bloom.dao,
      bloomSize: 4.5,
    );
  }
}

/// Cây rơm.
void _haystack(Canvas c, _Tone t) {
  const heap = 'M-34 2 C-40 -22 -26 -54 -3 -70 L3 -70 C26 -54 40 -22 34 2 Z';
  _seg(c, 0, -66, 0, -80, t.wood, 2.6);
  _shape(c, heap, t.straw, across: true);
  c.save();
  c.clipPath(_path(heap));
  _strands(c, 100, -68, 0, (y) => 6 + (y + 68) * .5);
  c.restore();
}

/// Cổng làng quét vôi, 2 tầng mái ngói cong, 2 trụ búp sen.
void _gate(Canvas c, _Tone t) {
  final groove = _shade(t.plaster[1], .28);
  void block(double l, double top, double r, double b) {
    final box = Rect.fromLTRB(l, top, r, b);
    _box(c, box, t.plaster);
    c.drawRect(box, _line(groove, 1));
  }

  // tường bao thấp có mái ngói
  for (final s in const [-1.0, 1.0]) {
    block(s * 74 - 24, -30, s * 74 + 24, 0);
    _seg(c, s * 50, -31, s * 99, -31, t.tile[1], 4.5);
    _seg(c, s * 50, -33, s * 98, -33, t.tile[0], 2);
  }
  // thân cổng, vòm nhìn ra trời sớm
  block(-38, -94, 38, 0);
  const arch = 'M-20 0 L-20 -44 C-20 -74 20 -74 20 -44 L20 0 Z';
  final dawn = [_mix(t.hills[0], t.sun[0], .35), _mix(t.sun[0], t.mist, .15)];
  c.save();
  c.clipPath(_path(arch));
  _shape(c, arch, dawn);
  _shape(c, 'M-20 -18 C-8 -26 8 -14 20 -22 L20 0 L-20 0 Z', [t.hills[1]]);
  _shape(c, 'M-20 -12 L20 -12 L20 0 L-20 0 Z', [t.leaf[1]]);
  _shape(c, 'M-20 0 C-9 -3 7 -5 1 -12 L4 -12 C15 -6 7 -3 20 0 Z', t.lane);
  c.restore();
  _ink(c, arch, t.tile[1], 2.6);
  _seg(c, -36, -73, 36, -73, groove, 1);
  for (var x = -28.0; x <= 28; x += 8) {
    c.drawPath(_diamond(x, -80, 3, 3.6), _fill(t.tile[0]));
  }
  // gạch lộ dưới lớp vôi cũ
  for (final at in const [
    Offset(-32, -13),
    Offset(-28, -9),
    Offset(30, -58),
    Offset(27, -54),
    Offset(31, -20),
  ]) {
    _box(c, _oval(at.dx, at.dy, 6, 3), [t.tile[0]]);
  }
  // trụ biểu 2 bên
  for (final x in const [-50.0, 50.0]) {
    block(x - 7, -98, x + 7, 0);
    block(x - 9.5, -102, x + 9.5, -97);
    block(x - 6, -113, x + 6, -102);
    block(x - 8.5, -116, x + 8.5, -113);
    const bud = 'M0 -15 C5 -10 7 -5 4 0 L-4 0 C-7 -5 -5 -10 0 -15 Z';
    _at(c, x, -116, 1, () => _shape(c, bud, t.tile));
    _box(c, _oval(x, -56, 5, 56), [t.red]);
  }
  _tiledRoof(c, t, 48, 31, -92, -110, 9);
  block(-26, -128, 26, -111);
  // biển gỗ không chữ, chỉ có hoa vàng
  final board = _oval(0, -119.5, 32, 11);
  _box(c, board, [t.red]);
  c.drawRect(board, _line(t.gold, 1));
  for (final x in const [-8.0, 0.0, 8.0]) {
    c.drawCircle(Offset(x, -119.5), x == 0 ? 2.2 : 1.4, _fill(t.gold));
  }
  _tiledRoof(c, t, 39, 22, -127, -147, 9);
  final horn = _mix(t.tile[0], t.plaster[0], .55);
  _ink(c, 'M-22 -147 C-27 -148 -28 -155 -23 -156', horn, 2.4);
  _ink(c, 'M22 -147 C27 -148 28 -155 23 -156', horn, 2.4);
}

/// Sân cỏ trước làng, lối đi từ cổng, hàng rào tre.
void _yard(Canvas c, _Tone t) {
  const lawn =
      'M0 250 C140 238 300 240 420 243 C560 240 700 238 820 250 '
      'L820 300 L0 300 Z';
  const lane =
      'M560 242 L600 242 C604 258 640 274 676 300 '
      'L552 300 C572 278 564 258 560 242 Z';
  _shape(c, lawn, [t.leaf[1], _mix(t.leaf[2], t.mist, .3)]);
  _shape(c, lane, t.lane);
  final r = math.Random(5);
  for (var i = 0; i < 90; i++) {
    final at = Offset(30 + r.nextDouble() * 760, 246 + r.nextDouble() * 10);
    if (at.dx > 545 && at.dx < 650) continue;
    final color = t.leaf[r.nextInt(2)];
    _blade(c, at, 5 + r.nextDouble() * 5, r.nextDouble() * 6 - 3, color);
  }
  for (var x = 408.0; x < 480; x += 8) {
    _seg(c, x, 246, x, 226, t.straw[1], 2.2);
  }
  _seg(c, 404, 231, 480, 231, t.straw[0], 1.6);
  _seg(c, 404, 239, 480, 239, t.straw[0], 1.6);
}

// ---------------------------------------------------------- bờ tre, con trâu

/// Bờ ruộng, em bé thổi sáo lưng trâu, bụi tre vươn từ mép phải (450 x 330).
void _riverbank(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 450, 330);
  final t = _Tone(dark);
  c.saveLayer(area, Paint());
  _dyke(c, t);
  _at(c, 150, 300, 1, () {
    _buffalo(c, t);
    _fluteBoy(c, t);
  });
  _grove(c, t);
  // ngả về màu trang cho dịu mà vẫn che kín ruộng lúa phía sau
  final veil = _fill(t.mist.withValues(alpha: dark ? .16 : .22));
  c.drawRect(area, veil..blendMode = BlendMode.srcATop);
  c.restore();
}

void _dyke(Canvas c, _Tone t) {
  const crest = '120 299 C210 292 320 300 450 286';
  _shape(c, 'M4 330 C50 326 70 304 $crest L450 330 Z', [t.leaf[1], t.leaf[2]]);
  _ink(c, 'M40 318 C70 304 90 301 $crest', t.leaf[0], 1.6);
  final r = math.Random(9);
  for (var i = 0; i < 130; i++) {
    final x = 60 + r.nextDouble() * 390;
    final at = Offset(x, 302 + r.nextDouble() * 22 - (x - 60) * .02);
    final color = t.leaf[r.nextInt(3)];
    _blade(c, at, 7 + r.nextDouble() * 8, r.nextDouble() * 9 - 4.5, color);
  }
}

/// Trâu đứng, đầu hướng trái; gốc toạ độ = mặt đất dưới bụng.
void _buffalo(Canvas c, _Tone t) {
  const body =
      'M-24 -65 C-8 -60 14 -60 28 -65 C42 -69 56 -62 57 -48 '
      'C58 -36 53 -30 52 -22 C51 -14 53 -8 51 0 L42 0 C42 -8 40 -16 36 -24 '
      'C24 -18 4 -18 -10 -22 C-12 -14 -12 -8 -13 0 L-22 0 '
      'C-23 -10 -25 -18 -30 -26 C-36 -30 -40 -33 -45 -34 '
      'C-50 -30 -58 -26 -64 -28 C-70 -30 -70 -37 -65 -41 '
      'C-61 -48 -58 -58 -48 -62 C-40 -66 -32 -67 -24 -65 Z';
  const backLegs =
      'M-10 -28 L-8 0 L0 0 L1 -28 Z '
      'M24 -30 L28 -14 L26 0 L34 0 L37 -16 L38 -30 Z';
  const farHorn =
      'M-47 -58 C-46 -72 -34 -82 -18 -80 C-28 -76 -36 -70 -40 -58 Z';
  const horn = 'M-51 -60 C-52 -76 -40 -88 -22 -88 C-32 -83 -40 -76 -42 -61 Z';
  const muzzle = 'M-64 -28 C-70 -30 -70 -37 -65 -41 C-60 -39 -58 -33 -60 -28 Z';
  const ear = 'M-44 -55 C-38 -56 -31 -52 -29 -46 C-36 -45 -42 -48 -44 -55 Z';
  const spine = 'M-50 -66 C-20 -62 10 -58 60 -70 L60 -74 L-50 -74 Z';
  final far = [t.hide[2]], crease = t.hide[2].withValues(alpha: .6);

  c.drawOval(_oval(7, 0, 110, 9), blurPaint(_black(.3), 3));
  _shape(c, backLegs, far);
  _shape(c, farHorn, far);
  _shape(c, body, t.hide);
  c.save();
  c.clipPath(_path(body));
  c.drawPath(_path(spine), blurPaint(_white(.35), 3));
  _ink(c, 'M34 -56 C26 -44 28 -32 38 -24', crease, 1.4);
  _ink(c, 'M-24 -58 C-32 -48 -30 -36 -22 -26', crease, 1.4);
  c.restore();
  // móng, mõm sáng, mắt hiền, tai, sừng gần
  for (final x in const [-22.0, 42.0]) {
    _box(c, Rect.fromLTWH(x, -3.4, 9, 3.4), [_shade(t.hide[2], .3)], round: 1);
  }
  _shape(c, muzzle, [_mix(t.hide[0], Colors.white, .25)]);
  c.drawCircle(const Offset(-66, -35.5), 1.1, _fill(t.hide[2]));
  _ink(c, 'M-57 -48 Q-54 -45.5 -51 -48', const Color(0xFF1C222B), 1.4);
  _shape(c, ear, [t.hide[1]]);
  _shape(c, horn, [_mix(t.hide[0], Colors.white, .4), t.hide[2]]);
  // đuôi + dây mũi
  _ink(c, 'M56 -54 C64 -46 62 -34 65 -24', t.hide[1], 2.4);
  _shape(c, 'M65 -26 C62 -20 63 -15 66 -12 C69 -16 69 -21 65 -26 Z', far);
  _ink(c, 'M-62 -32 C-44 -14 -20 -34 -6 -52', t.straw[0], .9);
}

/// Em bé áo nâu, đội nón lá ngồi thổi sáo trên lưng trâu.
void _fluteBoy(Canvas c, _Tone t) {
  const shirt =
      'M-6 -24 C0 -27 7 -26 10 -21 C13 -14 13 -6 12 1 '
      'L-6 1 C-7 -7 -8 -16 -6 -24 Z';
  c.save();
  c.translate(2, -62);
  _ink(c, 'M4 -2 C-4 -4 -12 -2 -13 4 L-12 16', t.wood, 7);
  _ink(c, 'M-12 15 L-12 20 L-16 21', t.skin, 3.4);
  _shape(c, shirt, [t.cloth, _shade(t.cloth, .3)]);
  c.drawCircle(const Offset(-2, -32), 7, _fill(t.skin));
  _shape(c, 'M-1 -39 C7 -40 8 -30 4 -25 C1 -28 0 -33 -1 -39 Z', [
    _shade(t.wood, .45),
  ]);
  _ink(c, 'M-7 -29 L-26 -23', t.straw[0], 2.2);
  _ink(c, 'M3 -20 C-1 -14 -8 -16 -13 -25', t.cloth, 4.6);
  _ink(c, 'M-4 -20 C-10 -18 -15 -20 -18 -23', t.cloth, 3.8);
  c.drawCircle(const Offset(-13, -26), 2.2, _fill(t.skin));
  c.drawCircle(const Offset(-19, -24), 2.2, _fill(t.skin));
  _shape(c, 'M-17 -34 Q-1 -32 14 -36 L-4 -51 Z', t.straw, across: true);
  _ink(c, 'M-12 -38 Q-2 -37 9 -40', t.straw[1], .8);
  c.restore();
}

/// 3 cây tre thân cong, lá rủ thành chùm ở mỗi đốt.
void _grove(Canvas c, _Tone t) {
  final r = math.Random(21);
  final cane = [_mix(t.leaf[0], Colors.white, .35), t.leaf[0], t.leaf[2]];
  for (final (stem, w, joints) in const [
    ('M462 336 C452 200 430 90 316 34', 10.0, 9),
    ('M416 336 C414 240 388 160 296 142', 7.0, 8),
    ('M438 336 C434 190 384 70 232 78', 11.0, 11),
  ]) {
    final tip = _walk(_path(stem), 1).last;
    final nodes = [..._bamboo(c, stem, w, 1.6, joints, cane), tip];
    for (final (at, dir) in nodes.skip((joints * .42).ceil())) {
      for (var j = 0; j < 7; j++) {
        final spread = r.nextDouble();
        final angle = j < 5
            ? math.pi / 2 + (spread - .35) * 1.7
            : dir + (spread - .5) * .9;
        final color = t.leaf[r.nextInt(3)];
        _leaf(c, at, 24 + r.nextDouble() * 16, angle, color);
      }
    }
  }
}

// ---------------------------------------------------------------- ruộng lúa

/// Ruộng mạ non soi bóng nước (120 x 88), lặp ngang liền mạch.
void _ricePaddy(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 120, 88);
  final t = _Tone(dark);
  c.saveLayer(area, Paint());
  c.drawRect(area, _fill(t.water));
  final glint = _mix(t.hills[0], Colors.white, dark ? .2 : .8);
  // (y gốc lúa, khoảng cách, cao)
  for (final (i, (y, step, h)) in const [
    (28.0, 7.5, 7.0),
    (39.0, 10.0, 9.5),
    (52.0, 12.0, 13.0),
    (68.0, 15.0, 17.0),
    (87.0, 20.0, 21.0),
  ].indexed) {
    final n = 120 ~/ step;
    for (var x = i * 17.0 - 120; x < 120; x += 40) {
      final len = 9.0 + i * 3;
      _seg(c, x, y + 3, x + len, y + 3, glint.withValues(alpha: .5), 1);
    }
    for (var j = -1; j <= n + 1; j++) {
      final x = (j + (i.isEven ? 0 : .5)) * step;
      _seedling(c, t, Offset(x, y), h, j % n + i * 40);
    }
  }
  final fade = _tint(area, [
    _black(0),
    _black(dark ? .58 : .68),
    _black(dark ? .7 : .85),
  ]);
  c.drawRect(area, fade..blendMode = BlendMode.dstIn);
  c.restore();
}

/// 1 khóm mạ + bóng nước.
void _seedling(Canvas c, _Tone t, Offset at, double h, int seed) {
  final r = math.Random(seed);
  final glass = t.leaf[1].withValues(alpha: .2);
  for (final lean in const [-.28, -.13, .02, .14, .30]) {
    final a = lean + r.nextDouble() * .12 - .06;
    final len = h * (1 - a.abs() * .8) * (.85 + r.nextDouble() * .25);
    final foot = at.translate(a * h * .25, 0);
    _blade(c, foot, len, a * h, t.leaf[r.nextInt(3) == 0 ? 0 : 1]);
    _blade(c, foot.translate(0, 1), -len * .45, a * h * .5, glass);
  }
}
