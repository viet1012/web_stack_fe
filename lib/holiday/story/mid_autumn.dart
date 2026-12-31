import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit_mua_lan.dart';
import 'art.dart';

/// Trung thu: sự tích chú Cuội, chị Hằng rồi tới đêm rằm phá cỗ.
final midAutumnStory = HolidayStory([
  chapter(
    'cayThuoc',
    'Ngày xửa ngày xưa',
    'Chú Cuội tìm được cây đa thần, lá chữa lành muôn bệnh',
    _healingTree,
  ),
  chapter(
    'bayLen',
    'Một chiều nọ',
    'Cây đa bật gốc bay lên trời, Cuội níu rễ theo tới cung trăng',
    _flyingTree,
  ),
  chapter(
    'cungTrang',
    'Trên cung trăng',
    'Chị Hằng múa giữa mây ngũ sắc, thỏ ngọc giã thuốc tiên',
    _moonPalace,
  ),
  chapter(
    'ruocDen',
    'Đêm rằm tháng Tám',
    'Trống lân rộn ràng, đèn ông sao rước khắp xóm',
    _lanternParade,
  ),
  chapter(
    'phaCo',
    'Phá cỗ trông trăng',
    'Cả nhà quây quần, kể nhau nghe chuyện chú Cuội cung trăng',
    _feast,
  ),
]);

/// Chú Cuội: áo nâu, khăn vấn, da ngăm.
Pose _cuoi(
  Stage s,
  Offset p,
  double h, {
  Offset l = const Offset(-14, -42),
  Offset r = const Offset(14, -42),
  double look = 0,
  double walk = 0,
  double lean = 0,
  bool sit = false,
  bool grounded = true,
}) => s.person(
  p,
  h,
  wear: Wear.tunic,
  top: const Color(0xFFA5673C),
  bottom: const Color(0xFF5E4433),
  trim: const Color(0xFFE5533D),
  hat: Hat.turban,
  hatColor: const Color(0xFFD9483A),
  skin: skinTan,
  l: l,
  r: r,
  look: look,
  walk: walk,
  lean: lean,
  sit: sit,
  grounded: grounded,
);

/// Cây đa thần: tán rộng nhiều tầng, rễ phụ, lá phát sáng. Gốc tại [p].
void _magicBanyan(Stage s, Offset p, double k, {bool uprooted = false}) {
  final c = s.c;
  placed(c, p, k: k, () {
    halo(c, const Offset(0, -128), 170, const Color(0xFFD9FFA0), .55);
    if (uprooted) {
      for (final (x, y, bend) in const [
        (-46.0, 44.0, -12.0),
        (-26.0, 62.0, 10.0),
        (-6.0, 74.0, -8.0),
        (14.0, 66.0, 12.0),
        (34.0, 56.0, -6.0),
        (52.0, 38.0, 12.0),
      ]) {
        c.drawPath(
          svg('M${x * .4} -6 Q${x * .8 + bend} ${y * .4} $x $y'),
          stroke(const Color(0xFF7A5030), 5),
        );
        c.drawPath(
          svg(
            'M${x * .7} ${y * .5} Q${x + bend} ${y * .7} ${x + bend * 1.6} ${y * .86}',
          ),
          stroke(const Color(0xFF7A5030), 2.4),
        );
      }
      c.drawOval(
        const Rect.fromLTRB(-34, -12, 34, 14),
        fill(const Color(0xFF6B4527)),
      );
    } else {
      s.shadow(Offset.zero, 150);
    }
    pour(
      c,
      svg(
        'M-40 2 C-18 -10 -22 -50 -20 -84 L-52 -118 L-40 -122 L-8 -98 L-4 -130 '
        'L8 -130 L10 -98 L44 -124 L54 -118 L22 -82 C22 -50 20 -10 42 2 Z',
      ),
      const [Color(0xFFB07A4C), Color(0xFF7E5230), Color(0xFF50321C)],
      across: true,
    );
    for (final x in const [-12.0, 0.0, 11.0]) {
      c.drawPath(
        svg('M${x * .8} -88 Q${x * 1.3} -50 ${x * 1.8} -4'),
        stroke(const Color(0xFF3F2615).thin(.5), 1.6),
      );
    }
    for (final (x, t, b) in const [
      (-66.0, -112.0, -22.0),
      (-50.0, -104.0, -8.0),
      (52.0, -104.0, -10.0),
      (70.0, -112.0, -26.0),
    ]) {
      c.drawPath(
        svg('M$x $t Q${x + 5} ${(t + b) / 2} ${x - 1} $b'),
        stroke(const Color(0xFF8E6238), 2.6),
      );
    }
    final rnd = math.Random(815);
    const leaf = Color(0xFF3FA05A), lit = Color(0xFFE6FF9A);
    const clumps = [
      Offset(-84, -124),
      Offset(84, -126),
      Offset(-48, -150),
      Offset(48, -152),
      Offset(0, -164),
      Offset(-22, -126),
      Offset(24, -128),
    ];
    for (final (r, tone, shift, n) in [
      (40.0, mix(leaf, Colors.black, .36), const Offset(0, 5), 1),
      (35.0, mix(leaf, Colors.black, .12), Offset.zero, 1),
      (13.0, mix(leaf, lit, .16), const Offset(-4, -5), 7),
      (8.0, mix(leaf, lit, .4), const Offset(-7, -9), 7),
      (4.4, mix(leaf, lit, .7), const Offset(-9, -12), 6),
    ]) {
      for (final o in clumps) {
        for (var i = 0; i < n; i++) {
          final off = n == 1
              ? Offset.zero
              : polar(rnd.nextDouble() * 6.3, 26 * math.sqrt(rnd.nextDouble()));
          c.drawCircle(o + shift + off, r, fill(tone));
        }
      }
    }
    for (var i = 0; i < 26; i++) {
      final o =
          clumps[i % 7] + polar(rnd.nextDouble() * 6.3, 34 * rnd.nextDouble());
      twinkle(c, o, 2 + rnd.nextDouble() * 2.6, const Color(0xFFFFFFB0), .9);
    }
  });
}

