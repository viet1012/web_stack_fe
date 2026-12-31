import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'goat_art.dart';
import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Xuân năm Mùi: đồng cỏ mùa xuân có đàn dê gặm cỏ dưới cây đào, cây mai,
/// mái nhà tranh dán câu đối; góc phải là cành mai trên mâm bánh chưng, dưa
/// hấu, lì xì. Vật chính là chú dê đeo chuông cúi đầu chúc Tết, bên cạnh dê
/// con nhảy tung tăng.
class XuanMuiKit extends HolidayKit {
  const XuanMuiKit();

  @override
  String get id => 'xuanmui';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    KitDrop(
      const Size(16, 16),
      (c, dark) => paintBloom(c, Offset.zero, 6.5, 0, Bloom.mai),
      weight: 2,
      flip: false,
      min: .5,
      max: .9,
    ),
    KitDrop(
      const Size(16, 16),
      (c, dark) => paintBloom(c, Offset.zero, 6.5, 0, Bloom.dao),
      flip: false,
      min: .5,
      max: .9,
    ),
    KitDrop(
      const Size(10, 12),
      (c, dark) => _petal(c, Bloom.mai),
      weight: 2,
      min: .6,
    ),
    KitDrop(const Size(10, 12), (c, dark) => _petal(c, Bloom.dao), min: .6),
    KitDrop(
      const Size(14, 14),
      (c, dark) => twinkle(
        c,
        Offset.zero,
        4.6,
        dark ? _gold : const Color(0xFFC98510),
        dark ? 1 : .95,
      ),
      weight: 2,
      flip: false,
      min: .5,
      max: 1,
    ),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 18000;

  // ---------------------------------------------------------- dây mép trên

  static final _hangs = [
    KitHang(
      const Size(34, 34),
      (c, dark) => halo(c, Offset.zero, 15, _gold, dark ? .5 : .3),
      at: const [(.2, 15, 1), (.5, 16, 1.1), (.8, 15, 1)],
      swing: 0,
      centered: true,
      blink: true,
    ),
    KitHang(
      const Size(16, 28),
      _liXi,
      at: const [(.2, 0, 1), (.5, 0, 1.1), (.8, 0, 1)],
    ),
    KitHang(
      const Size(18, 18),
      (c, dark) => paintBloom(c, Offset.zero, 7, .3, Bloom.mai),
      at: const [
        (.04, 0, 1),
        (.12, 0, .8),
        (.29, 0, .9),
        (.41, 0, .8),
        (.59, 0, .8),
        (.71, 0, .9),
        (.88, 0, .8),
        (.96, 0, 1),
      ],
      swing: .05,
      centered: true,
    ),
    KitHang(
      const Size(18, 18),
      (c, dark) => paintBloom(c, Offset.zero, 7, .9, Bloom.dao),
      at: const [(.08, 0, .8), (.35, 0, .9), (.65, 0, .9), (.92, 0, .8)],
      swing: .05,
      centered: true,
    ),
    KitHang(
      const Size(14, 36),
      _coins,
      at: const [(.35, 0, 1), (.65, 0, 1)],
      swing: .1,
    ),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x80D9B26A) : const Color(0x99B08A50);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('dong', Size(820, 300), _pasture, x: .03, lift: 20),
    KitScene(
      'mam',
      Size(450, 330),
      _tetCorner,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .92,
      lightAlpha: .96,
    ),
  ];
  static const _strip = KitStrip(_meadowSize, _meadow);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- dê chúc Tết

  @override
  void prop(Canvas c, double v, double k) {
    // cúi đầu chúc Tết 1 lần mỗi vòng, còn lại gật gù nhẹ
    final bow = v > .5 && v < .74 ? math.sin(math.pi * (v - .5) / .24) : 0.0;
    final nod = .05 * wave(v, 3) + .6 * bow;
    stampArea(
      c,
      'xuanmui.grass',
      const Rect.fromLTRB(0, 96, 120, 120),
      k,
      _groundTuft,
    );
    c.save();
    c.translate(0, 22);
    GoatArt.tail(c, .35 * wave(v, 8));
    stampArea(
      c,
      'xuanmui.body',
      const Rect.fromLTRB(14, 30, 100, 100),
      k,
      (c) => GoatArt.body(c),
    );
    placed(c, GoatArt.neck, rot: nod, () {
      c.translate(-GoatArt.neck.dx, -GoatArt.neck.dy);
      stampArea(
        c,
        'xuanmui.head',
        const Rect.fromLTRB(60, 6, 114, 70),
        k,
        GoatArt.head,
      );
    });
    c.restore();
    // hoa mai rơi trước mặt
    for (var i = 0; i < 2; i++) {
      final t = (v * 2 + i * .5) % 1;
      final p = Offset(96 + 9 * wave(v, 4, i * .3) - i * 70, -4 + 112 * t);
      paintBloom(c, p, 5, t * 6 + i, Bloom.mai);
    }
    for (final (i, p) in const [
      Offset(14, 28),
      Offset(112, 22),
      Offset(10, 84),
    ].indexed) {
      twinkle(c, p, 3.2, _gold, math.max(0, wave(v, 3, i * .33)));
    }
  }

  // ---------------------------------------------------------- dê con nhảy

  static const _kid = .56;

  @override
  double get companionWidth => 72;

  @override
  void companion(Canvas c, double v, double k) {
    final p = (v * 4) % 1;
    final h = p < .5 ? 13 * math.sin(2 * math.pi * p) : 0.0;
    final squash = p >= .5 && p < .62
        ? 1 - .1 * math.sin(math.pi * (p - .5) / .12)
        : 1.0;
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(36, 116.6),
        width: 44 * (1 - h / 36),
        height: 3.6,
      ),
      fill(Colors.black.thin(.22 * (1 - h / 26))),
    );
    c.save();
    c.translate(36, 118);
    c.scale(1 + (1 - squash) * .6, squash);
    c.translate(-36, -118 - h);
    stampProp(c, 'xuanmui.kid', companionWidth, k, (c) {
      c.translate(70, 118 - GoatArt.size.height * _kid);
      c.scale(-_kid, _kid);
      GoatArt.paint(c, nod: -.08, wag: .3, shadow: false);
    });
    c.restore();
  }
}

