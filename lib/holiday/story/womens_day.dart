import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// Quốc tế Phụ nữ 8/3: từ cuộc đấu tranh đòi bình đẳng tới hôm nay.
final womensDayStory = HolidayStory([
  chapter(
    'dauTranh',
    'Đầu thế kỷ 20',
    'Nữ công nhân xuống đường đòi quyền sống bình đẳng',
    _march,
  ),
  chapter(
    'copenhagen',
    'Copenhagen 1910',
    'Phụ nữ 17 nước cùng tán thành lập ngày Quốc tế Phụ nữ',
    _copenhagen,
  ),
  chapter(
    'haiBaTrung',
    'Mùa xuân năm 40',
    'Hai Bà Trưng cưỡi voi, phất cờ khởi nghĩa',
    _trungSisters,
  ),
  chapter(
    'homNay',
    'Hôm nay',
    'Phụ nữ toả sáng trong mọi lĩnh vực, từ xưởng máy tới bầu trời',
    _today,
  ),
  chapter(
    'camOn',
    'Mùng 8 tháng 3',
    'Gửi chị em lời cảm ơn và những bó hoa tươi thắm nhất',
    _thanks,
  ),
]);

void _march(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(480, 128), 34)
    ..cloud(const Offset(260, 66), .9)
    ..cloud(const Offset(712, 62), 1);
  final c = s.c;
  // dãy phố châu Âu đầu thế kỷ
  const paints = [
    Color(0xFFD98C6A),
    Color(0xFFE9C48A),
    Color(0xFF9FB8A6),
    Color(0xFFC98A9C),
    Color(0xFFB9A2CC),
  ];
  void block(double x, double w, double h, int i) {
    final col = paints[i % 5];
    final r = Rect.fromLTWH(x, 256 - h, w, h);
    c.drawRect(
      r,
      shade(r, [mix(col, Colors.white, .22), mix(col, Colors.black, .12)]),
    );
    pour(
      c,
      svg(
        'M${x - 3} ${r.top} L${x + 10} ${r.top - 26} L${x + w - 10} '
        '${r.top - 26} L${x + w + 3} ${r.top} Z',
      ),
      const [Color(0xFF7E7A94), Color(0xFF4F4A66)],
    );
    c.drawRect(
      Rect.fromLTRB(x - 3, r.top - 2, x + w + 3, r.top + 3),
      fill(Colors.white.thin(.8)),
    );
    for (var wx = x + 11; wx < x + w - 14; wx += 25) {
      for (var wy = r.top + 13; wy < 222; wy += 31) {
        s.window(Rect.fromLTWH(wx, wy, 13, 19));
        c.drawRect(
          Rect.fromLTWH(wx - 2, wy + 19, 17, 3),
          fill(Colors.white.thin(.8)),
        );
      }
    }
  }

  var x = 34.0;
  for (final (i, (w, h)) in const [
    (92.0, 138.0),
    (84.0, 116.0),
    (88.0, 146.0),
    (82.0, 122.0),
  ].indexed) {
    block(x, w, h, i);
    block(960 - x - w, w, h + (i.isEven ? -8 : 10), i + 2);
    x += w + 3;
  }
  s.bunting(
    const Offset(372, 142),
    const Offset(588, 142),
    sag: 13,
    size: 12,
    colors: const [Color(0xFF7E57C2), Colors.white, Color(0xFF43A06B)],
  );
  const street = Rect.fromLTRB(0, 252, 960, 320);
  c.drawRect(
    street,
    shade(street, [
      s.ink(0xFF80657E, 0xFFF0D2C4),
      s.ink(0xFF463754, 0xFFC4A3A8),
    ]),
  );
  s.crowd(
    266,
    from: 110,
    to: 860,
    rows: 2,
    size: 50,
    seed: 38,
    flags: 0,
    nonLaRate: 0,
    clothes: const [
      Color(0xFF7E57C2),
      Color(0xFFC2607E),
      Color(0xFF5E86B8),
      Color(0xFFEDE3D6),
      Color(0xFF6DA184),
    ],
  );
  const dress = [
    Color(0xFF7E57C2),
    Color(0xFFC94F6D),
    Color(0xFF3E7FA8),
    Color(0xFFE09A3E),
    Color(0xFF3F9A74),
    Color(0xFFB04C8E),
    Color(0xFF5563A8),
  ];
  const locks = [
    Color(0xFF6B3E26),
    Color(0xFFD9A24B),
    Color(0xFF2B2026),
    Color(0xFFA8542E),
    Color(0xFF4A2F28),
    Color(0xFFE0B66A),
    Color(0xFF3A2620),
  ];
  final team = <Pose>[];
  for (var i = 0; i < 7; i++) {
    final edge = i == 0 || i == 6;
    team.add(
      s.person(
        Offset(240 + i * 80.0, 312 - (i.isEven ? 0 : 4)),
        i.isEven ? 94 : 90,
        wear: Wear.robe,
        top: dress[i],
        trim: Colors.white,
        hair: i.isEven ? Hair.bun : Hair.bob,
        hairColor: locks[i],
        skin: i == 2 ? skinTan : const Color(0xFFF7D3B5),
        l: edge ? const Offset(-20, -98) : const Offset(-17, -58),
        r: edge ? const Offset(20, -98) : const Offset(17, -58),
      ),
    );
  }
  s
    ..banner(
      const Offset(300, 254),
      const Offset(660, 254),
      32,
      const Color(0xFF7B3FA8),
      star: false,
    )
    ..flag(
      team.first.r + const Offset(0, 16),
      98,
      52,
      star: false,
      field: const Color(0xFF8E4FC0),
    )
    ..flag(
      team.last.l + const Offset(0, 16),
      98,
      52,
      star: false,
      field: const Color(0xFF8E4FC0),
      left: true,
    );
  // "bánh mì và hoa hồng" trên băng-rôn
  placed(c, const Offset(446, 276), () {
    pour(c, svg('M-20 4 C-20 -10 20 -10 20 4 C14 10 -14 10 -20 4 Z'), const [
      Color(0xFFFFD79A),
      Color(0xFFD98F3E),
    ]);
    c.drawPath(
      svg('M-9 -4 L-5 3 M-1 -6 L3 2 M7 -5 L11 2'),
      stroke(const Color(0xFFA5642A), 1.8),
    );
  });
  c.drawLine(
    const Offset(516, 272),
    const Offset(516, 288),
    stroke(const Color(0xFF6FD08A), 2.4),
  );
  paintRose(c, const Offset(516, 270), 11, const Color(0xFFFF6F91));
  placed(c, const Offset(481, 277), k: 15, () {
    c.drawPath(heartShape, fill(Colors.white));
  });
}