void _healingTree(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(720, 96), 26)
    ..cloud(const Offset(560, 62), .9)
    ..cloud(const Offset(226, 72), .8)
    ..peaks(222, 116, karst: true, seed: 64)
    ..hills(222, layer: 1, seed: 21, amp: 9)
    ..house(const Rect.fromLTRB(742, 206, 832, 254), thatch: true)
    ..smoke(const Offset(806, 164), 50)
    ..banana(const Offset(858, 256), 72)
    ..bamboo(const Offset(118, 260), 140, seed: 4)
    ..hills(262, layer: 2, amp: 4, seed: 15);
  final c = s.c;
  _magicBanyan(s, const Offset(372, 296), 1.32);
  s
    ..tufts(46, 282, 318, 31)
    ..flowers(26, 286, 314, 8, const [
      Color(0xFFFFFFFF),
      Color(0xFFFF9FB4),
      Color(0xFFFFD166),
    ]);
  // Cuội rịt lá thuốc cứu ông cụ, dân làng mừng rỡ
  final man = s.person(
    const Offset(590, 308),
    92,
    sit: true,
    top: const Color(0xFF6F86B8),
    bottom: const Color(0xFF3B4460),
    beard: Colors.white,
    hairColor: hairGrey,
    look: -.4,
    l: const Offset(-22, -58),
  );
  final cuoi = _cuoi(
    s,
    const Offset(520, 310),
    98,
    look: .7,
    l: const Offset(-18, -52),
    r: const Offset(30, -54),
  );
  s.aura(man.head + const Offset(-14, 26), 34, const Color(0xFFE6FF9A), .75);
  for (final (i, a) in const [-.9, -.3, .3].indexed) {
    placed(c, cuoi.r + const Offset(2, -2), rot: a - .4, () {
      pour(c, svg('M0 0 Q9 -9 22 0 Q9 9 0 0 Z'), [
        const Color(0xFFD9FF9A),
        i.isEven ? const Color(0xFF4FB85E) : const Color(0xFF7CCB5A),
      ]);
    });
  }
  s.twinkleRing(
    cuoi.r + const Offset(12, -4),
    26,
    n: 8,
    color: const Color(0xFFE6FF9A),
  );
  // giỏ lá đeo hông
  pour(
    c,
    svg(
      'M${cuoi.l.dx - 14} ${cuoi.l.dy + 2} L${cuoi.l.dx + 10} ${cuoi.l.dy + 2} '
      'L${cuoi.l.dx + 6} ${cuoi.l.dy + 20} L${cuoi.l.dx - 10} ${cuoi.l.dy + 20} Z',
    ),
    const [Color(0xFFE9BC74), Color(0xFFA56F32)],
  );
  for (final d in const [-9.0, -2.0, 5.0]) {
    c.drawCircle(cuoi.l + Offset(d, 0), 4.6, fill(const Color(0xFF6FC05A)));
  }
  s
    ..person(
      const Offset(652, 310),
      86,
      wear: Wear.aoDai,
      top: const Color(0xFFC94F6D),
      bottom: const Color(0xFF2A2232),
      trim: const Color(0xFFFFE08A),
      hat: Hat.turban,
      hatColor: const Color(0xFF2A2232),
      hair: Hair.bun,
      look: -.6,
      l: const Offset(-6, -56),
      r: const Offset(2, -56),
    )
    ..person(
      const Offset(702, 312),
      56,
      kid: true,
      hair: Hair.bun,
      top: const Color(0xFFFFB627),
      look: -.6,
      l: const Offset(-22, -92),
      r: const Offset(22, -92),
    )
    ..puppy(const Offset(456, 314), 1.1);
}

