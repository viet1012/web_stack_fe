import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// 20/10 — Ngày Phụ nữ Việt Nam.
final vnWomensDayStory = HolidayStory([
  chapter(
    'nam1930',
    '20/10/1930',
    'Hội Phụ nữ Phản đế Việt Nam ra đời, chị em nắm tay đoàn kết',
    _founding,
  ),
  chapter(
    'baDamDang',
    'Phong trào “Ba đảm đang”',
    'Chị em vững tay cày, chắc tay liềm, giữ hậu phương xanh',
    _threeDuties,
  ),
  chapter(
    'aoDai',
    'Tà áo dài',
    'Nữ sinh Huế dịu dàng qua cầu Tràng Tiền, bên dòng sông Hương',
    _trangTien,
  ),
  chapter(
    'homNay',
    'Hôm nay',
    'Những nữ kỹ sư, công nhân làm chủ nhà máy hiện đại',
    _factory,
  ),
  chapter(
    'giaDinh',
    '20 tháng 10',
    'Cả nhà vào bếp, dành tặng mẹ một ngày thật vui',
    _family,
  ),
]);

void _founding(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(480, 112), 30)
    ..cloud(const Offset(262, 70), 1)
    ..cloud(const Offset(720, 66), .9)
    ..peaks(214, 66, seed: 30)
    ..hills(216, layer: 1, seed: 8, amp: 6)
    ..temple(const Offset(480, 252), 190, tiers: 2)
    ..tree(const Offset(176, 262), 190, seed: 20)
    ..bamboo(const Offset(806, 262), 160, seed: 11, n: 9)
    ..palm(const Offset(690, 254), 150, slim: true, lean: .03)
    ..hills(262, layer: 2, amp: 3, seed: 5);
  final c = s.c;
  // sân đình lát gạch
  pour(c, svg('M300 264 L660 264 L800 320 L160 320 Z'), [
    s.ink(0xFFA9705A, 0xFFF2C09A),
    s.ink(0xFF70434A, 0xFFD99A76),
  ]);
  s
    ..flag(const Offset(350, 282), 150, 80, star: false, phase: .2)
    ..flag(const Offset(610, 282), 150, 80, star: false, phase: .7, left: true);
  // vòng tay lớn: áo tứ thân, áo bà ba, áo dài… khắp ba miền
  const row = [
    (232.0, Color(0xFF8A5A3C), Hat.scarf, Wear.shirt, Color(0xFF2F2A38)),
    (302.0, Color(0xFFB5476E), Hat.turban, Wear.aoDai, Color(0xFF2A2232)),
    (372.0, Color(0xFF7A4FA3), Hat.nonLa, Wear.shirt, null),
    (444.0, Color(0xFF3557A5), Hat.scarf, Wear.tunic, Color(0xFFE5714E)),
    (516.0, Color(0xFF2F8A6E), Hat.quaiThao, Wear.aoDai, null),
    (588.0, Color(0xFFE09A3E), Hat.turban, Wear.aoDai, Color(0xFFC62F3C)),
    (658.0, Color(0xFF26242E), Hat.scarf, Wear.shirt, Color(0xFFF4F1E8)),
    (728.0, Color(0xFFC94F4F), Hat.nonLa, Wear.shirt, null),
  ];
  Pose? before;
  for (final (i, (x, col, hat, wear, tint)) in row.indexed) {
    final p = s.person(
      Offset(x, 310 - (i.isEven ? 0 : 4)),
      i.isEven ? 94 : 90,
      wear: wear,
      top: col,
      bottom: wear == Wear.aoDai
          ? const Color(0xFF2A2232)
          : const Color(0xFF2A2834),
      trim: const Color(0xFFFFE08A),
      hat: hat,
      hatColor: tint,
      hair: hat == Hat.nonLa ? Hair.long : Hair.bun,
      l: const Offset(-36, -60),
      r: const Offset(36, -60),
    );
    if (before case final b?) {
      s.aura(Offset.lerp(b.r, p.l, .5)!, 9, const Color(0xFFFFE2A0), .8);
      c.drawLine(b.r, p.l, stroke(skinTone, 4.4));
    }
    before = p;
  }
  for (final (x, y, k, left) in const [
    (400.0, 76.0, .8, false),
    (566.0, 66.0, .7, true),
    (606.0, 92.0, .55, true),
  ]) {
    s.dove(Offset(x, y), k, left: left);
  }
}

