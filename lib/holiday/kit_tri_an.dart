import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Đêm hoa đăng tri ân (27/7): đài tưởng niệm giữa hàng tùng, sông thả đèn
/// hoa sen, nến lung linh. Tông trầm ấm, ít hạt rơi, chuyển động chậm.
class TriAnKit extends HolidayKit {
  const TriAnKit();

  @override
  String get id => 'trian';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    KitDrop(
      const Size(14, 24),
      (c, dark) => lotusPetal(c..translate(0, 11), 22, lotusPink),
      weight: 3,
      min: .5,
      max: .85,
    ),
    KitDrop(const Size(16, 16), _spark, weight: 3, flip: false),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 26000;

  // ---------------------------------------------------------- dây mép trên

  static final _hangs = [
    KitHang(
      const Size(30, 30),
      (c, dark) => halo(c, Offset.zero, 14, _amber, dark ? .50 : .30),
      at: const [(.17, 9, 1), (.5, 9, 1), (.83, 9, 1)],
      swing: 0,
      centered: true,
      blink: true,
    ),
    KitHang(
      const Size(20, 20),
      _hangingLamp,
      at: const [(.17, 0, 1), (.83, 0, 1)],
    ),
    KitHang(
      const Size(20, 20),
      (c, dark) => _hangingLamp(c, dark, tone: _white),
      at: const [(.5, 0, 1)],
    ),
    KitHang(
      const Size(10, 14),
      (c, dark) {
        c.drawLine(Offset.zero, const Offset(0, 3), stroke(_gold, .6));
        placed(c, const Offset(0, 2.4), rot: math.pi, () {
          lotus(c, 9, open: .42, front: false);
        });
      },
      at: const [(.335, 0, 1), (.665, 0, 1), (.01, 0, 1)],
      swing: .08,
    ),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x80C9A26A) : const Color(0x99A98452);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('dai', Size(820, 300), _memorial, x: .04, lift: 26, maxWidth: .92),
    KitScene(
      'sen',
      Size(450, 330),
      _pond,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .9,
      lightAlpha: .94,
    ),
  ];
  static const _strip = KitStrip(_waterSize, _water, flow: 6);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- đèn hoa sen

  @override
  void prop(Canvas c, double v, double k) {
    const heart = Offset(60, 62);
    final flick = .5 + .3 * wave(v, 7) + .2 * wave(v, 11, .3);
    // gợn nước lan ra
    for (var i = 0; i < 3; i++) {
      final t = (v * 3 + i / 3) % 1;
      final w = 64 + 56 * t;
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(60, 108),
          width: w,
          height: w * .15,
        ),
        stroke(const Color(0xFF7FB6C4).thin(.42 * math.sin(math.pi * t)), .9),
      );
    }
    final bob = .7 * wave(v, 2);
    c.save();
    c.translate(0, bob);
    breathe(c, heart, 50, .20 + .10 * flick);
    stampArea(c, 'trian.back', const Rect.fromLTRB(4, 40, 116, 118), k, (c) {
      _leaf(c, const Offset(60, 106), 47, .17);
      placed(c, const Offset(60, 104), () => lotus(c, 60, front: false));
    });
    _flame(c, const Offset(60, 74), 25, wave(v, 5) * .6 + wave(v, 8, .2) * .4);
    breathe(c, heart, 26, .45 + .25 * flick);
    stampArea(c, 'trian.front', const Rect.fromLTRB(0, 44, 120, 118), k, (c) {
      placed(c, const Offset(60, 105), () => lotus(c, 56, back: false));
    });
    breathe(c, const Offset(60, 80), 30, .16 + .12 * flick);
    c.restore();
    // đốm sáng bay lên
    for (var i = 0; i < 5; i++) {
      final t = (v * 2 + i * .2) % 1;
      final x = 60 + (i - 2) * 13 + 5 * wave(v, 3, i * .37);
      breathe(c, Offset(x, 64 - 56 * t), 2.6, .9 * math.sin(math.pi * t));
    }
  }

  // ---------------------------------------------------------- nến

  static const _candles = [
    (13.0, 42.0, 6.0),
    (32.0, 62.0, 7.0),
    (50.0, 31.0, 6.0),
  ];

  @override
  double get companionWidth => 62;

  @override
  void companion(Canvas c, double v, double k) {
    for (final (i, (x, h, _)) in _candles.indexed) {
      final glow = .30 + .10 * wave(v, 5 + i * 2, i * .3);
      breathe(c, Offset(x, 108 - h - 8), 24, glow);
    }
    stampProp(c, 'trian.candles', companionWidth, k, _candleSet);
    for (final (i, (x, h, _)) in _candles.indexed) {
      final sway = .6 * wave(v, 4 + i, i * .4) + .4 * wave(v, 9, i * .2);
      _flame(c, Offset(x, 108 - h - 1.5), 13, sway);
    }
  }
}

