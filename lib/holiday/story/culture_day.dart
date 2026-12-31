import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit_di_san.dart';
import 'art.dart';

/// 24/11 — Ngày Văn hoá Việt Nam: 5 mảng di sản từ Đông Sơn tới hôm nay.
final cultureDayStory = HolidayStory([
  chapter(
    'dongSon',
    'Văn hoá Đông Sơn',
    'Tiếng trống đồng vang trên sông Hồng hơn hai nghìn năm trước',
    _bronzeDrum,
  ),
  chapter(
    'quanHo',
    'Hội Lim xứ Kinh Bắc',
    'Liền anh liền chị trao câu quan họ trên thuyền rồng',
    _quanHo,
  ),
  chapter(
    'roiNuoc',
    'Múa rối nước',
    'Chú Tễu mở màn, rồng phun nước giữa ao làng',
    _waterPuppets,
  ),
  chapter(
    'nhaNhac',
    'Nhã nhạc cung đình Huế',
    'Kiệt tác di sản được UNESCO vinh danh năm 2003',
    _royalCourt,
  ),
  chapter(
    'traoNghe',
    'Hôm nay',
    'Ông bà trao nghề, con cháu giữ hồn dân tộc',
    _passingOn,
  ),
]);

void _bronzeDrum(Stage s) {
  s
    ..sky(Sky.gold)
    ..peaks(226, 100, karst: true, seed: 18);
  final c = s.c;
  // mặt trống đồng mọc như mặt trời
  halo(
    c,
    const Offset(480, 164),
    250,
    const Color(0xFFFFE08A),
    s.dark ? .7 : .9,
  );
  for (var i = 0; i < 28; i++) {
    placed(c, const Offset(480, 164), rot: i * math.pi / 14, () {
      c.drawPath(
        svg('M116 -3 L${i.isEven ? 176 : 150} 0 L116 3 Z'),
        fill(const Color(0xFFFFD66B).thin(.75)),
      );
    });
  }
  placed(c, const Offset(480, 164), () => paintDrumFace(c, 108));
  s
    ..water(230, 320, seed: 11)
    ..glitter(480, 232, 316, const Color(0xFFFFE2A0), w: 70);
  for (final (x, y, k, left) in const [
    (218.0, 92.0, .52, false),
    (292.0, 126.0, .38, false),
    (160.0, 138.0, .36, false),
    (738.0, 88.0, .52, true),
    (668.0, 124.0, .38, true),
    (806.0, 134.0, .36, true),
  ]) {
    placed(c, Offset(x, y), k: k, rot: left ? .1 : -.1, () {
      if (left) c.scale(-1, 1);
      paintLacBird(
        c,
        s.ink(0xFFFFE3A6, 0xFF9A5A22),
        s.ink(0xFF8A4E1C, 0xFFFFE9BE),
      );
    });
  }
  // thuyền độc mộc đầu chim, người chèo đội mũ lông chim
  for (final (x, y, w, n) in const [
    (300.0, 282.0, 250.0, 5),
    (672.0, 292.0, 280.0, 6),
  ]) {
    for (var i = 0; i < n; i++) {
      final px = x + (i - (n - 1) / 2) * w * .135;
      final drummer = i == n ~/ 2;
      final p = s.person(
        Offset(px, y + 14),
        w * .27,
        wear: Wear.tunic,
        hat: Hat.feathers,
        top: const [
          Color(0xFFB4552D),
          Color(0xFF2F7F8A),
          Color(0xFF8E3F6E),
        ][i % 3],
        bottom: skinTan,
        trim: goldTone,
        skin: skinTan,
        look: .7,
        grounded: false,
        lean: drummer ? 0 : .12,
        l: drummer ? const Offset(-18, -82) : const Offset(4, -50),
        r: drummer ? const Offset(20, -88) : const Offset(24, -54),
      );
      if (!drummer) {
        c.drawLine(
          p.r + const Offset(5, -12),
          Offset(px - 6, y + 24),
          stroke(const Color(0xFF7A4A24), 2.4),
        );
      }
    }
    s.boat(Offset(x, y), w, wood: const Color(0xFF8A4E2A));
    // mũi thuyền hình đầu chim Lạc
    placed(c, Offset(x + w * .5, y - w * .13), k: w / 260, () {
      pour(
        c,
        svg(
          'M-6 10 C2 -6 6 -20 16 -26 C24 -30 32 -26 34 -20 L58 -14 L33 -12 '
          'C26 -4 18 8 12 18 Z',
        ),
        const [Color(0xFFE2A24A), Color(0xFF8A4E2A)],
      );
      c.drawCircle(const Offset(25, -20), 2.4, fill(const Color(0xFF2A1810)));
    });
    s.ripple(Offset(x, y + 22), w * .7);
  }
}

