import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';

/// Múa lân ngày Tết: đầu lân nhún nhảy theo nhịp trống, lân leo mai hoa thung
/// trước mái đình có Ông Địa cầm quạt, sào tre treo tràng pháo tép nổ giòn.
///
/// Đầu lân ([_head], [_jaw], [_ear], [_eyes]) dùng chung cho vật chính và 2 con
/// lân trong tranh; toạ độ theo khung 120 x 120, trục giữa mặt x = [_cx].
class MuaLanKit extends HolidayKit {
  const MuaLanKit();

  @override
  String get id => 'mualan';

  static final _drops = [
    for (final (i, color) in const [
      _red,
      Color(0xFFF0554A),
      Color(0xFFB3241D),
    ].indexed)
      KitDrop(
        const Size(16, 16),
        (c, dark) => _paperBit(c, color, i),
        weight: 2,
        flip: i < 2,
        min: .65,
        max: .95,
      ),
    KitDrop(
      const Size(20, 20),
      (c, dark) => _coin(c, Offset.zero, 8),
      weight: 2,
      min: .7,
      max: 1,
    ),
    KitDrop(const Size(20, 24), (c, dark) => _peachPetal(c), min: .5, max: .9),
  ];

  static final _hangs = [
    KitHang(
      const Size(24, 22),
      (c, dark) => _miniLantern(c),
      at: const [(0, 1, 1), (.5, -1, 1)],
      swing: .1,
    ),
    KitHang(
      const Size(16, 22),
      (c, dark) => _crackerBraid(c, 5, 5),
      at: const [(.25, -1, 1), (.75, -1, 1)],
      swing: .16,
    ),
    KitHang(
      const Size(14, 18),
      (c, dark) => _miniCoin(c),
      at: const [(.125, 0, 1), (.375, 0, 1), (.625, 0, 1), (.875, 0, 1)],
      swing: .2,
    ),
  ];

  static final _scenes = [
    KitScene(
      'dance',
      _danceSize,
      (c, dark) => _paintDance(c, dark: dark),
      x: .04,
      maxWidth: .62,
      lift: 20,
      darkAlpha: .7,
      lightAlpha: .76,
    ),
    KitScene(
      'crackers',
      _crackerSize,
      (c, dark) => _paintCrackerPole(c, dark: dark),
      x: 1,
      maxWidth: .42,
      front: true,
      darkAlpha: .84,
      lightAlpha: .92,
    ),
  ];

  static final _strip = KitStrip(
    _cloudSize,
    (c, dark) => _paintClouds(c, dark: dark),
    flow: 4,
  );

  @override
  List<KitDrop> get drops => _drops;
  @override
  List<KitHang> get hangs => _hangs;
  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;
  @override
  Color wireColor(bool dark) => _tone(dark, 0xFFB9822F, 0xFFC62828);
  @override
  double get wireWidth => 1.2;

  // ---------------------------------------------------------- vật chính

  @override
  void prop(Canvas c, double v, double k) {
    final beat = _burst(v), rest = 1 - beat;
    final step = _wave(v, _steps), late = _wave(v, _steps, -.11);
    final calm = _wave(v, 4);

    stampProp(c, 'mualan.body', 120, k, _heroBody);
    for (final d in const [1.0, -1.0]) {
      c.save();
      _flip(c, _cx, d < 0);
      c.translate(0, -4.5 * beat * math.max(0, d * step));
      _part(c, 'mualan.leg', 36, 32, k, _frontLeg);
      c.restore();
    }

    // Cả đầu nhún lên theo nhịp, nghiêng qua lại; lúc nghỉ chỉ thở nhẹ.
    c.save();
    c.translate(-1.4, -5 * beat * step.abs() + .7 * calm * rest);
    _turn(c, const Offset(_cx, 98), -.055 * beat * step + .012 * calm * rest);

    final open = .25 + .08 * calm * rest + .7 * beat * step.abs();
    _place(
      c,
      Offset(0, -5 + 10 * open),
      () => _part(c, 'mualan.jaw', 28, 72, k, (c) => _jaw(c, _redCoat)),
    );

    for (final d in const [1.0, -1.0]) {
      c.save();
      _flip(c, _cx, d < 0);
      _turn(c, const Offset(34, 42), .16 * beat * late.abs() + .03 * calm);
      _part(c, 'mualan.ear', 4, 40, k, (c) => _ear(c, _redCoat));
      c.restore();
    }
    _part(c, 'mualan.head', 12, 104, k, (c) => _head(c, _redCoat));
    final look = Offset(.9 + .9 * calm, -.6 - beat * .6);
    _eyes(c, _redCoat, lid: _blink(v), look: look);

    for (final d in const [-1.0, 1.0]) {
      final lag = Offset(
        late * 3 * beat + calm * .5,
        2.4 * beat * late.abs() - d * .5 * calm,
      );
      final at = _spring(c, d, lag) - const Offset(8, 8);
      _place(c, at, () => stampProp(c, 'mualan.pom', 16, k, _pom));
    }
    c.restore();
  }

  // ---------------------------------------------------------- bạn đồng hành

  @override
  double get companionWidth => 76;

  @override
  void companion(Canvas c, double v, double k) {
    final beat = _burst(v), calm = _wave(v, 4);
    stampProp(c, 'mualan.drum', 76, k, _drum);

    // Mặt trống rung: vòng sóng loe ra ngay sau mỗi nhịp gõ.
    final since = _steps * 2 * v % 1, wide = 12 + 34 * since;
    final ripple = _goldDeep.withValues(alpha: .7 * beat * (1 - since));
    _oval(c, _skinAt, wide, wide * _skinTilt, _line(ripple, 1));

    for (final d in const [1.0, -1.0]) {
      final up = beat * (1 - d * _wave(v, _steps, .25)) / 2;
      c.save();
      _flip(c, 38, d < 0);
      c.save();
      _turn(c, const Offset(9, 74), .05 * calm + .1 * beat * _wave(v, _steps));
      stampProp(c, 'mualan.sash', 24, k, _sash);
      c.restore();
      c.translate(0, -3 * up);
      _turn(c, const Offset(6, 34), -.55 * up - .04 * calm.abs() * (1 - beat));
      stampProp(c, 'mualan.stick', 44, k, _stick);
      c.restore();
    }
  }
}

// ============================================================
// MÀU + NHỊP
// ============================================================

const _red = Color(0xFFD93025);
const _redLight = Color(0xFFFF6A55);
const _redDeep = Color(0xFF9C1A17);
const _redDark = Color(0xFFB3241D);
const _gold = Color(0xFFFFB627);
const _goldLight = Color(0xFFFFE28A);
const _goldDeep = Color(0xFFC47A10);
const _ink = Color(0xFF3B0D10);
const _cream = Color(0xFFFFF3D0);

// Bộ 3 sắc: sáng, chính, tối.
const _goldTones = [_goldLight, _gold, _goldDeep];
const _redTones = [_redLight, _red, _redDeep];
const _tealTones = [Color(0xFF7BE0CF), Color(0xFF17A398), Color(0xFF0B6B68)];
const _furTones = [Color(0xFFFFFBF0), Color(0xFFFFF0D2), Color(0xFFF6DDB0)];

/// Màu 1 con lân: sọ, viền (môi, sừng, vân), điểm nhấn (mũi, mí mắt), vảy.
class _Coat {
  final List<Color> skull, trim, accent, scale;
  const _Coat(this.skull, this.trim, this.accent, this.scale);
}

const _redCoat = _Coat(_redTones, _goldTones, _tealTones, [
  _red,
  Color(0xFFC62A20),
]);
const _goldCoat = _Coat(
  [_goldLight, _gold, Color(0xFFE48A12)],
  _redTones,
  _redTones,
  [_gold, Color(0xFFF0A01E)],
);

