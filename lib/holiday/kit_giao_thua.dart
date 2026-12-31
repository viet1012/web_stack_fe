import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Đêm giao thừa: phố đêm bên sông, tháp đồng hồ điểm 12 giờ giữa pháo hoa,
/// bóng bay buộc vào hộp quà. Vật chính là đồng hồ báo thức reo mỗi khi kim
/// giây qua số 12, bên cạnh xô đá ướp chai sâm panh sủi bọt.
class GiaoThuaKit extends HolidayKit {
  const GiaoThuaKit();

  @override
  String get id => 'giaothua';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    for (final (i, color) in _party.indexed)
      KitDrop(
        const Size(6, 12),
        (c, dark) => _confetti(c, color, round: i == 3),
        weight: 2,
        min: .6,
        max: 1.1,
      ),
    KitDrop(const Size(14, 18), (c, dark) => _curl(c, _violet), min: .6),
    KitDrop(const Size(14, 18), (c, dark) => _curl(c, _teal), min: .6),
    KitDrop(
      const Size(16, 16),
      (c, dark) => twinkle(
        c,
        Offset.zero,
        5,
        dark ? _gold : _sparkLight,
        dark ? 1 : .95,
      ),
      weight: 3,
      flip: false,
      min: .5,
      max: 1,
    ),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 15000;

  // ---------------------------------------------------------- dây mép trên

  static const _bulbAt = [.05, .28, .39, .61, .72, .95];

  static final _hangs = [
    for (final (i, x) in _bulbAt.indexed) ...[
      KitHang(
        const Size(30, 30),
        (c, dark) => halo(c, Offset.zero, 13, _party[i % 4], dark ? .55 : .34),
        at: [(x, 9, 1)],
        swing: 0,
        centered: true,
        blink: true,
      ),
      KitHang(
        const Size(10, 16),
        (c, dark) => glassBulb(c, _party[i % 4]),
        at: [(x, 0, 1)],
        swing: .1,
      ),
    ],
    KitHang(
      const Size(24, 32),
      _starOrnament,
      at: const [(.17, 0, 1), (.83, 0, .85)],
    ),
    KitHang(
      const Size(44, 44),
      (c, dark) => halo(c, Offset.zero, 20, Colors.white, dark ? .32 : .22),
      at: const [(.5, 20, 1)],
      swing: 0,
      centered: true,
      blink: true,
    ),
    KitHang(const Size(24, 32), _discoBall, at: const [(.5, 0, 1)], swing: .05),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x80B9B0F0) : const Color(0x998C84C4);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('pho', Size(820, 300), _city, x: .04, lift: 26, maxWidth: .92),
    KitScene(
      'qua',
      Size(450, 330),
      _gifts,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .9,
      lightAlpha: .94,
    ),
  ];
  static const _strip = KitStrip(_riverSize, _river, flow: 7);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- đồng hồ reo

  @override
  void prop(Canvas c, double v, double k) {
    const face = Offset(60, 66);
    // chuông reo khi kim giây qua số 12 (đầu mỗi vòng)
    final ring = v < .16 ? math.sin(math.pi * v / .16) : 0.0;
    breathe(c, face, 54, .14 + .26 * ring);
    if (v < .34) {
      final t = v / .34;
      final ray = stroke(_gold.thin(.9 * (1 - t)), 1.6);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6 + math.pi / 12;
        c.drawLine(
          face + polar(a, 38 + 12 * t),
          face + polar(a, 43 + 11 * t),
          ray,
        );
      }
    }
    c.save();
    c.translate(60, 116);
    c.rotate(.06 * ring * wave(v, 64));
    c.translate(-60, -116);
    // búa gõ chuông, nằm sau vỏ
    placed(c, const Offset(60, 33), rot: .7 * ring * wave(v, 128), () {
      c.drawLine(Offset.zero, const Offset(0, -10), stroke(_bronze, 1.6));
      c.drawCircle(const Offset(0, -10.5), 2.6, fill(const Color(0xFFFFD36B)));
    });
    stampArea(
      c,
      'giaothua.clock',
      const Rect.fromLTRB(16, 14, 104, 118),
      k,
      _alarmClock,
    );
    final a = 2 * math.pi * v;
    final dir = Offset(math.sin(a), -math.cos(a));
    c.drawLine(face - dir * 5, face + dir * 23, stroke(_second, 1.1));
    c.drawCircle(face, 2.2, fill(_goldDeep));
    c.restore();
    // giấy kim tuyến bung lên
    if (v < .4) {
      final t = v / .4;
      for (var i = 0; i < 10; i++) {
        final a = -math.pi / 2 + (i - 4.5) * .3;
        final speed = 20.0 + (i * 7) % 11;
        final p =
            const Offset(60, 26) + polar(a, speed * t) + Offset(0, 40 * t * t);
        placed(c, p, rot: t * 9 + i, () {
          c.drawRect(
            const Rect.fromLTRB(-2, -1, 2, 1),
            fill(_party[i % 4].thin(1 - t)),
          );
        });
      }
    }
  }

  // ---------------------------------------------------------- sâm panh

  @override
  double get companionWidth => 64;

  @override
  void companion(Canvas c, double v, double k) {
    stampProp(c, 'giaothua.champagne', companionWidth, k, _champagne);
    // bọt li ti trong ly
    inside(c, _bowl, () {
      for (var i = 0; i < 7; i++) {
        final t = (v * 3 + i / 7) % 1;
        final x =
            53 + (i % 5 - 2) * 1.5 * (.3 + .7 * t) + .6 * wave(v, 6, i * .3);
        c.drawCircle(
          Offset(x, 92 - 22 * t),
          .7 + .4 * t,
          fill(Colors.white.thin(.85 * math.sin(math.pi * t))),
        );
      }
    });
    // ga bốc lên từ miệng chai
    for (var i = 0; i < 4; i++) {
      final t = (v * 2 + i / 4) % 1;
      final p = _mouth + Offset(2.2 * wave(v, 4, i * .25), -16 * t);
      c.drawCircle(
        p,
        1.4 - t,
        fill(const Color(0xFFFFF4CC).thin(.75 * (1 - t))),
      );
    }
  }
}

