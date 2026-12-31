import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Làng tuyết đêm Noel: nhà gỗ sáng đèn giữa rừng thông, cực quang mờ trên
/// núi, cột đèn quấn vòng nguyệt quế, xe trượt chở quà. Vật chính là người
/// tuyết vẫy tay, bên cạnh cốc ca cao bốc khói.
class LangTuyetKit extends HolidayKit {
  const LangTuyetKit();

  @override
  String get id => 'tuyet';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    KitDrop(
      const Size(18, 18),
      _flake,
      weight: 2,
      flip: false,
      min: .5,
      max: 1,
    ),
    KitDrop(
      const Size(9, 9),
      _snowDot,
      weight: 5,
      flip: false,
      min: .5,
      max: 1.1,
    ),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 11000;

  // ---------------------------------------------------------- dây mép trên

  static const _icicleAt = [
    (.04, 0.0, .7),
    (.12, 0.0, 1.0),
    (.2, 0.0, .6),
    (.33, 0.0, .85),
    (.45, 0.0, .55),
    (.55, 0.0, .6),
    (.67, 0.0, .9),
    (.8, 0.0, .65),
    (.88, 0.0, 1.0),
    (.96, 0.0, .75),
  ];
  static const _bulbAt = [.08, .27, .39, .61, .73, .92];

  static final _hangs = [
    KitHang(const Size(8, 26), _icicle, at: _icicleAt, swing: 0),
    for (final (i, x) in _bulbAt.indexed) ...[
      KitHang(
        const Size(30, 30),
        (c, dark) => halo(c, Offset.zero, 13, _lights[i % 4], dark ? .55 : .34),
        at: [(x, 9, 1)],
        swing: 0,
        centered: true,
        blink: true,
      ),
      KitHang(
        const Size(10, 16),
        (c, dark) => glassBulb(c, _lights[i % 4]),
        at: [(x, 0, 1)],
        swing: .08,
      ),
    ],
    KitHang(const Size(22, 30), _bell, at: const [(.5, 0, 1)], swing: .14),
    KitHang(
      const Size(16, 8),
      _snowClump,
      at: [for (final (x, _, _) in _icicleAt) (x, -1, 1)],
      swing: 0,
      centered: true,
    ),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x99A9C7E6) : const Color(0x998AA6C2);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('lang', Size(820, 300), _village, x: .03, lift: 22),
    KitScene(
      'den',
      Size(450, 330),
      _lampSled,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .9,
      lightAlpha: .95,
    ),
  ];
  static const _strip = KitStrip(_bankSize, _snowbank);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- người tuyết

  @override
  void prop(Canvas c, double v, double k) {
    c.save();
    c.translate(60, 116);
    c.rotate(.025 * wave(v, 2));
    c.translate(-60, -116);
    stampArea(
      c,
      'tuyet.snowman',
      const Rect.fromLTRB(14, 4, 106, 118),
      k,
      _snowman,
    );
    // đuôi khăn bay
    final f = wave(v, 4) * .7 + wave(v, 9, .2) * .3;
    final tail = Path()
      ..moveTo(63, 48)
      ..quadraticBezierTo(62 + 2 * f, 60, 66 + 4 * f, 71)
      ..lineTo(74 + 5 * f, 69)
      ..quadraticBezierTo(71 + 3 * f, 58, 70, 47)
      ..close();
    c.drawPath(tail, fill(_scarf));
    final stripe = stroke(_gold, 1.2);
    for (final t in const [.45, .75]) {
      c.drawLine(
        Offset(62.5 + 3.5 * f * t + t * 3, 48 + 23 * t),
        Offset(70.5 + 4.5 * f * t + t * 3, 47 + 22 * t),
        stripe,
      );
    }
    final fringe = stroke(_scarf, 1);
    for (var i = 0; i < 4; i++) {
      final p = Offset(66 + 4 * f + i * 2.6, 71 - i * .6);
      c.drawLine(p, p + Offset(.6 * f, 3.4), fringe);
    }
    // tay phải vẫy
    placed(c, const Offset(75, 61), rot: -.55 + .32 * wave(v, 3), () {
      final twig = stroke(_twig, 2.2);
      c.drawLine(Offset.zero, const Offset(24, 0), twig);
      c.drawLine(const Offset(15, 0), const Offset(21, -6), stroke(_twig, 1.5));
      c.drawLine(
        const Offset(24, 0),
        const Offset(29, -3.4),
        stroke(_twig, 1.3),
      );
      c.drawLine(const Offset(24, 0), const Offset(29, 3), stroke(_twig, 1.3));
    });
    c.restore();
    for (final (i, p) in const [
      Offset(18, 24),
      Offset(104, 30),
      Offset(100, 92),
    ].indexed) {
      twinkle(c, p, 3, _ice, math.max(0, wave(v, 3, i * .33)));
    }
  }

  // ---------------------------------------------------------- ca cao nóng

  @override
  double get companionWidth => 56;

  @override
  void companion(Canvas c, double v, double k) {
    for (var i = 0; i < 3; i++) {
      final x0 = 17.0 + i * 9;
      final phase = 2 * math.pi * (v * 2 + i / 3);
      for (var j = 0; j < 10; j++) {
        final p0 = Offset(x0 + 2.2 * math.sin(j * .55 + phase), 76 - j * 3.6);
        final p1 = Offset(
          x0 + 2.2 * math.sin((j + 1) * .55 + phase),
          72.4 - j * 3.6,
        );
        c.drawLine(p0, p1, stroke(_steam.thin(.42 * (1 - j / 10)), 3));
      }
    }
    stampProp(c, 'tuyet.cocoa', companionWidth, k, _cocoa);
  }
}