/// Số bước nhún trong 1 vòng 12 s; mỗi bước 2 nhịp trống (trái, phải).
const _steps = 9;

double _wave(double v, int cycles, [double phase = 0]) =>
    math.sin(2 * math.pi * (cycles * v + phase));

double _smooth(double a, double b, double x) {
  final k = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

/// 0 = nghỉ, 1 = đang múa. Mỗi vòng có 2 đợt múa, xen giữa là lúc nghỉ.
double _burst(double v) =>
    _smooth(.06, .12, v) * (1 - _smooth(.36, .43, v)) +
    _smooth(.56, .62, v) * (1 - _smooth(.86, .93, v));

/// Độ khép mí mắt: 0 = mở to, 1 = nhắm. Có 1 lần chớp đôi lúc nghỉ.
double _blink(double v) {
  var lid = 0.0;
  for (final at in const [.04, .28, .465, .535, .8]) {
    lid = math.max(lid, 1 - ((v - at).abs() / .013).clamp(0.0, 1.0));
  }
  return lid;
}

// ============================================================
// NÉT DÙNG CHUNG
// ============================================================

/// Lật gương qua trục đứng x = [axis].
void _flip(Canvas c, double axis, bool on) {
  if (!on) return;
  c.translate(axis * 2, 0);
  c.scale(-1, 1);
}

/// Vẽ [body] với gốc toạ độ dời tới [at], xoay [turn], phóng [size].
void _place(
  Canvas c,
  Offset at,
  void Function() body, {
  double turn = 0,
  double size = 1,
}) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(turn);
  c.scale(size);
  body();
  c.restore();
}

/// Xoay quanh điểm [pivot].
void _turn(Canvas c, Offset pivot, double angle) {
  c.translate(pivot.dx, pivot.dy);
  c.rotate(angle);
  c.translate(-pivot.dx, -pivot.dy);
}

/// Vẽ [side] 2 lần: nguyên bản và lật gương qua x = [axis].
void _both(Canvas c, double axis, void Function() side) {
  for (final on in const [false, true]) {
    c.save();
    _flip(c, axis, on);
    side();
    c.restore();
  }
}

/// Như [stampProp] nhưng chỉ lấy dải dọc [x] → [x] + [width] của khung, cho
/// hình hẹp đỡ tốn diện tích dán.
void _part(
  Canvas c,
  String key,
  double x,
  double width,
  double k,
  void Function(Canvas) paint,
) {
  c.save();
  c.translate(x, 0);
  stampProp(c, key, width, k, (c) {
    c.translate(-x, 0);
    paint(c);
  });
  c.restore();
}

/// Đường vẽ theo cú pháp SVG rút gọn: M L Q C Z, toạ độ tuyệt đối.
Path _svg(String data) {
  final p = Path();
  for (final m in RegExp('([MLQCZ])([^MLQCZ]*)').allMatches(data)) {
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
      case 'Z':
        p.close();
    }
  }
  return p;
}

void _draw(Canvas c, String data, Paint paint) => c.drawPath(_svg(data), paint);

void _shape(Canvas c, String data, Color color) => _draw(c, data, _fill(color));

void _stroke(Canvas c, String data, Color color, double width) =>
    _draw(c, data, _line(color, width));

void _dot(Canvas c, double x, double y, double r, Color color) =>
    c.drawCircle(Offset(x, y), r, _fill(color));

/// Vector đơn vị theo góc [a].
Offset _ray(double a) => Offset(math.cos(a), math.sin(a));

/// Màu theo nền tối / nền sáng.
Color _tone(bool dark, int onDark, int onLight) =>
    Color(dark ? onDark : onLight);

Paint _fill(Color color) => Paint()..color = color;

Paint _line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width;

/// Khối tròn bắt sáng từ góc trái trên.
Paint _ball(Offset at, double r, List<Color> colors, [List<double>? stops]) =>
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.3, -.45),
        colors: colors,
        stops: stops,
      ).createShader(Rect.fromCircle(center: at, radius: r));

Paint _down(Rect box, List<Color> colors) => Paint()
  ..shader = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colors,
  ).createShader(box);

Paint _across(Rect box, List<Color> colors, [List<double>? stops]) =>
    Paint()
      ..shader = LinearGradient(colors: colors, stops: stops).createShader(box);

void _oval(Canvas c, Offset at, double w, double h, Paint paint) =>
    c.drawOval(Rect.fromCenter(center: at, width: w, height: h), paint);

void _shadow(Canvas c, double cx, double w) {
  final soft = blurPaint(Colors.black.withValues(alpha: .38), 2.5);
  _oval(c, Offset(cx, 117.5), w, 6, soft);
}

/// Nét viền nổi khối, [tones] = sáng, chính, tối.
void _ridge(Canvas c, Path path, double w, List<Color> tones) {
  c.drawPath(path, _line(tones[2], w));
  c.drawPath(path, _line(tones[1], w * .77));
  c.drawPath(path.shift(Offset(0, -w * .19)), _line(tones[0], w * .21));
}

/// Làm lớp đang vẽ tan dần theo chiều dọc: độ đậm [alphas] tại các mốc [stops].
void _fade(Canvas c, Rect area, List<double> alphas, List<double> stops) =>
    c.drawRect(
      area,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final a in alphas) Color.fromRGBO(0, 0, 0, a)],
          stops: stops,
        ).createShader(area),
    );

/// Chùm lông mọc dọc theo [along], chĩa về bên trái hướng đi (hoặc bên phải nếu
/// [flip]).
void _fur(
  Canvas c,
  Path along, {
  required double len,
  required double width,
  bool flip = false,
  int seed = 1,
  List<Color> tones = _furTones,
}) {
  final rnd = math.Random(seed);
  final edge = _line(_goldDeep.withValues(alpha: .38), width * .09);
  for (final m in along.computeMetrics()) {
    final n = math.max(1, (m.length / (width * .62)).round());
    for (var i = 0; i <= n; i++) {
      final t = m.getTangentForOffset(m.length * i / n)!;
      final h = len * (.78 + rnd.nextDouble() * .34), w = width;
      final x = (rnd.nextDouble() - .5) * w * .7;
      c.save();
      c.translate(t.position.dx, t.position.dy);
      c.rotate(-t.angle + (flip ? math.pi : 0));
      final tuft = Path()
        ..moveTo(-w * .5, len * .12)
        ..cubicTo(-w * .7, -h * .45, x - w * .2, -h * .8, x, -h)
        ..cubicTo(x + w * .3, -h * .7, w * .7, -h * .4, w * .5, 0)
        ..close();
      c.drawPath(tuft, _fill(tones[rnd.nextInt(tones.length)]));
      c.drawPath(tuft, edge);
      c.restore();
    }
  }
}

/// Đường xoắn ốc từ ngoài vào tâm.
Path _curl(Offset at, double r, double from, double turns, {bool cw = true}) {
  final p = Path();
  final n = (turns * 18).ceil();
  for (var i = 0; i <= n; i++) {
    final a = from + (cw ? 1 : -1) * turns * 2 * math.pi * i / n;
    final e = at + _ray(a) * r * (1 - .86 * i / n);
    i == 0 ? p.moveTo(e.dx, e.dy) : p.lineTo(e.dx, e.dy);
  }
  return p;
}

// ============================================================
// ĐẦU LÂN (khung 120 x 120)
// ============================================================

/// Trục giữa mặt lân.
const _cx = 64.0;
const _eyeY = 48.0, _eyeDx = 17.0, _eyeR = 11.0;