// ============================================================
// MÀU + ĐÈN NẾN
// ============================================================

const _amber = Color(0xFFFFB347);
const _gold = Color(0xFFE9C176);
const _white = [Color(0xFFFFF7DF), Color(0xFFFFF3E2), Color(0xFFE9C9A8)];

void _spark(Canvas c, bool dark) {
  halo(c, Offset.zero, 7, _amber, dark ? .7 : .55);
  c.drawCircle(
    Offset.zero,
    1.1,
    fill(dark ? const Color(0xFFFFF3CF) : const Color(0xFFF2A33A)),
  );
}

void _hangingLamp(Canvas c, bool dark, {List<Color> tone = lotusPink}) {
  c.drawLine(Offset.zero, const Offset(0, 5), stroke(_gold, .7));
  placed(c, const Offset(0, 15), () {
    lotus(c, 11, front: false, tone: tone);
    c.drawOval(
      const Rect.fromLTRB(-1.5, -9, 1.5, -3),
      fill(const Color(0xFFFFE9A8)),
    );
    lotus(c, 9, back: false, tone: tone);
  });
}

final _flameShape = svg(
  'M0 0 C-.34 0 -.36 -.34 -.22 -.52 C-.12 -.66 -.03 -.78 0 -1 '
  'C.03 -.78 .12 -.66 .22 -.52 C.36 -.34 .34 0 0 0 Z',
);
final _flamePaint = shade(const Rect.fromLTRB(-.4, -1, .4, 0), const [
  Color(0xFFFFD36B),
  Color(0xFFFFB13D),
  Color(0xFFF07A2A),
]);
final _flameCore = fill(const Color(0xFFFFF6D5));

/// Ngọn lửa cao [h], chân tại [p], nghiêng theo [sway] (-1..1).
void _flame(Canvas c, Offset p, double h, double sway) {
  c.save();
  c.translate(p.dx, p.dy);
  c.scale(h, h * (1 + .06 * sway));
  c.skew(-.12 * sway, 0);
  c.drawPath(_flameShape, _flamePaint);
  c.translate(0, -.05);
  c.scale(.52, .60);
  c.drawPath(_flameShape, _flameCore);
  c.restore();
}