void _copenhagen(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(196, 80), 20)
    ..cloud(const Offset(420, 58), .9)
    ..cloud(const Offset(752, 64), 1);
  final c = s.c;
  // bến Nyhavn: dãy nhà sắc màu soi nước
  const paints = [
    Color(0xFFE5674C),
    Color(0xFFF2B63C),
    Color(0xFF4C9ED0),
    Color(0xFFF2EBDD),
    Color(0xFFD9577E),
    Color(0xFF63B08A),
    Color(0xFFF0934E),
    Color(0xFF7C7CC8),
  ];
  final homes = <(Rect, Color)>[];
  var x = 56.0;
  var i = 0;
  while (x < 890) {
    final w = 58.0 + (i * 17 % 20), h = 96.0 + (i * 29 % 38);
    homes.add((Rect.fromLTWH(x, 208 - h, w, h), paints[i % 8]));
    x += w + 1;
    i++;
  }
  s.water(206, 320, seed: 19);
  for (final (r, col) in homes) {
    c.drawRect(
      Rect.fromLTWH(r.left, 208, r.width, r.height * .6),
      shade(Rect.fromLTWH(r.left, 208, r.width, r.height * .6), [
        col.thin(.5),
        col.thin(0),
      ]),
    );
    final w0 = s.dark ? mix(col, const Color(0xFF1E2A55), .22) : col;
    c.drawRect(
      r,
      shade(r, [mix(w0, Colors.white, .16), mix(w0, Colors.black, .1)]),
    );
    pour(
      c,
      svg(
        'M${r.left - 2} ${r.top} L${r.center.dx} ${r.top - r.width * .52} '
        'L${r.right + 2} ${r.top} Z',
      ),
      const [Color(0xFFC46A4E), Color(0xFF8A3F34)],
    );
    c.drawCircle(
      Offset(r.center.dx, r.top - r.width * .16),
      4.6,
      fill(const Color(0xFFD9F0FA)),
    );
    for (var wy = r.top + 10; wy < 186; wy += 25) {
      for (var wx = r.left + 8; wx < r.right - 10; wx += 16) {
        s.window(Rect.fromLTWH(wx, wy, 9, 14));
      }
    }
  }
  for (var j = 0; j < 40; j++) {
    c.drawLine(
      Offset(60 + (j * 97 % 840).toDouble(), 214 + (j * 31 % 48).toDouble()),
      Offset(78 + (j * 97 % 840).toDouble(), 214 + (j * 31 % 48).toDouble()),
      stroke(Colors.white.thin(.42), 1.2),
    );
  }
  // thuyền buồm neo bến
  for (final (bx, k) in const [(206.0, 1.0), (784.0, 1.1)]) {
    placed(c, Offset(bx, 240), k: k, () {
      final mast = stroke(const Color(0xFF8A5A34), 2.6);
      c.drawLine(const Offset(-16, 0), const Offset(-16, -112), mast);
      c.drawLine(const Offset(22, 0), const Offset(22, -92), mast);
      c.drawPath(
        svg(
          'M-54 -8 L-16 -112 L22 -92 L56 -10 M-16 -112 L-34 -4 M22 -92 L40 -4',
        ),
        stroke(const Color(0xFFF3EBDD).thin(.8), .9),
      );
      s.boat(Offset.zero, 122, wood: const Color(0xFF7A4630));
    });
  }
  // bến đá: diễn giả và đại biểu các nước giơ tay tán thành
  const quay = Rect.fromLTRB(0, 256, 960, 320);
  c.drawRect(
    quay,
    shade(quay, [s.ink(0xFF97A0B8, 0xFFF4EBDC), s.ink(0xFF616A88, 0xFFD6C6B2)]),
  );
  for (var gx = 0.0; gx < 960; gx += 40) {
    c.drawLine(
      Offset(gx, 256),
      Offset(gx - 8, 266),
      stroke(const Color(0xFF7A6E66).thin(.5), 1),
    );
  }
  c.drawLine(
    const Offset(0, 266),
    const Offset(960, 266),
    stroke(const Color(0xFF7A6E66).thin(.5), 1.2),
  );
  s.bunting(
    const Offset(322, 190),
    const Offset(638, 190),
    sag: 12,
    size: 13,
    colors: const [
      Color(0xFFE5533D),
      Color(0xFFFFC93C),
      Color(0xFF3F86C9),
      Colors.white,
      Color(0xFF43A06B),
      Color(0xFF8E57C2),
    ],
  );
  for (final px in const [322.0, 638.0]) {
    c.drawLine(
      Offset(px, 190),
      Offset(px, 290),
      stroke(const Color(0xFF8A5A34), 3.6),
    );
  }
  const stand = Rect.fromLTRB(420, 284, 540, 298);
  c.drawRect(stand, shade(stand, const [Color(0xFFD9A25C), Color(0xFF8A5A2C)]));
  halo(c, const Offset(480, 226), 88, const Color(0xFFFFF1C4), .8);
  final lead = s.person(
    const Offset(480, 286),
    104,
    wear: Wear.robe,
    top: const Color(0xFF8E3F6E),
    trim: Colors.white,
    hair: Hair.bun,
    hairColor: const Color(0xFF9A8A86),
    skin: const Color(0xFFF7D3B5),
    l: const Offset(-12, -52),
    r: const Offset(28, -96),
  );
  c.drawRect(
    Rect.fromCenter(
      center: lead.l + const Offset(-3, -4),
      width: 14,
      height: 18,
    ),
    fill(Colors.white),
  );
  const looks = [
    (252.0, Color(0xFF3F86C9), Color(0xFFD9A24B), Color(0xFFF7D3B5), Hair.bob),
    (306.0, Color(0xFFE09A3E), Color(0xFF2B2026), Color(0xFF9A6240), Hair.bun),
    (360.0, Color(0xFF43A06B), Color(0xFFA8542E), Color(0xFFF7D3B5), Hair.long),
    (600.0, Color(0xFFC94F6D), Color(0xFF2B2026), skinTone, Hair.bun),
    (654.0, Color(0xFF5563A8), Color(0xFF4A2F28), Color(0xFFC98A5C), Hair.long),
    (708.0, Color(0xFFD9703E), Color(0xFFE0B66A), Color(0xFFF7D3B5), Hair.bob),
  ];
  for (final (px, col, lock, skin, cut) in looks) {
    final left = px < 480;
    s.person(
      Offset(px, 312),
      92,
      wear: Wear.robe,
      top: col,
      trim: const Color(0xFFFFF3DC),
      hair: cut,
      hairColor: lock,
      skin: skin,
      look: left ? .7 : -.7,
      l: left ? const Offset(-14, -44) : const Offset(-20, -100),
      r: left ? const Offset(20, -100) : const Offset(14, -44),
    );
  }
}