/// Tai bên trái: lá tai vểnh ngang, lòng tai khác màu, viền lông phía ngoài.
void _ear(Canvas c, _Coat coat) {
  _fur(c, _svg('M33 49 C25 47 19 43 15.5 36'), len: 4.6, width: 4, seed: 4);
  _draw(
    c,
    'M38 32 C31 22 20 20.5 13 26 C10.5 28.5 11.5 32 14 36 C19 45 27 51 35 51 Z',
    _ball(const Offset(28, 36), 20, [coat.skull[0], coat.skull[1]]),
  );
  _shape(
    c,
    'M38 35 C31 26 22.5 24.5 16.5 28.5 C15 31 16.5 34 18 37 C22 44 28 48 35 48.5 Z',
    coat.trim[1],
  );
  _shape(
    c,
    'M38 38 C32 31 26 29 21 31.5 C20.5 34 22 37 24 39.5 C27 43.5 30 45.5 35 46 Z',
    Color.lerp(coat.skull[0], coat.skull[1], .5)!,
  );
}

/// Hàm dưới + khoang miệng + lưỡi + chòm râu; trượt xuống khi há miệng.
void _jaw(Canvas c, _Coat coat) {
  final mouth = _svg('M40 56 C38 78 46 88 64 88 C82 88 90 78 88 56');
  final chin = _svg('M42 74 C46 85 54 89 64 89 C74 89 82 85 86 74');
  const pink = [Color(0xFFFFA2A2), Color(0xFFEF5A68)];
  _fur(c, chin, len: 11, width: 5.4, seed: 8, flip: true);
  c.drawPath(mouth, _fill(_ink));
  c.save();
  c.clipPath(mouth);
  _oval(
    c,
    const Offset(_cx, 87),
    32,
    19,
    _ball(const Offset(_cx, 84), 16, pink),
  );
  _stroke(c, 'M64 80 L64 87', const Color(0xFFC93A4C), .9);
  c.restore();
  _ridge(c, chin, 4.3, coat.trim);
}

void _head(Canvas c, _Coat coat) {
  // bờm lông trắng 2 bên má
  _both(c, _cx, () {
    final cheek = _svg('M98 40 C102 54 100 68 88 75');
    _fur(c, cheek, len: 11.5, width: 6, seed: 11);
  });
  final skull = _svg(
    'M30 66 C21 40 39 22 64 22 C89 22 107 40 98 66 C88 82 40 82 30 66 Z',
  );
  const lit = [0.0, .5, 1.0];
  c.drawPath(skull, _ball(const Offset(_cx, 50), 46, coat.skull, lit));
  // vân toả từ gốc sừng
  c.save();
  c.clipPath(skull);
  _both(c, _cx, () {
    _stroke(c, 'M68 20 Q76 21 85 31', coat.trim[1], 2);
    _stroke(c, 'M68 20 Q82 21 91 34', coat.trim[1], 1.5);
  });
  c.restore();
  _horn(c, coat);
  _mirror(c, const Offset(_cx, 34));
  _both(c, _cx, () => _eyeSocket(c, coat));
  _snout(c, coat);
  _both(c, _cx, () => _cheek(c, coat));
}

/// Sừng cong 1 chiếc quấn đai, gốc sừng viền lông.
void _horn(Canvas c, _Coat coat) {
  final horn = _svg('M55 30 C53 20 56 10 69 6 C66.6 12 70 21 73 30 Z');
  c.drawPath(horn, _across(horn.getBounds(), coat.trim));
  c.save();
  c.clipPath(horn);
  for (final (y, w) in const [(13.6, 1.2), (18.6, 1.6), (24.2, 2.0)]) {
    _stroke(c, 'M52 ${y + 1} Q62 ${y + 3.6} 74 ${y - 2}', coat.skull[1], w);
  }
  c.restore();
  _fur(c, _svg('M53.5 30 Q64 26.5 74.5 30'), len: 5.5, width: 4, seed: 3);
}

/// Gương tròn giữa trán, khung vàng cánh hoa.
void _mirror(Canvas c, Offset at) {
  const glass = [Colors.white, Color(0xFFBFE6F5), Color(0xFF6FB2D2)];
  for (var i = 0; i < 10; i++) {
    final petal = _fill(i.isEven ? _gold : _goldLight);
    c.drawCircle(at + _ray(i * math.pi / 5) * 6.4, 2.1, petal);
  }
  c.drawCircle(at, 6.2, _fill(_goldDeep));
  c.drawCircle(at, 5, _ball(at, 6, glass));
  _stroke(c, 'M61.6 34.6 L64.6 31.6', Colors.white, 1.3);
}

/// Hốc mắt phải: vành lông, vành màu, tròng trắng. Con ngươi + mí ở [_eyes].
void _eyeSocket(Canvas c, _Coat coat) {
  const at = Offset(_cx + _eyeDx, _eyeY);
  const white = [Colors.white, Color(0xFFFFFDF6), Color(0xFFF1E6D4)];
  final ring = Rect.fromCircle(center: at, radius: _eyeR + .6);
  _fur(c, Path()..addArc(ring, 3.5, 3.4), len: 5, width: 3.8, seed: 6);
  c.drawCircle(at, _eyeR + 1.8, _fill(coat.trim[2]));
  c.drawCircle(at, _eyeR + 1.2, _fill(coat.trim[1]));
  c.drawCircle(at, _eyeR, _ball(at, 14, white));
}

/// Má phải ửng hồng, khoé môi cuộn thành vân xoáy.
void _cheek(Canvas c, _Coat coat) {
  const at = Offset(_cx + 32.5, 61.5);
  final curl = _curl(at, 4.6, math.pi / 2, 1.5, cw: false);
  c.drawCircle(at, 5.4, _fill(const Color(0xFFFF8C74)));
  c.drawPath(curl, _line(coat.trim[2], 2.6));
  c.drawPath(curl, _line(coat.trim[0], 1.6));
}

/// Răng, ria lông, môi trên cong như cười và mũi.
void _snout(Canvas c, _Coat coat) {
  final lip = _svg('M33 63 C42 81 86 81 95 63');
  final m = lip.computeMetrics().first;
  for (var i = 0; i < 7; i++) {
    final t = m.getTangentForOffset(m.length * (.255 + .49 * i / 6))!;
    final tooth = _fill(i.isEven ? Colors.white : const Color(0xFFF7F0E0));
    _place(c, t.position, turn: -t.angle, () {
      _draw(c, 'M-2.7 0 L-2.7 4 Q-2.7 6 0 6 Q2.7 6 2.7 4 L2.7 0 Z', tooth);
    });
  }
  _fur(c, lip, len: 6.5, width: 4.6, seed: 14);
  _ridge(c, lip, 4.3, coat.trim);

  _draw(
    c,
    'M64 54 C71 54 77 59 76 64 C75 69 69 69.5 64 69.5 '
    'C59 69.5 53 69 52 64 C51 59 57 54 64 54 Z',
    _ball(const Offset(_cx, 61), 13, coat.accent, const [0, .55, 1]),
  );
  final nostril = _fill(Color.lerp(coat.accent[2], Colors.black, .45)!);
  _both(c, _cx, () => _oval(c, const Offset(69.6, 65), 4, 2.8, nostril));
  _oval(c, const Offset(60, 57.6), 7, 2.6, _fill(Colors.white70));
}

