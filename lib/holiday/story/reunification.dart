import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// 30/4 – 1/5: đất nước thống nhất và ngày của người lao động.
final reunificationStory = HolidayStory([
  chapter(
    'hoaBinh',
    '30/4/1975',
    'Đất nước trọn niềm vui, non sông liền một dải',
    _peace,
  ),
  chapter(
    'tauThongNhat',
    '31/12/1976',
    'Chuyến tàu Thống Nhất đầu tiên nối hai miền Bắc – Nam',
    _unityTrain,
  ),
  chapter(
    'chicago',
    '1/5/1886',
    'Công nhân Chicago xuống đường đòi ngày làm 8 giờ',
    _eightHours,
  ),
  chapter(
    'laoDong',
    'Hôm nay',
    'Triệu đôi tay dựng xây đất nước mỗi ngày',
    _builders,
  ),
  chapter(
    'nghiLe',
    'Kỳ nghỉ lễ',
    'Cả nhà sum họp, cùng ra biển đón hè',
    _seaside,
  ),
]);

/// Dinh Độc Lập: khối nhà trắng, rèm đá hình đốt trúc, cờ trên nóc.
void _palace(Stage s, Offset p) {
  final c = s.c;
  final white = [s.ink(0xFFC9D2E8, 0xFFFFFFFF), s.ink(0xFF93A0C2, 0xFFDDE4EE)];
  void slab(Rect r) {
    c.drawRect(r, shade(r, white));
    c.drawLine(r.bottomLeft, r.bottomRight, stroke(const Color(0xFF8995B0), 1));
  }

  placed(c, p, () {
    s.shadow(Offset.zero, 420);
    const body = Rect.fromLTRB(-180, -92, 180, 0);
    c.drawRect(body, fill(s.ink(0xFF52608C, 0xFFAFC0D8)));
    // rèm đá: các trụ đốt trúc đứng đều nhau
    for (var x = -172.0; x <= 172; x += 10) {
      if (x.abs() < 34) continue;
      for (final y in const [-86.0, -60.0, -34.0]) {
        final r = Rect.fromCenter(
          center: Offset(x, y + 11),
          width: 5,
          height: 21,
        );
        c.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(2.4)),
          shade(r, white, across: true),
        );
      }
    }
    for (final y in const [-94.0, -66.0, -40.0]) {
      slab(Rect.fromLTRB(-186, y, 186, y + 6));
    }
    slab(const Rect.fromLTRB(-196, -8, 196, 0));
    // khối giữa nhô ra + lầu tứ phương vô sự
    const mid = Rect.fromLTRB(-40, -92, 40, 0);
    c.drawRect(mid, shade(mid, white));
    for (var i = 0; i < 4; i++) {
      final x = -28.0 + i * 18.6;
      s.window(Rect.fromLTWH(x - 4, -82, 9, 20));
      s.window(Rect.fromLTWH(x - 4, -54, 9, 20));
    }
    slab(const Rect.fromLTRB(-50, -30, 50, -24));
    for (final x in const [-44.0, -16.0, 16.0, 44.0]) {
      c.drawRect(
        Rect.fromCenter(center: Offset(x, -14), width: 4, height: 24),
        fill(white[0]),
      );
    }
    c.drawRect(
      const Rect.fromLTRB(-12, -24, 12, -2),
      shade(const Rect.fromLTRB(-12, -24, 12, 0), const [
        Color(0xFF7B4A2C),
        Color(0xFFB0703E),
      ]),
    );
    slab(const Rect.fromLTRB(-66, -122, 66, -116));
    for (var x = -58.0; x <= 58; x += 14.5) {
      c.drawRect(Rect.fromLTRB(x - 1.6, -116, x + 1.6, -94), fill(white[1]));
    }
    slab(const Rect.fromLTRB(-30, -132, 30, -122));
    s.flag(const Offset(0, -132), 62, 60, phase: .3);
  });
}