// ============================================================
// MÀU + HẠT + ĐỒ TREO
// ============================================================

const _ice = Color(0xFF9FD3FF);
const _gold = Color(0xFFFFCB57);
const _scarf = Color(0xFF2FA89C);
const _twig = Color(0xFF6B4A2E);
const _coal = Color(0xFF2B2B33);
const _steam = Color(0xFFB9C6D6);
const _lights = [
  Color(0xFFFF5A6E),
  Color(0xFF4CD08A),
  Color(0xFFFFC94A),
  Color(0xFF5AB4FF),
];

void _flake(Canvas c, bool dark) {
  final color = dark ? Colors.white : const Color(0xFF8FBCE6);
  final arm = stroke(color, 1.1);
  final twig = stroke(color, .8);
  for (var i = 0; i < 6; i++) {
    placed(c, Offset.zero, rot: i * math.pi / 3, () {
      c.drawLine(Offset.zero, const Offset(0, -8), arm);
      c.drawLine(const Offset(0, -4.5), const Offset(-2.4, -6.6), twig);
      c.drawLine(const Offset(0, -4.5), const Offset(2.4, -6.6), twig);
      c.drawLine(const Offset(0, -6.8), const Offset(-1.3, -8), twig);
      c.drawLine(const Offset(0, -6.8), const Offset(1.3, -8), twig);
    });
  }
  c.drawCircle(Offset.zero, 1.3, fill(color));
}

void _snowDot(Canvas c, bool dark) {
  final color = dark ? Colors.white : const Color(0xFF9CC7EA);
  halo(c, Offset.zero, 4.4, color, .8);
  c.drawCircle(Offset.zero, 1.6, fill(color));
}

final _icicleShape = svg('M-3.4 0 C-3 6 -1.4 14 0 24 C1.4 14 3 6 3.4 0 Z');