/// Con ngươi nhìn theo [look] và 2 mí mắt khép theo [lid] (0 mở → 1 nhắm).
void _eyes(Canvas c, _Coat coat, {required double lid, required Offset look}) {
  // mí trên hạ xuống, mí dưới nhích lên, gặp nhau thành nét cười cong xuống
  final top = _eyeR * (-.84 + 1.29 * lid), low = _eyeR * (1 - .55 * lid);
  for (final d in const [-1.0, 1.0]) {
    final at = Offset(_cx + d * _eyeDx, _eyeY);
    var gaze = Offset(-d * 1.6, .9) + look;
    if (gaze.distance > 3.6) gaze *= 3.6 / gaze.distance;
    final pupil = at + gaze;
    c.drawCircle(pupil, 7.2, _fill(const Color(0xFF8A4B12)));
    c.drawCircle(pupil, 6, _fill(const Color(0xFF1B1210)));
    c.drawCircle(pupil + const Offset(-2.2, -2.4), 2.3, _fill(Colors.white));
    c.drawCircle(pupil + const Offset(2.2, 2), .9, _fill(Colors.white70));

    if (lid > 0) c.drawPath(_lid(at, low, up: false), _fill(coat.accent[2]));
    c.drawPath(_lid(at, top, up: true), _fill(coat.accent[1]));
    final edge = _lidEdge(at, top);
    final sweep = top > 0 ? math.pi : -math.pi;
    if (lid < .5) {
      c.drawArc(edge, 0, sweep, false, _line(coat.trim[0], 1.7));
      continue;
    }
    final fold = Rect.fromCircle(center: at, radius: _eyeR * .65);
    c.drawArc(fold, 3.7, 2, false, _line(coat.accent[0], 1.4));
    c.drawArc(edge, 0, sweep, false, _line(_ink, 1.8));
    final lashes = Path();
    for (final a in const [.15, .5, .85]) {
      final root = at + Offset(d * math.cos(a) * _eyeR, math.sin(a) * top);
      final tip = root + Offset(d * (2.6 - a), 1.2 + a * 1.6);
      lashes
        ..moveTo(root.dx, root.dy)
        ..lineTo(tip.dx, tip.dy);
    }
    c.drawPath(lashes, _line(_ink, 1.3));
  }
}

/// Bầu dục chứa mép mí mắt, [edge] = độ cao đáy cung so với tâm mắt.
Rect _lidEdge(Offset at, double edge) =>
    Rect.fromCenter(center: at, width: _eyeR * 2, height: edge.abs() * 2);

/// Mí trên ([up]) hoặc mí dưới: từ vành mắt tới mép cong [edge].
Path _lid(Offset at, double edge, {required bool up}) => Path()
  ..arcTo(
    Rect.fromCircle(center: at, radius: _eyeR + .3),
    math.pi,
    up ? math.pi : -math.pi,
    true,
  )
  ..arcTo(_lidEdge(at, edge), 0, edge > 0 ? math.pi : -math.pi, false)
  ..close();

/// Lò xo nối trán với quả bông bên [d]; trả về chỗ gắn quả bông.
Offset _spring(Canvas c, double d, Offset lag) {
  final from = Offset(_cx + d * 14, 28), end = Offset(_cx + d * 25, 14) + lag;
  const n = 5;
  final step = (end - from) / (n * 1.0);
  final bend = Offset(-step.dy, step.dx) / step.distance * 3.4;
  final coil = Path()..moveTo(from.dx, from.dy);
  for (var i = 0; i < n; i++) {
    final mid = from + step * (i + .5) + bend * (i.isEven ? 1 : -1);
    final to = from + step * (i + 1.0);
    coil.quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy);
  }
  c.drawPath(coil, _line(_goldDeep, 1.2));
  return end;
}

/// Quả bông xù đỏ vàng (khung 16 x 16 ở góc trái trên).
void _pom(Canvas c) {
  const at = Offset(8, 8), tones = [_redLight, _gold, _cream, _red];
  for (final (r, len, seed) in const [(3.6, 2.9, 5), (2.0, 2.6, 9)]) {
    final ring = Path()..addOval(Rect.fromCircle(center: at, radius: r));
    _fur(c, ring, len: len, width: 2.8, seed: seed, tones: tones);
  }
  c.drawCircle(at, 2.6, _ball(at, 3.4, const [_cream, _gold, _redLight]));
}

/// Đầu lân hoàn chỉnh, đứng yên, dùng trong tranh; gốc toạ độ = giữa mặt.
void _stillHead(
  Canvas c,
  _Coat coat, {
  required double open,
  required Offset look,
}) {
  c.save();
  c.translate(-_cx, -56);
  _place(c, Offset(0, -5 + 10 * open), () => _jaw(c, coat));
  _both(c, _cx, () => _ear(c, coat));
  _head(c, coat);
  _eyes(c, coat, lid: 0, look: look);
  for (final d in const [-1.0, 1.0]) {
    final at = _spring(c, d, Offset.zero) - const Offset(8, 8);
    _place(c, at, () => _pom(c));
  }
  c.restore();
}

// ============================================================
// MÌNH LÂN + CHÂN NGƯỜI MÚA
// ============================================================

/// Vảy vải kim tuyến xếp lớp phủ kín [shape].
void _scales(Canvas c, Path shape, double r, _Coat coat, double stitch) {
  final box = shape.getBounds();
  final line = _line(coat.trim[1].withValues(alpha: stitch), r * .16);
  c.save();
  c.clipPath(shape);
  var row = 0;
  for (var y = box.bottom + r; y > box.top - r; y -= r * .82, row++) {
    final tone = _fill(coat.scale[row % 2]);
    final x0 = box.left - (row.isEven ? 0 : r);
    for (var x = x0; x < box.right + r; x += r * 2) {
      c.drawCircle(Offset(x, y), r, tone);
      c.drawCircle(Offset(x, y), r * .93, line);
    }
  }
  c.restore();
}

/// Tấm vải mình lân: vảy, nếp gấp, lông dọc sống lưng và gấu vải. [stitch] =
/// độ đậm chỉ viền vảy.
void _cloth(
  Canvas c,
  _Coat coat, {
  required String body,
  required String spine,
  required String hem,
  required double r,
  double stitch = .4,
  String folds = 'M0 0',
}) {
  final shape = _svg(body), edge = _svg(hem);
  final shade = Color.lerp(coat.skull[2], _ink, .35)!;
  _fur(c, _svg(spine), len: r * 1.5, width: r * .95, seed: 21);
  _scales(c, shape, r, coat, stitch);
  c.drawPath(
    shape,
    _down(shape.getBounds(), [
      Colors.white.withValues(alpha: .18),
      Colors.transparent,
      shade.withValues(alpha: .4),
    ]),
  );
  c.save();
  c.clipPath(shape);
  _stroke(c, folds, shade.withValues(alpha: .3), r * .5);
  c.restore();
  _fur(c, edge, len: r * 1.7, width: r, seed: 22, flip: true);
  c.drawPath(edge, _line(coat.trim[1], r * .4));
}

/// Chân mặc quần đỏ viền lông, đi giày vải vàng, gấp theo [joints] (hông → cổ
/// chân). [toe] = 1 mũi giày sang phải, -1 sang trái; [tilt] = chúc mũi giày;
/// [far] = chân ở phía xa, tối hơn và chỉ còn vòng lông cổ chân.
void _leg(
  Canvas c,
  List<Offset> joints,
  double w, {
  double toe = 1,
  double tilt = 0,
  bool far = false,
}) {
  final path = Path()..addPolygon(joints, false);
  c.drawPath(path, _line(_redDeep, w));
  final cloth = _line(far ? _redDark : _red, w * .82);
  c.drawPath(path.shift(Offset(-w * .06, -w * .04)), cloth);
  if (!far) {
    final light = _line(_redLight.withValues(alpha: .6), w * .16);
    c.drawPath(path.shift(Offset(-w * .2, 0)), light);
  }
  final foot = joints.last;
  c.save();
  c.translate(foot.dx, foot.dy);
  c.rotate(tilt);
  c.scale(toe * w, w);
  final shoe = far ? const Color(0xFFE79A17) : _gold;
  _shape(c, 'M-.5 -.1 L.4 -.1 Q1.15 .1 1.1 .5 L-.55 .5 Z', shoe);
  _stroke(c, 'M-.5 .5 L1.05 .5', _cream, .14);
  c.restore();

  final shin = foot - joints[joints.length - 2];
  final dir = shin / shin.distance;
  final side = Offset(-dir.dy, dir.dx) * w * .54;
  for (final back in far ? const [.05] : const [.62, .05]) {
    final ring = Path()
      ..addPolygon([
        foot - dir * w * back + side,
        foot - dir * w * back - side,
      ], false);
    _fur(c, ring, len: w * .5, width: w * .34, seed: 31);
  }
}