// ============================================================
// MÀU + ĐỒ TREO + HẠT
// ============================================================

const _gold = Color(0xFFFFCB57);
const _goldDeep = Color(0xFFE09A1F);
const _bronze = Color(0xFF9A6A1C);
const _violet = Color(0xFF8E7CFF);
const _teal = Color(0xFF41C9BD);
const _pink = Color(0xFFFF7EB6);
const _second = Color(0xFFE5487D);
const _sparkLight = Color(0xFFC98510);
const _party = [_gold, _violet, _teal, _pink];

void _confetti(Canvas c, Color color, {bool round = false}) {
  if (round) {
    c.drawCircle(Offset.zero, 2.6, fill(color));
    return;
  }
  c.drawRect(const Rect.fromLTRB(-2.2, -5, 2.2, 5), fill(color));
  c.drawRect(const Rect.fromLTRB(-2.2, -5, 0, 5), fill(Colors.white.thin(.25)));
}

final _curlPath = svg('M-5 -7 C3 -7 3 -2 -1 0 C-5 2 -4 7 5 7');

void _curl(Canvas c, Color color) => c.drawPath(_curlPath, stroke(color, 2.2));

void _starOrnament(Canvas c, bool dark) {
  c.drawLine(Offset.zero, const Offset(0, 10), stroke(_gold, .7));
  placed(c, const Offset(0, 19.5), () {
    final star = starShape(9, inner: .48);
    pour(c, star, const [
      Color(0xFFFFF0B3),
      Color(0xFFFFC340),
      Color(0xFFD58A12),
    ]);
    c.drawPath(star, stroke(const Color(0xFFB87A10).thin(.7), .7));
    c.drawPath(starShape(4.6, inner: .48), stroke(Colors.white.thin(.55), .8));
  });
}

void _discoBall(Canvas c, bool dark) {
  c.drawLine(
    Offset.zero,
    const Offset(0, 9),
    stroke(const Color(0xFFB8BCC8), .8),
  );
  const o = Offset(0, 19);
  final ball = Path()..addOval(Rect.fromCircle(center: o, radius: 9));
  c.drawPath(
    ball,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.35, -.4),
        colors: [Color(0xFFFFFFFF), Color(0xFFC9CEDB), Color(0xFF6E7488)],
        stops: [0, .5, 1],
      ).createShader(Rect.fromCircle(center: o, radius: 9)),
  );
  inside(c, ball, () {
    final grid = stroke(const Color(0xFF5B6075).thin(.55), .45);
    for (var y = -9.0; y <= 9; y += 3) {
      c.drawLine(o + Offset(-9, y), o + Offset(9, y), grid);
    }
    for (var i = -3; i <= 3; i++) {
      c.drawOval(
        Rect.fromCenter(center: o, width: (i.abs() * 6).toDouble(), height: 18),
        grid,
      );
    }
    final rnd = math.Random(4);
    for (var i = 0; i < 9; i++) {
      final at =
          o + Offset(rnd.nextDouble() * 14 - 7, rnd.nextDouble() * 14 - 7);
      c.drawRect(
        Rect.fromCenter(center: at, width: 2.6, height: 2.4),
        fill(_party[i % 4].thin(.55)),
      );
    }
  });
  twinkle(c, o + const Offset(-3.5, -4), 3, Colors.white, .9);
}