/// Đầu rồng thuyền hội.
void _dragonBoat(Stage s, Offset p, double w) {
  final c = s.c;
  s.boat(p, w, wood: const Color(0xFFB33A2C));
  final k = w / 300;
  s.dragon(
    p + Offset(-w * .56, -w * .2),
    p + Offset(-w * .36, w * .02),
    k: 1.1 * k,
    waves: .7,
    amp: 6,
    color: const Color(0xFFF6B93B),
  );
  for (final a in const [-.3, .15, .6]) {
    placed(c, p + Offset(w * .5, -w * .12), rot: -1.1 + a, k: k, () {
      pour(c, svg('M0 -5 C16 -12 34 -6 48 2 C32 6 16 8 0 5 Z'), const [
        Color(0xFFFFD66B),
        Color(0xFFE2572F),
      ]);
    });
  }
}

void _quanHo(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(250, 118), 26)
    ..cloud(const Offset(430, 66), .9)
    ..cloud(const Offset(776, 72), 1)
    ..peaks(204, 60, seed: 26)
    ..hills(206, layer: 1, seed: 14, amp: 8)
    ..temple(const Offset(716, 216), 118, tiers: 2)
    ..tree(const Offset(620, 214), 78, seed: 6)
    ..tree(const Offset(818, 214), 92, seed: 8)
    ..water(212, 320, seed: 21)
    ..glitter(250, 214, 300, const Color(0xFFFFE2A0), w: 32);
  final c = s.c;
  // bóng đình soi nước
  c.drawOval(
    const Rect.fromLTRB(640, 214, 800, 228),
    blurPaint(const Color(0xFFB8432F).thin(.4), 4),
  );
  // liễu rủ bên trái
  c.drawPath(
    svg('M96 250 C120 170 90 110 132 40'),
    stroke(const Color(0xFF6E4A2C), 13),
  );
  final rnd = math.Random(7);
  for (var i = 0; i < 34; i++) {
    final x = 88 + rnd.nextDouble() * 150;
    final top = 34 + (x - 130).abs() * .3;
    final len = 70 + rnd.nextDouble() * 80;
    final strand = Path()
      ..moveTo(x, top)
      ..quadraticBezierTo(x + 14, top + len * .5, x + 4, top + len);
    c.drawPath(
      strand,
      stroke(mix(s.land[1], const Color(0xFFA8D85A), .6).thin(.9), 1.3),
    );
    final m = strand.computeMetrics().first;
    for (var d = 5.0; d < m.length; d += 6) {
      final p = m.getTangentForOffset(d)!.position;
      c.drawOval(
        Rect.fromCenter(center: p, width: 3, height: 7),
        fill(mix(s.land[1], const Color(0xFFB9E070), .7)),
      );
    }
  }
  _dragonBoat(s, const Offset(486, 276), 420);
  // lọng che, liền chị nón quai thao, liền anh áo the khăn xếp
  placed(c, const Offset(486, 268), () {
    c.drawLine(
      Offset.zero,
      const Offset(0, -138),
      stroke(const Color(0xFF8A5A2C), 3),
    );
    pour(
      c,
      svg('M-56 -120 Q0 -160 56 -120 Q28 -128 0 -124 Q-28 -128 -56 -120 Z'),
      const [Color(0xFFFFD66B), Color(0xFFE5533D)],
    );
    for (var x = -52.0; x <= 52; x += 8) {
      c.drawLine(Offset(x, -121), Offset(x, -113), stroke(goldTone, 1.4));
    }
  });
  final ladies = <Pose>[];
  for (final (x, col, trim) in const [
    (354.0, Color(0xFF8E3FA0), Color(0xFFFF8FB0)),
    (402.0, Color(0xFFC23B5A), Color(0xFF9BE0B0)),
    (450.0, Color(0xFF2F8A6E), Color(0xFFFFC93C)),
  ]) {
    ladies.add(
      s.person(
        Offset(x, 272),
        92,
        wear: Wear.aoDai,
        top: col,
        bottom: const Color(0xFF2A2232),
        trim: trim,
        hat: x == 402 ? Hat.quaiThao : Hat.turban,
        hatColor: const Color(0xFF2A2232),
        hair: Hair.bun,
        grounded: false,
        look: .5,
        l: const Offset(-6, -54),
        r: Offset(x == 402 ? 26 : 6, x == 402 ? -68 : -54),
      ),
    );
  }
  // nón quai thao cầm tay trước ngực
  for (final i in const [0, 2]) {
    final o = Offset.lerp(ladies[i].l, ladies[i].r, .5)! + const Offset(0, 6);
    c.drawOval(
      Rect.fromCenter(center: o, width: 34, height: 26),
      shade(Rect.fromCenter(center: o, width: 34, height: 26), const [
        Color(0xFFFFF0C4),
        Color(0xFFD6AE5C),
      ]),
    );
    c.drawOval(
      Rect.fromCenter(center: o, width: 20, height: 15),
      stroke(const Color(0xFFB0853F), 1),
    );
  }
  for (final (x, r) in const [
    (532.0, Offset(-2, -54)),
    (580.0, Offset(26, -70)),
    (626.0, Offset(-2, -54)),
  ]) {
    s.person(
      Offset(x, 272),
      96,
      wear: Wear.aoDai,
      top: const Color(0xFF34406E),
      bottom: Colors.white,
      hat: Hat.turban,
      hatColor: const Color(0xFF222A4A),
      grounded: false,
      look: -.5,
      l: const Offset(-8, -54),
      r: r,
    );
  }
  s.boat(const Offset(486, 276), 420, wood: const Color(0xFFB33A2C));
  s.ripple(const Offset(486, 312), 260);
  // sen hồng quanh mạn thuyền
  for (final (x, y, r) in const [
    (180.0, 300.0, 20.0),
    (236.0, 312.0, 15.0),
    (770.0, 296.0, 20.0),
    (824.0, 308.0, 16.0),
    (716.0, 312.0, 14.0),
  ]) {
    final leaf = Rect.fromCenter(
      center: Offset(x + 16, y + 6),
      width: r * 3.4,
      height: r * .8,
    );
    c.drawOval(leaf, shade(leaf, const [Color(0xFF6FC07A), Color(0xFF2F7F4F)]));
    placed(c, Offset(x, y + 3), () => lotus(c, r));
  }
}