/// 3 cây nến trên đĩa gốm + nụ sen.
void _candleSet(Canvas c) {
  groundShadow(c, 31, 58);
  final plate = svg('M3 108 C5 114 14 117 31 117 C48 117 57 114 59 108 Z');
  for (final (x, h, r) in TriAnKit._candles) {
    final body = RRect.fromLTRBR(
      x - r,
      108 - h,
      x + r,
      110,
      const Radius.circular(1.6),
    );
    c.drawRRect(
      body,
      shade(
        body.outerRect,
        across: true,
        const [Color(0xFFE9CFA2), Color(0xFFFFF8E8), Color(0xFFDDBB88)],
        stops: const [0, .42, 1],
      ),
    );
    // nến trong lên ở phần gần lửa
    c.drawRRect(
      body,
      shade(Rect.fromLTRB(x - r, 108 - h, x + r, 108 - h + 20), const [
        Color(0xB3FFC766),
        Color(0x00FFC766),
      ]),
    );
    final top = Rect.fromCenter(
      center: Offset(x, 108 - h + .6),
      width: r * 2,
      height: r * .62,
    );
    c.drawOval(top, fill(const Color(0xFFFFE7B0)));
    // sáp chảy
    final wax = fill(const Color(0xFFFFF6E2));
    for (final (dx, len) in [(-r * .72, 9.0), (r * .5, 13.0), (r * .1, 5.0)]) {
      c.drawRRect(
        RRect.fromLTRBR(
          x + dx - 1.1,
          108 - h + .8,
          x + dx + 1.1,
          108 - h + len,
          const Radius.circular(1.1),
        ),
        wax,
      );
    }
    c.drawLine(
      Offset(x, 108 - h + .6),
      Offset(x, 108 - h - 3),
      stroke(const Color(0xFF4A3426), 1),
    );
  }
  pour(c, plate, const [Color(0xFF5E8C8A), Color(0xFF2F5557)]);
  c.drawPath(
    svg('M3 108 C14 112 48 112 59 108'),
    stroke(const Color(0xFFBFDDD6), 1.2),
  );
  c.drawPath(svg('M12 113 Q31 117 50 113'), stroke(_gold.thin(.7), .8));
  placed(c, const Offset(43, 113), rot: .32, () => lotus(c, 19, open: .62));
}

// ============================================================
// SEN + LÁ
// ============================================================

/// Lá sen nằm ngang: rộng [r] * 2, dẹt theo [flat].
void _leaf(Canvas c, Offset at, double r, double flat, {bool dark = true}) {
  final edge = <Offset>[
    for (var i = 0; i < 48; i++)
      polar(i * math.pi / 24, r * (1 + .035 * math.sin(i * math.pi / 24 * 9))),
  ];
  c.save();
  c.translate(at.dx, at.dy);
  c.scale(1, flat);
  final shape = polygon(edge);
  final tone = dark
      ? const [Color(0xFF3F8A66), Color(0xFF1E5745), Color(0xFF123B33)]
      : const [Color(0xFF7CC49A), Color(0xFF3F9270), Color(0xFF2C725A)];
  c.drawPath(shape, radial(r, tone, const [0, .62, 1]));
  final vein = stroke(tone.first.thin(.75), .9);
  for (var i = 0; i < 14; i++) {
    c.drawLine(Offset.zero, polar(i * math.pi / 7 + .1, r * .88), vein);
  }
  c.drawPath(shape, stroke(tone.first.thin(.8), 1));
  c.restore();
}

/// Đèn hoa sen thả trên nước, gốc toạ độ = mặt nước.
void _floating(Canvas c, bool dark, {List<Color> tone = lotusPink}) {
  halo(c, const Offset(0, -8), 34, _amber, dark ? .55 : .42);
  for (var i = 0; i < 4; i++) {
    c.drawOval(
      Rect.fromCenter(
        center: Offset(0, 5 + i * 4),
        width: 24 - i * 5.5,
        height: 1.8,
      ),
      fill(_amber.thin(.50 - i * .11)),
    );
  }
  lotus(c, 18, front: false, tone: tone);
  placed(c, const Offset(0, -6), k: 11, () {
    c.drawPath(_flameShape, _flamePaint);
  });
  lotus(c, 16, back: false, tone: tone);
}