void _trungSisters(Stage s) {
  s
    ..sky(Sky.gold)
    ..sun(const Offset(480, 122), 38)
    ..cloud(const Offset(222, 70), 1)
    ..cloud(const Offset(756, 66), 1.1)
    ..peaks(224, 120, karst: true, seed: 40)
    ..hills(224, layer: 1, seed: 3, amp: 7);
  final c = s.c;
  // tia nắng xoè sau lưng Hai Bà
  for (var i = 0; i < 18; i++) {
    placed(c, const Offset(480, 122), rot: i * math.pi / 9, () {
      c.drawPath(
        svg('M50 -5 L190 -17 L190 17 L50 5 Z'),
        shade(const Rect.fromLTRB(50, -17, 190, 17), [
          const Color(0xFFFFF0B8).thin(.34),
          const Color(0xFFFFF0B8).thin(0),
        ], across: true),
      );
    });
  }
  // quân khởi nghĩa: rừng giáo, cờ lau
  final rnd = math.Random(40);
  for (var i = 0; i < 62; i++) {
    final x = 70 + i * 13.4 + rnd.nextDouble() * 6;
    final y = 252 + rnd.nextDouble() * 10;
    c.drawLine(
      Offset(x, y),
      Offset(x + 2, y - 58),
      stroke(const Color(0xFF7A4A24), 1.6),
    );
    c.drawPath(
      svg('M${x - 1.4} ${y - 57} L${x + 2} ${y - 70} L${x + 5.4} ${y - 57} Z'),
      fill(const Color(0xFFF0E3C4)),
    );
  }
  for (final (x, h, col) in const [
    (132.0, 128.0, Color(0xFFFFC93C)),
    (226.0, 146.0, Color(0xFFD9372C)),
    (744.0, 146.0, Color(0xFFD9372C)),
    (838.0, 128.0, Color(0xFFFFC93C)),
  ]) {
    s.flag(
      Offset(x, 268),
      h,
      58,
      star: false,
      field: col,
      phase: x % 1 + x / 300,
    );
  }
  s.crowd(
    264,
    from: 70,
    to: 900,
    rows: 2,
    size: 50,
    seed: 43,
    flags: 0,
    nonLaRate: .3,
    clothes: const [
      Color(0xFFB4552D),
      Color(0xFF7A3E2A),
      Color(0xFFD98E3F),
      Color(0xFF3F7F6C),
    ],
  );
  s.hills(284, layer: 2, amp: 3, seed: 6);
  // voi chiến + Hai Bà: áo vàng, áo đỏ
  for (final (x, top, trim, left) in const [
    (342.0, Color(0xFFF2B320), Color(0xFFC62F3C), false),
    (618.0, Color(0xFFD9304C), Color(0xFFFFD66B), true),
  ]) {
    s.elephant(
      Offset(x, 312),
      1.32,
      left: left,
      cloth: left ? const Color(0xFF2F6FA8) : const Color(0xFFC62828),
    );
    final d = left ? -1.0 : 1.0;
    // bành voi
    final seat = Rect.fromCenter(
      center: Offset(x - 6 * d, 204),
      width: 62,
      height: 16,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(seat, const Radius.circular(6)),
      shade(seat, const [Color(0xFFFFD66B), Color(0xFFB5762A)]),
    );
    final p = s.person(
      Offset(x - 6 * d, 206),
      108,
      sit: true,
      wear: Wear.tunic,
      top: top,
      bottom: top,
      trim: trim,
      hat: Hat.turban,
      hatColor: trim,
      hair: Hair.long,
      look: .6 * d,
      grounded: false,
      l: left ? const Offset(-30, -84) : const Offset(-24, -50),
      r: left ? const Offset(24, -50) : const Offset(30, -84),
    );
    final hand = left ? p.l : p.r;
    // gươm
    placed(c, hand, rot: .55 * d, () {
      pour(c, svg('M-2.4 -4 L-2 -50 L0 -58 L2 -50 L2.4 -4 Z'), const [
        Colors.white,
        Color(0xFFAFC0DA),
      ]);
      c.drawLine(
        const Offset(-7, -3),
        const Offset(7, -3),
        stroke(goldTone, 3),
      );
      c.drawLine(
        const Offset(0, -2),
        const Offset(0, 7),
        stroke(const Color(0xFF7A3B24), 3),
      );
    });
    // khăn choàng bay
    pour(
      c,
      svg(
        'M${p.head.dx - 8 * d} ${p.head.dy + 14} '
        'C${p.head.dx - 34 * d} ${p.head.dy + 10} ${p.head.dx - 46 * d} '
        '${p.head.dy + 34} ${p.head.dx - 74 * d} ${p.head.dy + 26} '
        'C${p.head.dx - 56 * d} ${p.head.dy + 50} ${p.head.dx - 30 * d} '
        '${p.head.dy + 44} ${p.head.dx - 8 * d} ${p.head.dy + 26} Z',
      ),
      [trim, mix(trim, Colors.black, .22)],
    );
  }
  // trống trận
  placed(c, const Offset(480, 312), () {
    s.shadow(Offset.zero, 66);
    c.drawPath(
      svg('M-22 0 L-12 -20 M22 0 L12 -20'),
      stroke(const Color(0xFF7A3B24), 4.4),
    );
    pour(
      c,
      svg('M-24 -56 C-33 -42 -33 -28 -24 -14 L24 -14 C33 -28 33 -42 24 -56 Z'),
      const [Color(0xFF8E2218), Color(0xFFF0624A), Color(0xFF8E2218)],
      across: true,
    );
    c.drawOval(
      const Rect.fromLTRB(-25, -64, 25, -48),
      fill(const Color(0xFFFFF0CF)),
    );
    c.drawOval(const Rect.fromLTRB(-25, -64, 25, -48), stroke(goldTone, 2.2));
  });
  s
    ..tufts(26, 298, 318, 4)
    ..flowers(14, 300, 314, 40, const [Color(0xFFFFFFFF), Color(0xFFFF8F6B)]);
}