void _threeDuties(Stage s) {
  s
    ..sky(Sky.gold)
    ..sun(const Offset(700, 104), 30)
    ..cloud(const Offset(300, 64), 1.1)
    ..cloud(const Offset(520, 84), .7)
    ..peaks(204, 84, seed: 65)
    ..hills(204, layer: 1, seed: 16, amp: 5);
  final c = s.c;
  s
    ..house(const Rect.fromLTRB(118, 176, 190, 214), thatch: true)
    ..house(const Rect.fromLTRB(214, 184, 270, 214), thatch: true)
    ..bamboo(const Offset(90, 218), 110, seed: 8)
    ..palm(const Offset(300, 216), 118, slim: true, lean: .04)
    ..palm(const Offset(866, 216), 128, slim: true, lean: -.05)
    ..paddy(212, 320, ripe: true, seed: 12);
  // máng nước xanh chạy qua đồng
  pour(
    c,
    svg(
      'M600 212 L622 212 C660 250 720 280 850 320 L730 320 '
      'C660 286 620 250 600 212 Z',
    ),
    [s.ink(0xFF8FC3D9, 0xFFC9F0F7), s.ink(0xFF3F7FA8, 0xFF6FC1E0)],
  );
  // đường cày: trâu + chị cầm cày
  pour(c, svg('M130 288 Q300 276 470 288 L500 320 L110 320 Z'), const [
    Color(0xFFA5714A),
    Color(0xFF6B4229),
  ]);
  for (var i = 0; i < 4; i++) {
    c.drawPath(
      svg('M126 ${296 + i * 7} Q300 ${285 + i * 7.5} 486 ${297 + i * 7}'),
      stroke(const Color(0xFF4F2F1E).thin(.55), 1.5),
    );
  }
  s.buffalo(const Offset(384, 306), 1.2);
  final plow = s.person(
    const Offset(246, 308),
    94,
    top: const Color(0xFF7A4FA3),
    bottom: const Color(0xFF2A2834),
    hat: Hat.nonLa,
    hair: Hair.long,
    skin: skinTan,
    walk: 1,
    look: .8,
    l: const Offset(22, -52),
    r: const Offset(30, -52),
  );
  final wood = stroke(const Color(0xFF8A5A2C), 4);
  c.drawPath(svg('M${plow.r.dx - 2} ${plow.r.dy} L296 306 L340 282'), wood);
  c.drawPath(
    svg('M286 298 L306 314 L292 314 Z'),
    fill(const Color(0xFFB9C3D6)),
  );
  c.drawLine(
    const Offset(300, 296),
    const Offset(358, 268),
    stroke(const Color(0xFFD9B26A), 1.6),
  );
  // các chị gặt lúa, ôm lượm vàng
  void sheaf(Offset p, double k) => placed(c, p, k: k, () {
    for (var i = -6; i <= 6; i++) {
      final tip = Offset(i * 3.4, -30 + i.abs() * 1.2);
      c.drawPath(
        Path()
          ..moveTo(i * 1.2, 12)
          ..quadraticBezierTo(i * .3, -8, tip.dx, tip.dy),
        stroke(const Color(0xFFE2B23A), 1.7),
      );
      placed(c, tip, rot: i * .14, () {
        c.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 4.6, height: 12),
          fill(i.isEven ? const Color(0xFFFFDC6B) : const Color(0xFFF2B93A)),
        );
      });
    }
    c.drawLine(
      const Offset(-6, -3),
      const Offset(6, -3),
      stroke(const Color(0xFFB5562C), 2.6),
    );
  });

  final cut = s.person(
    const Offset(556, 308),
    90,
    top: const Color(0xFFD9577E),
    bottom: const Color(0xFF2A2834),
    hat: Hat.nonLa,
    hair: Hair.long,
    look: -.4,
    l: const Offset(-27, -50),
    r: const Offset(24, -48),
  );
  sheaf(cut.l + const Offset(-6, 0), .9);
  c.drawArc(
    Rect.fromCircle(center: cut.r + const Offset(6, -4), radius: 9),
    -1.6,
    3.4,
    false,
    stroke(const Color(0xFFD5DEEC), 2.6),
  );
  // chị gánh lúa về làng
  final carry = s.person(
    const Offset(670, 306),
    92,
    top: const Color(0xFF2F8A6E),
    bottom: const Color(0xFF2A2834),
    hat: Hat.nonLa,
    hair: Hair.long,
    walk: 1,
    look: .6,
    l: const Offset(-22, -78),
    r: const Offset(24, -72),
  );
  final yoke = carry.head + const Offset(0, 15);
  c.drawPath(
    svg(
      'M${yoke.dx - 62} ${yoke.dy + 7} Q${yoke.dx} ${yoke.dy - 7} '
      '${yoke.dx + 62} ${yoke.dy + 7}',
    ),
    stroke(const Color(0xFFC98F4A), 3.8),
  );
  for (final d in const [-1.0, 1.0]) {
    final at = yoke + Offset(d * 60, 6);
    c.drawPath(
      svg(
        'M${at.dx} ${at.dy} L${at.dx - 15} ${at.dy + 42} '
        'M${at.dx} ${at.dy} L${at.dx + 15} ${at.dy + 42}',
      ),
      stroke(const Color(0xFFD9B26A), 1.3),
    );
    sheaf(at + const Offset(-7, 34), .72);
    sheaf(at + const Offset(8, 34), .72);
    pour(
      c,
      svg(
        'M${at.dx - 18} ${at.dy + 40} L${at.dx + 18} ${at.dy + 40} '
        'L${at.dx + 13} ${at.dy + 53} L${at.dx - 13} ${at.dy + 53} Z',
      ),
      const [Color(0xFFE9BC74), Color(0xFFA56F32)],
    );
  }
  // em nhỏ ngồi học bên đống rơm, có bà trông
  sheaf(const Offset(800, 306), 1.3);
  s.person(
    const Offset(836, 312),
    58,
    kid: true,
    sit: true,
    top: const Color(0xFFE5533D),
    look: -.5,
  );
  for (final (x, y, k) in const [
    (420.0, 100.0, 1.2),
    (462.0, 118.0, .9),
    (380.0, 124.0, .8),
  ]) {
    s.bird(Offset(x, y), k, Colors.white);
  }
}