/// Đuôi lông xù.
void _tail(Canvas c, Offset at, double angle) => _place(c, at, turn: angle, () {
  _fur(c, _svg('M-7 3 C-8 -5 8 -5 7 3'), len: 25, width: 7, seed: 18);
});

/// Phần đứng yên của vật chính: bóng, mình lân và chân người múa sau.
void _heroBody(Canvas c) {
  _shadow(c, 56, 100);
  _leg(c, const [Offset(13, 96), Offset(13, 113)], 8, far: true);
  _leg(c, const [Offset(28, 96), Offset(28, 113)], 8, far: true);
  _cloth(
    c,
    _redCoat,
    body:
        'M44 42 C25 40 11 54 9.5 76 C8.5 88 9.5 96 10.5 103 '
        'Q30 109 60 102 L62 60 Z',
    spine: 'M9.5 80 C10.5 56 23 42 42 42',
    hem: 'M10.5 102 Q30 108 58 102',
    r: 4.6,
    stitch: .75,
  );
}

/// Chân trước bên trái của vật chính.
void _frontLeg(Canvas c) =>
    _leg(c, const [Offset(54, 84), Offset(51.5, 112)], 11, toe: -1);

// ============================================================
// TRỐNG LÂN (khung 76 x 120)
// ============================================================

/// Tâm mặt da và độ dẹt phối cảnh chung của mọi vòng trên mặt trống.
const _skinAt = Offset(38, 59.6), _skinTilt = .27;

void _drum(Canvas c) {
  _shadow(c, 38, 66);
  // giá gỗ
  const wood = Color(0xFF8A4B24), light = Color(0xFFC07B44);
  _both(c, 38, () {
    _stroke(c, 'M13 92 L8 116', wood, 5);
    _stroke(c, 'M12 92 L7 116', light, 1.2);
  });
  _stroke(c, 'M10 110 L66 110', wood, 4);
  _stroke(c, 'M10 109 L66 109', light, 1);

  final barrel = _svg(
    'M10 61 C4 74 5 90 13 101 Q38 111 63 101 C71 90 72 74 66 61 Z',
  );
  const lacquer = [_red, _redLight, _red, Color(0xFF7E1213)];
  const lit = [0.0, .28, .58, 1.0];
  c.drawPath(barrel, _across(barrel.getBounds(), lacquer, lit));
  // đai vàng + đinh tán ôm theo thân trống
  for (final belt in const ['M8.5 66 Q38 84 67.5 66', 'M10 96 Q38 112 66 96']) {
    final band = _svg(belt), m = band.computeMetrics().first;
    c.save();
    c.clipPath(barrel);
    c.drawPath(band, _line(_goldDeep, 5));
    c.drawPath(band, _line(_gold, 3.8));
    c.restore();
    for (var i = 0; i < 13; i++) {
      final t = m.getTangentForOffset(m.length * (.04 + .92 * i / 12))!;
      c.drawCircle(t.position, 1.25, _fill(_cream));
      c.drawCircle(t.position, 1.25, _line(_goldDeep, .4));
    }
  }
  paintBloom(c, const Offset(38, 90), 8, 0, Bloom.mai);

  // vành đinh + mặt da
  _oval(c, const Offset(38, 60), 60, 19, _fill(_goldDeep));
  _oval(c, const Offset(38, 59.4), 58.5, 17.6, _fill(_gold));
  for (var i = 0; i < 26; i++) {
    final e = _ray(i * math.pi / 13);
    _dot(c, _skinAt.dx + e.dx * 27.6, _skinAt.dy + e.dy * 7.8, .8, _cream);
  }
  final skin = Rect.fromCenter(
    center: _skinAt,
    width: 52,
    height: 52 * _skinTilt,
  );
  c.drawOval(skin, _down(skin, const [Color(0xFFE8CFA0), Color(0xFFFFF4DC)]));
  final ring = _line(const Color(0x73D9B67C), .8);
  _oval(c, _skinAt, 38, 38 * _skinTilt, ring);
}

/// Nơ + tua lụa vàng buộc bên hông trống.
void _sash(Canvas c) {
  for (final tail in const [
    'M9 74 C6.6 82 3.2 88 6.6 98 L10 96 C6.7 88 8.6 82 10.5 74 Z',
    'M9 74 C11.2 82 14.3 88 11.2 103 L14.6 101 C16.8 88 13.2 82 10.5 74 Z',
  ]) {
    final silk = _svg(tail);
    c.drawPath(silk, _down(silk.getBounds(), const [_goldLight, _gold]));
  }
  _shape(c, 'M9 74 C6 68 1 68 1.6 73 C2 78 6 78 9 74', _gold);
  _shape(c, 'M9 74 C12 68 17 68 16.4 73 C16 78 12 78 9 74', _goldLight);
  _dot(c, 9, 74, 2.2, _goldDeep);
}

/// Dùi trống bên trái, chuôi buộc lụa đỏ.
void _stick(Canvas c) {
  const wood = Color(0xFF7A3F1C);
  _stroke(c, 'M6 34 L29 57', wood, 3.6);
  _stroke(c, 'M6 34 L29 57', const Color(0xFFD79A5B), 2.2);
  _dot(c, 29, 57, 2.9, wood);
  _dot(c, 29, 57, 2.2, const Color(0xFFE9B77C));
  _stroke(c, 'M8 36 Q5 40 4 48 M8 36 Q9.5 40 8.5 50', _red, 2);
  _stroke(c, 'M6 34 L10 38', _red, 4.4);
}

// ============================================================
// HẠT RƠI + ĐỒ TREO DÂY
// ============================================================

/// Mẩu xác pháo: giấy đỏ xé nham nhở, 1 góc gập lộ mặt trong màu kem.
void _paperBit(Canvas c, Color color, int seed) {
  final rnd = math.Random(40 + seed);
  final rim = [
    for (var i = 0; i < 12; i++)
      _ray(i * math.pi / 6 + .5).scale(6.8, 6) *
          (const [1.0, .72, .86][i % 3] * (.88 + rnd.nextDouble() * .2)),
  ];
  Path part(Iterable<Offset> points) => Path()..addPolygon([...points], true);
  c.drawPath(part(rim.skip(1)), _fill(color));
  c.drawPath(
    part(rim.sublist(1, 6)),
    _fill(Colors.white.withValues(alpha: .2)),
  );
  final inner = (rim[1] + rim[11]) - rim[0] * .7;
  c.drawPath(part([rim[1], inner, rim[11]]), _fill(const Color(0xFFFFE3CC)));
}

/// Đồng tiền vàng lỗ vuông.
void _coin(Canvas c, Offset at, double r) {
  final hole = Rect.fromCenter(center: at, width: r * .56, height: r * .56);
  c.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: at, radius: r))
      ..addRect(hole),
    _ball(at, r * 1.15, _goldTones, const [0, .55, 1]),
  );
  c.drawCircle(at, r * .8, _line(_goldDeep.withValues(alpha: .8), r * .1));
  c.drawCircle(at, r * .94, _line(_goldLight, r * .1));
  c.drawRect(hole.inflate(r * .06), _line(_goldDeep, r * .11));
}

void _peachPetal(Canvas c) {
  const box = Rect.fromLTWH(-8, -11, 16, 11);
  c.translate(0, 5.5);
  c.drawPath(petalPath(11), _down(box, Bloom.dao.petal.reversed.toList()));
}