void _peace(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(250, 84), 22)
    ..cloud(const Offset(360, 62), .8)
    ..cloud(const Offset(720, 72), 1.1)
    ..hills(232, layer: 1, seed: 3, amp: 5);
  for (final (x, h, seed) in const [
    (150.0, 92.0, 2),
    (212.0, 76.0, 3),
    (748.0, 78.0, 4),
    (812.0, 94.0, 5),
  ]) {
    s.tree(Offset(x, 242), h, seed: seed);
  }
  _palace(s, const Offset(480, 236));
  s.hills(244, layer: 2, amp: 2, seed: 8);
  final c = s.c;
  // thảm cỏ hình bầu dục + đài phun nước
  pour(c, svg('M330 246 L630 246 L760 320 L200 320 Z'), [
    s.ink(0xFF8C93AE, 0xFFF1ECE0),
    s.ink(0xFF6E7590, 0xFFD8D1C2),
  ]);
  c.drawOval(
    const Rect.fromLTRB(356, 248, 604, 292),
    shade(const Rect.fromLTRB(356, 248, 604, 292), [
      mix(s.land[2], Colors.white, .2),
      s.land[2],
    ]),
  );
  c.drawOval(
    const Rect.fromLTRB(424, 256, 536, 282),
    fill(s.ink(0xFF4E8DB4, 0xFF9AD8F2)),
  );
  for (final (dx, h) in const [(0.0, 34.0), (-22.0, 24.0), (22.0, 24.0)]) {
    for (final side in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(480 + dx, 268)
          ..quadraticBezierTo(
            480 + dx + side * 3,
            268 - h * 1.5,
            480 + dx + side * 11,
            268,
          ),
        stroke(Colors.white.thin(.85), 1.5),
      );
    }
  }
  s.crowd(300, from: 90, to: 392, rows: 2, size: 62, seed: 4, flags: .6);
  s.crowd(300, from: 576, to: 880, rows: 2, size: 62, seed: 6, flags: .6);
  // người lính trở về ôm mẹ
  s
    ..person(
      const Offset(452, 312),
      88,
      top: const Color(0xFF5F7A45),
      bottom: const Color(0xFF4A6138),
      hat: Hat.pith,
      look: .7,
      r: const Offset(24, -66),
      l: const Offset(-22, -84),
    )
    ..person(
      const Offset(494, 312),
      78,
      top: const Color(0xFF7B4A8E),
      bottom: const Color(0xFF26242E),
      hairColor: hairGrey,
      hair: Hair.bun,
      look: -.7,
      l: const Offset(-22, -64),
      r: const Offset(2, -56),
    );
  final kid = s.person(
    const Offset(534, 312),
    56,
    kid: true,
    hair: Hair.tails,
    wear: Wear.dress,
    top: const Color(0xFFFFB627),
    r: const Offset(22, -92),
    look: -.6,
  );
  s.flag(kid.r + const Offset(0, 6), 32, 24, phase: .4);
  for (final (x, y, k, left) in const [
    (330.0, 98.0, 1.0, false),
    (392.0, 66.0, .8, false),
    (590.0, 84.0, .95, true),
    (652.0, 118.0, .75, true),
    (300.0, 140.0, .65, false),
  ]) {
    s.dove(Offset(x, y), k, left: left);
  }
}