void _waterPuppets(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(40, 19)
    ..moon(const Offset(800, 72), 20)
    ..hills(212, layer: 1, seed: 8, amp: 6)
    ..bamboo(const Offset(116, 236), 140, seed: 3)
    ..tree(const Offset(858, 236), 120, seed: 5);
  final c = s.c;
  s.water(
    216,
    320,
    tone: [s.ink(0xFF3FA08A, 0xFF86DCC2), s.ink(0xFF14514F, 0xFF3F9C98)],
  );
  // thuỷ đình 2 tầng mái
  halo(c, const Offset(480, 170), 260, const Color(0xFFFFB347), .6);
  for (final x in const [288.0, 384.0, 576.0, 672.0]) {
    final r = Rect.fromLTRB(x - 6, 112, x + 6, 232);
    c.drawRect(
      r,
      shade(r, const [Color(0xFFE5533D), Color(0xFF8E2218)], across: true),
    );
  }
  // mành tre
  const blind = Rect.fromLTRB(294, 136, 666, 226);
  c.drawRect(blind, shade(blind, const [Color(0xFFD9483A), Color(0xFF8A1F1C)]));
  for (var y = 140.0; y < 226; y += 5) {
    c.drawLine(
      Offset(294, y),
      Offset(666, y),
      stroke(const Color(0xFFFFC46B).thin(.34), 1.2),
    );
  }
  for (final x in const [340.0, 480.0, 620.0]) {
    placed(c, Offset(x, 180), () {
      c.drawCircle(Offset.zero, 21, fill(goldTone));
      c.drawCircle(Offset.zero, 17, fill(const Color(0xFFB3261E)));
      c.drawPath(starShape(14, points: 8, inner: .55), fill(goldTone));
    });
  }
  for (final (hw, y, h) in const [(232.0, 128.0, 34.0), (140.0, 82.0, 30.0)]) {
    if (hw < 200) {
      const box = Rect.fromLTRB(370, 80, 590, 98);
      c.drawRect(box, shade(box, const [Color(0xFFF2C36B), Color(0xFFB3672C)]));
    }
    final roof = roofPath(480, y, hw, h);
    pour(c, roof, const [
      Color(0xFFE2705A),
      Color(0xFFB0402F),
      Color(0xFF70251F),
    ]);
    inside(c, roof, () {
      for (var i = -30; i <= 30; i++) {
        c.drawLine(
          Offset(480 + i * hw * .02, y - h),
          Offset(480 + i * hw * .036, y + 2),
          stroke(const Color(0xFF5E1D18).thin(.4), 1),
        );
      }
    });
    c.drawPath(roof, stroke(goldTone.thin(.8), 1.3));
  }
  for (final x in const [312.0, 408.0, 552.0, 648.0]) {
    paintLantern(c, Offset(x, 128), .8, thread: 5);
  }
  c.drawRect(
    const Rect.fromLTRB(286, 224, 674, 232),
    fill(const Color(0xFF6E2A1C)),
  );
  // 2 con rồng phun nước
  for (final left in const [true, false]) {
    final x = left ? 372.0 : 588.0;
    final d = left ? 1.0 : -1.0;
    s.dragon(
      Offset(x, 214),
      Offset(x - d * 118, 256),
      k: 1.05,
      waves: 1.5,
      amp: 17,
      color: left ? const Color(0xFFF6B93B) : const Color(0xFF5BC46A),
      fin: const Color(0xFFE5533D),
    );
    for (var i = 0; i < 5; i++) {
      c.drawPath(
        Path()
          ..moveTo(x + d * 34, 212)
          ..quadraticBezierTo(
            x + d * (56 + i * 5),
            170 - i * 5,
            x + d * (74 + i * 9),
            250,
          ),
        stroke(Colors.white.thin(.72 - i * .08), 1.8),
      );
    }
  }
  // chú Tễu: búi tóc chỏm, áo đỏ mở ngực, đóng khố, cười tươi
  placed(c, const Offset(480, 268), k: 1.12, () {
    c.drawOval(
      const Rect.fromLTRB(-34, -6, 34, 8),
      fill(Colors.white.thin(.35)),
    );
    const skin = Color(0xFFF6B98A);
    final limb = stroke(skin, 11);
    c.drawPath(svg('M-18 -46 L-34 -58 L-30 -78'), limb);
    c.drawPath(svg('M18 -46 L36 -38 L44 -54'), limb);
    c.drawPath(
      svg('M-19 -52 C-26 -30 -22 -10 -16 0 L16 0 C22 -10 26 -30 19 -52 Z'),
      fill(skin),
    );
    c.drawCircle(const Offset(0, -20), 2, fill(const Color(0xFFB5703F)));
    for (final d in const [-1.0, 1.0]) {
      pour(
        c,
        svg(
          'M${d * 4} -54 L${d * 23} -52 C${d * 30} -34 ${d * 26} -14 '
          '${d * 21} -4 L${d * 12} -8 C${d * 14} -24 ${d * 10} -40 ${d * 4} -54 Z',
        ),
        const [Color(0xFFF0524F), Color(0xFFA81E26)],
      );
    }
    c.drawRect(
      const Rect.fromLTRB(-20, -9, 20, 2),
      fill(const Color(0xFF2F6FC4)),
    );
    c.drawCircle(const Offset(0, -72), 22, fill(skin));
    c.drawCircle(const Offset(-22, -70), 5, fill(skin));
    c.drawCircle(const Offset(22, -70), 5, fill(skin));
    c.drawCircle(const Offset(0, -98), 7, fill(hairInk));
    c.drawPath(svg('M-12 -90 Q0 -98 12 -90 Q0 -92 -12 -90 Z'), fill(hairInk));
    for (final d in const [-1.0, 1.0]) {
      c.drawArc(
        Rect.fromCenter(center: Offset(d * 8, -75), width: 9, height: 8),
        math.pi + .2,
        math.pi - .4,
        false,
        stroke(hairInk, 2),
      );
      c.drawCircle(
        Offset(d * 13, -65),
        4.4,
        fill(const Color(0xFFF0705F).thin(.6)),
      );
    }
    c.drawPath(svg('M-10 -66 Q0 -50 10 -66 Z'), fill(const Color(0xFFB3261E)));
    c.drawPath(
      svg('M-8 -65.6 L8 -65.6 L6 -62.6 L-6 -62.6 Z'),
      fill(Colors.white),
    );
    // quạt mo
    placed(c, const Offset(45, -58), rot: .3, () {
      pour(c, svg('M-3 0 C-20 -12 -16 -36 0 -40 C16 -36 20 -12 3 0 Z'), const [
        Color(0xFFFFE9A8),
        Color(0xFFD9A33F),
      ]);
      c.drawLine(
        const Offset(0, 6),
        const Offset(0, -36),
        stroke(const Color(0xFFA9742C), 1.6),
      );
    });
  });
  // cá chép vờn sóng
  for (final (x, y, left) in const [
    (212.0, 262.0, false),
    (752.0, 262.0, true),
  ]) {
    placed(c, Offset(x, y), rot: left ? .3 : -.3, () {
      if (left) c.scale(-1, 1);
      pour(c, svg('M-22 0 C-12 -14 12 -14 24 0 C12 12 -12 12 -22 0 Z'), const [
        Color(0xFFFF8A50),
        Color(0xFFE5342C),
      ]);
      pour(c, svg('M-18 0 L-38 -12 L-32 0 L-38 12 Z'), const [
        Color(0xFFFFC46B),
        Color(0xFFF2763C),
      ]);
      c.drawCircle(const Offset(15, -2), 2.2, fill(Colors.white));
      c.drawCircle(const Offset(15.6, -2), 1.1, fill(hairInk));
    });
    s.ripple(Offset(x, y + 8), 52);
  }
  // khán giả
  s.crowd(
    326,
    from: 90,
    to: 880,
    rows: 1,
    size: 52,
    seed: 60,
    flags: 0,
    nonLaRate: .15,
    clothes: const [
      Color(0xFFE5533D),
      Color(0xFF3C78B8),
      Color(0xFFFFB627),
      Color(0xFF2FA37C),
      Color(0xFFE0568F),
      Color(0xFFE9EDF6),
    ],
  );
}