void _icicle(Canvas c, bool dark) {
  pour(
    c,
    _icicleShape,
    dark
        ? const [Color(0xF2F0F8FF), Color(0x99A9D6F5)]
        : const [Color(0xFFE6F3FC), Color(0xCC8EC3E8)],
  );
  c.drawPath(
    _icicleShape,
    stroke(const Color(0xFF8EC3E8).thin(dark ? .4 : .8), .5),
  );
  c.drawLine(
    const Offset(-1.3, 2),
    const Offset(-.4, 13),
    stroke(Colors.white.thin(.85), .8),
  );
}

void _snowClump(Canvas c, bool dark) {
  final snow = fill(dark ? const Color(0xFFF2F7FD) : Colors.white);
  final edge = stroke(const Color(0xFF9DB9D6).thin(dark ? .4 : .7), .6);
  final clump = Path()
    ..addOval(const Rect.fromLTRB(-7, -2.5, 1, 2.5))
    ..addOval(const Rect.fromLTRB(-3, -3.5, 7, 2.2));
  c.drawPath(clump, edge);
  c.drawPath(clump, snow);
}

void _bell(Canvas c, bool dark) {
  c.drawLine(
    Offset.zero,
    const Offset(0, 6),
    stroke(const Color(0xFFB8862F), .8),
  );
  final body = svg(
    'M-8 20 C-8 14 -6 8 -4 6 C-3 4.5 3 4.5 4 6 C6 8 8 14 8 20 Z',
  );
  pour(c, body, const [
    Color(0xFFFFE9A6),
    Color(0xFFF0B73A),
    Color(0xFFB8761A),
  ], across: true);
  c.drawRRect(
    RRect.fromLTRBR(-9, 19, 9, 21.5, const Radius.circular(1.2)),
    fill(const Color(0xFFD99A2A)),
  );
  c.drawCircle(const Offset(0, 23), 1.8, fill(const Color(0xFFB8761A)));
  c.drawLine(
    const Offset(-4, 9),
    const Offset(-5.5, 17),
    stroke(Colors.white.thin(.6), 1.2),
  );
  ribbonBow(c, const Offset(0, 6), const Color(0xFFE53950), 7);
}

// ============================================================
// NGƯỜI TUYẾT + CỐC CA CAO
// ============================================================

void _snowball(Canvas c, Offset p, double r) {
  final area = Rect.fromCircle(center: p, radius: r);
  c.drawCircle(
    p,
    r,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.35, -.4),
        colors: [Colors.white, Color(0xFFF1F6FB), Color(0xFFC6D7E8)],
        stops: [0, .55, 1],
      ).createShader(area),
  );
  c.drawCircle(p, r, stroke(const Color(0xFFA9BED4).thin(.7), .8));
}