// ============================================================
// MÀU + HẠT + ĐỒ TREO
// ============================================================

const _gold = Color(0xFFFFCB57);
const _red = [Color(0xFFE8394F), Color(0xFFB71C33)];

void _petal(Canvas c, Bloom b) {
  placed(c, const Offset(0, 5), () {
    c.drawPath(
      petalPath(10),
      shade(const Rect.fromLTRB(-5, -10, 5, 0), [b.petal[2], b.petal[0]]),
    );
  });
}

void _liXi(Canvas c, bool dark) {
  c.drawLine(Offset.zero, const Offset(0, 5), stroke(_gold, .7));
  final body = RRect.fromLTRBR(-6.5, 5, 6.5, 24, const Radius.circular(1.5));
  c.drawRRect(body, shade(body.outerRect, _red));
  c.drawPath(
    polygon(const [Offset(-6.5, 5.5), Offset(0, 11.5), Offset(6.5, 5.5)]),
    fill(const Color(0xFF9E1428)),
  );
  c.drawRRect(body.deflate(1.2), stroke(_gold.thin(.8), .5));
  c.drawCircle(const Offset(0, 11.5), 2.6, fill(_gold));
  placed(c, const Offset(0, 18.5), () {
    c.drawPath(starShape(2.4, points: 4, inner: .4), fill(_gold.thin(.9)));
  });
}

void _coin(Canvas c, Offset o, double r) {
  c.drawCircle(
    o,
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.3, -.35),
        colors: const [Color(0xFFFFF1B8), Color(0xFFF2B53A), Color(0xFFB8761A)],
        stops: const [0, .55, 1],
      ).createShader(Rect.fromCircle(center: o, radius: r)),
  );
  c.drawCircle(o, r * .78, stroke(const Color(0xFFB8761A).thin(.7), .5));
  c.drawRect(
    Rect.fromCenter(center: o, width: r * .5, height: r * .5),
    fill(const Color(0xFF8A5A14)),
  );
}

void _coins(Canvas c, bool dark) {
  c.drawLine(Offset.zero, const Offset(0, 25), stroke(_red[0], .9));
  _coin(c, const Offset(0, 9), 4.6);
  _coin(c, const Offset(0, 19), 4.6);
  final strand = stroke(_red[0], .8);
  for (var i = -2; i <= 2; i++) {
    c.drawLine(const Offset(0, 25), Offset(i * .9, 34), strand);
  }
}

void _groundTuft(Canvas c) {
  final blade = stroke(const Color(0xFF5E9A52), 1.5);
  for (final (x, dx, h) in const [
    (16.0, -3.0, 9.0),
    (20.0, 1.0, 12.0),
    (24.0, 3.0, 8.0),
    (96.0, -2.0, 10.0),
    (100.0, 2.0, 13.0),
    (105.0, 4.0, 8.0),
  ]) {
    c.drawPath(
      Path()
        ..moveTo(x, 118)
        ..quadraticBezierTo(x + dx * .3, 118 - h * .6, x + dx, 118 - h),
      blade,
    );
  }
  paintBloom(c, const Offset(22, 110), 3.6, .4, Bloom.mai);
  paintBloom(c, const Offset(104, 108), 3.2, 1.2, Bloom.dao);
}