// ============================================================
// ĐỒNG HỒ BÁO THỨC + XÔ SÂM PANH
// ============================================================

void _alarmClock(Canvas c) {
  const face = Offset(60, 66);
  groundShadow(c, 60, 66);
  // chân
  for (final s in const [-1.0, 1.0]) {
    c.drawLine(
      face + Offset(s * 22, 24),
      Offset(60 + s * 30, 114),
      stroke(_bronze, 4),
    );
    c.drawCircle(Offset(60 + s * 30, 114.5), 3, fill(const Color(0xFFD9A034)));
  }
  // 2 quả chuông
  final dome = svg('M-13 5 C-13 -8 -7 -13 0 -13 C7 -13 13 -8 13 5 Z');
  for (final s in const [-1.0, 1.0]) {
    placed(c, face + polar(-math.pi / 2 + s * .56, 37), rot: s * .56, () {
      c.drawLine(const Offset(0, 4), const Offset(0, 10), stroke(_bronze, 2.4));
      pour(c, dome, _metal, across: true);
      c.drawPath(dome, stroke(_bronze.thin(.6), .8));
      c.drawCircle(const Offset(0, -14), 2.2, fill(const Color(0xFFF0B73A)));
      c.drawPath(
        svg('M-8 -2 C-8 -7 -5 -9 -2 -10'),
        stroke(Colors.white.thin(.6), 1.4),
      );
    });
  }
  // vỏ, viền, mặt số
  final rim = Rect.fromCircle(center: face, radius: 35);
  c.drawCircle(
    face,
    35,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: _metal,
      ).createShader(rim),
  );
  c.drawCircle(
    face,
    30.5,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB8761A), Color(0xFFFFE08A)],
      ).createShader(rim),
  );
  c.drawCircle(
    face,
    28.5,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.2, -.3),
        colors: [Color(0xFFFFFDF5), Color(0xFFFFF3D6), Color(0xFFF1DBA8)],
        stops: [0, .6, 1],
      ).createShader(Rect.fromCircle(center: face, radius: 28.5)),
  );
  const ink = Color(0xFF4E3B24);
  for (var i = 0; i < 60; i++) {
    final a = i * math.pi / 30;
    final hour = i % 5 == 0, quarter = i % 15 == 0;
    c.drawLine(
      face + polar(a, 26.5),
      face + polar(a, quarter ? 21.5 : (hour ? 23 : 25)),
      stroke(ink.thin(hour ? .9 : .4), quarter ? 2 : (hour ? 1.3 : .6)),
    );
  }
  placed(c, face + const Offset(0, 13), () {
    c.drawPath(starShape(3.6), fill(_goldDeep));
  });
  // kim giờ, kim phút cùng chỉ 12 giờ
  c.drawPath(
    polygon([
      face + const Offset(-2.2, 2),
      face + const Offset(0, -15),
      face + const Offset(2.2, 2),
    ]),
    fill(ink),
  );
  c.drawPath(
    polygon([
      face + const Offset(-1.5, 2),
      face + const Offset(0, -23),
      face + const Offset(1.5, 2),
    ]),
    fill(ink),
  );
  // mặt kính
  c.drawArc(
    Rect.fromCircle(center: face, radius: 24),
    math.pi * 1.1,
    math.pi * .45,
    false,
    stroke(Colors.white.thin(.7), 2.2),
  );
}

const _metal = [Color(0xFFFFE9A6), Color(0xFFF0B73A), Color(0xFFB8761A)];

final _bowl = svg('M46 66 L60 66 C60 82 57 91 53 93 C49 91 46 82 46 66 Z');