void _tassel(Canvas c, Offset at, double len, double w) {
  for (var i = -1; i <= 1; i++) {
    c.drawLine(at, at + Offset(i * w * .5, len), _line(_gold, w * .42));
  }
  c.drawCircle(at, w * .55, _fill(_goldLight));
}

/// Đèn lồng tròn đỏ viền vàng có quầng sáng; [top] = chỗ treo, [r] = bán kính.
void _lantern(Canvas c, Offset top, double r) {
  final at = top + Offset(0, r * 1.45), h = r * 1.72;
  final glow = blurPaint(_redLight.withValues(alpha: .32), r * .4);
  c.drawCircle(at, r * 1.4, glow);
  c.drawLine(top, at, _line(_goldDeep, r * .15));
  const silk = [Color(0xFFFFA06B), _red, Color(0xFFA81B18)];
  _oval(c, at, r * 2.1, h, _ball(at, r * 1.15, silk, const [0, .6, 1]));
  for (final w in const [.65, 1.45]) {
    _oval(c, at, r * w, h, _line(_gold.withValues(alpha: .75), r * .1));
  }
  for (final d in const [-1.0, 1.0]) {
    final cap = at + Offset(0, d * h / 2);
    final box = Rect.fromCenter(center: cap, width: r * .9, height: r * .28);
    c.drawRect(box, _fill(_gold));
  }
  _tassel(c, at + Offset(0, h / 2 + r * .22), r * .6, r * .32);
}

void _miniLantern(Canvas c) => _lantern(c, Offset.zero, 5.9);

void _miniCoin(Canvas c) {
  _stroke(c, 'M0 0 L0 3', _red, 1);
  _coin(c, const Offset(0, 7), 4.6);
  _tassel(c, const Offset(0, 12.2), 3.6, 1.6);
}

/// Tràng pháo tép [rows] tầng, mỗi viên dài [len]: lớp trong tối, lớp ngoài
/// xoè 2 bên, tầng trên gối tầng dưới, đầu dây chụp chóp vàng thắt nơ đỏ. Gốc
/// toạ độ = chỗ treo.
void _crackerBraid(Canvas c, int rows, double len) {
  const inner = [_redDark, _redDeep, Color(0xFF7E1213)];
  const outer = [Color(0xFFFF7A62), _red, _redDeep];
  final rnd = math.Random(9);
  double y(double row) => len * (.75 + .575 * row);
  c.drawLine(Offset.zero, Offset(0, y(rows + .4)), _line(_goldDeep, len * .1));
  for (final back in const [true, false]) {
    for (var i = rows - 1; i >= 0; i--) {
      for (final d in const [-1.0, 1.0]) {
        c.save();
        c.translate(d * len * .06, y(back ? i + .5 : i * 1.0));
        c.rotate(-d * ((back ? .3 : .72) + (rnd.nextDouble() - .5) * .16));
        _cracker(c, len * (back ? .8 : 1), len * .42, back ? inner : outer);
        c.restore();
      }
    }
  }
  _place(c, Offset.zero, size: len / 20, () {
    final cap = _svg('M-10 21 Q0 25 10 21 L5.5 7 Q0 5 -5.5 7 Z');
    c.drawPath(cap, _across(cap.getBounds(), _goldTones));
    _stroke(c, 'M-8.6 17.6 Q0 21 8.6 17.6', _red, 2.4);
    _shape(c, 'M0 5 C-5 -2 -13 -1 -11 5 C-10 10 -4 9 0 5', _red);
    _shape(c, 'M0 5 C5 -2 13 -1 11 5 C10 10 4 9 0 5', _redLight);
    _dot(c, 0, 5, 2.8, _gold);
  });
}

/// 1 viên pháo dài [len], ngòi ở gốc toạ độ, chĩa xuống.
void _cracker(Canvas c, double len, double w, List<Color> tones) {
  final tube = Rect.fromLTWH(-w / 2, 0, w, len);
  final skin = RRect.fromRectAndRadius(tube, Radius.circular(w * .25));
  c.drawRRect(skin, _across(tube, tones));
  for (final y in const [.1, .78]) {
    c.drawRect(Rect.fromLTWH(-w / 2, len * y, w, len * .13), _fill(_gold));
  }
}

// ============================================================
// TRANH TRÁI: LÂN LEO MAI HOA THUNG TRƯỚC MÁI ĐÌNH
// ============================================================

const _danceSize = Size(820, 300);

void _paintDance(Canvas c, {required bool dark}) {
  final area = Offset.zero & _danceSize;
  c.saveLayer(area, Paint());
  final glow = Rect.fromCircle(center: const Offset(440, 124), radius: 124);
  final warm = _gold.withValues(alpha: dark ? .15 : .2);
  c.drawOval(
    glow,
    Paint()
      ..shader = RadialGradient(
        colors: [warm, _gold.withValues(alpha: 0)],
      ).createShader(glow),
  );
  _place(c, const Offset(142, 138), size: .78, () => _communalHouse(c, dark));
  // sương mỏng
  final mist = blurPaint(_tone(dark, 0x8C3A2A33, 0xCCFFFFFF), 12);
  for (final (x, w) in const [(150.0, 300.0), (420.0, 380.0), (690.0, 260.0)]) {
    _oval(c, Offset(x, 268), w, 32, mist);
  }
  _poles(c, dark);
  _place(c, const Offset(433, 285), () => paintEarthGod(c));
  paintLeapingLion(c);
  c.save();
  _flip(c, 685, true);
  _groundLion(c);
  c.restore();
  for (final (x, y, r) in const [
    (378.0, 26.0, 4.0),
    (582.0, 40.0, 7.0),
    (598.0, 92.0, 4.0),
    (330.0, 74.0, 5.0),
    (668.0, 118.0, 5.0),
    (756.0, 138.0, 3.6),
  ]) {
    _sparkle(c, Offset(x, y), r, dark ? _goldLight : _gold);
  }
  _fade(c, area, const [1, 1, 0], const [0, .93, 1]);
  c.restore();
}

/// Ngôi sao 4 cánh lấp lánh.
void _sparkle(Canvas c, Offset at, double r, Color color) {
  final p = Path()..moveTo(at.dx, at.dy - r);
  for (final e in [Offset(r, 0), Offset(0, r), Offset(-r, 0), Offset(0, -r)]) {
    p.quadraticBezierTo(at.dx, at.dy, at.dx + e.dx, at.dy + e.dy);
  }
  c.drawPath(p, _fill(color));
}