/// Xe đạp nữ, [hub] = giữa 2 bánh trên mặt đất.
void _bicycle(Stage s, Offset hub, double k, Color col) {
  final c = s.c;
  placed(c, hub, k: k, () {
    for (final x in const [-24.0, 24.0]) {
      c.drawCircle(Offset(x, -15), 15, stroke(const Color(0xFF39405A), 2.4));
      for (var i = 0; i < 6; i++) {
        c.drawLine(
          Offset(x, -15),
          Offset(x, -15) + polar(i * math.pi / 3, 14),
          stroke(const Color(0xFFD5DBEA), .7),
        );
      }
      c.drawCircle(Offset(x, -15), 2.2, fill(const Color(0xFF39405A)));
    }
    final frame = stroke(col, 2.8);
    c.drawPath(
      svg(
        'M-24 -15 L-8 -16 L-13 -38 M-8 -16 L18 -36 M-13 -34 Q4 -22 17 -34 '
        'M24 -15 L16 -44 M-24 -15 L-12 -34',
      ),
      frame,
    );
    c.drawPath(
      svg('M16 -44 Q10 -48 6 -45 M16 -44 L22 -46'),
      stroke(const Color(0xFF39405A), 2.4),
    );
    c.drawOval(
      const Rect.fromLTRB(-20, -42, -6, -37),
      fill(const Color(0xFF39405A)),
    );
    // giỏ hoa phượng
    pour(c, svg('M20 -46 L38 -46 L35 -32 L23 -32 Z'), const [
      Color(0xFFE9BC74),
      Color(0xFFA56F32),
    ]);
    for (final (x, y, r) in const [
      (24.0, -48.0, 4.0),
      (30.0, -51.0, 4.6),
      (35.0, -48.0, 4.0),
    ]) {
      c.drawCircle(Offset(x, y), r, fill(const Color(0xFFFF5A5F)));
    }
  });
}