void _snowman(Canvas c) {
  groundShadow(c, 60, 62);
  c.drawPath(
    svg('M22 118 C30 108 46 106 60 108 C76 106 92 108 98 118 Z'),
    fill(const Color(0xFFE2ECF6)),
  );
  _snowball(c, const Offset(60, 94), 22);
  // tay trái đứng yên, sau thân
  final twig = stroke(_twig, 2.2);
  c.drawLine(const Offset(46, 61), const Offset(24, 47), twig);
  c.drawLine(const Offset(31, 51.5), const Offset(28, 43), stroke(_twig, 1.5));
  c.drawLine(const Offset(24, 47), const Offset(18, 47), stroke(_twig, 1.3));
  _snowball(c, const Offset(60, 62), 16.5);
  _snowball(c, const Offset(60, 36), 13);
  // khăn quàng
  final wrap = RRect.fromLTRBR(46, 45, 74, 52, const Radius.circular(3.5));
  c.drawRRect(
    wrap,
    shade(wrap.outerRect, const [Color(0xFF5FD0C6), Color(0xFF238E85)]),
  );
  for (final x in const [52.0, 58.0, 64.0, 70.0]) {
    c.drawLine(Offset(x, 45.5), Offset(x - 1.5, 51.5), stroke(_gold, 1.2));
  }
  // cúc áo than
  for (final y in const [58.0, 66.0, 74.0]) {
    c.drawCircle(Offset(60, y), 1.9, fill(_coal));
  }
  // mắt, mũi cà rốt, miệng
  for (final x in const [55.5, 64.5]) {
    c.drawCircle(Offset(x, 33), 1.7, fill(_coal));
    c.drawCircle(Offset(x - .5, 32.4), .5, fill(Colors.white));
  }
  pour(
    c,
    polygon(const [Offset(60, 36.2), Offset(74, 38.6), Offset(60, 39.8)]),
    const [Color(0xFFFFA24C), Color(0xFFE0691C)],
  );
  for (var i = 0; i < 5; i++) {
    final a = (i - 2) * .34;
    c.drawCircle(
      Offset(60 + 6.5 * math.sin(a), 41.5 + 2.2 * math.cos(a)),
      .9,
      fill(_coal),
    );
  }
  // mũ chóp
  c.drawOval(
    Rect.fromCenter(center: const Offset(60, 25.5), width: 30, height: 5.5),
    fill(const Color(0xFF26262F)),
  );
  const crown = Rect.fromLTRB(51, 9, 69, 25);
  c.drawRect(
    crown,
    shade(crown, const [Color(0xFF454556), Color(0xFF1F1F2A)], across: true),
  );
  c.drawRect(const Rect.fromLTRB(51, 19, 69, 23.5), fill(_scarf));
  for (final (x, rot) in const [(64.0, -.5), (68.0, .5)]) {
    placed(c, Offset(x, 20.5), rot: rot, () {
      c.drawOval(
        const Rect.fromLTRB(-3.2, -1.3, 3.2, 1.3),
        fill(const Color(0xFF2E7D4F)),
      );
    });
  }
  c.drawCircle(const Offset(66, 21), 1.4, fill(const Color(0xFFE53950)));
  c.drawOval(
    const Rect.fromLTRB(50, 6.5, 70, 10.5),
    fill(const Color(0xFFF4F8FC)),
  );
}

void _cocoa(Canvas c) {
  groundShadow(c, 27, 48);
  // kẹo gậy cắm trong cốc
  final cane = Path()
    ..moveTo(35, 96)
    ..lineTo(37, 70)
    ..arcToPoint(const Offset(47, 70), radius: const Radius.circular(5))
    ..lineTo(47, 75);
  c.drawPath(cane, stroke(Colors.white, 3.4));
  final stripe = Paint()
    ..color = const Color(0xFFE53950)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.4;
  final metric = cane.computeMetrics().first;
  for (var d = 0.0; d < metric.length; d += 4.5) {
    c.drawPath(metric.extractPath(d, d + 2), stripe);
  }
  // quai cốc
  final handle = svg('M42 86 C54 86 54 104 40 104');
  c.drawPath(handle, stroke(const Color(0xFFA82F44), 4.6));
  c.drawPath(handle, stroke(const Color(0xFFD84860), 2));
  // thân cốc
  final mug = svg(
    'M8 80 L44 80 L42 110 C41 114 38 116 34 116 L18 116 C14 116 11 114 10 110 Z',
  );
  pour(
    c,
    mug,
    const [Color(0xFFF06A7E), Color(0xFFC23B52), Color(0xFF9E2A40)],
    stops: const [0, .55, 1],
    across: true,
  );
  final flake = stroke(Colors.white.thin(.85), .9);
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    c.drawLine(const Offset(26, 98), const Offset(26, 98) + polar(a, 6), flake);
  }
  c.drawLine(
    const Offset(13, 84),
    const Offset(14.5, 108),
    stroke(Colors.white.thin(.3), 2),
  );
  // miệng cốc: ca cao + kẹo dẻo
  c.drawOval(const Rect.fromLTRB(8, 77, 44, 83), fill(const Color(0xFFF7B3BF)));
  c.drawOval(
    const Rect.fromLTRB(10, 78, 42, 83),
    fill(const Color(0xFF6B3E26)),
  );
  for (final (x, y, rot) in const [
    (17.0, 79.0, .3),
    (25.0, 78.0, -.2),
    (32.0, 79.5, .5),
  ]) {
    placed(c, Offset(x, y), rot: rot, () {
      final m = RRect.fromLTRBR(-3, -2.2, 3, 2.2, const Radius.circular(1.2));
      c.drawRRect(m, fill(const Color(0xFFFFFBF5)));
      c.drawRRect(m, stroke(const Color(0xFFD9C8B8), .5));
    });
  }
}