void _unityTrain(Stage s) {
  s
    ..sky(Sky.gold)
    ..sun(const Offset(700, 150), 30)
    ..cloud(const Offset(250, 74), 1)
    ..cloud(const Offset(520, 58), .8)
    ..water(196, 320, seed: 3)
    ..glitter(700, 197, 300, const Color(0xFFFFE2A0), w: 34);
  final c = s.c;
  // đèo Hải Vân bên trái đổ xuống biển
  pour(
    c,
    svg(
      'M0 70 C90 64 170 96 240 128 C330 166 400 182 520 214 L520 320 L0 320 Z',
    ),
    [mix(s.land[0], Colors.white, .1), s.land[0]],
  );
  pour(
    c,
    svg(
      'M0 140 C120 130 210 176 330 214 C400 232 480 244 560 262 L560 320 '
      'L0 320 Z',
    ),
    [mix(s.land[1], Colors.white, .12), s.land[1], s.land[2]],
  );
  for (final (x, y, h, seed) in const [
    (84.0, 172.0, 64.0, 2),
    (140.0, 180.0, 54.0, 3),
    (206.0, 200.0, 60.0, 4),
    (278.0, 222.0, 52.0, 5),
  ]) {
    s.tree(Offset(x, y), h, seed: seed);
  }
  // cầu đá vòm cho đường ray
  for (var x = 60.0; x < 960; x += 82) {
    final pier = Rect.fromLTRB(x, 258, x + 18, 320);
    c.drawRect(
      pier,
      shade(pier, const [Color(0xFFCBB79A), Color(0xFF8A7559)], across: true),
    );
    c.drawPath(
      Path()
        ..moveTo(x + 18, 290)
        ..quadraticBezierTo(x + 50, 246, x + 82, 290)
        ..lineTo(x + 82, 256)
        ..lineTo(x + 18, 256)
        ..close(),
      fill(const Color(0xFFA99373)),
    );
  }
  const deck = Rect.fromLTRB(0, 250, 960, 262);
  c.drawRect(deck, shade(deck, const [Color(0xFFDCC9A8), Color(0xFF9A8464)]));
  for (var x = 0.0; x < 960; x += 9) {
    c.drawLine(
      Offset(x, 249),
      Offset(x + 5, 249),
      stroke(const Color(0xFF5B4632), 2.4),
    );
  }
  c.drawLine(
    const Offset(0, 246.6),
    const Offset(960, 246.6),
    stroke(const Color(0xFF8E94A6), 1.8),
  );
  // đầu máy hơi nước + 4 toa
  const green = Color(0xFF1F7A54), red = Color(0xFFC62F2F);
  void wheel(Offset o, double r) {
    c.drawCircle(o, r, fill(const Color(0xFF2A2D3A)));
    c.drawCircle(o, r * .72, stroke(const Color(0xFFC9402F), r * .2));
    for (var i = 0; i < 4; i++) {
      c.drawLine(
        o + polar(i * math.pi / 4, r * .7),
        o - polar(i * math.pi / 4, r * .7),
        stroke(const Color(0xFFD9DCE6), .9),
      );
    }
  }

  for (var i = 0; i < 4; i++) {
    final r = Rect.fromLTWH(118.0 + i * 118, 196, 110, 42);
    final col = i.isEven ? green : const Color(0xFF2C5FA3);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(5)),
      shade(r, [mix(col, Colors.white, .25), col, mix(col, Colors.black, .25)]),
    );
    c.drawRect(
      Rect.fromLTRB(r.left, r.top + 27, r.right, r.top + 31),
      fill(goldTone),
    );
    c.drawRRect(
      RRect.fromLTRBR(
        r.left - 2,
        r.top - 5,
        r.right + 2,
        r.top + 2,
        const Radius.circular(3),
      ),
      fill(const Color(0xFFE6E9F0)),
    );
    for (var w = 0; w < 5; w++) {
      final win = Rect.fromLTWH(r.left + 8 + w * 20.0, r.top + 8, 14, 14);
      c.drawRRect(
        RRect.fromRectAndRadius(win, const Radius.circular(2)),
        shade(win, const [Color(0xFFFFF3C4), Color(0xFFFFC766)]),
      );
      // hành khách vẫy tay ở cửa sổ
      if ((i + w) % 2 == 0) {
        c.drawCircle(win.center + const Offset(0, 3), 4, fill(skinTone));
        c.drawArc(
          Rect.fromCircle(center: win.center + const Offset(0, 2), radius: 4.2),
          math.pi,
          math.pi,
          true,
          fill(hairInk),
        );
      }
    }
    for (final x in const [18.0, 34.0, 78.0, 94.0]) {
      wheel(Offset(r.left + x, 240), 6.6);
    }
    c.drawLine(
      Offset(r.right, 236),
      Offset(r.right + 8, 236),
      stroke(const Color(0xFF3A3F50), 3),
    );
  }
  placed(c, const Offset(592, 246), () {
    const cab = Rect.fromLTRB(0, -62, 46, -8);
    c.drawRect(cab, shade(cab, [mix(red, Colors.white, .2), red]));
    c.drawRRect(
      RRect.fromLTRBR(-5, -68, 52, -60, const Radius.circular(3)),
      fill(const Color(0xFF2A2D3A)),
    );
    s.window(const Rect.fromLTRB(12, -53, 34, -34));
    const boiler = Rect.fromLTRB(44, -46, 128, -14);
    c.drawRRect(
      RRect.fromRectAndRadius(boiler, const Radius.circular(8)),
      shade(boiler, const [
        Color(0xFF8C95B0),
        Color(0xFF39415C),
        Color(0xFF1E2338),
      ]),
    );
    for (final x in const [62.0, 84.0, 106.0]) {
      c.drawLine(Offset(x, -46), Offset(x, -14), stroke(goldTone, 2));
    }
    c.drawPath(
      svg('M104 -46 L101 -68 L95 -76 L121 -76 L115 -68 L112 -46 Z'),
      fill(const Color(0xFF2A2D3A)),
    );
    c.drawArc(
      const Rect.fromLTRB(68, -56, 88, -36),
      math.pi,
      math.pi,
      true,
      fill(goldTone),
    );
    c.drawRect(const Rect.fromLTRB(-2, -14, 134, -7), fill(red));
    c.drawPath(svg('M128 -12 L150 0 L128 2 Z'), fill(const Color(0xFFC9402F)));
    halo(c, const Offset(134, -32), 34, const Color(0xFFFFE9A8), .9);
    c.drawCircle(const Offset(130, -32), 5.5, fill(const Color(0xFFFFFBE0)));
    placed(
      c,
      const Offset(118, -30),
      () => c.drawPath(starShape(9), fill(flagStar)),
    );
    for (final x in const [16.0, 52.0, 78.0, 104.0]) {
      wheel(Offset(x, -8), x < 20 ? 7 : 10);
    }
    c.drawLine(
      const Offset(52, -8),
      const Offset(104, -8),
      stroke(const Color(0xFFD9DCE6), 2.6),
    );
    // 2 lá cờ cắm trước mũi tàu
    s.flag(const Offset(126, -44), 40, 34, phase: .5, left: true);
  });
  // khói cuộn ngược về sau
  for (final (x, y, r) in const [
    (700.0, 160.0, 9.0),
    (689.0, 151.0, 12.0),
    (674.0, 143.0, 14.0),
    (655.0, 137.0, 17.0),
    (634.0, 130.0, 17.0),
    (612.0, 133.0, 20.0),
    (586.0, 126.0, 19.0),
    (560.0, 131.0, 20.0),
    (533.0, 125.0, 17.0),
    (508.0, 130.0, 15.0),
    (486.0, 127.0, 11.0),
    (466.0, 130.0, 7.0),
  ]) {
    c.drawCircle(
      Offset(x, y),
      r,
      blurPaint(Colors.white.thin(s.dark ? .42 : .8), r * .22),
    );
  }
  // bà con ven đường vẫy cờ đón tàu
  s.crowd(300, from: 200, to: 560, rows: 2, size: 58, seed: 3, flags: .65);
  for (final (x, y) in const [(806.0, 116.0), (850.0, 96.0), (766.0, 92.0)]) {
    s.bird(Offset(x, y), 1, Colors.white.thin(.95), left: true);
  }
}