/// Miệng chai (chai nghiêng -0.18 rad, đáy tại (24, 108), cao 76).
const _mouth = Offset(10.4, 31.5);

void _champagne(Canvas c) {
  groundShadow(c, 32, 60);
  // chai nghiêng trong xô
  placed(c, const Offset(24, 108), rot: -.18, () {
    final bottle = svg(
      'M-9 0 L-9 -40 C-9 -50 -3 -54 -3 -62 L-3 -76 L3 -76 L3 -62 '
      'C3 -54 9 -50 9 -40 L9 0 Z',
    );
    pour(
      c,
      bottle,
      const [Color(0xFF0B2A20), Color(0xFF2F7A5B), Color(0xFF0B2A20)],
      stops: const [0, .4, 1],
      across: true,
    );
    c.drawRect(
      const Rect.fromLTRB(-9, -36, 9, -24),
      fill(const Color(0xFFFFF4DC)),
    );
    c.drawRect(const Rect.fromLTRB(-9, -36, 9, -33.5), fill(_gold));
    placed(c, const Offset(0, -28.5), () {
      c.drawPath(starShape(3), fill(_goldDeep));
    });
    pour(c, svg('M-4 -58 L-3.6 -77 L3.6 -77 L4 -58 Z'), const [
      Color(0xFFFFE9A6),
      Color(0xFFD59A2A),
    ], across: true);
    c.drawLine(
      const Offset(-5.5, -46),
      const Offset(-5.5, -8),
      stroke(Colors.white.thin(.35), 1.6),
    );
  });
  // đá viên nhô khỏi miệng xô
  for (final (x, y, rot) in const [
    (12.0, 80.0, .3),
    (34.0, 79.0, -.2),
    (40.0, 81.0, .5),
  ]) {
    placed(c, Offset(x, y), rot: rot, () {
      final cube = RRect.fromLTRBR(
        -4.5,
        -4.5,
        4.5,
        4.5,
        const Radius.circular(1.6),
      );
      c.drawRRect(cube, fill(const Color(0xCCDDF2FF)));
      c.drawRRect(cube, stroke(Colors.white.thin(.8), .7));
    });
  }
  // xô bạc
  pour(
    c,
    svg('M4 84 L44 84 L39 116 L9 116 Z'),
    const [
      Color(0xFF9AA5B1),
      Color(0xFFF4F7FA),
      Color(0xFFB4BEC9),
      Color(0xFF7D8894),
    ],
    stops: const [0, .35, .7, 1],
    across: true,
  );
  final rim = RRect.fromLTRBR(2, 81, 46, 87, const Radius.circular(3));
  c.drawRRect(
    rim,
    shade(rim.outerRect, const [
      Color(0xFFB4BEC9),
      Color(0xFFFFFFFF),
      Color(0xFF8994A0),
    ], across: true),
  );
  for (final x in const [3.0, 45.0]) {
    c.drawCircle(Offset(x, 93), 3.2, stroke(const Color(0xFF8994A0), 1.2));
  }
  // ly
  const glassEdge = Color(0xFFAFC0D4);
  c.drawPath(_bowl, fill(glassEdge.thin(.18)));
  inside(c, _bowl, () {
    const wine = Rect.fromLTRB(44, 72, 62, 95);
    c.drawRect(wine, shade(wine, const [Color(0xFFFFE08A), Color(0xFFF2B53A)]));
  });
  c.drawPath(_bowl, stroke(glassEdge, .9));
  c.drawLine(
    const Offset(46.4, 72),
    const Offset(59.6, 72),
    stroke(Colors.white.thin(.8), 1),
  );
  c.drawLine(
    const Offset(53, 93),
    const Offset(53, 113),
    stroke(glassEdge, 1.6),
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(53, 114.5), width: 15, height: 3.6),
    fill(glassEdge.thin(.8)),
  );
  c.drawLine(
    const Offset(48, 69),
    const Offset(48.6, 84),
    stroke(Colors.white.thin(.7), 1),
  );
}

// ============================================================
// PHỐ ĐÊM + THÁP ĐỒNG HỒ
// ============================================================