// ============================================================
// LÀNG TUYẾT
// ============================================================

void _village(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);
  fading(c, area, Alignment.centerRight, .72, () {
    fading(c, area, Alignment.centerLeft, .76, () {
      // cực quang
      for (final (d, color, a) in const [
        (
          'M60 96 C200 40 340 112 480 62 C590 24 690 74 790 40',
          Color(0xFF4FE3B0),
          .30,
        ),
        (
          'M120 66 C250 22 380 84 520 36 C620 8 700 44 770 22',
          Color(0xFF8E7CFF),
          .22,
        ),
      ]) {
        c.drawPath(
          svg(d),
          blurPaint(color.thin(dark ? a : a * .5), 9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 20,
        );
      }
      if (dark) {
        final rnd = math.Random(12);
        for (var i = 0; i < 46; i++) {
          c.drawCircle(
            Offset(rnd.nextDouble() * 820, rnd.nextDouble() * 140),
            .5 + rnd.nextDouble() * .9,
            fill(Colors.white.thin(.3 + .5 * rnd.nextDouble())),
          );
        }
      }
      // núi xa + mũ tuyết
      pour(
        c,
        svg(
          'M0 210 L90 150 L140 176 L230 112 L300 168 L380 132 L460 180 '
          'L560 118 L640 164 L720 136 L820 190 L820 300 L0 300 Z',
        ),
        [ink(0xFF2B3F5E, 0xFFD3E0EE), ink(0xFF22344F, 0xFFC2D3E6)],
      );
      final cap = fill(ink(0xFFDCE8F5, 0xFFFFFFFF));
      for (final (x, y, l, r) in const [
        (90.0, 150.0, 1.5, 1.92),
        (230.0, 112.0, 1.41, 1.25),
        (380.0, 132.0, 2.22, 1.67),
        (560.0, 118.0, 1.61, 1.74),
        (720.0, 136.0, 2.86, 1.85),
      ]) {
        // l, r: độ dốc sườn trái / phải (dx / dy)
        const d = 16.0;
        c.drawPath(
          polygon([
            Offset(x, y),
            Offset(x + d * r, y + d),
            Offset(x + d * r * .4, y + d * .7),
            Offset(x, y + d * .95),
            Offset(x - d * l * .45, y + d * .7),
            Offset(x - d * l, y + d),
          ]),
          cap,
        );
      }
      // đồi tuyết
      pour(
        c,
        svg(
          'M0 236 C120 206 240 210 340 224 C460 206 600 204 700 220 '
          'C760 214 800 222 820 228 L820 300 L0 300 Z',
        ),
        [ink(0xFF3A5272, 0xFFF1F6FB), ink(0xFF2A3E5A, 0xFFD8E4F0)],
      );
      for (final (x, y, h) in const [
        (60.0, 232.0, 46.0),
        (96.0, 230.0, 62.0),
        (132.0, 234.0, 40.0),
        (300.0, 228.0, 40.0),
        (520.0, 222.0, 50.0),
        (556.0, 220.0, 66.0),
        (594.0, 224.0, 44.0),
        (760.0, 224.0, 58.0),
        (794.0, 228.0, 40.0),
      ]) {
        _pine(c, x, y, h, dark);
      }
      for (final (x, w, h) in const [
        (166.0, 74.0, 34.0),
        (382.0, 92.0, 40.0),
        (640.0, 70.0, 32.0),
      ]) {
        _cabin(c, x, 248, w, h, dark);
      }
      // đồi gần
      pour(
        c,
        svg(
          'M0 254 C140 238 280 242 420 248 C560 254 700 242 820 250 L820 300 L0 300 Z',
        ),
        [ink(0xFF4A6386, 0xFFFFFFFF), ink(0xFF34496A, 0xFFE3ECF5)],
      );
      c.drawPath(
        svg('M0 254 C140 238 280 242 420 248 C560 254 700 242 820 250'),
        stroke(ink(0xFF8FA8C8, 0xFFC5D5E6), 1.2),
      );
      for (final (x, y, h) in const [
        (30.0, 266.0, 34.0),
        (486.0, 262.0, 30.0),
        (700.0, 262.0, 36.0),
      ]) {
        _pine(c, x, y, h, dark);
      }
    });
  });
}