void _eightHours(Stage s) {
  s
    ..sky(Sky.gold)
    ..sun(const Offset(480, 120), 26)
    ..cloud(const Offset(250, 66), 1)
    ..cloud(const Offset(716, 70), .9);
  final c = s.c;
  // phố công xưởng gạch đỏ
  final rnd = math.Random(1886);
  for (final (x, w, h) in const [
    (40.0, 130.0, 128.0),
    (176.0, 104.0, 98.0),
    (286.0, 116.0, 142.0),
    (560.0, 116.0, 142.0),
    (682.0, 104.0, 100.0),
    (792.0, 136.0, 128.0),
  ]) {
    final r = Rect.fromLTWH(x, 262 - h, w, h);
    final col = mix(
      const Color(0xFFB65A3E),
      const Color(0xFF8E3F38),
      rnd.nextDouble(),
    );
    c.drawRect(
      r,
      shade(r, [mix(col, Colors.white, .1), mix(col, Colors.black, .22)]),
    );
    // răng cưa mái xưởng
    if (w < 110) {
      for (var i = 0; i < 3; i++) {
        final sx = x + i * w / 3;
        c.drawPath(
          polygon([
            Offset(sx, r.top),
            Offset(sx, r.top - 20),
            Offset(sx + w / 3, r.top),
          ]),
          fill(mix(col, Colors.black, .12)),
        );
      }
    } else {
      final cx = x + w * .74;
      final stack = Rect.fromLTRB(cx - 8, r.top - 52, cx + 8, r.top);
      c.drawRect(
        stack,
        shade(stack, [
          mix(col, Colors.white, .15),
          mix(col, Colors.black, .3),
        ], across: true),
      );
      c.drawRect(
        Rect.fromLTRB(cx - 10, stack.top - 4, cx + 10, stack.top + 3),
        fill(mix(col, Colors.black, .3)),
      );
      s.smoke(Offset(cx, stack.top - 6), 58);
      c.drawRect(
        Rect.fromLTRB(x - 3, r.top - 5, x + w + 3, r.top + 2),
        fill(mix(col, Colors.white, .25)),
      );
    }
    for (var wy = r.top + 14; wy < 236; wy += 27) {
      for (var wx = x + 12; wx < x + w - 14; wx += 22) {
        s.window(Rect.fromLTWH(wx, wy, 12, 17), arch: true);
      }
    }
  }
  const street = Rect.fromLTRB(0, 260, 960, 320);
  c.drawRect(
    street,
    shade(street, [
      s.ink(0xFF6E5F70, 0xFFE3CDB4),
      s.ink(0xFF43394E, 0xFFBFA58B),
    ]),
  );
  for (var i = 0; i < 70; i++) {
    final p = Offset(rnd.nextDouble() * 960, 266 + rnd.nextDouble() * 50);
    c.drawArc(
      Rect.fromCenter(center: p, width: 15, height: 6),
      math.pi,
      math.pi,
      false,
      stroke(const Color(0xFF6B5548).thin(.35), 1),
    );
  }
  // tháp đồng hồ chỉ 8 giờ
  const tower = Rect.fromLTRB(436, 78, 524, 262);
  c.drawRect(
    tower,
    shade(tower, const [Color(0xFFE9C79A), Color(0xFFA9774C)], across: true),
  );
  pour(c, svg('M426 80 L480 24 L534 80 Z'), const [
    Color(0xFF7E9A8C),
    Color(0xFF3F6158),
  ]);
  c.drawRect(
    const Rect.fromLTRB(430, 76, 530, 84),
    fill(const Color(0xFFF2DDB8)),
  );
  placed(c, const Offset(480, 124), () {
    halo(c, Offset.zero, 58, const Color(0xFFFFE9A8), .8);
    c.drawCircle(Offset.zero, 33, fill(const Color(0xFF6B4527)));
    c.drawCircle(Offset.zero, 29, fill(const Color(0xFFFFFBEC)));
    // cung 8 giờ làm việc tô đỏ
    c.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 29),
      -math.pi / 2,
      math.pi * 4 / 3,
      true,
      fill(const Color(0xFFE5533D).thin(.26)),
    );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawLine(
        polar(a, i % 3 == 0 ? 21 : 24),
        polar(a, 27),
        stroke(const Color(0xFF4A3426), i % 3 == 0 ? 2.4 : 1.3),
      );
    }
    c.drawLine(
      Offset.zero,
      polar(math.pi * 5 / 6, 16),
      stroke(const Color(0xFFC62828), 4),
    );
    c.drawLine(
      Offset.zero,
      polar(-math.pi / 2, 23),
      stroke(const Color(0xFF33241C), 2.8),
    );
    c.drawCircle(Offset.zero, 3, fill(const Color(0xFF33241C)));
  });
  s
    ..window(const Rect.fromLTRB(464, 176, 496, 210), arch: true)
    ..crowd(
      276,
      from: 130,
      to: 840,
      rows: 1,
      size: 54,
      seed: 18,
      flags: 0,
      nonLaRate: 0,
    );
  // đoàn người đi đầu, giương băng-rôn
  const wear = [
    Color(0xFF7D5A45),
    Color(0xFF4C6A8E),
    Color(0xFF8E4A44),
    Color(0xFF5C7550),
    Color(0xFFB08A4E),
    Color(0xFF5B5478),
  ];
  final hands = <Pose>[];
  for (var i = 0; i < 7; i++) {
    final x = 246.0 + i * 78;
    final woman = i == 2 || i == 5;
    hands.add(
      s.person(
        Offset(x, 312 - (i.isEven ? 0 : 3)),
        woman ? 86 : 92,
        wear: woman ? Wear.dress : Wear.shirt,
        top: wear[i % 6],
        bottom: const Color(0xFF40362F),
        trim: const Color(0xFFEFE0C4),
        hat: woman ? Hat.scarf : Hat.cap,
        hatColor: woman ? const Color(0xFFD9A35A) : const Color(0xFF4B4038),
        hair: woman ? Hair.bun : Hair.short,
        walk: .7,
        l: i == 0 || i == 6 ? const Offset(-20, -98) : const Offset(-16, -60),
        r: i == 0 || i == 6 ? const Offset(20, -98) : const Offset(16, -60),
      ),
    );
  }
  s
    ..banner(
      const Offset(306, 254),
      const Offset(654, 254),
      30,
      const Color(0xFFC62828),
      star: false,
    )
    ..flag(
      hands.first.r + const Offset(0, 16),
      96,
      52,
      star: false,
      field: const Color(0xFFD32F2F),
    )
    ..flag(
      hands.last.l + const Offset(0, 16),
      96,
      52,
      star: false,
      field: const Color(0xFFD32F2F),
      left: true,
    );
  // 3 đồng hồ trên băng-rôn: 8 giờ làm – 8 giờ nghỉ – 8 giờ sống
  for (final (i, col) in const [
    Color(0xFFFFD54F),
    Color(0xFFFFFFFF),
    Color(0xFFFFD54F),
  ].indexed) {
    final o = Offset(424 + i * 56.0, 273 + (i == 1 ? 1.5 : 0));
    c.drawCircle(o, 11.5, fill(col));
    c.drawArc(
      Rect.fromCircle(center: o, radius: 9.4),
      -math.pi / 2 + i * math.pi * 2 / 3,
      math.pi * 2 / 3,
      true,
      fill(const Color(0xFFC62828)),
    );
  }
}