void _today(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(236, 74), 20)
    ..cloud(const Offset(380, 70), .9)
    ..cloud(const Offset(604, 96), .7)
    ..city(248, 124, seed: 33, fade: .42)
    ..hills(248, layer: 1, seed: 5, amp: 4);
  final c = s.c;
  // tên lửa phóng lên: phụ nữ và bầu trời
  final plume = Path()
    ..moveTo(806, 250)
    ..quadraticBezierTo(800, 170, 770, 108);
  for (final m in plume.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 7) {
      final f = d / m.length;
      c.drawCircle(
        m.getTangentForOffset(d)!.position + Offset(math.sin(d) * 3, 0),
        17 - 11 * f,
        blurPaint(Colors.white.thin(s.dark ? .4 : .8), 3),
      );
    }
  }
  placed(c, const Offset(766, 92), rot: -.42, k: 1.15, () {
    s.flame(const Offset(0, 34), 7, 26);
    pour(
      c,
      svg('M0 -40 C13 -26 14 -4 10 16 L-10 16 C-14 -4 -13 -26 0 -40 Z'),
      const [Colors.white, Color(0xFFC6D2E8)],
      across: true,
    );
    pour(
      c,
      svg('M0 -40 C7 -32 10 -24 11 -18 L-11 -18 C-10 -24 -7 -32 0 -40 Z'),
      const [Color(0xFFFF7A9A), Color(0xFFE0436F)],
    );
    for (final d in const [-1.0, 1.0]) {
      c.drawPath(
        svg('M${d * 10} 0 L${d * 20} 20 L${d * 9} 16 Z'),
        fill(const Color(0xFFE0436F)),
      );
    }
    c.drawCircle(const Offset(0, -6), 5.4, fill(const Color(0xFF3F86C9)));
    c.drawCircle(
      const Offset(0, -6),
      5.4,
      stroke(const Color(0xFF9FB2D0), 1.6),
    );
  });
  // bục hình cánh hoa hồng nhạt
  final stage = const Rect.fromLTRB(150, 286, 810, 330);
  c.drawOval(
    stage,
    shade(stage, [
      s.ink(0xFFB45A84, 0xFFFFC4D8),
      s.ink(0xFF6E3560, 0xFFF08FB4),
    ]),
  );
  c.drawOval(stage.deflate(6), stroke(Colors.white.thin(.6), 1.6));
  final a = s.person(
    const Offset(232, 312),
    94,
    top: const Color(0xFFF2763C),
    bottom: const Color(0xFF2F3E63),
    hat: Hat.helmet,
    hair: Hair.long,
    l: const Offset(-14, -44),
    r: const Offset(10, -54),
  );
  // cờ lê
  placed(c, a.r, rot: .5, () {
    c.drawLine(
      const Offset(0, 4),
      const Offset(0, -18),
      stroke(const Color(0xFFC3CEE2), 4),
    );
    c.drawArc(
      const Rect.fromLTRB(-6, -30, 6, -18),
      -math.pi * .2,
      math.pi * 1.4,
      false,
      stroke(const Color(0xFFC3CEE2), 4),
    );
  });
  final b = s.person(
    const Offset(312, 306),
    94,
    top: Colors.white,
    bottom: const Color(0xFFDDEBF5),
    wear: Wear.tunic,
    trim: const Color(0xFFBFE0EE),
    hair: Hair.bun,
    r: const Offset(24, -72),
  );
  c.drawPath(
    svg(
      'M${b.head.dx - 6} ${b.head.dy + 13} Q${b.head.dx} ${b.head.dy + 38} '
      '${b.head.dx + 6} ${b.head.dy + 13}',
    ),
    stroke(const Color(0xFF2F7FA8), 1.8),
  );
  placed(c, b.r - const Offset(0, 13), k: 20, () {
    c.drawPath(heartShape, fill(const Color(0xFFF0436B)));
  });
  final t = s.person(
    const Offset(394, 314),
    96,
    wear: Wear.aoDai,
    top: const Color(0xFFE0568F),
    bottom: Colors.white,
    trim: const Color(0xFFFFE08A),
    hair: Hair.long,
    l: const Offset(-6, -54),
    r: const Offset(6, -54),
  );
  s.book(
    Offset.lerp(t.l, t.r, .5)! - const Offset(0, 3),
    24,
    cover: const Color(0xFF3F86C9),
  );
  // vận động viên giơ cúp
  final v = s.person(
    const Offset(480, 306),
    98,
    top: flagRed,
    bottom: const Color(0xFFF4F6FB),
    hair: Hair.long,
    l: const Offset(-14, -106),
    r: const Offset(14, -106),
  );
  final cup = Offset.lerp(v.l, v.r, .5)! - const Offset(0, 4);
  halo(c, cup - const Offset(0, 12), 44, const Color(0xFFFFE08A), .95);
  placed(c, cup, () {
    c.drawPath(
      svg('M-11 -26 C-22 -26 -20 -12 -9 -12 M11 -26 C22 -26 20 -12 9 -12'),
      stroke(goldTone, 2.6),
    );
    pour(
      c,
      svg(
        'M-13 -30 L13 -30 C13 -14 8 -8 3 -6 L4 0 L9 3 L-9 3 L-4 0 '
        'L-3 -6 C-8 -8 -13 -14 -13 -30 Z',
      ),
      const [Color(0xFFFFF0A8), Color(0xFFE09A1F)],
    );
    placed(
      c,
      const Offset(0, -20),
      () => c.drawPath(starShape(5.6), fill(Colors.white)),
    );
  });
  // nhà khoa học với bình thí nghiệm
  final sci = s.person(
    const Offset(566, 314),
    94,
    wear: Wear.tunic,
    top: const Color(0xFFF4F7FC),
    bottom: const Color(0xFF6E5BB0),
    trim: const Color(0xFFD9D2F2),
    hair: Hair.bob,
    l: const Offset(-24, -70),
  );
  for (final d in const [-1.0, 1.0]) {
    c.drawCircle(
      sci.head + Offset(d * 3.4, 1),
      3.2,
      stroke(const Color(0xFF3A2F55), 1.1),
    );
  }
  placed(c, sci.l - const Offset(0, 4), () {
    halo(c, const Offset(0, -10), 26, const Color(0xFF7CF0C8), .8);
    c.drawPath(
      svg('M-3 -24 L3 -24 L3 -15 L11 0 L-11 0 L-3 -15 Z'),
      fill(Colors.white.thin(.6)),
    );
    c.drawPath(
      svg('M-7.4 -7 L7.4 -7 L11 0 L-11 0 Z'),
      fill(const Color(0xFF2FC79A)),
    );
    c.drawPath(
      svg('M-3 -24 L3 -24 L3 -15 L11 0 L-11 0 L-3 -15 Z'),
      stroke(const Color(0xFF7E8FB0), 1),
    );
  });
  // phi công
  final pilot = s.person(
    const Offset(648, 306),
    96,
    top: const Color(0xFF2F4A86),
    bottom: const Color(0xFF22335E),
    hat: Hat.cap,
    hatColor: const Color(0xFF22335E),
    hair: Hair.long,
    r: const Offset(18, -86),
    look: .3,
  );
  c.drawPath(
    svg(
      'M${pilot.head.dx - 7} ${pilot.head.dy + 24} '
      'L${pilot.head.dx + 7} ${pilot.head.dy + 24}',
    ),
    stroke(goldTone, 2),
  );
  // chị lao công, chị nông dân: việc nào cũng đáng quý
  final farmer = s.person(
    const Offset(728, 312),
    92,
    top: const Color(0xFF3F9A74),
    bottom: const Color(0xFF26242E),
    hat: Hat.nonLa,
    hair: Hair.long,
    skin: skinTan,
    l: const Offset(-10, -52),
    r: const Offset(10, -52),
  );
  final basket = Offset.lerp(farmer.l, farmer.r, .5)! + const Offset(0, 5);
  for (final (dx, col) in const [
    (-10.0, Color(0xFFE5342C)),
    (-1.0, Color(0xFF7CC04A)),
    (8.0, Color(0xFFFF9F1C)),
  ]) {
    c.drawCircle(basket + Offset(dx, -5), 6, fill(col));
  }
  pour(
    c,
    svg(
      'M${basket.dx - 18} ${basket.dy - 3} L${basket.dx + 18} ${basket.dy - 3} '
      'L${basket.dx + 12} ${basket.dy + 11} L${basket.dx - 12} ${basket.dy + 11} Z',
    ),
    const [Color(0xFFE9BC74), Color(0xFFA56F32)],
  );
  s.twinkleRing(const Offset(480, 190), 96, n: 10);
}