void _royalCourt(Stage s) {
  s
    ..sky(Sky.dusk)
    ..stars(34, 28, maxY: 100)
    ..cloud(const Offset(210, 82), 1, alpha: .7)
    ..cloud(const Offset(760, 78), 1, alpha: .7)
    ..hills(218, layer: 1, seed: 4, amp: 4)
    ..tree(const Offset(132, 240), 96, seed: 2)
    ..tree(const Offset(830, 240), 96, seed: 3);
  final c = s.c;
  // Ngọ Môn: đài gạch chữ U + lầu Ngũ Phụng
  halo(c, const Offset(480, 170), 280, const Color(0xFFFFB968), .55);
  const wall = Rect.fromLTRB(220, 176, 740, 250);
  c.drawRect(wall, shade(wall, const [Color(0xFFE7B98C), Color(0xFFA5694A)]));
  for (var y = 182.0; y < 250; y += 8) {
    c.drawLine(
      Offset(220, y),
      Offset(740, y),
      stroke(const Color(0xFF7E4630).thin(.28), .8),
    );
  }
  c.drawRect(
    const Rect.fromLTRB(214, 170, 746, 178),
    fill(const Color(0xFFF3DDB4)),
  );
  for (final (x, w, h) in const [
    (480.0, 38.0, 58.0),
    (416.0, 28.0, 48.0),
    (544.0, 28.0, 48.0),
    (300.0, 26.0, 44.0),
    (660.0, 26.0, 44.0),
  ]) {
    final gate = RRect.fromRectAndCorners(
      Rect.fromLTRB(x - w / 2, 250 - h, x + w / 2, 250),
      topLeft: Radius.circular(w / 2),
      topRight: Radius.circular(w / 2),
    );
    c.drawRRect(
      gate,
      shade(gate.outerRect, const [Color(0xFF7A2A20), Color(0xFFFFB968)]),
    );
    c.drawRRect(gate, stroke(const Color(0xFFF3DDB4), 2));
  }
  void pavilion(double cx, double hw, double base, double h, Color tile) {
    final r = Rect.fromLTRB(cx - hw, base - h, cx + hw, base);
    c.drawRect(r, shade(r, const [Color(0xFF8E2A20), Color(0xFFFFC27A)]));
    final n = (hw / 9).round();
    for (var i = 0; i <= n; i++) {
      final x = r.left + r.width * i / n;
      c.drawRect(
        Rect.fromLTRB(x - 1.8, r.top, x + 1.8, r.bottom),
        fill(const Color(0xFFB3261E)),
      );
    }
    pour(c, roofPath(cx, r.top + 2, hw + 8, h * .62), [
      mix(tile, Colors.white, .35),
      tile,
      mix(tile, Colors.black, .25),
    ]);
    c.drawPath(
      roofPath(cx, r.top + 2, hw + 8, h * .62),
      stroke(goldTone.thin(.8), 1.1),
    );
  }

  const yellow = Color(0xFFE9A92B), green = Color(0xFF4F9E6A);
  for (final (cx, hw) in const [(282.0, 40.0), (678.0, 40.0)]) {
    pavilion(cx, hw, 170, 24, green);
    pavilion(cx, hw * .6, 134, 18, green);
  }
  pavilion(480, 118, 170, 32, yellow);
  pavilion(480, 78, 122, 24, yellow);
  halo(c, const Offset(480, 74), 24, goldTone, .8);
  c.drawPath(
    svg('M462 82 C468 72 474 78 480 68 C486 78 492 72 498 82 Z'),
    fill(goldTone),
  );
  // sân chầu lát gạch
  const yard = Rect.fromLTRB(0, 250, 960, 320);
  c.drawRect(
    yard,
    shade(yard, [s.ink(0xFF8A6E82, 0xFFF2D3B8), s.ink(0xFF4F4262, 0xFFCFA08C)]),
  );
  for (var i = 1; i < 6; i++) {
    final y = 250 + 70 * math.pow(i / 6, 1.5).toDouble();
    c.drawLine(Offset(0, y), Offset(960, y), stroke(Colors.white.thin(.2), 1));
  }
  for (var x = -480.0; x <= 1440; x += 96) {
    c.drawLine(
      Offset(480 + (x - 480) * .55, 250),
      Offset(x, 320),
      stroke(Colors.white.thin(.2), 1),
    );
  }
  // vũ công múa Lục cúng hoa đăng: 2 tay nâng đèn sen
  for (final (x, y, h) in const [
    (300.0, 292.0, 84.0),
    (372.0, 306.0, 94.0),
    (588.0, 306.0, 94.0),
    (660.0, 292.0, 84.0),
    (480.0, 312.0, 102.0),
  ]) {
    final p = s.person(
      Offset(x, y),
      h,
      wear: Wear.robe,
      top: x == 480 ? const Color(0xFFE2A126) : const Color(0xFFD2446A),
      trim: x == 480 ? const Color(0xFFC62F3C) : const Color(0xFF8FE0D0),
      hat: Hat.crown,
      hair: Hair.bun,
      l: const Offset(-32, -84),
      r: const Offset(32, -84),
    );
    for (final hand in [p.l, p.r]) {
      halo(c, hand - const Offset(0, 8), 26, const Color(0xFFFFC46B), .85);
      placed(c, hand - const Offset(0, 1), () => lotus(c, 13, front: false));
      s.candle(hand - const Offset(0, 1), 7);
      placed(c, hand - const Offset(0, 1), () => lotus(c, 12, back: false));
    }
  }
  // dàn nhạc: trống đại, đàn nguyệt, sáo
  for (final left in const [true, false]) {
    final x = left ? 214.0 : 746.0, d = left ? 1.0 : -1.0;
    placed(c, Offset(x, 306), () {
      s.shadow(Offset.zero, 60);
      c.drawPath(
        svg('M-20 -2 L-10 -22 M20 -2 L10 -22'),
        stroke(const Color(0xFF7A3B24), 4),
      );
      final drum = svg(
        'M-22 -52 C-30 -40 -30 -26 -22 -16 L22 -16 '
        'C30 -26 30 -40 22 -52 Z',
      );
      pour(c, drum, const [
        Color(0xFF8E2218),
        Color(0xFFF0624A),
        Color(0xFF8E2218),
      ], across: true);
      c.drawOval(
        const Rect.fromLTRB(-23, -59, 23, -45),
        fill(const Color(0xFFFFF0CF)),
      );
      c.drawOval(const Rect.fromLTRB(-23, -59, 23, -45), stroke(goldTone, 2));
      placed(
        c,
        const Offset(0, -33),
        () => c.drawPath(starShape(9, points: 8, inner: .5), fill(goldTone)),
      );
    });
    s.person(
      Offset(x - d * 44, 306),
      88,
      wear: Wear.robe,
      top: const Color(0xFF3557A5),
      trim: goldTone,
      hat: Hat.turban,
      hatColor: const Color(0xFFC62F3C),
      look: d * .7,
      l: left ? const Offset(4, -72) : const Offset(-32, -70),
      r: left ? const Offset(32, -70) : const Offset(-4, -72),
    );
  }
  for (final x in const [256.0, 352.0, 608.0, 704.0]) {
    paintLantern(c, Offset(x, 178), .7, thread: 4);
  }
}