/// Đầm sen góc phải: lá, bông, nụ, gương sen + đèn thả.
void _pond(Canvas c, bool dark) {
  final green = dark ? const Color(0xFF2F6E57) : const Color(0xFF4F9C7B);
  void stem(String d, [double w = 3]) {
    c.drawPath(svg(d), stroke(mix(green, Colors.black, .25), w));
    c.drawPath(svg(d), stroke(green, w * .5));
  }

  void raisedLeaf(Offset at, double r, double flat, double rot) =>
      placed(c, at, rot: rot, () => _leaf(c, Offset.zero, r, flat, dark: dark));

  stem('M346 330 C342 260 312 210 296 164');
  stem('M412 330 C412 250 386 170 376 96');
  stem('M296 330 C288 300 266 276 256 250', 2.6);
  stem('M388 330 C380 290 372 250 366 218', 2.6);
  stem('M440 330 C444 280 442 240 436 206', 2.6);
  stem('M290 330 C280 300 240 250 222 204', 2.2);

  raisedLeaf(const Offset(372, 212), 62, .34, -.10);
  raisedLeaf(const Offset(440, 196), 48, .38, .22);
  placed(c, const Offset(296, 168), rot: -.12, () => lotus(c, 54));
  placed(c, const Offset(376, 100), rot: .06, () => lotus(c, 66));
  placed(c, const Offset(222, 206), rot: -.16, () => lotus(c, 34, open: .34));
  // gương sen
  placed(c, const Offset(256, 250), rot: -.12, () {
    final pod = svg(
      'M-4 0 C-14 -8 -17 -18 -16 -24 L16 -24 C17 -18 14 -8 4 0 Z',
    );
    pour(c, pod, [mix(green, Colors.white, .25), green]);
    c.drawOval(
      const Rect.fromLTRB(-16.5, -29, 16.5, -19),
      fill(mix(green, const Color(0xFFF2E3A0), .45)),
    );
    for (final (x, y) in const [
      (-9.0, -24.0),
      (-3.0, -26.2),
      (3.5, -26.2),
      (9.5, -24.0),
      (-3.5, -22.0),
      (3.5, -22.0),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 3.6, height: 2.4),
        fill(mix(green, Colors.black, .4)),
      );
    }
  });
  raisedLeaf(const Offset(424, 296), 74, .30, .05);
  raisedLeaf(const Offset(312, 306), 56, .28, -.04);

  for (final (x, y, k, tone) in const [
    (60.0, 280.0, .8, _white),
    (150.0, 266.0, .7, lotusPink),
    (108.0, 306.0, 1.25, lotusPink),
    (206.0, 300.0, 1.1, _white),
    (372.0, 312.0, 1.3, lotusPink),
  ]) {
    placed(c, Offset(x, y), k: k, () => _floating(c, dark, tone: tone));
  }
}

// ============================================================
// MẶT SÔNG
// ============================================================

const _waterSize = Size(720, 84);

void _water(Canvas c, bool dark) {
  final area = Offset.zero & _waterSize;
  c.drawRect(
    area,
    shade(
      area,
      dark
          ? const [Color(0x00102A3A), Color(0xD9123142), Color(0xF20B1F2E)]
          : const [Color(0x00BFDCE4), Color(0xD9B4D5DF), Color(0xF29CC4D2)],
      stops: const [0, .32, 1],
    ),
  );
  final rnd = math.Random(27);
  // vẽ thêm ở mép bên kia → lát liền mạch
  void dash(double x, double y, double w, Paint p) {
    for (final dx in const [-720.0, 0.0, 720.0]) {
      c.drawLine(Offset(x - w / 2 + dx, y), Offset(x + w / 2 + dx, y), p);
    }
  }

  final ripple = dark ? const Color(0xFF8FC3D2) : Colors.white;
  for (var i = 0; i < 70; i++) {
    final y = 18 + rnd.nextDouble() * 64;
    dash(
      rnd.nextDouble() * 720,
      y,
      8 + rnd.nextDouble() * 22 * y / 60,
      stroke(ripple.thin((dark ? .10 : .30) + .14 * rnd.nextDouble()), 1),
    );
  }
  // vệt nến soi xuống nước
  for (final x in const [58.0, 170.0, 262.0, 391.0, 480.0, 604.0, 676.0]) {
    for (var y = 20.0; y < 78; y += 4.5) {
      final t = (y - 20) / 58;
      dash(
        x + (rnd.nextDouble() - .5) * 7,
        y,
        (5 + rnd.nextDouble() * 9) * (1 - t * .4),
        stroke(_amber.thin((dark ? .50 : .62) * (1 - t)), 1.5),
      );
    }
  }
}