/// Đình làng 5 gian: mái ngói xoè rộng, đầu đao uốn cong, lưỡng long chầu
/// nguyệt trên nóc, đèn lồng dưới hiên. Gốc toạ độ = giữa bờ nóc.
void _communalHouse(Canvas c, bool dark) {
  final roofTop = _tone(dark, 0xFF8A4236, 0xFFC0634A);
  final roofLow = _tone(dark, 0xFF4A2226, 0xFFE29E80);
  final trim = _tone(dark, 0xFFB98A45, 0xFFC98B32);
  final wood = _fill(_tone(dark, 0xFF57302A, 0xFFB9765A));
  final door = _fill(_tone(dark, 0x52E8A33D, 0xFFFFDC93));

  const wall = Rect.fromLTRB(-118, 86, 118, 210);
  c.drawRect(wall, _fill(_tone(dark, 0xFF2A181C, 0xFFF2CDB4)));
  for (var i = 0; i < 6; i++) {
    final x = -112.0 + i * 44.8;
    c.drawRect(Rect.fromLTWH(x - 3.5, 86, 7, 124), wood);
    for (var j = 0; i < 5 && j < 3; j++) {
      c.drawRect(Rect.fromLTWH(x + 8 + j * 10, 106, 8, 104), door);
    }
  }

  const eave = 'M-168 68 Q-130 92 -106 92 Q0 100 106 92 Q130 92 168 68';
  final roof = _svg(
    '$eave C122 74 92 46 76 0 Q0 12 -76 0 C-92 46 -122 74 -168 68 Z',
  );
  c.drawPath(roof, _down(roof.getBounds(), [roofTop, roofLow]));
  c.save();
  c.clipPath(roof);
  final column = _line(roofLow.withValues(alpha: .7), 1.3);
  for (var i = -13; i <= 13; i++) {
    _draw(c, 'M${i * 6} 0 Q${i * 7.4} 48 ${i * 12.6} 98', column);
  }
  final course = _line(roofTop.withValues(alpha: .6), 1);
  for (var y = 18; y < 92; y += 11) {
    _draw(c, 'M-170 ${y - 14} Q0 ${y + 14} 170 ${y - 14}', course);
  }
  c.restore();
  _stroke(c, eave, trim, 2.4);

  // bờ nóc, mặt nguyệt toả lửa đặt trên bệ
  _stroke(c, 'M-86 -9 Q-84 1 -72 1 Q0 12 72 1 Q84 1 86 -9', trim, 5);
  _shape(c, 'M-11 7 Q-6 1 0 1 Q6 1 11 7 Z', trim);
  _shape(c, 'M-6 -3 Q-5 -10 0 -15 Q5 -10 6 -3 Z', trim);
  _dot(c, 0, -.5, 6, trim);
  _dot(c, 0, -.5, 3.6, _tone(dark, 0xFFE9C06A, 0xFFFFE7A8));
  _both(c, 0, () {
    // rồng uốn khúc, bờ chảy cong thành đầu đao, đèn lồng
    _stroke(c, 'M15 -4 Q19 -9 23 -3 Q27 5 33 0 Q38 -6 44 -1', trim, 2.6);
    _stroke(c, 'M76 2 C92 46 122 74 164 69 Q180 65 177 51', trim, 3.2);
    c.drawPath(
      _curl(const Offset(173, 51), 4, 0, 1, cw: false),
      _line(trim, 2),
    );
    _lantern(c, const Offset(44.8, 95), 8.4);
    _lantern(c, const Offset(89.6, 95), 8.4);
  });
}

/// Mai hoa thung: cột sơn đỏ khoanh vàng, đầu cột là đĩa tròn.
void _poles(Canvas c, bool dark) {
  final brace = _line(_tone(dark, 0xFF6B5550, 0xFFCBB0A5), 2);
  _draw(c, 'M306 232 L350 262 M306 262 L350 232', brace);
  _draw(c, 'M516 232 L562 262 M516 262 L562 232', brace);
  for (final top in const [
    Offset(306, 200),
    Offset(350, 176),
    Offset(516, 154),
    Offset(562, 172),
  ]) {
    final stem = Rect.fromLTRB(top.dx - 4.5, top.dy, top.dx + 4.5, 300);
    c.drawRect(stem, _across(stem, _redTones));
    for (var y = top.dy + 18; y < 300; y += 26) {
      c.drawRect(Rect.fromLTWH(stem.left, y, 9, 5), _fill(_gold));
    }
    _oval(c, top + const Offset(0, 4), 34, 9, _fill(_goldDeep));
    _oval(c, top, 34, 9, _fill(_redLight));
    _oval(c, top, 34, 9, _line(_gold, 1.4));
  }
}

/// Lân đỏ tung mình qua khoảng trống giữa 2 cụm cột: người sau vừa đạp cột,
/// người trước vươn chân đón đĩa bên kia.
void paintLeapingLion(Canvas c) {
  _tail(c, const Offset(362, 96), -.9);
  const back = [Offset(400, 100), Offset(416, 128), Offset(400, 150)];
  const front = [Offset(462, 98), Offset(480, 126), Offset(462, 144)];
  _leg(c, back, 12, tilt: .6, far: true);
  _leg(c, front, 12, tilt: .5, far: true);
  const push = [Offset(386, 100), Offset(380, 134), Offset(354, 160)];
  const land = [Offset(476, 98), Offset(500, 112), Offset(510, 134)];
  _leg(c, push, 13, tilt: .75);
  _leg(c, land, 13, tilt: -.05);
  _cloth(
    c,
    _redCoat,
    body:
        'M360 114 C350 82 370 54 396 57 C420 60 430 82 450 76 '
        'C462 72 468 62 480 58 L506 60 L506 110 C486 120 466 116 450 106 '
        'C436 98 424 100 412 110 C398 122 376 124 360 114 Z',
    spine: 'M358 108 C352 80 370 54 396 57 C420 60 430 82 450 76 L480 58',
    hem: 'M360 114 C376 124 398 122 412 110 C424 100 436 98 450 106 L496 114',
    folds:
        'M422 74 Q414 92 418 104 M440 80 Q438 92 444 102 M404 62 Q396 86 404 112',
    r: 6.6,
  );
  _place(c, const Offset(504, 72), turn: .1, size: .92, () {
    _stillHead(c, _redCoat, open: .9, look: const Offset(1.8, 1.4));
  });
}

/// Lân vàng dưới đất chúi mình lấy đà, ngước nhìn bạn diễn (vẽ quay phải, đặt
/// vào tranh thì lật).
void _groundLion(Canvas c) {
  _tail(c, const Offset(604, 222), -.9);
  _leg(c, const [Offset(642, 232), Offset(648, 279)], 12, far: true);
  _leg(c, const [Offset(722, 238), Offset(730, 279)], 12, far: true);
  _leg(c, const [Offset(618, 232), Offset(612, 280)], 13);
  _leg(c, const [Offset(694, 238), Offset(690, 280)], 13);
  _cloth(
    c,
    _goldCoat,
    body:
        'M600 240 C592 204 610 180 634 182 C658 184 664 210 684 204 '
        'C696 200 702 194 710 190 L734 196 L734 250 C712 258 696 252 682 242 '
        'C668 234 658 236 648 244 C634 254 612 254 600 240 Z',
    spine:
        'M598 234 C592 204 610 180 634 182 C658 184 664 210 684 204 L710 190',
    hem: 'M600 242 C612 254 634 254 648 244 C658 236 668 234 682 242 L726 252',
    folds: 'M658 200 Q650 218 654 236 M676 208 Q672 224 678 238',
    r: 6.6,
  );
  _place(c, const Offset(716, 206), turn: -.24, size: .9, () {
    _stillHead(c, _goldCoat, open: .35, look: const Offset(2.6, -3.2));
  });
}

/// Ông Địa bụng tròn, mặt nạ cười, phe phẩy quạt mo; gốc toạ độ = chỗ đứng.
void paintEarthGod(Canvas c) {
  const skin = Color(0xFFFFC7A3), dark = Color(0xFF4A3A4E);
  final fan = _svg('M29 -52 C12 -66 18 -92 38 -94 C60 -92 62 -66 43 -54 Z');
  c.drawPath(fan, _down(fan.getBounds(), const [_goldLight, _goldDeep]));
  _stroke(c, 'M37 -90 L35 -54 M27 -82 L33 -55 M48 -82 L39 -55', _goldDeep, .9);
  _stroke(c, 'M36 -56 L25 -44', _goldDeep, 2.4);
  _both(c, 0, () {
    _stroke(c, 'M7 -14 L8 -4', _redDeep, 9);
    _oval(c, const Offset(10, -2.4), 14, 6, _fill(dark));
  });
  _stroke(c, 'M10 -36 L23 -46 M-12 -36 L-21 -26', const Color(0xFF1B5F78), 9);
  _dot(c, 26, -48, 3.8, skin);
  _dot(c, -20, -22, 3.8, skin);

  // áo xanh căng tròn thắt đai đỏ
  const belly = Offset(0, -26), robe = [Color(0xFF5CC1CF), Color(0xFF2F8FA8)];
  _oval(c, belly, 40, 36, _ball(belly, 22, robe));
  _stroke(c, 'M-18 -19 Q0 1 18 -19', _gold, 1.8);
  _stroke(c, 'M-19.4 -25 Q0 -14 19.4 -25 M3 -19 L6 -9', _red, 4);

  // mặt nạ: tai to, má hồng, cười tít mắt, búi tóc buộc đỏ
  const face = Offset(0, -56);
  _dot(c, 0, -75, 4, dark);
  _dot(c, 0, -71.5, 2.6, _red);
  _oval(c, face + const Offset(0, 2), 39, 11, _fill(const Color(0xFFF2A987)));
  _oval(c, face, 33, 30, _ball(face, 18, const [Color(0xFFFFE6D0), skin]));
  _both(c, 0, () {
    _dot(c, 10, -52, 3.8, const Color(0xFFFF8E7E));
    _stroke(c, 'M3 -58 Q6.4 -63 9.8 -58', const Color(0xFF4A2A22), 1.6);
  });
  _shape(
    c,
    'M-7.5 -52 Q0 -49 7.5 -52 Q5 -43.5 0 -43.5 Q-5 -43.5 -7.5 -52 Z',
    _redDark,
  );
  _stroke(c, 'M-4.6 -49.6 L4.6 -49.6', Colors.white, 1.8);
}