void _flyingTree(Stage s) {
  s
    ..sky(Sky.dusk)
    ..stars(70, 14, maxY: 170)
    ..moon(const Offset(668, 90), 48)
    ..cloud(const Offset(232, 128), 1, alpha: .75)
    ..cloud(const Offset(812, 158), 1.1, alpha: .75)
    ..peaks(256, 80, karst: true, seed: 71)
    ..hills(262, layer: 1, seed: 19, amp: 7)
    ..house(const Rect.fromLTRB(182, 226, 264, 270), thatch: true)
    ..bamboo(const Offset(132, 276), 110, seed: 6)
    ..palm(const Offset(836, 278), 130, slim: true, lean: -.05)
    ..hills(280, layer: 2, amp: 4, seed: 12);
  final c = s.c;
  // hố đất nơi cây bật gốc
  c.drawOval(
    const Rect.fromLTRB(330, 288, 450, 310),
    fill(const Color(0xFF3F2A22).thin(.75)),
  );
  for (var i = 0; i < 16; i++) {
    c.drawCircle(
      Offset(342 + i * 6.4, 284 - (i * 37 % 30)),
      1.6 + (i % 3),
      fill(const Color(0xFF8E6238)),
    );
  }
  // vệt sáng kéo cây về phía trăng
  final trail = Path()
    ..moveTo(392, 292)
    ..quadraticBezierTo(436, 236, 500, 196);
  c.drawPath(
    trail,
    stroke(const Color(0xFFFFF3B0).thin(.55), 26)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
  );
  for (final m in trail.computeMetrics()) {
    for (var i = 0; i < 12; i++) {
      twinkle(
        c,
        m.getTangentForOffset(m.length * i / 12)!.position +
            Offset((i * 31 % 32) - 16.0, (i * 17 % 20) - 10.0),
        2.4 + i % 3,
        const Color(0xFFFFF3B0),
        .95,
      );
    }
  }
  placed(c, const Offset(486, 188), rot: .2, () {
    _magicBanyan(s, Offset.zero, .92, uprooted: true);
  });
  // Cuội bám rễ, chân chới với
  final p = _cuoi(
    s,
    const Offset(462, 300),
    72,
    lean: .28,
    walk: .8,
    look: .5,
    grounded: false,
    l: const Offset(-6, -106),
    r: const Offset(12, -106),
  );
  c.drawCircle(p.l, 3, fill(skinTan));
  // vợ và xóm giềng ngước nhìn
  s
    ..person(
      const Offset(300, 308),
      84,
      wear: Wear.aoDai,
      top: const Color(0xFFD9577E),
      bottom: const Color(0xFF2A2232),
      trim: const Color(0xFFFFE08A),
      hair: Hair.long,
      look: .8,
      l: const Offset(-12, -50),
      r: const Offset(30, -92),
    )
    ..person(
      const Offset(248, 310),
      54,
      kid: true,
      hair: Hair.bun,
      top: const Color(0xFFFFB627),
      look: .8,
      l: const Offset(-20, -90),
      r: const Offset(22, -92),
    )
    ..puppy(const Offset(350, 314), 1)
    ..person(
      const Offset(640, 310),
      84,
      top: const Color(0xFF8A5A3C),
      bottom: const Color(0xFF2A2834),
      hat: Hat.nonLa,
      look: -.8,
      l: const Offset(-30, -88),
    )
    ..person(
      const Offset(690, 310),
      80,
      top: const Color(0xFF3F7F9A),
      bottom: const Color(0xFF2A2834),
      hair: Hair.bun,
      hairColor: hairGrey,
      look: -.8,
      l: const Offset(-4, -56),
      r: const Offset(2, -56),
    );
}