/// Cây thông 3 tầng phủ tuyết, gốc tại ([x], [y]), cao [h].
void _pine(Canvas c, double x, double y, double h, bool dark) {
  final green = dark
      ? const [Color(0xFF2C6150), Color(0xFF173A31)]
      : const [Color(0xFF6FA88C), Color(0xFF3F7D65)];
  final snow = fill(dark ? const Color(0xFFDDEAF7) : Colors.white);
  placed(c, Offset(x, y), () {
    c.drawRect(
      Rect.fromLTRB(-h * .05, -h * .16, h * .05, 0),
      fill(const Color(0xFF5A4030)),
    );
    for (var i = 2; i >= 0; i--) {
      final top = -h * (1 - i * .24);
      final bottom = -h * (.42 - i * .14);
      final w = h * (.26 + i * .09);
      pour(
        c,
        polygon([Offset(0, top), Offset(w, bottom), Offset(-w, bottom)]),
        green,
        across: true,
      );
      c.drawPath(
        Path()
          ..moveTo(-w, bottom)
          ..quadraticBezierTo(0, bottom - h * .1, w, bottom)
          ..quadraticBezierTo(0, bottom + h * .04, -w, bottom)
          ..close(),
        snow,
      );
    }
    c.drawPath(
      polygon([
        Offset(0, -h),
        Offset(h * .08, -h * .88),
        Offset(-h * .08, -h * .88),
      ]),
      snow,
    );
  });
}