// ============================================================
// ĐỒNG CỎ MÙA XUÂN
// ============================================================

/// Dê đứng tại [foot] (chân chạm đất), cỡ [s]; [left] = quay sang trái.
void _goat(
  Canvas c,
  Offset foot,
  double s, {
  bool left = false,
  double nod = 0,
}) {
  placed(c, foot, () {
    c.scale(left ? -s : s, s);
    c.translate(-60, -96);
    GoatArt.paint(c, nod: nod);
  });
}

/// Mây cát tường: viền vàng, xoắn ốc bên trong.
void _cloud(Canvas c, Offset o, double s, bool dark) {
  placed(c, o, k: s, () {
    var shape = Path()
      ..addRRect(RRect.fromLTRBR(-42, 4, 48, 18, const Radius.circular(7)));
    for (final (x, y, r) in const [
      (-26.0, 4.0, 14.0),
      (-5.0, -6.0, 20.0),
      (19.0, 2.0, 15.0),
      (37.0, 8.0, 9.0),
    ]) {
      shape = Path.combine(
        PathOperation.union,
        shape,
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
      );
    }
    c.drawPath(
      shape,
      fill(dark ? const Color(0x2EFFFFFF) : const Color(0xE6FFFFFF)),
    );
    final line = stroke(
      dark ? const Color(0x66FFE2A0) : const Color(0xCCE2B96A),
      1.4,
    );
    c.drawPath(shape, line);
    c.drawArc(
      Rect.fromCircle(center: const Offset(-5, -3), radius: 8),
      math.pi * .2,
      math.pi * 1.5,
      false,
      line,
    );
    c.drawArc(
      Rect.fromCircle(center: const Offset(-5, -3), radius: 3.6),
      math.pi * 1.2,
      math.pi * 1.3,
      false,
      line,
    );
    c.drawArc(
      Rect.fromCircle(center: const Offset(20, 5), radius: 5.5),
      math.pi * 1.1,
      math.pi * 1.4,
      false,
      line,
    );
  });
}

void _pasture(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);
  fading(c, area, Alignment.centerRight, .72, () {
    fading(c, area, Alignment.centerLeft, .76, () {
      halo(
        c,
        const Offset(170, 96),
        130,
        const Color(0xFFFFD98A),
        dark ? .22 : .45,
      );
      _cloud(c, const Offset(310, 70), 1.0, dark);
      _cloud(c, const Offset(650, 46), .8, dark);
      pour(
        c,
        svg(
          'M0 206 C90 170 190 166 280 188 C370 160 470 158 560 182 '
          'C650 160 740 164 820 190 L820 300 L0 300 Z',
        ),
        [ink(0xFF24423C, 0xFFD4EAD0), ink(0xFF1B3530, 0xFFBEDDB8)],
      );
      paintBranch(
        c,
        from: const Offset(112, 252),
        angle: -math.pi / 2 - .12,
        length: 170,
        width: 8,
        seed: 3,
        bloom: Bloom.dao,
        bloomSize: 7,
      );
      paintBranch(
        c,
        from: const Offset(726, 248),
        angle: -math.pi / 2 + .18,
        length: 150,
        width: 7,
        seed: 9,
        bloom: Bloom.mai,
        bloomSize: 7,
      );
      _hut(c, 548, 246, dark);
      pour(
        c,
        svg(
          'M0 240 C160 226 320 230 480 236 C620 240 720 232 820 240 '
          'L820 300 L0 300 Z',
        ),
        [ink(0xFF2C5A3E, 0xFFA9D6A0), ink(0xFF1E4430, 0xFF86C07E)],
      );
      final rnd = math.Random(4);
      for (var i = 0; i < 60; i++) {
        final p = Offset(
          20 + rnd.nextDouble() * 780,
          246 + rnd.nextDouble() * 40,
        );
        c.drawCircle(
          p,
          1 + rnd.nextDouble() * .8,
          fill(
            (i.isEven ? Bloom.mai : Bloom.dao).petal[1].thin(dark ? .7 : .9),
          ),
        );
      }
      _goat(c, const Offset(250, 262), .4, nod: .45);
      _goat(c, const Offset(340, 260), .62, nod: .55);
      _goat(c, const Offset(432, 264), .42, left: true);
    });
  });
}