void _thanks(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(480, 104), 28)
    ..cloud(const Offset(240, 74), 1.1)
    ..cloud(const Offset(726, 70), 1.1)
    ..hills(214, layer: 0, seed: 7, amp: 12)
    ..hills(234, layer: 1, seed: 13, amp: 8);
  final c = s.c;
  // cổng vòm hoa hồng
  final arch = Path()
    ..moveTo(330, 286)
    ..cubicTo(326, 70, 634, 70, 630, 286);
  c.drawPath(arch, stroke(const Color(0xFF6E8F5A), 7));
  final rnd = math.Random(83);
  const roses = [
    Color(0xFFE8436F),
    Color(0xFFFF8FAB),
    Color(0xFFFFD1DC),
    Color(0xFFFFB347),
    Color(0xFFC2255C),
  ];
  for (final m in arch.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 7) {
      final p = m.getTangentForOffset(d)!.position;
      placed(
        c,
        p + polar(rnd.nextDouble() * 6.3, 7),
        rot: rnd.nextDouble() * 6.3,
        () {
          pour(c, svg('M0 0 Q8 -7 17 0 Q8 7 0 0 Z'), const [
            Color(0xFF8CCB7A),
            Color(0xFF3E8F57),
          ]);
        },
      );
    }
    for (var d = 6.0; d < m.length; d += 19) {
      final p = m.getTangentForOffset(d)!.position;
      paintRose(
        c,
        p + polar(rnd.nextDouble() * 6.3, 4),
        9 + rnd.nextDouble() * 5,
        roses[rnd.nextInt(5)],
        rot: rnd.nextDouble() * 6,
      );
    }
  }
  s.hills(272, layer: 2, amp: 4, seed: 9);
  // luống hoa 2 bên
  for (final (x, n) in const [(90.0, 9), (668.0, 9)]) {
    for (var i = 0; i < n; i++) {
      final p = Offset(x + i * 24, 296 + (i.isEven ? 0 : 12));
      c.drawLine(
        p,
        p + const Offset(0, 22),
        stroke(const Color(0xFF3E8F57), 2),
      );
      if (i % 3 == 0) {
        placed(
          c,
          p + const Offset(0, 2),
          () => lotus(
            c,
            14,
            open: .5,
            tone: const [
              Color(0xFFFFF3D0),
              Color(0xFFFFC44D),
              Color(0xFFF08A24),
            ],
          ),
        );
      } else {
        paintRose(c, p, 10.5, roses[(i + x.round()) % 5], rot: i * 1.1);
      }
    }
  }
  // đồng nghiệp tặng hoa chị em
  const women = [
    (398.0, 88.0, Color(0xFFE0568F), Wear.aoDai, Hair.long),
    (452.0, 92.0, Color(0xFF8E5BC0), Wear.dress, Hair.bob),
    (508.0, 92.0, Color(0xFFF2A93B), Wear.dress, Hair.bun),
    (562.0, 88.0, Color(0xFF2FA08C), Wear.aoDai, Hair.long),
  ];
  for (final (i, (x, h, col, wear, hair)) in women.indexed) {
    final p = s.person(
      Offset(x, 312),
      h,
      wear: wear,
      top: col,
      bottom: Colors.white,
      trim: const Color(0xFFFFF0C4),
      hair: hair,
      l: const Offset(-4, -41),
      r: const Offset(5, -41),
      look: i < 2 ? -.2 : .2,
    );
    s.posy(
      Offset.lerp(p.l, p.r, .5)!,
      .9,
      colors: [roses[i], roses[(i + 1) % 5], roses[(i + 3) % 5]],
    );
  }
  for (final left in const [true, false]) {
    final x = left ? 318.0 : 642.0;
    final p = s.person(
      Offset(x, 312),
      98,
      top: left ? const Color(0xFF3C78B8) : const Color(0xFF4F8F6A),
      bottom: const Color(0xFF2B3554),
      look: left ? .7 : -.7,
      l: left ? const Offset(-14, -44) : const Offset(-28, -66),
      r: left ? const Offset(28, -66) : const Offset(14, -44),
    );
    s.posy((left ? p.r : p.l) - const Offset(0, 3), 1.15);
    final other = left ? p.l : p.r;
    for (final (i, col) in const [
      Color(0xFFFF6F91),
      Color(0xFFFFD166),
      Color(0xFF8E7BE0),
    ].indexed) {
      s.balloon(
        Offset(x + (left ? -1 : 1) * (22 + i * 17.0), 150 - (i == 1 ? 24 : 0)),
        12.5,
        col,
        other,
      );
    }
  }
  // trái tim bay lên
  for (final (x, y, k, col) in const [
    (408.0, 178.0, 15.0, Color(0xFFFF6F91)),
    (446.0, 152.0, 11.0, Color(0xFFFFB3C6)),
    (516.0, 158.0, 13.0, Color(0xFFFF8FAB)),
    (552.0, 184.0, 16.0, Color(0xFFE8436F)),
    (480.0, 186.0, 9.0, Color(0xFFFFD1DC)),
  ]) {
    placed(c, Offset(x, y), k: k, rot: (x - 480) / 500, () {
      c.drawPath(heartShape, fill(col));
    });
  }
}