void _cabin(Canvas c, double x, double y, double w, double h, bool dark) {
  Color ink(int d, int l) => Color(dark ? d : l);
  final snow = ink(0xFFE3EEF9, 0xFFFFFFFF);
  // ống khói + khói
  final chimney = Rect.fromLTRB(
    x + w * .66,
    y - h - h * .72,
    x + w * .8,
    y - h - h * .1,
  );
  c.drawRect(chimney, fill(ink(0xFF5B5662, 0xFFA59A9A)));
  c.drawRect(
    Rect.fromLTRB(
      chimney.left - 1.5,
      chimney.top - 3,
      chimney.right + 1.5,
      chimney.top + 1,
    ),
    fill(snow),
  );
  for (var i = 0; i < 3; i++) {
    c.drawCircle(
      Offset(chimney.center.dx + i * 5, chimney.top - 7 - i * 9),
      3.4 + i * 1.8,
      blurPaint(ink(0xFF8A9BB4, 0xFFB8C4D4).thin(.32 - i * .08), 2.5),
    );
  }
  // tường gỗ
  final wall = Rect.fromLTRB(x, y - h, x + w, y);
  c.drawRect(
    wall,
    shade(wall, [ink(0xFF5A3F33, 0xFFB98B66), ink(0xFF3F2B23, 0xFF9A6E4E)]),
  );
  final grain = stroke(Colors.black.thin(.15), .8);
  for (var yy = y - h + 5; yy < y; yy += 5) {
    c.drawLine(Offset(x, yy), Offset(x + w, yy), grain);
  }
  // cửa sổ sáng + cửa ra vào
  final window = Rect.fromCenter(
    center: Offset(x + w * .3, y - h * .55),
    width: w * .22,
    height: h * .36,
  );
  halo(c, window.center, w * .32, const Color(0xFFFFB347), dark ? .6 : .38);
  c.drawRect(window, fill(const Color(0xFFFFD27A)));
  final bar = stroke(ink(0xFF3F2B23, 0xFF7A563C), 1.2);
  c.drawLine(window.topCenter, window.bottomCenter, bar);
  c.drawLine(window.centerLeft, window.centerRight, bar);
  c.drawRect(window, bar);
  c.drawRect(
    Rect.fromLTRB(
      window.left - 1.5,
      window.bottom,
      window.right + 1.5,
      window.bottom + 2.4,
    ),
    fill(snow),
  );
  c.drawRect(
    Rect.fromLTRB(x + w * .6, y - h * .64, x + w * .8, y),
    fill(ink(0xFF2E201A, 0xFF6E4A34)),
  );
  // mái phủ tuyết
  final ridge = Offset(x + w / 2, y - h - h * .7);
  c.drawPath(
    polygon([Offset(x - 6, y - h), ridge, Offset(x + w + 6, y - h)]),
    fill(ink(0xFF3B2A24, 0xFF7A5442)),
  );
  final eave = Path()
    ..moveTo(x - 7, y - h + 1)
    ..lineTo(ridge.dx, ridge.dy - 1)
    ..lineTo(x + w + 7, y - h + 1);
  c.drawPath(
    eave.shift(const Offset(0, 1.6)),
    stroke(ink(0xFF9FB6D0, 0xFFC9D8E8), 5.5),
  );
  c.drawPath(eave, stroke(snow, 5.5));
}