void _moonPalace(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(96, 8, maxY: 260);
  final c = s.c;
  // vầng trăng khổng lồ làm nền
  halo(
    c,
    const Offset(480, 214),
    330,
    const Color(0xFFFFE9A8),
    s.dark ? .65 : .85,
  );
  const disk = Rect.fromLTRB(276, 10, 684, 418);
  c.drawOval(
    disk,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.2, -.35),
        colors: [Color(0xFFFFFDF0), Color(0xFFFFF0B8), Color(0xFFF4CC6A)],
        stops: [0, .6, 1],
      ).createShader(disk),
  );
  inside(c, Path()..addOval(disk), () {
    for (final (x, y, r) in const [
      (352.0, 130.0, 34.0),
      (598.0, 96.0, 24.0),
      (632.0, 196.0, 30.0),
      (420.0, 66.0, 16.0),
    ]) {
      c.drawCircle(
        Offset(x, y),
        r,
        blurPaint(const Color(0xFFE2B455).thin(.34), 3),
      );
    }
  });
  // cung Quảng Hàn + cây đa của Cuội
  s.ghost(.92, () {
    s.temple(
      const Offset(612, 262),
      128,
      tiers: 3,
      roof: const Color(0xFF4F9FA8),
      wall: const Color(0xFFFFF0D0),
    );
  });
  _magicBanyan(s, const Offset(344, 268), .82);
  // mây ngũ sắc cuộn dưới chân
  void puff(double x, double y, double k, Color col) {
    final parts = <(double, double, double)>[
      (-46, 0, 20),
      (-20, -14, 26),
      (12, -18, 29),
      (42, -4, 23),
      (66, 6, 14),
      (-68, 8, 13),
    ];
    for (final (dx, dy, r) in parts) {
      final o = Offset(x + dx * k, y + dy * k);
      final rc = Rect.fromCircle(center: o, radius: r * k);
      c.drawCircle(o, r * k, shade(rc, [mix(col, Colors.white, .75), col]));
    }
    c.drawArc(
      Rect.fromCircle(center: Offset(x + 12 * k, y - 16 * k), radius: 13 * k),
      -2.6,
      4.2,
      false,
      stroke(Colors.white.thin(.9), 2.2 * k),
    );
    c.drawArc(
      Rect.fromCircle(center: Offset(x - 24 * k, y - 10 * k), radius: 10 * k),
      -.6,
      -4.2,
      false,
      stroke(Colors.white.thin(.9), 2 * k),
    );
  }

  for (final (x, y, k, col) in const [
    (120.0, 292.0, 1.3, Color(0xFFB9A2F0)),
    (262.0, 280.0, 1.2, Color(0xFFFFB3D0)),
    (400.0, 288.0, 1.3, Color(0xFFFFD79A)),
    (560.0, 284.0, 1.3, Color(0xFFA8E6D8)),
    (706.0, 284.0, 1.3, Color(0xFFFFB3C6)),
    (846.0, 292.0, 1.3, Color(0xFF9FC4F6)),
    (190.0, 320.0, 1.4, Color(0xFFFFE0A8)),
    (340.0, 322.0, 1.4, Color(0xFF9FD8F0)),
    (640.0, 324.0, 1.4, Color(0xFFD0B4F6)),
    (790.0, 322.0, 1.4, Color(0xFFFFD0B0)),
  ]) {
    puff(x, y, k, col);
  }
  // chị Hằng múa dải lụa
  void ribbon(String d, List<Color> colors) {
    final p = svg(d);
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: colors).createShader(p.getBounds()),
    );
    c.drawPath(p, stroke(Colors.white.thin(.65), 1.8));
  }

  ribbon('M448 176 C392 122 350 178 312 134 C288 108 262 120 236 92', const [
    Color(0xFFB07BE0),
    Color(0xFFFF8FB8),
  ]);
  ribbon('M512 176 C566 122 610 178 652 132 C678 106 704 118 732 88', const [
    Color(0xFFFF8FB8),
    Color(0xFFFFC46B),
  ]);
  s.aura(const Offset(480, 206), 90, const Color(0xFFFFFFFF), .7);
  final h = s.person(
    const Offset(480, 296),
    142,
    wear: Wear.robe,
    top: const Color(0xFFF58FB4),
    trim: const Color(0xFFFFE08A),
    hair: Hair.long,
    l: const Offset(-26, -86),
    r: const Offset(26, -86),
    grounded: false,
  );
  // búi tóc tiên, trâm vàng
  for (final d in const [-1.0, 1.0]) {
    c.drawOval(
      Rect.fromCenter(
        center: h.head + Offset(d * 8, -19),
        width: 13,
        height: 18,
      ),
      stroke(hairInk, 4.6),
    );
  }
  c.drawPath(
    svg(
      'M${h.head.dx - 11} ${h.head.dy - 11} Q${h.head.dx} ${h.head.dy - 21} '
      '${h.head.dx + 11} ${h.head.dy - 11}',
    ),
    stroke(goldTone, 3),
  );
  c.drawCircle(h.head - const Offset(0, 16), 3, fill(const Color(0xFFE5342C)));
  // thỏ ngọc giã thuốc
  paintRabbit(c, const Offset(696, 296), s.dark);
  placed(c, const Offset(752, 300), () {
    c.drawPath(svg('M6 -76 L-4 -22'), stroke(const Color(0xFFB9783C), 6));
    c.drawPath(svg('M7 -80 L4 -60'), stroke(const Color(0xFF8A5426), 10));
    pour(
      c,
      svg(
        'M-22 -30 L22 -30 C22 -12 14 -6 8 -4 L13 4 L-13 4 L-8 -4 '
        'C-14 -6 -22 -12 -22 -30 Z',
      ),
      const [Color(0xFFD9F0EE), Color(0xFF6FB0AE)],
    );
    c.drawOval(
      const Rect.fromLTRB(-22, -35, 22, -25),
      fill(const Color(0xFF9AD8B0)),
    );
    s.twinkleRing(const Offset(0, -42), 20, n: 6);
  });
  puff(226, 306, .7, const Color(0xFFFFFFFF));
  puff(560, 318, .7, const Color(0xFFFFE3EE));
  // Cuội ngồi gốc đa thổi sáo
  final p = _cuoi(
    s,
    const Offset(276, 298),
    92,
    sit: true,
    look: .4,
    grounded: false,
    l: const Offset(2, -72),
    r: const Offset(20, -70),
  );
  c.drawLine(
    p.l + const Offset(-6, -1),
    p.r + const Offset(18, 3),
    stroke(const Color(0xFFD9B26A), 3.6),
  );
}