// ============================================================
// TRANH PHẢI: SÀO TRE TREO TRÀNG PHÁO + CÀNH ĐÀO
// ============================================================

const _crackerSize = Size(450, 330);

void _paintCrackerPole(Canvas c, {required bool dark}) {
  _bamboo(c, dark);
  paintBranch(
    c,
    from: const Offset(456, 312),
    angle: -math.pi * .84,
    length: 300,
    width: 8,
    seed: 31,
    bloom: Bloom.dao,
    bloomSize: 12,
    droop: .3,
  );
  _place(c, const Offset(128, 56), () => _crackerBraid(c, 13, 21));
  _place(c, const Offset(128, 238), () => _pop(c, dark));
}

/// Sào tre uốn cong, có đốt sáng, về ngọn còn chùm lá.
void _bamboo(Canvas c, bool dark) {
  final m = _svg(
    'M404 336 C396 180 330 40 180 38 Q146 40 128 58',
  ).computeMetrics().first;
  final base = _tone(dark, 0xFF4E7F3E, 0xFF6FA653);
  final light = _tone(dark, 0xFF9CC777, 0xFFB6DB90);
  const n = 16;
  double thick(int i) => 9.5 - 7 * i / n;
  for (var i = 0; i < n; i++) {
    final part = m.extractPath(m.length * i / n, m.length * (i + 1) / n);
    final w = thick(i), shine = _line(light.withValues(alpha: .7), w * .25);
    c.drawPath(part, _line(base, w));
    c.drawPath(part.shift(Offset(-w * .2, -w * .1)), shine);
  }
  for (var i = 1; i < n; i++) {
    final t = m.getTangentForOffset(m.length * i / n)!;
    final side = Offset(-t.vector.dy, t.vector.dx) * thick(i) * .6;
    c.drawLine(t.position - side, t.position + side, _line(light, 1.5));
    if (i.isEven || i < 5) continue;
    final rnd = math.Random(i);
    for (var leaf = 0; leaf < 4; leaf++) {
      c.save();
      c.translate(t.position.dx, t.position.dy);
      c.rotate(math.pi * (.62 + .2 * leaf) + rnd.nextDouble() * .3);
      c.scale(20 + rnd.nextDouble() * 14, 1);
      _shape(c, 'M0 0 Q.4 -4 1 0 Q.4 4 0 0 Z', leaf.isEven ? base : light);
      c.restore();
    }
  }
}

/// Chỗ pháo đang nổ: khói, chớp sáng, tia lửa, xác pháo bắn ra.
void _pop(Canvas c, bool dark) {
  final rnd = math.Random(77);
  _smoke(c, dark);
  c.drawCircle(Offset.zero, 30, blurPaint(_gold.withValues(alpha: .5), 12));
  for (var i = 0; i < 22; i++) {
    final dir = _ray(i * math.pi / 11 + rnd.nextDouble() * .2);
    final r = 12 + rnd.nextDouble() * 6;
    c.drawLine(
      dir * r,
      dir * (r + 10 + rnd.nextDouble() * 20),
      _line(i.isEven ? _gold : _redLight, 1.6),
    );
  }
  _sparkle(c, Offset.zero, 24, _cream);
  _place(c, Offset.zero, turn: math.pi / 4, () {
    _sparkle(c, Offset.zero, 17, Colors.white);
  });
  for (var i = 0; i < 14; i++) {
    final at = _ray(rnd.nextDouble() * 7) * (34 + rnd.nextDouble() * 44);
    final turn = rnd.nextDouble() * 6, size = .5 + rnd.nextDouble() * .4;
    _place(c, at, turn: turn, size: size, () {
      _paperBit(c, i.isEven ? _red : _redLight, i % 3);
    });
  }
}

/// Các cụm khói tròn bay chếch lên trái, càng xa càng nhỏ.
void _smoke(Canvas c, bool dark) {
  final tones = dark
      ? const [Color(0xFFFFF4EE), Color(0xFFC9B6B6)]
      : const [Colors.white, Color(0xFFEBD9D1), Color(0xFFD9BFB6)];
  // cả đám khói chung 1 lớp mờ: chỗ chồng nhau không bị đậm lên
  final veil = Colors.black.withValues(alpha: dark ? .3 : .85);
  c.saveLayer(null, Paint()..color = veil);
  for (final (x, y, r) in const [
    (-66.0, -36.0, 6.5),
    (-53.0, -20.0, 9.5),
    (-37.0, -4.0, 12.0),
    (-20.0, 10.0, 14.0),
    (39.0, -4.0, 7.5),
    (24.0, 10.0, 12.0),
  ]) {
    for (final (dx, dy, k) in const [
      (-.7, .3, .6),
      (.7, .35, .55),
      (0.0, 0.0, 1.0),
    ]) {
      final at = Offset(x + dx * r, y + dy * r);
      final puff = _ball(at, r * k * 1.1, tones);
      c.drawCircle(
        at,
        r * k,
        puff..maskFilter = blurPaint(_red, .8).maskFilter,
      );
    }
  }
  c.restore();
}

// ============================================================
// DẢI VÂN MÂY CHÂN TRANG
// ============================================================

const _cloudSize = Size(96, 66);

/// Lớp mây cuộn chồng nhau, đường viền vàng mảnh; tan dần lên trên.
void _paintClouds(Canvas c, {required bool dark}) {
  final area = Offset.zero & _cloudSize;
  c.saveLayer(area, Paint());
  final fills = dark
      ? const [Color(0xFF2B1418), Color(0xFF381619), Color(0xFF45191B)]
      : const [Color(0xFFFCE9E4), Color(0xFFFADCD5), Color(0xFFF6CEC5)];
  final line = _line(_tone(dark, 0x8CD29A3C, 0x99CB8A3A), 1);
  for (var row = 0; row < 3; row++) {
    for (var x = row.isEven ? 0.0 : -48.0; x <= 144; x += 96) {
      for (final (dx, dy, r, cw) in const [
        (-33.0, 6.0, 16.0, true),
        (33.0, 6.0, 16.0, false),
        (0.0, 0.0, 22.0, true),
      ]) {
        final at = Offset(x + dx, 30 + row * 17 + dy);
        c.drawCircle(at, r, _fill(fills[row]));
        c.drawCircle(at, r, line);
        c.drawPath(_curl(at, r * .72, cw ? math.pi : 0, 1.5, cw: cw), line);
      }
    }
  }
  _fade(c, area, const [.06, .6, .9], const [0, .42, 1]);
  c.restore();
}