void _passingOn(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(740, 72), 20)
    ..cloud(const Offset(560, 64), .8)
    ..cloud(const Offset(330, 58), .7)
    ..hills(216, layer: 1, seed: 12, amp: 8)
    ..temple(const Offset(700, 244), 150, tiers: 2)
    ..tree(const Offset(840, 250), 130, seed: 4)
    ..banana(const Offset(588, 250), 62)
    ..tree(const Offset(116, 254), 150, seed: 14)
    ..hills(250, layer: 2, amp: 2, seed: 9);
  final c = s.c;
  // sân đình lát gạch đỏ
  const yard = Rect.fromLTRB(0, 262, 960, 320);
  c.drawRect(
    yard,
    shade(yard, [s.ink(0xFFA0634C, 0xFFF0B48C), s.ink(0xFF6B3C3A, 0xFFD08A66)]),
  );
  for (var i = 0; i < 5; i++) {
    final y = 262 + 58 * math.pow(i / 5, 1.4).toDouble();
    c.drawLine(Offset(0, y), Offset(960, y), stroke(Colors.white.thin(.26), 1));
  }
  // dây treo tranh dân gian Đông Hồ + đèn lồng
  c.drawPath(
    svg('M150 128 Q330 158 520 124'),
    stroke(const Color(0xFF8A6A48), 1.4),
  );
  c.drawLine(
    const Offset(520, 124),
    const Offset(520, 268),
    stroke(const Color(0xFF7D5230), 4),
  );
  for (final (i, x) in const [232.0, 316.0, 400.0, 470.0].indexed) {
    final y = 140.0 + (i == 1 || i == 2 ? 3 : -1);
    if (i == 3) {
      paintLantern(c, Offset(x, y - 4), 1, thread: 6);
      continue;
    }
    final r = Rect.fromLTWH(x - 25, y, 50, 62);
    c.drawRect(r, fill(const Color(0xFFFFF0C9)));
    c.drawRect(r.deflate(3.5), stroke(const Color(0xFFB5382A), 1.4));
    placed(c, r.center, () {
      if (i == 0) {
        // gà đại cát
        pour(
          c,
          svg(
            'M-12 4 C-14 -8 -4 -8 2 -10 C2 -18 10 -20 12 -14 L16 -11 '
            'L11 -9 C12 4 4 12 -4 12 Z',
          ),
          const [Color(0xFFF2A93B), Color(0xFFD9483A)],
        );
        c.drawPath(
          svg('M-10 4 C-22 -2 -20 -16 -14 -18 M-10 2 C-18 -6 -12 -16 -8 -16'),
          stroke(const Color(0xFF2F7F5A), 3),
        );
        c.drawPath(
          svg('M4 -17 L7 -22 L9 -17 L13 -20 L12 -14 Z'),
          fill(const Color(0xFFE5342C)),
        );
        c.drawPath(
          svg('M-4 12 L-5 20 M2 11 L2 20'),
          stroke(const Color(0xFFB07A2C), 1.8),
        );
      } else if (i == 1) {
        // đàn lợn âm dương
        c.drawOval(
          const Rect.fromLTRB(-18, -12, 16, 12),
          fill(const Color(0xFFE8747C)),
        );
        c.drawCircle(const Offset(15, -1), 7, fill(const Color(0xFFE8747C)));
        c.drawOval(
          const Rect.fromLTRB(18, -3, 25, 5),
          fill(const Color(0xFFB5444E)),
        );
        c.drawPath(
          svg('M10 -7 L6 -13 L15 -10 Z'),
          fill(const Color(0xFFB5444E)),
        );
        for (final o in const [Offset(-7, 0), Offset(4, 0)]) {
          c.drawArc(
            Rect.fromCircle(center: o, radius: 5),
            0,
            5.4,
            false,
            stroke(const Color(0xFF7A2A34), 1.6),
          );
        }
        c.drawPath(
          svg('M-11 11 L-11 17 M8 11 L8 17'),
          stroke(const Color(0xFFB5444E), 3),
        );
      } else {
        // em bé ôm sen
        placed(c, const Offset(0, 18), () => lotus(c, 26));
        c.drawCircle(const Offset(0, -10), 7.5, fill(skinTone));
        c.drawCircle(const Offset(0, -18), 2.6, fill(hairInk));
      }
    });
  }
  // ông đồ dạy cháu viết chữ
  s
    ..rug(const Offset(250, 304), 190, const Color(0xFFB5382A))
    ..person(
      const Offset(196, 306),
      98,
      sit: true,
      wear: Wear.robe,
      top: const Color(0xFF34406E),
      trim: Colors.white,
      hat: Hat.turban,
      hatColor: const Color(0xFF1F2746),
      beard: hairGrey,
      hairColor: hairGrey,
      look: .7,
      r: const Offset(30, -46),
      l: const Offset(-10, -50),
    );
  const paper = Rect.fromLTRB(232, 284, 284, 306);
  c.drawPath(
    svg('M236 286 L282 286 L290 306 L228 306 Z'),
    fill(const Color(0xFFF0524F)),
  );
  c.drawPath(
    svg('M252 292 Q258 288 262 296 Q266 302 274 294 M246 300 L256 298'),
    stroke(hairInk, 2.2),
  );
  c.drawLine(
    paper.topLeft + const Offset(4, -20),
    const Offset(254, 294),
    stroke(const Color(0xFF7A4A24), 2.6),
  );
  s.person(
    const Offset(312, 308),
    62,
    kid: true,
    sit: true,
    hair: Hair.tails,
    top: const Color(0xFFFFB627),
    look: -.7,
    l: const Offset(-24, -42),
  );
  // bà gảy đàn bầu, cháu gái hát theo
  s.person(
    const Offset(426, 306),
    94,
    sit: true,
    wear: Wear.aoDai,
    top: const Color(0xFF8E3FA0),
    trim: const Color(0xFFFFE08A),
    hairColor: hairGrey,
    hair: Hair.bun,
    look: .5,
    l: const Offset(-24, -44),
    r: const Offset(26, -44),
  );
  const zither = Rect.fromLTRB(376, 294, 488, 304);
  c.drawRRect(
    RRect.fromRectAndRadius(zither, const Radius.circular(3)),
    shade(zither, const [Color(0xFFC07A42), Color(0xFF6E3A1C)]),
  );
  c.drawPath(
    svg('M382 294 C378 270 380 256 390 248'),
    stroke(const Color(0xFF6E3A1C), 2.4),
  );
  c.drawOval(
    const Rect.fromLTRB(375, 270, 389, 282),
    fill(const Color(0xFFE2A24A)),
  );
  c.drawLine(
    const Offset(382, 272),
    const Offset(484, 293),
    stroke(Colors.white, 1),
  );
  s.person(
    const Offset(516, 310),
    66,
    kid: true,
    hair: Hair.bun,
    wear: Wear.aoDai,
    top: const Color(0xFFE5487A),
    bottom: Colors.white,
    trim: const Color(0xFFFFE08A),
    look: -.5,
    l: const Offset(-24, -72),
    r: const Offset(24, -72),
  );
  // nốt nhạc bay lên
  for (final (x, y, col) in const [
    (470.0, 238.0, Color(0xFFFFD54F)),
    (548.0, 206.0, Color(0xFFFF8FB0)),
    (566.0, 178.0, Color(0xFF8FE0D0)),
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 9, height: 7),
      fill(col),
    );
    c.drawPath(
      svg(
        'M${x + 4} $y L${x + 4} ${y - 18} Q${x + 12} ${y - 14} ${x + 11} ${y - 6}',
      ),
      stroke(col, 2),
    );
  }
  // bác thợ gốm và cậu bé nặn bình
  s.table(
    690,
    280,
    62,
    310,
    cloth: const Color(0xFF8A5A3C),
    edge: const Color(0xFFD9A35A),
  );
  s.person(
    const Offset(640, 310),
    92,
    top: const Color(0xFF4C7A8E),
    bottom: const Color(0xFF39404F),
    skin: skinTan,
    hair: Hair.bald,
    hairColor: hairGrey,
    look: .7,
    l: const Offset(20, -50),
    r: const Offset(32, -58),
  );
  final vase = svg(
    'M682 246 L698 246 C696 252 706 258 706 266 C706 276 698 280 690 280 '
    'C682 280 674 276 674 266 C674 258 684 252 682 246 Z',
  );
  pour(c, vase, const [Color(0xFFFFFFFF), Color(0xFFBCD4EC)], across: true);
  inside(c, vase, () {
    final blue = stroke(const Color(0xFF2F5FB0), 1.6);
    c.drawPath(
      svg('M670 262 Q680 256 690 262 Q700 268 712 262 M670 273 L712 273'),
      blue,
    );
    for (var i = 0; i < 5; i++) {
      c.drawCircle(
        const Offset(690, 268) + polar(i * 1.2566, 2.6),
        1.9,
        fill(const Color(0xFF2F5FB0)),
      );
    }
  });
  s.person(
    const Offset(744, 312),
    64,
    kid: true,
    top: const Color(0xFF2FA37C),
    look: -.7,
    l: const Offset(-26, -72),
    r: const Offset(-14, -66),
  );
}