/// Mái nhà tranh, cửa dán câu đối đỏ.
void _hut(Canvas c, double x, double y, bool dark) {
  Color ink(int d, int l) => Color(dark ? d : l);
  const w = 84.0, h = 36.0;
  final wall = Rect.fromLTRB(x, y - h, x + w, y);
  c.drawRect(
    wall,
    shade(wall, [ink(0xFF6B5A4A, 0xFFE8D2AE), ink(0xFF4E4034, 0xFFD2B88E)]),
  );
  final door = Rect.fromLTRB(x + w * .4, y - h * .7, x + w * .6, y);
  c.drawRect(door, fill(ink(0xFF2E2420, 0xFF7A5A40)));
  for (final dx in const [-9.0, 9.0]) {
    final strip = Rect.fromCenter(
      center: Offset(
        door.center.dx + dx + (dx < 0 ? -w * .1 : w * .1),
        y - h * .38,
      ),
      width: 5.5,
      height: h * .6,
    );
    c.drawRect(strip, fill(const Color(0xFFD7263D)));
    for (var i = 0; i < 4; i++) {
      c.drawCircle(
        Offset(strip.center.dx, strip.top + 3 + i * strip.height / 4),
        .9,
        fill(_gold),
      );
    }
  }
  final roof = svg(
    'M${x - 12} ${y - h + 4} C${x + 8} ${y - h - 20} ${x + w / 2 - 10} '
    '${y - h - 34} ${x + w / 2} ${y - h - 36} C${x + w / 2 + 10} ${y - h - 34} '
    '${x + w - 8} ${y - h - 20} ${x + w + 12} ${y - h + 4} Z',
  );
  pour(c, roof, [ink(0xFF8A7448, 0xFFE2C17A), ink(0xFF6A5634, 0xFFC49A52)]);
  final straw = stroke(ink(0xFF5A4A2C, 0xFFB08440).thin(.6), .9);
  for (var i = 0; i < 9; i++) {
    final tx = x - 4 + i * (w + 8) / 8;
    c.drawLine(
      Offset(tx, y - h + 2),
      Offset(x + w / 2 + (tx - x - w / 2) * .35, y - h - 26),
      straw,
    );
  }
}

// ============================================================
// GÓC TẾT: CÀNH MAI, BÁNH CHƯNG, DƯA HẤU, LÌ XÌ
// ============================================================

void _tetCorner(Canvas c, bool dark) {
  paintBranch(
    c,
    from: const Offset(456, 290),
    angle: -math.pi * .72,
    length: 300,
    width: 10,
    seed: 27,
    bloom: Bloom.mai,
    bloomSize: 11,
    accent: Bloom.dao,
    droop: .25,
  );
  // mâm sơn mài
  const tray = Rect.fromLTRB(170, 300, 440, 330);
  c.drawOval(
    tray.shift(const Offset(0, 3)),
    blurPaint(Colors.black.thin(dark ? .45 : .2), 3),
  );
  c.drawOval(tray, shade(tray, const [Color(0xFFC0392B), Color(0xFF7B1E1E)]));
  c.drawOval(tray.deflate(3), stroke(_gold.thin(.85), 1.4));
  _banhChung(c, const Rect.fromLTRB(196, 268, 266, 314));
  _banhChung(c, const Rect.fromLTRB(206, 230, 256, 268));
  _watermelon(c, const Offset(322, 288), 28);
  _melonSlice(c, const Offset(380, 312));
  for (final (x, y, rot) in const [(418.0, 300.0, .25), (402.0, 306.0, -.15)]) {
    placed(c, Offset(x, y), rot: rot, k: 1.6, () {
      c.translate(0, -14);
      _liXi(c, dark);
    });
  }
}