/// Cột đèn quấn vòng nguyệt quế, xe trượt chở quà, thông nhỏ.
void _lampSled(Canvas c, bool dark) {
  Color ink(int d, int l) => Color(dark ? d : l);
  _pine(c, 96, 318, 96, dark);
  _pine(c, 130, 324, 62, dark);
  // cột đèn
  final iron = ink(0xFF2E3440, 0xFF5A6478);
  c.drawRect(const Rect.fromLTRB(372, 112, 380, 310), fill(iron));
  c.drawPath(
    polygon(const [
      Offset(364, 318),
      Offset(368, 304),
      Offset(384, 304),
      Offset(388, 318),
    ]),
    fill(iron),
  );
  halo(c, const Offset(376, 98), 96, const Color(0xFFFFC46B), dark ? .5 : .4);
  final glass = Rect.fromLTRB(364, 84, 388, 112);
  c.drawRect(glass, shade(glass, const [Color(0xFFFFF4D0), Color(0xFFFFC35C)]));
  final frame = stroke(iron, 1.6);
  c.drawRect(glass, frame);
  c.drawLine(const Offset(376, 84), const Offset(376, 112), frame);
  c.drawRect(const Rect.fromLTRB(361, 111, 391, 116), fill(iron));
  c.drawPath(
    polygon(const [Offset(358, 85), Offset(376, 70), Offset(394, 85)]),
    fill(iron),
  );
  c.drawPath(
    svg(
      'M356 86 C362 76 370 70 376 69 C382 70 390 76 396 86 C388 82 364 82 356 86 Z',
    ),
    fill(ink(0xFFE3EEF9, 0xFFFFFFFF)),
  );
  c.drawCircle(const Offset(376, 66), 2.6, fill(iron));
  // vòng nguyệt quế
  const wreath = Offset(376, 200);
  for (var i = 0; i < 18; i++) {
    final a = i * math.pi / 9;
    placed(c, wreath + polar(a, 15), rot: a + math.pi / 2, () {
      c.drawOval(
        const Rect.fromLTRB(-6, -3, 6, 3),
        fill(i.isEven ? const Color(0xFF2E7D4F) : const Color(0xFF3F9A62)),
      );
    });
  }
  for (final a in const [.4, 1.5, 2.6, 3.6, 4.7, 5.7]) {
    c.drawCircle(wreath + polar(a, 16), 2.2, fill(const Color(0xFFE53950)));
  }
  ribbonBow(c, wreath + const Offset(0, 15), const Color(0xFFE53950), 9);
  // xe trượt
  final runner = stroke(ink(0xFF6B4A2E, 0xFF8A5E3A), 4);
  c.drawPath(svg('M150 320 L300 320 C320 320 330 310 326 298'), runner);
  for (final x in const [176.0, 236.0, 290.0]) {
    c.drawLine(
      Offset(x, 320),
      Offset(x, 302),
      stroke(ink(0xFF6B4A2E, 0xFF8A5E3A), 3),
    );
  }
  final seat = polygon(const [
    Offset(156, 302),
    Offset(300, 302),
    Offset(294, 288),
    Offset(162, 288),
  ]);
  pour(c, seat, const [Color(0xFFD9534F), Color(0xFFA8323A)]);
  c.drawLine(
    const Offset(160, 291),
    const Offset(296, 291),
    stroke(_gold, 1.4),
  );
  c.drawPath(
    svg('M162 289 C150 272 150 256 164 252'),
    stroke(const Color(0xFFA8323A), 4.5),
  );
  giftBox(
    c,
    const Rect.fromLTRB(176, 250, 230, 288),
    const Color(0xFF2E9E63),
    _gold,
  );
  giftBox(
    c,
    const Rect.fromLTRB(228, 262, 272, 288),
    const Color(0xFF5AB4FF),
    Colors.white,
    dots: true,
  );
  giftBox(
    c,
    const Rect.fromLTRB(194, 222, 226, 242),
    _gold,
    const Color(0xFFE53950),
  );
  // gò tuyết phía trước
  pour(
    c,
    svg('M40 330 C120 306 250 304 340 312 C390 306 430 308 450 312 L450 330 Z'),
    [ink(0xFF4A6386, 0xFFFFFFFF), ink(0xFF34496A, 0xFFE3ECF5)],
  );
  c.drawPath(
    svg('M40 330 C120 306 250 304 340 312 C390 306 430 308 450 312'),
    stroke(ink(0xFF8FA8C8, 0xFFC5D5E6), 1.2),
  );
}

// ============================================================
// GÒ TUYẾT
// ============================================================

const _bankSize = Size(400, 70);

void _snowbank(Canvas c, bool dark) {
  final top = dark ? const Color(0xFF3B5274) : const Color(0xFFEAF2FA);
  final deep = dark ? const Color(0xFF26385A) : const Color(0xFFCFDDEB);
  double crest(double x) =>
      34 +
      7 * math.sin(x / 400 * 4 * math.pi) +
      2 * math.sin(x / 400 * 10 * math.pi + 1);
  final edge = Path()..moveTo(0, crest(0));
  for (var x = 4.0; x <= 400; x += 4) {
    edge.lineTo(x, crest(x));
  }
  final drift = Path.from(edge)
    ..lineTo(400, 70)
    ..lineTo(0, 70)
    ..close();
  pour(c, drift, [top, deep]);
  c.drawPath(edge, stroke(dark ? const Color(0xFF8FA8C8) : Colors.white, 1.4));
  final rnd = math.Random(9);
  for (var i = 0; i < 34; i++) {
    final x = rnd.nextDouble() * 400;
    final y = crest(x) + 4 + rnd.nextDouble() * (66 - crest(x));
    final a = .35 + .5 * rnd.nextDouble();
    for (final dx in const [-400.0, 0.0, 400.0]) {
      c.drawCircle(
        Offset(x + dx, y),
        .8,
        fill((dark ? Colors.white : const Color(0xFF7FA9D6)).thin(a)),
      );
    }
  }
}