/// Bánh răng tâm gốc toạ độ.
void _gear(Stage s, Offset p, double r, Color col, {int teeth = 12}) {
  final c = s.c;
  placed(c, p, () {
    final shape = Path();
    for (var i = 0; i < teeth * 4; i++) {
      final a = i * math.pi / teeth / 2;
      final pt = polar(a, (i % 4) < 2 ? r : r * .8);
      i == 0 ? shape.moveTo(pt.dx, pt.dy) : shape.lineTo(pt.dx, pt.dy);
    }
    shape
      ..close()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: r * .34))
      ..fillType = PathFillType.evenOdd;
    pour(c, shape, [
      mix(col, Colors.white, .35),
      col,
      mix(col, Colors.black, .25),
    ]);
    c.drawCircle(
      Offset.zero,
      r * .56,
      stroke(mix(col, Colors.white, .5).thin(.7), r * .06),
    );
  });
}

void _builders(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(560, 78), 22)
    ..cloud(const Offset(236, 66), .9)
    ..cloud(const Offset(770, 62), 1.1)
    ..city(250, 120, seed: 14, fade: .45)
    ..hills(250, layer: 1, amp: 5, seed: 7);
  final c = s.c;
  // công trình đang lên cao + cần cẩu tháp
  for (var fl = 0; fl < 5; fl++) {
    final y = 262.0 - fl * 27;
    final slab = Rect.fromLTRB(150, y - 5, 300, y);
    c.drawRect(slab, shade(slab, const [Color(0xFFE3E6EE), Color(0xFF9AA2B5)]));
    if (fl < 4) {
      for (final x in const [156.0, 202.0, 248.0, 292.0]) {
        c.drawRect(
          Rect.fromLTRB(x - 3, y - 27, x + 3, y - 5),
          fill(const Color(0xFFB4BBCB)),
        );
      }
    } else {
      for (var x = 158.0; x < 296; x += 9) {
        c.drawLine(
          Offset(x, y - 5),
          Offset(x, y - 18),
          stroke(const Color(0xFFB4623C), 1.5),
        );
      }
    }
  }
  const steel = Color(0xFFFFB627);
  final truss = stroke(steel, 2.6), thin = stroke(steel, 1.3);
  c.drawLine(const Offset(330, 262), const Offset(330, 60), truss);
  c.drawLine(const Offset(344, 262), const Offset(344, 60), truss);
  for (var y = 262.0; y > 70; y -= 14) {
    c.drawLine(Offset(330, y), Offset(344, y - 14), thin);
    c.drawLine(Offset(344, y), Offset(330, y - 14), thin);
  }
  c.drawLine(const Offset(140, 66), const Offset(402, 66), truss);
  c.drawLine(const Offset(160, 56), const Offset(392, 56), thin);
  for (var x = 150.0; x < 396; x += 14) {
    c.drawLine(Offset(x, 66), Offset(x + 7, 56), thin);
    c.drawLine(Offset(x + 7, 56), Offset(x + 14, 66), thin);
  }
  c.drawPath(svg('M180 56 L337 30 L390 56'), thin);
  c.drawRect(
    const Rect.fromLTRB(378, 66, 402, 84),
    fill(const Color(0xFF6E768C)),
  );
  c.drawRect(
    const Rect.fromLTRB(326, 68, 348, 86),
    fill(const Color(0xFFE5533D)),
  );
  c.drawLine(
    const Offset(218, 66),
    const Offset(218, 108),
    stroke(const Color(0xFF4A5064), 1.4),
  );
  c.drawRect(
    const Rect.fromLTRB(196, 108, 240, 115),
    fill(const Color(0xFFC9402F)),
  );
  s.flag(const Offset(337, 32), 26, 26, phase: .3);
  // nhà máy với cánh tay robot, bánh răng
  _gear(s, const Offset(676, 190), 34, const Color(0xFF6FA8D8));
  _gear(s, const Offset(722, 162), 21, const Color(0xFFF6A93B), teeth: 9);
  final floor = Rect.fromLTRB(590, 236, 830, 262);
  c.drawRect(floor, shade(floor, const [Color(0xFF7D88A6), Color(0xFF4A546F)]));
  for (var x = 596.0; x < 826; x += 16) {
    c.drawCircle(Offset(x, 249), 5, fill(const Color(0xFFCAD2E4)));
  }
  c.drawRect(
    const Rect.fromLTRB(590, 232, 830, 238),
    fill(const Color(0xFF2F374E)),
  );
  for (final x in const [612.0, 664.0, 780.0]) {
    giftBox(
      c,
      Rect.fromLTWH(x, 214, 24, 18),
      const Color(0xFFD9A35A),
      const Color(0xFFF7E3B8),
    );
  }
  void joint(Offset p, double r) {
    c.drawCircle(p, r, fill(const Color(0xFF3A4258)));
    c.drawCircle(p, r * .5, fill(const Color(0xFFE9EDF6)));
  }

  final arm = stroke(const Color(0xFFF2763C), 11);
  c.drawPath(svg('M808 230 L790 176 L738 152 L722 188'), arm);
  c.drawPath(
    svg('M714 188 L712 202 M730 188 L732 202'),
    stroke(const Color(0xFF3A4258), 4),
  );
  c.drawRect(
    const Rect.fromLTRB(792, 222, 824, 236),
    fill(const Color(0xFF3A4258)),
  );
  joint(const Offset(790, 176), 8);
  joint(const Offset(738, 152), 7);
  joint(const Offset(722, 186), 6);
  // đồng lúa chín phía trước
  s
    ..hills(268, layer: 2, amp: 3, seed: 5)
    ..tufts(40, 282, 318, 9);
  // những người lao động đứng cạnh nhau
  final eng = s.person(
    const Offset(300, 310),
    96,
    top: const Color(0xFFF2763C),
    bottom: const Color(0xFF2F3E63),
    hat: Hat.helmet,
    look: .3,
    l: const Offset(-26, -94),
    r: const Offset(6, -54),
  );
  c.drawRect(
    Rect.fromCenter(center: eng.r + const Offset(4, -2), width: 24, height: 17),
    fill(const Color(0xFF7FC4F0)),
  );
  s.person(
    const Offset(370, 310),
    94,
    top: const Color(0xFF3C78B8),
    bottom: const Color(0xFF274469),
    hat: Hat.helmet,
    hatColor: Colors.white,
    hair: Hair.long,
    l: const Offset(-10, -46),
    r: const Offset(14, -46),
  );
  final farmer = s.person(
    const Offset(438, 310),
    90,
    top: const Color(0xFF7A4FA3),
    bottom: const Color(0xFF2A2834),
    hat: Hat.nonLa,
    hair: Hair.long,
    skin: skinTan,
    l: const Offset(-12, -46),
    r: const Offset(24, -54),
  );
  for (var i = -4; i <= 4; i++) {
    final tip = farmer.r + Offset(7 + i * 3.6, -32 + i.abs() * 2.0);
    c.drawPath(
      Path()
        ..moveTo(farmer.r.dx - 2, farmer.r.dy + 14)
        ..quadraticBezierTo(
          farmer.r.dx + 1 + i,
          farmer.r.dy - 14,
          tip.dx,
          tip.dy,
        ),
      stroke(const Color(0xFFE2B23A), 1.6),
    );
    c.drawOval(
      Rect.fromCenter(center: tip, width: 5, height: 11),
      fill(const Color(0xFFFFD75E)),
    );
  }
  final doc = s.person(
    const Offset(506, 310),
    94,
    top: Colors.white,
    bottom: const Color(0xFFDDEBF5),
    wear: Wear.tunic,
    trim: const Color(0xFFBFE0EE),
    r: const Offset(8, -52),
  );
  c.drawPath(
    svg(
      'M${doc.head.dx - 6} ${doc.head.dy + 14} Q${doc.head.dx} '
      '${doc.head.dy + 40} ${doc.head.dx + 6} ${doc.head.dy + 14}',
    ),
    stroke(const Color(0xFF2F7FA8), 1.8),
  );
  final teach = s.person(
    const Offset(574, 310),
    92,
    wear: Wear.aoDai,
    top: const Color(0xFFE0568F),
    bottom: Colors.white,
    trim: const Color(0xFFFFE08A),
    hair: Hair.long,
    l: const Offset(-6, -54),
    r: const Offset(6, -54),
  );
  s.book(Offset.lerp(teach.l, teach.r, .5)! - const Offset(0, 3), 22);
  s.person(
    const Offset(642, 310),
    96,
    top: const Color(0xFF2FA37C),
    bottom: const Color(0xFF34405C),
    hat: Hat.cap,
    hatColor: const Color(0xFF1F7A5C),
    look: -.3,
    r: const Offset(24, -96),
  );
}