void _banhChung(Canvas c, Rect f) {
  final dx = f.width * .22, dy = f.width * .16;
  final top = polygon([
    f.topLeft,
    f.topLeft + Offset(dx, -dy),
    f.topRight + Offset(dx, -dy),
    f.topRight,
  ]);
  final side = polygon([
    f.topRight,
    f.topRight + Offset(dx, -dy),
    f.bottomRight + Offset(dx, -dy),
    f.bottomRight,
  ]);
  c.drawRect(
    f,
    shade(f, const [Color(0xFF4E8B3A), Color(0xFF2F6B2A)], across: true),
  );
  c.drawPath(top, fill(const Color(0xFF7FB35E)));
  c.drawPath(side, fill(const Color(0xFF285A22)));
  final vein = stroke(const Color(0xFF9CCB7A).thin(.45), .8);
  for (var i = 1; i < 4; i++) {
    final x = f.left + f.width * i / 4 + 3;
    c.drawLine(Offset(x, f.top + 2), Offset(x - 5, f.bottom - 2), vein);
  }
  final tie = stroke(const Color(0xFFEAD7A6), 1.8);
  for (final t in const [1 / 3, 2 / 3]) {
    final x = f.left + f.width * t, y = f.top + f.height * t;
    c.drawLine(Offset(x, f.top), Offset(x, f.bottom), tie);
    c.drawLine(Offset(f.left, y), Offset(f.right, y), tie);
    c.drawLine(Offset(x, f.top), Offset(x + dx, f.top - dy), tie);
    c.drawLine(
      Offset(f.left + dx * t, f.top - dy * t),
      Offset(f.right + dx * t, f.top - dy * t),
      tie,
    );
    c.drawLine(Offset(f.right, y), Offset(f.right + dx, y - dy), tie);
  }
}

void _watermelon(Canvas c, Offset o, double r) {
  final ball = Path()..addOval(Rect.fromCircle(center: o, radius: r));
  c.drawPath(
    ball,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.35, -.4),
        colors: const [Color(0xFF7CC46A), Color(0xFF2F7D32), Color(0xFF1B4D20)],
        stops: const [0, .55, 1],
      ).createShader(Rect.fromCircle(center: o, radius: r)),
  );
  inside(c, ball, () {
    final stripe = stroke(const Color(0xFF14401A).thin(.75), r * .14);
    for (var i = -3; i <= 3; i++) {
      final x = o.dx + i * r * .3;
      c.drawPath(
        Path()
          ..moveTo(x, o.dy - r)
          ..quadraticBezierTo(x + i * r * .12 + 3, o.dy, x, o.dy + r),
        stripe,
      );
    }
  });
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(-r * .4, -r * .45),
      width: r * .5,
      height: r * .3,
    ),
    fill(Colors.white.thin(.35)),
  );
}

void _melonSlice(Canvas c, Offset o) {
  placed(c, o, rot: -.25, () {
    c.drawPath(
      svg('M-24 0 L24 0 C24 -26 -24 -26 -24 0 Z'),
      fill(const Color(0xFF2F7D32)),
    );
    c.drawPath(
      svg('M-21 0 L21 0 C21 -22 -21 -22 -21 0 Z'),
      fill(const Color(0xFFF4F1D0)),
    );
    c.drawPath(
      svg('M-19 0 L19 0 C19 -19 -19 -19 -19 0 Z'),
      fill(const Color(0xFFE53950)),
    );
    for (final (x, y) in const [
      (-10.0, -6.0),
      (-3.0, -10.0),
      (5.0, -9.0),
      (11.0, -5.0),
      (0.0, -4.0),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 1.8, height: 2.8),
        fill(const Color(0xFF1E1A1A)),
      );
    }
  });
}

// ============================================================
// THẢM CỎ HOA
// ============================================================

const _meadowSize = Size(360, 56);

void _meadow(Canvas c, bool dark) {
  final area = Offset.zero & _meadowSize;
  c.drawRect(
    area,
    shade(
      area,
      dark
          ? const [Color(0x00173226), Color(0xCC1B3A2B), Color(0xF0132A1F)]
          : const [Color(0x00D8EED8), Color(0xCCBFE2BF), Color(0xF0A5D3A5)],
      stops: const [0, .4, 1],
    ),
  );
  final rnd = math.Random(33);
  final blade = stroke(Color(dark ? 0xFF2F6A48 : 0xFF5FA36A), 1.2);
  for (var i = 0; i < 100; i++) {
    final x = rnd.nextDouble() * 360;
    final base = 34 + rnd.nextDouble() * 24;
    final h = 4 + rnd.nextDouble() * 9;
    final lean = (rnd.nextDouble() - .5) * 5;
    for (final dx in const [-360.0, 0.0, 360.0]) {
      c.drawLine(Offset(x + dx, base), Offset(x + dx + lean, base - h), blade);
    }
  }
  for (var i = 0; i < 16; i++) {
    final p = Offset(rnd.nextDouble() * 360, 30 + rnd.nextDouble() * 22);
    final rot = rnd.nextDouble() * 6;
    for (final dx in const [-360.0, 0.0, 360.0]) {
      paintBloom(
        c,
        p + Offset(dx, 0),
        3.4,
        rot,
        i.isEven ? Bloom.mai : Bloom.dao,
      );
    }
  }
}