void _trangTien(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(262, 116), 26)
    ..cloud(const Offset(420, 66), .9)
    ..cloud(const Offset(706, 74), 1.1)
    ..peaks(198, 70, seed: 48)
    ..hills(200, layer: 1, seed: 10, amp: 6)
    ..temple(const Offset(120, 206), 74, tiers: 3)
    ..water(204, 320, seed: 17)
    ..glitter(262, 206, 300, const Color(0xFFFFE2A0), w: 32);
  final c = s.c;
  // cầu Tràng Tiền: 6 vài, 12 nhịp uốn cong
  final steel = s.ink(0xFFE6ECFA, 0xFFFFFFFF),
      edge = s.ink(0xFF9FAACB, 0xFFA9B4CC);
  for (var i = 0; i < 6; i++) {
    final x0 = 180.0 + i * 118, x1 = x0 + 114;
    final pier = Rect.fromLTRB(x0 - 8, 212, x0 + 6, 254);
    c.drawRect(
      pier,
      shade(pier, const [Color(0xFFEFE2CE), Color(0xFFA89684)], across: true),
    );
    double top(double f) => 206 - 50 * math.sin(f * math.pi);
    final arch = Path()..moveTo(x0, 206);
    for (var j = 1; j <= 24; j++) {
      arch.lineTo(x0 + (x1 - x0) * j / 24, top(j / 24));
    }
    for (var j = 1; j < 10; j++) {
      final f = j / 10, x = x0 + (x1 - x0) * f;
      c.drawLine(Offset(x, 206), Offset(x, top(f)), stroke(edge, 1.6));
      if (j < 9) {
        c.drawLine(
          Offset(x, 206),
          Offset(x + (x1 - x0) / 10, top(f + .1)),
          stroke(edge.thin(.8), 1.1),
        );
      }
    }
    c.drawPath(arch, stroke(edge, 6.4));
    c.drawPath(arch, stroke(steel, 4));
  }
  const deck = Rect.fromLTRB(160, 204, 910, 214);
  c.drawRect(deck, shade(deck, [steel, edge]));
  for (var x = 170.0; x < 900; x += 26) {
    c.drawLine(Offset(x, 204), Offset(x, 194), stroke(edge, 1.3));
  }
  c.drawLine(
    const Offset(160, 194),
    const Offset(910, 194),
    stroke(steel, 1.8),
  );
  // đò xuôi sông Hương
  s.person(
    const Offset(728, 262),
    56,
    top: const Color(0xFF8A5A3C),
    bottom: const Color(0xFF2A2834),
    hat: Hat.nonLa,
    grounded: false,
    look: -.6,
    r: const Offset(24, -66),
  );
  c.drawLine(
    const Offset(746, 214),
    const Offset(764, 280),
    stroke(const Color(0xFF7A4A24), 2.4),
  );
  placed(c, const Offset(694, 258), () {
    pour(c, svg('M-32 0 C-32 -28 24 -28 24 0 Z'), const [
      Color(0xFFD9B26A),
      Color(0xFF9A6E34),
    ]);
  });
  s
    ..boat(const Offset(704, 264), 140)
    ..ripple(const Offset(704, 278), 110);
  // bờ sông có phượng vĩ
  pour(
    c,
    svg('M0 320 L0 268 C160 252 380 270 560 288 C660 298 700 308 730 320 Z'),
    [mix(s.land[1], Colors.white, .12), s.land[2]],
  );
  pour(c, svg('M0 292 C200 280 420 296 640 320 L0 320 Z'), [
    s.ink(0xFFB98F7A, 0xFFFBE0C0),
    s.ink(0xFF80605E, 0xFFE3BE98),
  ]);
  s.tree(const Offset(162, 288), 196, leaf: const Color(0xFFE5453A), seed: 33);
  // nữ sinh áo dài tím, áo dài trắng
  _bicycle(s, const Offset(300, 310), 1.05, const Color(0xFF5E7FC8));
  s.person(
    const Offset(262, 308),
    94,
    wear: Wear.aoDai,
    top: const Color(0xFF8E5BC8),
    bottom: Colors.white,
    trim: const Color(0xFFE6D0FF),
    hat: Hat.nonLa,
    hair: Hair.long,
    walk: .6,
    look: .6,
    r: const Offset(36, -52),
  );
  final b = s.person(
    const Offset(398, 310),
    92,
    wear: Wear.aoDai,
    top: Colors.white,
    bottom: Colors.white,
    trim: const Color(0xFFFFC4D8),
    hair: Hair.long,
    look: .5,
    l: const Offset(-4, -52),
    r: const Offset(8, -52),
  );
  s.book(
    Offset.lerp(b.l, b.r, .5)! - const Offset(0, 1),
    20,
    cover: const Color(0xFF3F86C9),
  );
  final a = s.person(
    const Offset(458, 312),
    92,
    wear: Wear.aoDai,
    top: const Color(0xFFB07BE0),
    bottom: Colors.white,
    trim: Colors.white,
    hair: Hair.long,
    look: -.5,
    r: const Offset(24, -60),
  );
  s.nonLa(a.r + const Offset(2, 6), 18);
  // cánh phượng bay theo gió
  final rnd = math.Random(20);
  for (var i = 0; i < 26; i++) {
    final p = Offset(
      190 + rnd.nextDouble() * 420,
      150 + rnd.nextDouble() * 160,
    );
    placed(c, p, rot: rnd.nextDouble() * 6, k: 1 + rnd.nextDouble() * .7, () {
      c.drawPath(
        svg('M0 0 Q3 -5 7 -1 Q4 3 0 0 Z'),
        fill(const Color(0xFFFF5A4F).thin(.9)),
      );
    });
  }
}