void _seaside(Stage s) {
  s
    ..sky(Sky.day, horizon: 210)
    ..sun(const Offset(690, 76), 26)
    ..cloud(const Offset(300, 64), 1)
    ..cloud(const Offset(520, 86), .7)
    ..peaks(206, 74, karst: true, seed: 52)
    ..water(
      204,
      320,
      tone: [s.ink(0xFF2F9DB8, 0xFF6FD6E8), s.ink(0xFF1E6E9C, 0xFF2FA9CF)],
    )
    ..glitter(690, 206, 250, const Color(0xFFFFF6D0), w: 30);
  final c = s.c;
  // thuyền buồm
  for (final (x, y, k, col) in const [
    (356.0, 222.0, 1.0, Color(0xFFFF7F6B)),
    (560.0, 216.0, .7, Color(0xFFFFFFFF)),
    (812.0, 220.0, .9, Color(0xFFFFC93C)),
  ]) {
    placed(c, Offset(x, y), k: k, () {
      c.drawLine(
        Offset.zero,
        const Offset(0, -44),
        stroke(const Color(0xFF7A5230), 2),
      );
      pour(c, svg('M2 -44 Q26 -26 26 -8 L2 -8 Z'), [
        mix(col, Colors.white, .3),
        col,
      ]);
      pour(c, svg('M-2 -38 Q-18 -22 -18 -8 L-2 -8 Z'), [
        Colors.white,
        mix(col, Colors.white, .5),
      ]);
      s.boat(const Offset(2, 0), 52);
    });
  }
  // bãi cát + sóng bạc
  for (final (dy, col) in [
    (0.0, Colors.white.thin(.85)),
    (6.0, s.ink(0xFF6CC3CF, 0xFFC4F1F2)),
    (11.0, s.ink(0xFFB8935E, 0xFFF1D9A2)),
  ]) {
    c.drawPath(
      svg(
        'M0 ${250 + dy} Q80 ${238 + dy} 170 ${250 + dy} Q260 ${262 + dy} 350 '
        '${252 + dy} Q450 ${242 + dy} 540 ${254 + dy} Q640 ${264 + dy} 730 '
        '${252 + dy} Q840 ${240 + dy} 960 ${252 + dy} L960 320 L0 320 Z',
      ),
      fill(col),
    );
  }
  pour(
    c,
    svg(
      'M0 268 Q80 256 170 268 Q260 280 350 270 Q450 260 540 272 '
      'Q640 282 730 270 Q840 258 960 270 L960 320 L0 320 Z',
    ),
    [s.ink(0xFFCBA66E, 0xFFFFEDC2), s.ink(0xFF94713F, 0xFFEBCB8C)],
  );
  s
    ..palm(const Offset(176, 296), 200, lean: .16)
    ..palm(const Offset(216, 300), 160, lean: .3)
    ..palm(const Offset(836, 298), 190, lean: -.14);
  // dù che nắng + khăn trải
  c.drawPath(
    svg('M292 306 L396 306 L410 316 L278 316 Z'),
    fill(const Color(0xFFFF8FA3)),
  );
  placed(c, const Offset(344, 308), rot: -.12, () {
    c.drawLine(
      Offset.zero,
      const Offset(0, -92),
      stroke(const Color(0xFFEFE6D6), 3),
    );
    final dome = svg(
      'M-60 -76 C-50 -112 50 -112 60 -76 Q40 -84 24 -76 '
      'Q0 -86 -24 -76 Q-40 -84 -60 -76 Z',
    );
    c.drawPath(dome, fill(const Color(0xFFFFFFFF)));
    inside(c, dome, () {
      for (final d in const [
        'M0 -104 L-60 -72 L-24 -74 Z',
        'M0 -104 L24 -74 L60 -72 Z',
        'M0 -104 L-12 -74 L12 -74 Z',
      ]) {
        c.drawPath(svg(d), fill(const Color(0xFFE5533D)));
      }
    });
  });
  s
    ..person(
      const Offset(324, 312),
      84,
      sit: true,
      top: const Color(0xFFFFB627),
      bottom: const Color(0xFF3F86C9),
      l: const Offset(-26, -40),
      r: const Offset(20, -46),
    )
    ..person(
      const Offset(374, 312),
      82,
      sit: true,
      wear: Wear.dress,
      top: const Color(0xFFE0568F),
      hair: Hair.long,
      r: const Offset(24, -72),
    );
  // hai đứa trẻ xây lâu đài cát, một bạn chạy thả diều
  placed(c, const Offset(520, 308), () {
    const sand = Color(0xFFF0C77A);
    for (final (x, w, h) in const [
      (-22.0, 16.0, 26.0),
      (0.0, 20.0, 40.0),
      (22.0, 16.0, 26.0),
    ]) {
      final r = Rect.fromLTRB(x - w / 2, -h, x + w / 2, 0);
      c.drawRect(
        r,
        shade(r, [
          mix(sand, Colors.white, .3),
          const Color(0xFFC79648),
        ], across: true),
      );
      for (final d in const [-.38, 0.0, .38]) {
        c.drawRect(
          Rect.fromCenter(
            center: Offset(x + w * d, -h - 2),
            width: 3.6,
            height: 5,
          ),
          fill(sand),
        );
      }
    }
    c.drawArc(
      const Rect.fromLTRB(-5, -14, 5, 8),
      math.pi,
      math.pi,
      true,
      fill(const Color(0xFF9A6E30)),
    );
    s.flag(const Offset(0, -42), 20, 15);
  });
  s
    ..person(
      const Offset(470, 312),
      56,
      kid: true,
      sit: true,
      hair: Hair.tails,
      top: const Color(0xFF6C5CE7),
      look: .6,
      r: const Offset(26, -44),
    )
    ..person(
      const Offset(572, 312),
      58,
      kid: true,
      sit: true,
      top: const Color(0xFF2FA37C),
      hat: Hat.cap,
      hatColor: const Color(0xFFE5533D),
      look: -.6,
      l: const Offset(-26, -44),
    );
  final runner = s.person(
    const Offset(676, 306),
    64,
    kid: true,
    top: const Color(0xFFE5533D),
    bottom: const Color(0xFF2F5FA8),
    walk: 1.3,
    lean: .08,
    look: .5,
    r: const Offset(22, -94),
  );
  const kite = Offset(778, 116);
  c.drawPath(
    Path()
      ..moveTo(runner.r.dx, runner.r.dy)
      ..quadraticBezierTo(748, 196, kite.dx, kite.dy),
    stroke(s.ink(0xFFE6EBF7, 0xFF8893A8), 1),
  );
  placed(c, kite, rot: .5, () {
    pour(c, svg('M0 -30 L20 -4 L0 26 L-20 -4 Z'), const [
      Color(0xFFFFD54F),
      Color(0xFFF2763C),
    ]);
    c.drawPath(
      svg('M0 -30 L0 26 M-20 -4 L20 -4'),
      stroke(Colors.white.thin(.85), 1.4),
    );
    c.drawPath(
      svg('M0 26 Q12 38 0 50 Q-12 62 2 74'),
      stroke(const Color(0xFFE0568F), 2),
    );
  });
  // bóng bãi biển, sao biển, chim hải âu
  c.drawCircle(const Offset(618, 306), 10, fill(Colors.white));
  for (var i = 0; i < 3; i++) {
    c.drawArc(
      Rect.fromCircle(center: const Offset(618, 306), radius: 10),
      i * 2.1,
      1.05,
      true,
      fill(const [Color(0xFFE5533D), Color(0xFF3F86C9), Color(0xFFFFC93C)][i]),
    );
  }
  placed(
    c,
    const Offset(430, 312),
    () => c.drawPath(starShape(7, inner: .5), fill(const Color(0xFFFF8A5C))),
  );
  for (final (x, y, k) in const [
    (430.0, 110.0, 1.1),
    (470.0, 128.0, .8),
    (616.0, 118.0, .9),
  ]) {
    s.bird(Offset(x, y), k, Colors.white);
  }
}