void _city(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);
  fading(c, area, Alignment.centerRight, .70, () {
    fading(c, area, Alignment.centerLeft, .78, () {
      halo(c, const Offset(410, 150), 170, _violet, dark ? .30 : .22);
      for (final (x, y, r, color, seed) in const [
        (190.0, 66.0, 50.0, _gold, 1),
        (604.0, 58.0, 42.0, _teal, 2),
        (300.0, 30.0, 26.0, _pink, 3),
        (708.0, 116.0, 30.0, _violet, 4),
        (520.0, 26.0, 22.0, _gold, 5),
      ]) {
        _burst(
          c,
          Offset(x, y),
          r,
          dark ? color : mix(color, Colors.black, .12),
          dark,
          seed,
        );
      }
      _skyline(
        c,
        dark,
        seed: 7,
        minH: 40,
        maxH: 112,
        body: [ink(0xFF2B3160, 0xFFD5D7F0), ink(0xFF232850, 0xFFC7CAEA)],
        lit: .25,
      );
      _skyline(
        c,
        dark,
        seed: 11,
        minH: 26,
        maxH: 92,
        body: [ink(0xFF1C2145, 0xFFB7BCE2), ink(0xFF151938, 0xFFA6ACD9)],
        lit: .4,
        gap: true,
      );
      _tower(c, dark);
      // kè sông + hàng đèn
      c.drawRect(
        const Rect.fromLTRB(0, 258, 820, 266),
        fill(ink(0xFF10132A, 0xFF9399C9)),
      );
      for (var x = 30.0; x < 820; x += 64) {
        _quayLamp(c, Offset(x, 258), dark);
      }
    });
  });
}