void _factory(Stage s) {
  s.room(const Color(0xFFDCE8F6), const Color(0xFFB9C6D8), floorY: 244);
  final c = s.c;
  // cửa kính lớn nhìn ra thành phố, mái giàn thép
  const glass = Rect.fromLTRB(150, 62, 810, 196);
  inside(c, Path()..addRect(glass), () {
    s.sky(Sky.day, horizon: 196);
    s
      ..sun(const Offset(640, 104), 18)
      ..cloud(const Offset(330, 106), .8)
      ..city(198, 74, seed: 51, from: 140, to: 820, fade: .35);
    s.tree(const Offset(220, 204), 62, seed: 3);
    s.tree(const Offset(760, 204), 66, seed: 9);
  });
  s.mood = Sky.day;
  final frame = stroke(s.ink(0xFF8E9DC0, 0xFFFFFFFF), 5);
  for (var x = 150.0; x <= 810; x += 110) {
    c.drawLine(Offset(x, 62), Offset(x, 196), frame);
  }
  for (final y in const [62.0, 128.0, 196.0]) {
    c.drawLine(Offset(150, y), Offset(810, y), frame);
  }
  final beam = stroke(s.ink(0xFF5D6E99, 0xFF9FB2D3), 3);
  c.drawLine(const Offset(60, 44), const Offset(900, 44), beam);
  for (var x = 60.0; x < 900; x += 40) {
    c.drawPath(
      svg('M$x 44 L${x + 20} 20 L${x + 40} 44'),
      stroke(s.ink(0xFF5D6E99, 0xFF9FB2D3), 1.8),
    );
  }
  for (final x in const [260.0, 480.0, 700.0]) {
    c.drawLine(
      Offset(x, 44),
      Offset(x, 62),
      stroke(const Color(0xFF6E7C9C), 2),
    );
    c.drawPath(
      svg('M${x - 20} 76 Q$x 52 ${x + 20} 76 Z'),
      fill(const Color(0xFFF2A93B)),
    );
    halo(c, Offset(x, 80), 46, const Color(0xFFFFF1C4), .7);
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 76), width: 34, height: 6),
      fill(const Color(0xFFFFF8DC)),
    );
  }
  // vạch vàng an toàn
  c.drawPath(svg('M0 306 L960 306'), stroke(const Color(0xFFFFC93C), 4));
  // băng chuyền chi tiết máy
  s.shadow(const Offset(480, 282), 560);
  const belt = Rect.fromLTRB(206, 244, 754, 268);
  c.drawRRect(
    RRect.fromRectAndRadius(belt, const Radius.circular(12)),
    shade(belt, const [Color(0xFF5E6D90), Color(0xFF36415F)]),
  );
  for (var x = 220.0; x < 750; x += 22) {
    c.drawCircle(Offset(x, 256), 7, fill(const Color(0xFFD5DEEE)));
    c.drawCircle(Offset(x, 256), 3, fill(const Color(0xFF6E7C9C)));
  }
  for (final x in const [240.0, 480.0, 720.0]) {
    c.drawRect(
      Rect.fromLTRB(x - 6, 266, x + 6, 288),
      fill(const Color(0xFF4A5674)),
    );
  }
  void part(double x, int kind) {
    placed(c, Offset(x, 244), () {
      const metal = [Color(0xFFF6F9FF), Color(0xFF9FB0CC)];
      if (kind == 0) {
        final gear = Path();
        for (var i = 0; i < 40; i++) {
          final pt = polar(i * math.pi / 20, (i % 4) < 2 ? 13 : 10.4);
          i == 0
              ? gear.moveTo(pt.dx, pt.dy - 13)
              : gear.lineTo(pt.dx, pt.dy - 13);
        }
        gear
          ..close()
          ..addOval(Rect.fromCircle(center: const Offset(0, -13), radius: 4.6))
          ..fillType = PathFillType.evenOdd;
        pour(c, gear, const [Color(0xFFFFE08A), Color(0xFFD9932A)]);
      } else if (kind == 1) {
        for (final (hw, t, b) in const [
          (16.0, -8.0, 0.0),
          (9.0, -24.0, -8.0),
          (5.0, -31.0, -24.0),
        ]) {
          final r = Rect.fromLTRB(-hw, t, hw, b);
          c.drawRect(r, shade(r, metal, across: true));
        }
      } else {
        const r = Rect.fromLTRB(-15, -20, 15, 0);
        c.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(3)),
          shade(r, const [Color(0xFF8FD0F0), Color(0xFF3F86C9)]),
        );
        for (final x in const [-9.0, 9.0]) {
          c.drawCircle(Offset(x, -10), 2.4, fill(Colors.white));
        }
      }
    });
  }

  for (final (i, x) in const [
    264.0,
    326.0,
    392.0,
    566.0,
    634.0,
    700.0,
  ].indexed) {
    part(x, i % 3);
  }
  // cánh tay robot
  void joint(Offset p, double r) {
    c.drawCircle(p, r, fill(const Color(0xFF3A4668)));
    c.drawCircle(p, r * .5, fill(const Color(0xFFEFF4FF)));
  }

  placed(c, const Offset(480, 244), () {
    const base = Rect.fromLTRB(-20, -18, 20, 0);
    c.drawRect(base, shade(base, const [Color(0xFF6E7FA8), Color(0xFF36415F)]));
    final arm = stroke(const Color(0xFFF2763C), 11);
    c.drawPath(svg('M0 -18 L-14 -74 L44 -104 L62 -66'), arm);
    joint(const Offset(-14, -74), 9);
    joint(const Offset(44, -104), 8);
    c.drawPath(
      svg('M55 -58 L55 -46 M69 -58 L69 -46 M52 -60 L72 -60'),
      stroke(const Color(0xFF3A4668), 4),
    );
    joint(const Offset(62, -66), 6);
  });
  // nữ kỹ sư với máy tính bảng, công nhân kiểm tra, tổ trưởng
  final e = s.person(
    const Offset(300, 316),
    100,
    top: const Color(0xFF3C78B8),
    bottom: const Color(0xFF2B3A5C),
    hat: Hat.helmet,
    hatColor: Colors.white,
    hair: Hair.long,
    look: .3,
    l: const Offset(-4, -54),
    r: const Offset(14, -54),
  );
  final tab = Rect.fromCenter(
    center: Offset.lerp(e.l, e.r, .5)! - const Offset(-1, 5),
    width: 28,
    height: 20,
  );
  c.drawRRect(
    RRect.fromRectAndRadius(tab.inflate(2), const Radius.circular(3)),
    fill(const Color(0xFF26304A)),
  );
  c.drawRect(tab, shade(tab, const [Color(0xFFBDF0FF), Color(0xFF4FB6E8)]));
  c.drawPath(
    svg(
      'M${tab.left + 3} ${tab.bottom - 4} L${tab.left + 10} ${tab.center.dy} '
      'L${tab.left + 16} ${tab.center.dy + 3} L${tab.right - 3} ${tab.top + 4}',
    ),
    stroke(Colors.white, 1.8),
  );
  s.person(
    const Offset(396, 314),
    96,
    top: const Color(0xFFF08A3C),
    bottom: const Color(0xFF34405C),
    hat: Hat.helmet,
    hair: Hair.bob,
    look: .6,
    r: const Offset(28, -74),
  );
  final q = s.person(
    const Offset(590, 314),
    96,
    top: const Color(0xFF2FA08C),
    bottom: const Color(0xFF2B3A5C),
    hat: Hat.cap,
    hatColor: const Color(0xFF1F7A6C),
    hair: Hair.long,
    look: -.4,
    l: const Offset(-22, -74),
    r: const Offset(14, -46),
  );
  // kính lúp soi chi tiết
  c.drawLine(
    q.l,
    q.l + const Offset(-8, -8),
    stroke(const Color(0xFF7A4A24), 3.4),
  );
  c.drawCircle(
    q.l + const Offset(-15, -15),
    9.5,
    fill(const Color(0xFFD9F4FF).thin(.7)),
  );
  c.drawCircle(
    q.l + const Offset(-15, -15),
    9.5,
    stroke(const Color(0xFF5A6788), 2.6),
  );
  s.person(
    const Offset(676, 316),
    98,
    wear: Wear.aoDai,
    top: const Color(0xFFE0568F),
    bottom: Colors.white,
    trim: const Color(0xFFFFE08A),
    hair: Hair.long,
    look: -.3,
    l: const Offset(-26, -92),
    r: const Offset(3, -52),
  );
  s.posy(const Offset(679, 268), .85);
}