/// Đèn cá chép giấy bóng kính, treo dưới que tại [p].
void _carpLantern(Stage s, Offset p, double k) {
  final c = s.c;
  placed(c, p, k: k, () {
    c.drawLine(Offset.zero, const Offset(0, 8), stroke(goldTone, 1));
    halo(c, const Offset(0, 20), 40, const Color(0xFFFF9A5C), .75);
    pour(
      c,
      svg(
        'M-18 20 C-28 8 -36 8 -38 4 C-34 18 -34 24 -38 38 C-34 34 -26 32 -18 20 Z',
      ),
      const [Color(0xFFFFD66B), Color(0xFFFF7A3D)],
    );
    final body = svg('M-22 20 C-12 4 14 2 26 18 C16 36 -10 36 -22 20 Z');
    pour(c, body, const [
      Color(0xFFFFE08A),
      Color(0xFFFF7043),
      Color(0xFFE5342C),
    ]);
    inside(c, body, () {
      for (var x = -14.0; x < 12; x += 7) {
        for (var y = 10.0; y < 32; y += 7) {
          c.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: 4),
            -1.57,
            3.14,
            false,
            stroke(const Color(0xFFFFF3C4).thin(.75), 1),
          );
        }
      }
    });
    c.drawPath(body, stroke(goldTone, 1.4));
    c.drawCircle(const Offset(17, 16), 3, fill(Colors.white));
    c.drawCircle(const Offset(17.6, 16), 1.5, fill(hairInk));
  });
}