/// Pháo hoa đứng yên trên nền trời: tia toả tròn, đầu tia rủ xuống.
void _burst(Canvas c, Offset o, double r, Color color, bool dark, int seed) {
  final rnd = math.Random(seed);
  halo(c, o, r * 1.25, color, dark ? .26 : .2);
  final tip = mix(color, Colors.white, .45);
  const rays = 26;
  for (var i = 0; i < rays; i++) {
    final a = i * 2 * math.pi / rays + rnd.nextDouble() * .12;
    final len = r * (.78 + .22 * rnd.nextDouble());
    final from = o + polar(a, len * .3);
    final to = o + polar(a, len);
    c.drawLine(
      from,
      to,
      Paint()
        ..shader = ui.Gradient.linear(from, to, [
          color.thin(0),
          color.thin(dark ? .9 : .75),
        ])
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
    c.drawCircle(to, 1.5, fill(tip.thin(dark ? 1 : .85)));
    for (var j = 1; j <= 2; j++) {
      c.drawCircle(
        to + Offset(0, j * 3.6),
        1.1 - j * .3,
        fill(color.thin((dark ? .6 : .5) / j)),
      );
    }
  }
  c.drawCircle(o, 2.4, fill(tip));
}

/// 1 dãy nhà cao tầng chân y = 258, cửa sổ sáng ngẫu nhiên (cố định theo
/// [seed]). [gap]: chừa chỗ cho tháp đồng hồ ở giữa.
void _skyline(
  Canvas c,
  bool dark, {
  required int seed,
  required double minH,
  required double maxH,
  required List<Color> body,
  required double lit,
  bool gap = false,
}) {
  final rnd = math.Random(seed);
  final window = dark ? const Color(0xFFFFD98A) : const Color(0xFFFFC25A);
  var x = -10.0;
  while (x < 830) {
    final w = 24 + rnd.nextDouble() * 34;
    final h = minH + rnd.nextDouble() * (maxH - minH);
    final roof = rnd.nextInt(4);
    if (gap && x + w > 372 && x < 448) {
      x += w + 2;
      continue;
    }
    final top = 258 - h;
    final r = Rect.fromLTRB(x, top, x + w, 258);
    c.drawRect(r, shade(r, body));
    if (roof == 0) {
      final tip = Offset(x + w / 2, top - 14);
      c.drawLine(Offset(x + w / 2, top), tip, stroke(body.first, 1.2));
      halo(c, tip, 4, _pink, dark ? .8 : .5);
    } else if (roof == 1) {
      c.drawRect(
        Rect.fromLTRB(x + w * .2, top - 8, x + w * .8, top),
        fill(body.first),
      );
    } else if (roof == 2) {
      c.drawPath(
        polygon([
          Offset(x, top),
          Offset(x + w / 2, top - w * .45),
          Offset(x + w, top),
        ]),
        fill(body.first),
      );
    }
    for (var wy = top + 6; wy < 252; wy += 8) {
      for (var wx = x + 4; wx < x + w - 5; wx += 6) {
        if (rnd.nextDouble() > lit) continue;
        c.drawRect(
          Rect.fromLTWH(wx, wy, 2.6, 3.6),
          fill(window.thin(.45 + .45 * rnd.nextDouble())),
        );
      }
    }
    x += w + (gap ? 2 : -4) + rnd.nextDouble() * 6;
  }
}

void _tower(Canvas c, bool dark) {
  Color ink(int d, int l) => Color(dark ? d : l);
  final body = [ink(0xFF2A2F58, 0xFFB9BEE3), ink(0xFF181C3A, 0xFF9DA3D4)];
  final edge = stroke(ink(0xFF4A5290, 0xFFE6E8F7).thin(.8), 1);
  const shaft = Rect.fromLTRB(394, 120, 426, 258);
  c.drawRect(shaft, shade(shaft, body, across: true));
  for (var y = 136.0; y < 240; y += 22) {
    c.drawRRect(
      RRect.fromLTRBAndCorners(
        405,
        y,
        415,
        y + 13,
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      ),
      fill(_gold.thin(dark ? .75 : .6)),
    );
  }
  const head = Rect.fromLTRB(388, 80, 432, 122);
  c.drawRect(head, shade(head, body, across: true));
  c.drawRect(head, edge);
  c.drawLine(
    const Offset(385, 122),
    const Offset(435, 122),
    stroke(body.first, 3),
  );
  final roof = polygon(const [
    Offset(384, 82),
    Offset(410, 34),
    Offset(436, 82),
  ]);
  pour(c, roof, body, across: true);
  c.drawPath(roof, edge);
  c.drawLine(const Offset(410, 34), const Offset(410, 20), stroke(_gold, 1.4));
  c.drawCircle(const Offset(410, 19), 2.2, fill(_gold));
  // mặt đồng hồ sáng, 2 kim cùng chỉ 12 giờ
  const face = Offset(410, 101);
  halo(c, face, 34, const Color(0xFFFFE7A8), dark ? .55 : .45);
  c.drawCircle(face, 15, fill(const Color(0xFFFFF4D6)));
  c.drawCircle(face, 15, stroke(_gold, 1.6));
  const hand = Color(0xFF3A2E20);
  for (var i = 0; i < 12; i++) {
    final a = i * math.pi / 6;
    c.drawLine(
      face + polar(a, 11.5),
      face + polar(a, i % 3 == 0 ? 8.5 : 10),
      stroke(const Color(0xFF5B4A33), 1),
    );
  }
  c.drawLine(face, face + const Offset(0, -7.5), stroke(hand, 2));
  c.drawLine(face, face + const Offset(0, -11.5), stroke(hand, 1.3));
  c.drawCircle(face, 1.6, fill(hand));
}

void _quayLamp(Canvas c, Offset base, bool dark) {
  final head = base - const Offset(0, 20);
  halo(c, head, 14, _gold, dark ? .6 : .4);
  c.drawLine(base, head, stroke(Color(dark ? 0xFF3A3F6B : 0xFF7E85BB), 1.2));
  c.drawCircle(head, 2.2, fill(const Color(0xFFFFF1C4)));
}

// ============================================================
// BÓNG BAY + HỘP QUÀ
// ============================================================

void _gifts(Canvas c, bool dark) {
  const knot = Offset(352, 245);
  const balloons = [
    (300.0, 92.0, 34.0, _violet),
    (376.0, 58.0, 38.0, _gold),
    (420.0, 132.0, 29.0, _teal),
    (332.0, 168.0, 27.0, _pink),
  ];
  const star = Offset(246, 146);
  final string = stroke(Color(dark ? 0xCCE9E4FF : 0xCC8A84B8), 1.1);
  final ends = [
    for (final (x, y, r, _) in balloons) Offset(x, y + r + 4.5),
    star + const Offset(0, 28),
  ];
  for (final (i, end) in ends.indexed) {
    final mid = Offset.lerp(end, knot, .5)! + Offset(i.isEven ? 10 : -10, 0);
    c.drawPath(
      Path()
        ..moveTo(end.dx, end.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, knot.dx, knot.dy),
      string,
    );
  }
  _foilStar(c, star, 30);
  for (final (x, y, r, color) in balloons) {
    _balloon(c, Offset(x, y), r, color);
  }
  c.drawOval(
    Rect.fromCenter(center: const Offset(346, 323), width: 230, height: 10),
    blurPaint(Colors.black.thin(dark ? .4 : .18), 3),
  );
  giftBox(
    c,
    const Rect.fromLTRB(300, 263, 404, 322),
    _violet,
    _gold,
    dots: true,
  );
  giftBox(c, const Rect.fromLTRB(392, 284, 446, 322), _teal, _pink);
  giftBox(c, const Rect.fromLTRB(244, 290, 306, 322), _gold, _violet);
  // giấy kim tuyến vương vãi
  final rnd = math.Random(5);
  for (var i = 0; i < 46; i++) {
    final p = Offset(
      190 + rnd.nextDouble() * 260,
      i < 30 ? 316 + rnd.nextDouble() * 12 : 196 + rnd.nextDouble() * 110,
    );
    placed(c, p, rot: rnd.nextDouble() * math.pi, () {
      c.drawRect(
        const Rect.fromLTRB(-2.4, -1.1, 2.4, 1.1),
        fill(_party[i % 4].thin(.9)),
      );
    });
  }
}

void _balloon(Canvas c, Offset p, double r, Color color) {
  final oval = Rect.fromCenter(center: p, width: r * 1.7, height: r * 2);
  c.drawPath(
    polygon([
      p + Offset(0, r - 1),
      p + Offset(-3.5, r + 4.5),
      p + Offset(3.5, r + 4.5),
    ]),
    fill(mix(color, Colors.black, .2)),
  );
  c.drawOval(
    oval,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.35, -.45),
        radius: .9,
        colors: [
          mix(color, Colors.white, .65),
          color,
          mix(color, Colors.black, .28),
        ],
        stops: const [0, .45, 1],
      ).createShader(oval),
  );
  c.drawOval(
    Rect.fromCenter(
      center: p + Offset(-r * .38, -r * .5),
      width: r * .32,
      height: r * .55,
    ),
    fill(Colors.white.thin(.55)),
  );
}