void _family(Stage s) {
  s.room(
    const Color(0xFFFFE9C9),
    const Color(0xFFC98E5C),
    stripe: const Color(0xFFFFD6B0),
  );
  final c = s.c;
  // cửa sổ có nắng chiều và chậu hoa
  const win = Rect.fromLTRB(420, 64, 560, 160);
  inside(c, Path()..addRect(win), () {
    s
      ..sky(Sky.gold, horizon: 160)
      ..sun(const Offset(520, 112), 15)
      ..hills(142, layer: 1, seed: 4, amp: 4)
      ..tree(const Offset(448, 164), 60, seed: 6);
  });
  s.mood = Sky.night;
  c.drawRect(win, stroke(Colors.white, 6));
  c.drawLine(
    const Offset(490, 64),
    const Offset(490, 160),
    stroke(Colors.white, 4),
  );
  for (final d in const [-1.0, 1.0]) {
    pour(
      c,
      svg(
        'M${490 + d * 18} 52 L${490 + d * 92} 52 L${490 + d * 90} 176 '
        'Q${490 + d * 66} 150 ${490 + d * 18} 52 Z',
      ),
      const [Color(0xFFFF9FB4), Color(0xFFE5688A)],
    );
  }
  c.drawLine(
    const Offset(392, 52),
    const Offset(588, 52),
    stroke(const Color(0xFF9A5F34), 5),
  );
  s.bunting(
    const Offset(150, 58),
    const Offset(388, 54),
    sag: 12,
    size: 14,
    colors: const [Color(0xFFFF8FAB), Color(0xFFFFD166), Color(0xFF8FD3C1)],
  );
  s.bunting(
    const Offset(592, 54),
    const Offset(820, 58),
    sag: 12,
    size: 14,
    colors: const [Color(0xFF8FD3C1), Color(0xFFFFD166), Color(0xFFFF8FAB)],
  );
  // bếp bên trái: bố nấu ăn, khói thơm
  const counter = Rect.fromLTRB(110, 208, 330, 290);
  c.drawRect(
    counter,
    shade(counter, const [Color(0xFF7FB8B0), Color(0xFF4A857F)]),
  );
  c.drawRect(
    const Rect.fromLTRB(104, 200, 336, 210),
    fill(const Color(0xFFFFF6E6)),
  );
  for (final x in const [118.0, 190.0, 262.0]) {
    c.drawRRect(
      RRect.fromLTRBR(x, 218, x + 62, 284, const Radius.circular(4)),
      stroke(Colors.white.thin(.6), 1.8),
    );
    c.drawCircle(Offset(x + 54, 250), 2.6, fill(goldTone));
  }
  c.drawRect(
    const Rect.fromLTRB(128, 120, 236, 126),
    fill(const Color(0xFF9A5F34)),
  );
  for (final (x, h, col) in const [
    (140.0, 22.0, Color(0xFFE5533D)),
    (162.0, 28.0, Color(0xFFFFC93C)),
    (184.0, 20.0, Color(0xFF63B08A)),
    (208.0, 26.0, Color(0xFF7FB8E0)),
  ]) {
    final r = Rect.fromLTRB(x - 8, 120 - h, x + 8, 120);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(3)),
      shade(r, [mix(col, Colors.white, .35), col], across: true),
    );
    c.drawRect(
      Rect.fromLTRB(x - 8, 118 - h, x + 8, 122 - h),
      fill(const Color(0xFFF4EBDC)),
    );
  }
  s.flame(const Offset(166, 201), 11, 9, glows: false);
  const pot = Rect.fromLTRB(140, 170, 192, 197);
  c.drawRRect(
    RRect.fromRectAndRadius(pot, const Radius.circular(6)),
    shade(pot, const [Color(0xFFF0624A), Color(0xFFA82A22)]),
  );
  c.drawRect(
    const Rect.fromLTRB(136, 167, 196, 173),
    fill(const Color(0xFFFFD9C9)),
  );
  for (final x in const [152.0, 166.0, 180.0]) {
    s.smoke(Offset(x, 164), 42);
  }
  final dad = s.person(
    const Offset(250, 312),
    108,
    top: const Color(0xFF3C78B8),
    bottom: const Color(0xFF2F3E5C),
    look: -.6,
    l: const Offset(-32, -76),
    r: const Offset(14, -46),
  );
  // tạp dề
  pour(
    c,
    svg(
      'M${dad.head.dx - 8} ${dad.head.dy + 27} L${dad.head.dx + 8} '
      '${dad.head.dy + 27} L${dad.head.dx + 14} ${dad.head.dy + 72} '
      'L${dad.head.dx - 14} ${dad.head.dy + 72} Z',
    ),
    const [Color(0xFFFFF6E6), Color(0xFFF2D9BE)],
  );
  placed(c, dad.head + const Offset(0, 50), k: 11, () {
    c.drawPath(heartShape, fill(const Color(0xFFFF6F91)));
  });
  c.drawLine(
    dad.l + const Offset(2, 6),
    dad.l + const Offset(-14, -14),
    stroke(const Color(0xFFB9783C), 3.2),
  );
  // bàn tiệc: bánh, hoa, món ngon
  s
    ..rug(const Offset(520, 306), 380, const Color(0xFFE5839A))
    ..table(
      500,
      236,
      190,
      300,
      cloth: const Color(0xFFFFF1E0),
      edge: const Color(0xFFFF8FAB),
    );
  placed(c, const Offset(500, 236), () {
    for (final (hw, t, b, col) in const [
      (34.0, -20.0, 0.0, Color(0xFFFFB3C6)),
      (24.0, -37.0, -20.0, Color(0xFFFFF1F4)),
    ]) {
      final r = Rect.fromLTRB(-hw, t, hw, b);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(3)),
        shade(r, [mix(col, Colors.white, .4), col]),
      );
      for (var x = -hw + 4; x < hw; x += 8) {
        c.drawCircle(Offset(x, t + 1), 4, fill(Colors.white));
      }
    }
    for (final x in const [-12.0, 0.0, 12.0]) {
      c.drawCircle(Offset(x, -41), 4, fill(const Color(0xFFE5343F)));
    }
    s.candle(const Offset(0, -43), 10, wax: const Color(0xFFFFD166));
  });
  s.posy(const Offset(576, 226), 1.25);
  pour(c, svg('M566 224 L586 224 L583 238 L569 238 Z'), const [
    Color(0xFFBFE6F5),
    Color(0xFF7FB8D8),
  ]);
  for (final (x, col) in const [
    (424.0, Color(0xFFFF9F4A)),
    (452.0, Color(0xFF7CC04A)),
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 234), width: 30, height: 8),
      fill(Colors.white),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 231), width: 20, height: 8),
      fill(col),
    );
  }
  // con gái, con trai tặng quà; mẹ ngạc nhiên hạnh phúc
  final girl = s.person(
    const Offset(648, 312),
    66,
    kid: true,
    hair: Hair.tails,
    wear: Wear.dress,
    top: const Color(0xFFFFB627),
    look: .7,
    l: const Offset(10, -58),
    r: const Offset(28, -62),
  );
  final mom = s.person(
    const Offset(716, 312),
    102,
    wear: Wear.dress,
    top: const Color(0xFFE0568F),
    trim: const Color(0xFFFFF0C4),
    hair: Hair.long,
    look: -.4,
    l: const Offset(-20, -62),
    r: const Offset(18, -64),
  );
  s.posy(girl.r + const Offset(3, -4), 1.05);
  final boy = s.person(
    const Offset(782, 312),
    72,
    kid: true,
    top: const Color(0xFF2FA08C),
    bottom: const Color(0xFF34405C),
    look: -.7,
    l: const Offset(-26, -66),
    r: const Offset(-8, -58),
  );
  giftBox(
    c,
    Rect.fromCenter(center: boy.l + const Offset(2, -8), width: 24, height: 19),
    const Color(0xFF7E57C2),
    const Color(0xFFFFD54F),
    dots: true,
  );
  for (final (i, o) in const [
    Offset(-22, -20),
    Offset(0, -34),
    Offset(22, -20),
  ].indexed) {
    placed(c, mom.head + o, k: i == 1 ? 14 : 10, () {
      c.drawPath(heartShape, fill(const Color(0xFFFF6F91)));
    });
  }
  s.puppy(const Offset(600, 314), 1.1);
}