// ============================================================
// ĐÀI TƯỞNG NIỆM
// ============================================================

/// Đài tưởng niệm (tâm x = 400, chân y = 238), hàng tùng, nến trên bậc.
void _memorial(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);

  fading(c, area, Alignment.centerRight, .72, () {
    fading(c, area, Alignment.centerLeft, .80, () {
      halo(c, const Offset(400, 146), 146, _amber, dark ? .34 : .42);
      // đồi xa, đồi gần
      pour(
        c,
        svg(
          'M0 238 C70 176 150 168 226 196 C300 150 372 150 440 184 '
          'C520 140 610 150 680 190 C740 172 790 190 820 214 L820 300 L0 300 Z',
        ),
        [ink(0xFF1F3A48, 0xFFC5DAE0), ink(0xFF152B37, 0xFFA9C8D1)],
      );
      pour(
        c,
        svg(
          'M0 262 C110 208 220 214 320 226 L480 226 C600 212 720 212 820 258 '
          'L820 300 L0 300 Z',
        ),
        [ink(0xFF1D4038, 0xFF9CC4AA), ink(0xFF122A27, 0xFF7FAE95)],
      );
    });
  });

  for (final (x, h) in const [
    (150.0, 84.0),
    (194.0, 104.0),
    (240.0, 122.0),
    (560.0, 122.0),
    (606.0, 104.0),
    (650.0, 84.0),
  ]) {
    _cypress(c, x, 240, h, dark);
  }

  final stone = [ink(0xFFB9AC97, 0xFFF3EBDC), ink(0xFF7A705F, 0xFFCDBFA6)];
  final shadeSide = [ink(0xFF857A68, 0xFFD6C9B2), ink(0xFF554D41, 0xFFAFA088)];
  final edge = stroke(ink(0xFFD9CBAF, 0xFFFFFFFF).thin(.75), 1.1);

  // cánh đài hai bên
  for (final s in const [-1.0, 1.0]) {
    c.save();
    c.translate(400, 0);
    c.scale(s, 1);
    final wing = svg('M20 212 L20 120 C38 138 74 156 104 172 L104 212 Z');
    pour(c, wing, shadeSide);
    c.drawPath(svg('M20 120 C38 138 74 156 104 172'), edge);
    // phù điêu: bông lúa cách điệu
    final relief = stroke(ink(0xFFE6BE70, 0xFFB98A3E).thin(.75), 1.3);
    c.drawPath(svg('M42 206 C52 190 66 182 90 180'), relief);
    for (var i = 0; i < 6; i++) {
      final p = Offset(50 + i * 7.0, 194 - i * 2.6);
      c.drawPath(svg('M0 0 Q-1 -6 4 -9 M0 0 Q6 0 8 5').shift(p), relief);
    }
    c.restore();
  }
  // thân đài
  final left = svg('M374 212 L382 44 L400 32 L400 212 Z');
  final right = svg('M426 212 L418 44 L400 32 L400 212 Z');
  pour(c, left, stone);
  pour(c, right, shadeSide);
  c.drawPath(svg('M374 212 L382 44 L400 32 L418 44 L426 212'), edge);
  c.drawPath(svg('M400 84 L400 208'), stroke(Colors.black.thin(.12), 1));
  // sao vàng
  halo(c, const Offset(400, 68), 26, const Color(0xFFFFD25E), .6);
  final star = polygon([
    for (var i = 0; i < 10; i++)
      const Offset(400, 68) +
          polar(-math.pi / 2 + i * math.pi / 5, i.isEven ? 12.5 : 5),
  ]);
  pour(c, star, const [Color(0xFFFFE78F), Color(0xFFF2B431)]);
  // vòng hoa sen dưới chân đài
  c.drawLine(
    const Offset(380, 196),
    const Offset(420, 196),
    stroke(ink(0xFF3F7D5E, 0xFF5BA37F), 5),
  );
  for (final x in const [384.0, 416.0, 400.0]) {
    placed(c, Offset(x, 206), () => lotus(c, x == 400 ? 17 : 13));
  }

  // bậc thềm
  for (final (i, w) in const [122.0, 144.0, 168.0].indexed) {
    final r = Rect.fromLTRB(400 - w, 211 + i * 10, 400 + w, 221 + i * 10);
    c.drawRect(r, shade(r, i.isEven ? stone : shadeSide));
    c.drawLine(r.topLeft, r.topRight, edge);
  }
  // sân gạch, mờ dần ra hai bên
  const yard = Rect.fromLTRB(60, 241, 740, 262);
  fading(c, yard, Alignment.centerRight, .6, () {
    fading(c, yard, Alignment.centerLeft, .6, () {
      c.drawRect(
        yard,
        shade(yard, [ink(0xFF5E574B, 0xFFCDBFA6), ink(0x005E574B, 0x00CDBFA6)]),
      );
    });
  });
  // nến trên bậc và dọc bờ sông
  for (final (y, from, to, n, r) in const [
    (211.0, 292.0, 508.0, 10, 1.7),
    (221.0, 268.0, 532.0, 12, 2.0),
    (231.0, 244.0, 556.0, 13, 2.3),
    (243.0, 120.0, 680.0, 19, 2.7),
  ]) {
    for (var i = 0; i < n; i++) {
      final x = from + (to - from) * i / (n - 1);
      if (y < 215 && (x - 400).abs() < 26) continue;
      _tinyCandle(c, Offset(x, y), r, dark);
    }
  }
}