void _lanternParade(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(56, 15)
    ..moon(const Offset(480, 78), 40)
    ..cloud(const Offset(556, 104), .9, alpha: .55)
    ..hills(214, layer: 1, seed: 6, amp: 6);
  final c = s.c;
  // xóm nhà ngói, dây đèn lồng giăng ngang
  for (final (x, w, h, roof) in const [
    (96.0, 96.0, 50.0, Color(0xFFC8553D)),
    (222.0, 84.0, 44.0, Color(0xFFB5583F)),
    (652.0, 86.0, 46.0, Color(0xFFC8553D)),
    (768.0, 98.0, 52.0, Color(0xFFB5583F)),
  ]) {
    s.house(Rect.fromLTWH(x, 244 - h, w, h), roof: roof);
  }
  s
    ..tree(const Offset(204, 250), 100, seed: 5)
    ..tree(const Offset(754, 250), 104, seed: 9)
    ..bamboo(const Offset(334, 250), 104, seed: 2);
  void wire(Offset a, Offset b, double sag, int n) {
    final p = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo((a.dx + b.dx) / 2, a.dy + sag * 2, b.dx, b.dy);
    c.drawPath(p, stroke(const Color(0xFFD9C08A).thin(.8), 1.1));
    final m = p.computeMetrics().first;
    for (var i = 1; i <= n; i++) {
      final at = m.getTangentForOffset(m.length * i / (n + 1))!.position;
      if (i.isEven) {
        paintLantern(c, at, .9, thread: 4);
      } else {
        halo(
          c,
          at + const Offset(0, 14),
          24,
          const [Color(0xFF7CE0C0), Color(0xFFFFC46B), Color(0xFFFF8FB8)][i %
              3],
          .7,
        );
        final r = Rect.fromCenter(
          center: at + const Offset(0, 14),
          width: 17,
          height: 21,
        );
        final col = const [
          Color(0xFF2FA08C),
          Color(0xFFF2A93B),
          Color(0xFFE0568F),
        ][i % 3];
        c.drawLine(at, r.topCenter, stroke(goldTone, 1));
        c.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(8)),
          shade(r, [mix(col, Colors.white, .6), col]),
        );
      }
    }
  }

  wire(const Offset(90, 128), const Offset(430, 142), 16, 5);
  wire(const Offset(530, 142), const Offset(870, 128), 16, 5);
  // đường làng
  const lane = Rect.fromLTRB(0, 250, 960, 320);
  c.drawRect(
    lane,
    shade(lane, [s.ink(0xFF56507E, 0xFF9A93CC), s.ink(0xFF2C2A52, 0xFF6A66A6)]),
  );
  halo(c, const Offset(480, 290), 330, const Color(0xFFFFB347), .4);
  // lân múa giữa đường, ông Địa phe phẩy quạt, trống
  placed(c, const Offset(196, 158), k: .92, () => paintLeapingLion(c));
  placed(c, const Offset(672, 312), k: 1.02, () => paintEarthGod(c));
  placed(c, const Offset(792, 314), () {
    s.shadow(Offset.zero, 60);
    c.drawPath(
      svg('M-20 0 L-11 -20 M20 0 L11 -20'),
      stroke(const Color(0xFF7A3B24), 4),
    );
    pour(
      c,
      svg('M-23 -52 C-31 -40 -31 -26 -23 -13 L23 -13 C31 -26 31 -40 23 -52 Z'),
      const [Color(0xFF8E2218), Color(0xFFF0624A), Color(0xFF8E2218)],
      across: true,
    );
    c.drawOval(
      const Rect.fromLTRB(-24, -60, 24, -44),
      fill(const Color(0xFFFFF0CF)),
    );
    c.drawOval(const Rect.fromLTRB(-24, -60, 24, -44), stroke(goldTone, 2.2));
  });
  final drum = s.person(
    const Offset(746, 312),
    76,
    kid: true,
    top: const Color(0xFFE5342C),
    bottom: const Color(0xFF2B3554),
    trim: goldTone,
    look: .7,
    l: const Offset(18, -84),
    r: const Offset(30, -76),
  );
  c.drawLine(
    drum.l,
    drum.l + const Offset(18, -7),
    stroke(const Color(0xFFD9B26A), 3),
  );
  c.drawLine(
    drum.r,
    drum.r + const Offset(16, 6),
    stroke(const Color(0xFFD9B26A), 3),
  );
  // đoàn em nhỏ rước đèn
  for (final (i, (x, h, col, hair, dress)) in const [
    (150.0, 66.0, Color(0xFFE0568F), Hair.tails, true),
    (212.0, 72.0, Color(0xFF3C78B8), Hair.short, false),
    (276.0, 64.0, Color(0xFFFFB627), Hair.bob, true),
    (340.0, 70.0, Color(0xFF2FA08C), Hair.short, false),
    (406.0, 66.0, Color(0xFF8E5BC0), Hair.tails, true),
  ].indexed) {
    final p = s.person(
      Offset(x, 312 - (i.isEven ? 0 : 5)),
      h,
      kid: true,
      wear: dress ? Wear.dress : Wear.shirt,
      top: col,
      bottom: const Color(0xFF34405C),
      trim: const Color(0xFFFFF0C4),
      hair: hair,
      walk: .7,
      look: .5,
      r: const Offset(23, -78),
    );
    final tip = p.r + const Offset(15, -46);
    c.drawLine(
      p.r + const Offset(-4, 9),
      tip,
      stroke(const Color(0xFFB9783C), 2.4),
    );
    if (i == 1 || i == 4) {
      _carpLantern(s, tip, .8);
    } else {
      paintStarLantern(c, tip, 16, 4, true);
    }
  }
}