void _foilStar(Canvas c, Offset p, double r) {
  placed(c, p, rot: -.12, () {
    final s = starShape(r, inner: .5);
    c.drawPath(
      s,
      shade(
        s.getBounds(),
        const [
          Color(0xFFFFF3C4),
          Color(0xFFFFC94A),
          Color(0xFFD99317),
          Color(0xFFFFE08A),
        ],
        stops: const [0, .35, .7, 1],
      ),
    );
    c.drawPath(
      starShape(r * .6, inner: .5),
      stroke(Colors.white.thin(.45), 1.2),
    );
    c.drawPath(s, stroke(const Color(0xFFB87A10).thin(.6), 1));
  });
}

// ============================================================
// MẶT SÔNG
// ============================================================

const _riverSize = Size(720, 84);

void _river(Canvas c, bool dark) {
  final area = Offset.zero & _riverSize;
  c.drawRect(
    area,
    shade(
      area,
      dark
          ? const [Color(0x00131733), Color(0xD9181D42), Color(0xF20F122C)]
          : const [Color(0x00DCDDF3), Color(0xD9CDD0EE), Color(0xF2BCC0E5)],
      stops: const [0, .32, 1],
    ),
  );
  final rnd = math.Random(31);
  void dash(double x, double y, double w, Paint p) {
    for (final dx in const [-720.0, 0.0, 720.0]) {
      c.drawLine(Offset(x - w / 2 + dx, y), Offset(x + w / 2 + dx, y), p);
    }
  }

  final ripple = dark ? const Color(0xFF9AA3E0) : Colors.white;
  for (var i = 0; i < 64; i++) {
    final y = 18 + rnd.nextDouble() * 64;
    dash(
      rnd.nextDouble() * 720,
      y,
      8 + rnd.nextDouble() * 22 * y / 60,
      stroke(ripple.thin((dark ? .10 : .30) + .14 * rnd.nextDouble()), 1),
    );
  }
  // ánh đèn phố, pháo hoa soi xuống nước
  for (final (i, x) in const [
    40.0,
    128.0,
    210.0,
    300.0,
    388.0,
    470.0,
    560.0,
    650.0,
  ].indexed) {
    final color = _party[i % 4];
    for (var y = 20.0; y < 80; y += 4.2) {
      final t = (y - 20) / 60;
      dash(
        x + (rnd.nextDouble() - .5) * 8,
        y,
        (4 + rnd.nextDouble() * 10) * (1 - t * .4),
        stroke(color.thin((dark ? .55 : .6) * (1 - t)), 1.5),
      );
    }
  }
}