void _tinyCandle(Canvas c, Offset p, double r, bool dark) {
  halo(c, p - Offset(0, r * 3), r * 5.4, _amber, dark ? .62 : .55);
  c.drawRect(
    Rect.fromLTRB(p.dx - r * .55, p.dy - r * 2, p.dx + r * .55, p.dy),
    fill(const Color(0xFFFFF0D2)),
  );
  placed(c, p - Offset(0, r * 2), k: r * 2.3, () {
    c.drawPath(_flameShape, _flamePaint);
  });
}

/// Cây tùng dáng thon, chân tại ([x], [y]).
void _cypress(Canvas c, double x, double y, double h, bool dark) {
  final w = h * .17;
  final tone = dark
      ? const [Color(0xFF3B7A63), Color(0xFF1A4439)]
      : const [Color(0xFF7DB896), Color(0xFF3E8568)];
  c.drawRect(
    Rect.fromLTRB(x - 2, y - 10, x + 2, y),
    fill(const Color(0xFF5A4030)),
  );
  placed(c, Offset(x, y - 7), () {
    final body = Path()
      ..moveTo(0, -h)
      ..cubicTo(w * .7, -h * .7, w * 1.25, -h * .3, w * .8, -h * .05)
      ..quadraticBezierTo(0, h * .03, -w * .8, -h * .05)
      ..cubicTo(-w * 1.25, -h * .3, -w * .7, -h * .7, 0, -h);
    pour(c, body, tone);
    inside(c, body, () {
      final rnd = math.Random(h.toInt());
      for (var i = 0; i < 26; i++) {
        final at = Offset(
          (rnd.nextDouble() - .5) * w * 2.2,
          -h * (.04 + .88 * rnd.nextDouble()),
        );
        c.drawPath(
          svg('M0 0 Q3 -5 2 -12').shift(at),
          stroke(
            (i.isEven ? Colors.white : Colors.black).thin(i.isEven ? .10 : .16),
            1.6,
          ),
        );
      }
    });
  });
  // ánh nến hắt lên gốc
  c.drawOval(
    Rect.fromCenter(center: Offset(x, y), width: w * 2.4, height: 5),
    blurPaint(_amber.thin(.25), 2),
  );
}