void _feast(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(60, 88)
    ..moon(const Offset(628, 86), 46)
    ..cloud(const Offset(716, 128), 1, alpha: .5)
    ..hills(218, layer: 1, seed: 14, amp: 6)
    ..palm(const Offset(846, 252), 176, slim: true, lean: -.04)
    ..palm(const Offset(804, 254), 140, slim: true, lean: .02);
  final c = s.c;
  // nhà ngói ba gian, hiên treo đèn
  const wall = Rect.fromLTRB(112, 158, 404, 262);
  s.shadow(const Offset(258, 264), 340);
  final plaster = s.ink(0xFFB98F72, 0xFFFFE6BE);
  c.drawRect(wall, shade(wall, [plaster, mix(plaster, Colors.black, .16)]));
  for (final x in const [152.0, 230.0, 308.0]) {
    final door = Rect.fromLTRB(x, 176, x + 56, 262);
    c.drawRect(door, shade(door, const [Color(0xFFFFE39A), Color(0xFFF09A3E)]));
    final bar = stroke(const Color(0xFF7A3B24), 2.4);
    for (var i = 0; i <= 4; i++) {
      c.drawLine(Offset(x + i * 14, 176), Offset(x + i * 14, 262), bar);
    }
    c.drawLine(Offset(x, 200), Offset(x + 56, 200), bar);
  }
  halo(c, const Offset(258, 220), 190, const Color(0xFFFFB347), .5);
  pour(c, roofPath(258, 164, 176, 62), const [
    Color(0xFFE2806A),
    Color(0xFFB8503A),
    Color(0xFF7A2F28),
  ]);
  inside(c, roofPath(258, 164, 176, 62), () {
    for (var i = -26; i <= 26; i++) {
      c.drawLine(
        Offset(258 + i * 3.8, 100),
        Offset(258 + i * 7.2, 168),
        stroke(const Color(0xFF6A241E).thin(.45), 1),
      );
    }
    for (var y = 112.0; y < 166; y += 10) {
      c.drawLine(
        Offset(70, y),
        Offset(450, y),
        stroke(const Color(0xFF6A241E).thin(.3), 1),
      );
    }
  });
  paintStarLantern(c, const Offset(142, 164), 17, 6, true);
  paintLantern(c, const Offset(220, 164), 1.2, thread: 6);
  paintLantern(c, const Offset(297, 164), 1.2, thread: 6);
  _carpLantern(s, const Offset(376, 164), .82);
  // sân gạch dưới trăng
  const yard = Rect.fromLTRB(0, 258, 960, 320);
  c.drawRect(
    yard,
    shade(yard, [s.ink(0xFF7C5E78, 0xFFD9A9B4), s.ink(0xFF43345A, 0xFFA5809C)]),
  );
  for (var i = 1; i < 5; i++) {
    final y = 258 + 62 * math.pow(i / 5, 1.4).toDouble();
    c.drawLine(Offset(0, y), Offset(960, y), stroke(Colors.white.thin(.18), 1));
  }
  // chiếu cói + mâm cỗ
  c.drawPath(
    svg('M400 278 L716 278 L770 318 L352 318 Z'),
    shade(const Rect.fromLTRB(352, 278, 770, 318), const [
      Color(0xFFFFE9B0),
      Color(0xFFE2B45C),
    ]),
  );
  c.drawPath(
    svg('M408 282 L708 282 L756 314 L366 314 Z'),
    stroke(const Color(0xFFE5533D), 2.4),
  );
  halo(c, const Offset(560, 268), 190, const Color(0xFFFFD98A), .5);
  // cả nhà ngồi quanh mâm (người phía sau vẽ trước)
  s
    ..person(
      const Offset(470, 290),
      94,
      sit: true,
      wear: Wear.robe,
      top: const Color(0xFF3557A5),
      trim: const Color(0xFFBFD4FA),
      hat: Hat.turban,
      hatColor: const Color(0xFF22336A),
      beard: hairGrey,
      hairColor: hairGrey,
      look: .5,
      r: const Offset(26, -84),
    )
    ..person(
      const Offset(560, 286),
      90,
      sit: true,
      wear: Wear.dress,
      top: const Color(0xFFE0568F),
      hair: Hair.long,
      l: const Offset(-24, -46),
      r: const Offset(24, -46),
    )
    ..person(
      const Offset(650, 290),
      92,
      sit: true,
      top: const Color(0xFF2FA08C),
      bottom: const Color(0xFF34405C),
      look: -.5,
      l: const Offset(-28, -50),
    );
  // mâm ngũ quả + chó bưởi, bánh nướng, bánh dẻo
  c.drawOval(
    const Rect.fromLTRB(498, 280, 622, 306),
    fill(const Color(0xFFB5562C)),
  );
  c.drawOval(
    const Rect.fromLTRB(502, 279, 618, 301),
    fill(const Color(0xFFF0A24A)),
  );
  s.fruits(const Offset(560, 284), .92);
  for (final (x, y) in const [
    (520.0, 290.0),
    (600.0, 290.0),
    (536.0, 297.0),
    (584.0, 297.0),
  ]) {
    paintMooncake(c, Offset(x, y), 12);
  }
  s
    ..candle(const Offset(490, 302), 14, wax: const Color(0xFFFF8FAB))
    ..candle(const Offset(630, 302), 14, wax: const Color(0xFFFF8FAB));
  // hai bạn nhỏ: một bạn cầm đèn ông sao, một bạn chỉ lên trăng
  final kid = s.person(
    const Offset(412, 316),
    66,
    kid: true,
    hair: Hair.tails,
    wear: Wear.dress,
    top: const Color(0xFFFFB627),
    look: .6,
    l: const Offset(-22, -78),
  );
  c.drawLine(
    kid.l + const Offset(4, 9),
    kid.l + const Offset(-12, -44),
    stroke(const Color(0xFFB9783C), 2.4),
  );
  paintStarLantern(c, kid.l + const Offset(-12, -44), 16, 4, true);
  s
    ..person(
      const Offset(716, 316),
      70,
      kid: true,
      top: const Color(0xFFE5533D),
      bottom: const Color(0xFF2B3554),
      look: -.4,
      l: const Offset(-26, -98),
    )
    ..puppy(
      const Offset(772, 316),
      1.1,
      left: true,
      col: const Color(0xFFE9D2B0),
    );
}
