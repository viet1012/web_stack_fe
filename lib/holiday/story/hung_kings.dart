import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit_di_san.dart';
import 'art.dart';

/// Giỗ Tổ Hùng Vương: từ truyền thuyết con Rồng cháu Tiên tới lễ hội Đền Hùng.
final hungKingsStory = HolidayStory([
  chapter(
    'rongtien',
    'Thuở khai thiên',
    'Lạc Long Quân giống Rồng gặp Âu Cơ dòng Tiên',
    _dragonAndFairy,
  ),
  chapter(
    'bocTrung',
    'Bọc trăm trứng',
    'Trăm người con cùng một bọc, từ đó gọi nhau là đồng bào',
    _hundredEggs,
  ),
  chapter(
    'chiaCon',
    'Mở mang bờ cõi',
    'Năm mươi con theo mẹ lên non, năm mươi con theo cha xuống biển',
    _partingWays,
  ),
  chapter(
    'vanLang',
    'Nước Văn Lang',
    'Lang Liêu dâng Vua Hùng bánh chưng vuông, bánh dày tròn',
    _vanLang,
  ),
  chapter(
    'gioTo',
    'Mùng 10 tháng 3',
    'Muôn nẻo hành hương về Đền Hùng dâng hương Quốc Tổ',
    _pilgrimage,
  ),
]);

const _dragonBlue = Color(0xFF1F6FA8), _fairyPink = Color(0xFFF08FB0);

Pose _longQuan(Stage s, Offset p, double h, {Offset? l, Offset? r}) => s.person(
  p,
  h,
  wear: Wear.robe,
  top: _dragonBlue,
  trim: goldTone,
  hat: Hat.crown,
  beard: hairInk,
  hair: Hair.long,
  l: l ?? const Offset(-15, -42),
  r: r ?? const Offset(15, -42),
  look: .5,
);

Pose _auCo(Stage s, Offset p, double h, {Offset? l, Offset? r}) => s.person(
  p,
  h,
  wear: Wear.robe,
  top: _fairyPink,
  trim: const Color(0xFFFFF3D6),
  hair: Hair.long,
  l: l ?? const Offset(-15, -42),
  r: r ?? const Offset(15, -42),
  look: -.5,
);

/// Dải lụa bay của tiên nữ, vắt qua vai [p].
void _silk(Stage s, Offset p, Color color, {double k = 1, double dir = 1}) {
  final pen = stroke(color.thin(.85), 4 * k);
  s.c.drawPath(
    Path()
      ..moveTo(p.dx - 12 * k * dir, p.dy + 26 * k)
      ..cubicTo(
        p.dx - 34 * k * dir,
        p.dy - 6 * k,
        p.dx - 8 * k * dir,
        p.dy - 46 * k,
        p.dx + 16 * k * dir,
        p.dy - 34 * k,
      )
      ..cubicTo(
        p.dx + 44 * k * dir,
        p.dy - 22 * k,
        p.dx + 34 * k * dir,
        p.dy + 12 * k,
        p.dx + 66 * k * dir,
        p.dy - 4 * k,
      ),
    pen,
  );
}

void _dragonAndFairy(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(480, 128), 26)
    ..cloud(const Offset(180, 70), .9)
    ..cloud(const Offset(800, 64), 1.1)
    ..cloud(const Offset(640, 104), .6)
    ..peaks(236, 130, karst: true, seed: 12)
    ..peaks(244, 86, karst: true, seed: 5, layer: 1)
    ..water(240, 320)
    ..glitter(480, 241, 300, const Color(0xFFFFE2A0));
  // rồng vờn mây trên sóng (Lạc Long Quân đến từ biển)
  s.dragon(
    const Offset(352, 118),
    const Offset(120, 176),
    k: 1.35,
    waves: 1.8,
    amp: 20,
  );
  // chim Lạc bay cùng nàng tiên từ núi cao
  for (final (x, y, k) in const [
    (650.0, 96.0, .42),
    (724.0, 128.0, .34),
    (796.0, 108.0, .3),
  ]) {
    placed(s.c, Offset(x, y), k: k, rot: .12, () {
      s.c.scale(-1, 1);
      paintLacBird(s.c, const Color(0xFFFFF4DC), const Color(0xFFD08A5A));
    });
  }
  // bờ đá giữa sóng: nơi gặp gỡ
  pour(
    s.c,
    svg('M250 320 C280 284 360 272 480 272 C600 272 690 282 726 320 Z'),
    [s.land[1], mix(s.land[2], Colors.black, .2)],
  );
  s
    ..tufts(22, 288, 316, 7)
    ..bush(const Offset(300, 306), 16, bloom: const Color(0xFFFF8FB0))
    ..bush(const Offset(676, 304), 18, bloom: const Color(0xFFFFD166));
  _silk(s, const Offset(540, 226), const Color(0xFFFFE3EE), k: 1.1);
  final a = _longQuan(s, const Offset(430, 298), 104, r: const Offset(30, -62));
  final b = _auCo(s, const Offset(524, 298), 98, l: const Offset(-28, -64));
  s
    ..twinkleRing((a.r + b.l) / 2, 20)
    ..posy((a.r + b.l) / 2 + const Offset(0, 2), .8);
}

void _hundredEggs(Stage s) {
  s
    ..sky(Sky.gold)
    ..sun(const Offset(480, 150), 40, color: const Color(0xFFFFC24A))
    ..cloud(const Offset(230, 78), 1)
    ..cloud(const Offset(730, 72), 1)
    ..peaks(238, 120, karst: true, seed: 21)
    ..hills(236, layer: 1, seed: 4)
    ..hills(276, layer: 2, amp: 5, seed: 8)
    ..tufts(40, 288, 318, 3)
    ..flowers(26, 288, 312, 5, const [
      Color(0xFFFF7FA0),
      Color(0xFFFFFFFF),
      Color(0xFFFFB74D),
    ]);
  final c = s.c;
  // đài sen lụa đỡ bọc trứng
  halo(c, const Offset(480, 226), 170, const Color(0xFFFFE7A0), .9);
  placed(c, const Offset(480, 296), () {
    c.scale(1.5, .72);
    lotus(c, 84, front: false);
  });
  final rnd = math.Random(100);
  final eggs = <Offset>[
    for (var row = 0; row < 6; row++)
      for (var i = 0; i < 9 - row; i++)
        Offset(
          480 + (i - (8 - row) / 2) * 17 + rnd.nextDouble() * 3,
          284 - row * 14.5,
        ),
  ];
  for (final (i, e) in eggs.indexed) {
    final r = Rect.fromCenter(center: e, width: 18, height: 23);
    c.drawOval(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.3, -.4),
          colors: [
            Colors.white,
            const Color(0xFFFFF4D8),
            i.isEven ? const Color(0xFFF3C98A) : const Color(0xFFF0B9A8),
          ],
          stops: const [0, .5, 1],
        ).createShader(r),
    );
  }
  placed(c, const Offset(480, 300), () {
    c.scale(1.5, .6);
    lotus(c, 62, back: false);
  });
  // những người con đầu tiên bước ra
  for (final (x, h, col, dx) in const [
    (356.0, 44.0, Color(0xFFE8573F), 22.0),
    (398.0, 40.0, Color(0xFFF2A93B), -22.0),
    (566.0, 40.0, Color(0xFF3E9E6E), 22.0),
    (606.0, 44.0, Color(0xFF3F86C9), -22.0),
  ]) {
    s.person(
      Offset(x, 306),
      h,
      kid: true,
      hair: Hair.bun,
      top: col,
      bottom: mix(col, Colors.black, .3),
      l: Offset(-20, dx < 0 ? -92 : -48),
      r: Offset(20, dx > 0 ? -92 : -48),
    );
  }
  _silk(s, const Offset(672, 220), const Color(0xFFFFE3EE));
  _longQuan(s, const Offset(292, 304), 102, r: const Offset(28, -58));
  _auCo(s, const Offset(668, 304), 96, l: const Offset(-28, -56));
  s.twinkleRing(const Offset(480, 214), 92, n: 12);
}

void _partingWays(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(486, 70), 20)
    ..cloud(const Offset(330, 66), .8)
    ..cloud(const Offset(700, 74), 1.1)
    ..water(222, 320, seed: 6)
    ..glitter(520, 224, 290, const Color(0xFFFFF3C4));
  final c = s.c;
  // núi rừng bên trái
  inside(c, svg('M0 0 L400 0 Q470 200 520 320 L0 320 Z'), () {
    s
      ..peaks(236, 170, karst: true, seed: 31)
      ..peaks(262, 110, karst: true, seed: 9, layer: 1);
  });
  final slope = svg(
    'M0 214 C90 206 170 224 250 244 C340 262 430 276 540 320 L0 320 Z',
  );
  pour(c, slope, [mix(s.land[1], Colors.white, .1), s.land[2]]);
  s
    ..pine(const Offset(96, 226), 74)
    ..pine(const Offset(140, 232), 58)
    ..bamboo(const Offset(214, 246), 96, seed: 5)
    ..banana(const Offset(56, 246), 56);
  // mẹ Âu Cơ dắt đàn con lên núi
  _auCo(s, const Offset(262, 282), 84, r: const Offset(24, -46));
  const cloth = [
    Color(0xFFE8573F),
    Color(0xFFF2A93B),
    Color(0xFF7A5BC0),
    Color(0xFF3E9E6E),
    Color(0xFFE27AA0),
  ];
  for (var i = 0; i < 6; i++) {
    s.person(
      Offset(298 + i * 25.0, 290 + i * 3.4),
      44 - (i % 3) * 3,
      kid: true,
      hair: Hair.bun,
      top: cloth[i % 5],
      walk: .8,
      look: -.6,
      l: const Offset(-24, -52),
      r: Offset(20, i.isEven ? -88 : -46),
    );
  }
  // cha Rồng đưa đàn con ra khơi
  s.dragon(
    const Offset(886, 182),
    const Offset(690, 206),
    k: .95,
    waves: 1.6,
    amp: 14,
    color: const Color(0xFF49B6C6),
    fin: const Color(0xFFF2B23A),
  );
  for (final (x, y, w) in const [
    (604.0, 262.0, 120.0),
    (764.0, 286.0, 170.0),
  ]) {
    final n = w > 140 ? 5 : 3;
    if (w > 140) {
      _longQuan(s, Offset(x - 8, y + 4), 86, r: const Offset(30, -74));
    }
    for (var i = 0; i < n; i++) {
      final dx = (i - (n - 1) / 2) * w * .17;
      if (w > 140 && dx.abs() < 10) continue;
      s.person(
        Offset(x + dx, y + 2),
        w * .3,
        kid: true,
        hair: Hair.bun,
        top: cloth[(i + 2) % 5],
        grounded: false,
        r: Offset(20, i.isEven ? -92 : -50),
        look: .6,
      );
    }
    s.boat(Offset(x, y), w);
  }
  s.flag(
    const Offset(836, 276),
    58,
    34,
    star: false,
    left: true,
    field: const Color(0xFFF2A93B),
  );
}

void _vanLang(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(700, 92), 24)
    ..cloud(const Offset(420, 60), .9)
    ..peaks(228, 110, seed: 15)
    ..hills(222, layer: 1, seed: 11)
    ..stiltHouse(const Offset(196, 252), 128)
    ..stiltHouse(const Offset(816, 250), 116)
    ..palm(const Offset(104, 256), 128, lean: -.08)
    ..palm(const Offset(894, 258), 130, lean: -.12)
    ..banana(const Offset(280, 256), 60)
    ..hills(268, layer: 2, amp: 4, seed: 6)
    ..tufts(30, 284, 318, 12);
  final c = s.c;
  // trống đồng lớn toả sáng sau ngai vua
  halo(c, const Offset(480, 170), 130, const Color(0xFFFFD98A), .8);
  placed(c, const Offset(480, 170), () => paintDrumFace(c, 74));
  // bệ gỗ của vua
  for (final (w, y) in const [(190.0, 264.0), (150.0, 252.0)]) {
    final r = Rect.fromCenter(center: Offset(480, y + 6), width: w, height: 12);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(2)),
      shade(r, const [Color(0xFFD9A25C), Color(0xFF8A5A2C)]),
    );
  }
  s.person(
    const Offset(480, 254),
    112,
    wear: Wear.robe,
    top: const Color(0xFFD98E1F),
    trim: const Color(0xFFB3202C),
    hat: Hat.feathers,
    beard: hairGrey,
    hairColor: hairGrey,
    sit: true,
    l: const Offset(-26, -56),
    r: const Offset(28, -60),
  );
  // Lang Liêu quỳ dâng mâm bánh
  s
    ..table(588, 268, 74, 300, cloth: const Color(0xFF8A4B22))
    ..banhChung(const Offset(570, 267), 26)
    ..banhDay(const Offset(608, 267), 26)
    ..person(
      const Offset(668, 304),
      96,
      sit: true,
      wear: Wear.tunic,
      top: const Color(0xFF3E8E5A),
      bottom: const Color(0xFF2F6A45),
      trim: goldTone,
      skin: skinTan,
      hair: Hair.bun,
      look: -.7,
      l: const Offset(-34, -62),
      r: const Offset(-8, -56),
    );
  // lạc hầu, lạc tướng và dân làng
  for (final (x, h, col, hat) in const [
    (300.0, 88.0, Color(0xFFB4552D), Hat.feathers),
    (354.0, 92.0, Color(0xFF7A3E8E), Hat.feathers),
    (744.0, 90.0, Color(0xFF2F6FA8), Hat.feathers),
  ]) {
    final p = s.person(
      Offset(x, 302),
      h,
      wear: Wear.tunic,
      top: col,
      bottom: skinTan,
      trim: goldTone,
      skin: skinTan,
      hat: hat,
      look: x < 480 ? .6 : -.6,
      l: Offset(-20, x > 480 ? -58 : -44),
      r: Offset(20, x < 480 ? -58 : -44),
    );
    final hand = x < 480 ? p.r : p.l;
    c.drawLine(
      hand + const Offset(0, 42),
      hand - const Offset(0, 52),
      stroke(const Color(0xFF8A5A2C), 2.4),
    );
    c.drawPath(
      svg(
        'M${hand.dx - 4} ${hand.dy - 50} L${hand.dx} ${hand.dy - 66} '
        'L${hand.dx + 4} ${hand.dy - 50} Z',
      ),
      fill(const Color(0xFFE2C27A)),
    );
  }
  for (final (x, y, k) in const [(620.0, 96.0, .36), (330.0, 100.0, .4)]) {
    placed(c, Offset(x, y), k: k, () {
      paintLacBird(c, const Color(0xFFFFF0D0), const Color(0xFFB9723C));
    });
  }
}

/// Cờ hội ngũ sắc viền răng cưa.
void _festivalFlag(Stage s, Offset p, double h, double w) {
  final c = s.c;
  c.drawLine(p, p - Offset(0, h), stroke(const Color(0xFFB5382A), 2));
  final o = p + Offset(w / 2 + 1, -h + w / 2);
  final fringe = Path();
  for (var i = 0; i < 28; i++) {
    final a = i * math.pi / 14;
    final q = Offset(math.cos(a), math.sin(a));
    final edge = w * .5 / math.max(q.dx.abs(), q.dy.abs());
    final pt = o + q * (edge + (i.isEven ? w * .12 : 0));
    i == 0 ? fringe.moveTo(pt.dx, pt.dy) : fringe.lineTo(pt.dx, pt.dy);
  }
  c.drawPath(fringe..close(), fill(const Color(0xFF2C8C4B)));
  for (final (k, col) in const [
    (1.0, Color(0xFF2C8C4B)),
    (.8, Color(0xFFFFD23F)),
    (.6, Color(0xFF2F6FC4)),
    (.4, Color(0xFFFFFFFF)),
    (.22, Color(0xFFDA2F27)),
  ]) {
    c.drawRect(
      Rect.fromCenter(center: o, width: w * k, height: w * k),
      fill(col),
    );
  }
}

void _pilgrimage(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(250, 72), 20)
    ..cloud(const Offset(700, 66), 1.1)
    ..cloud(const Offset(860, 96), .7)
    ..peaks(232, 90, seed: 44);
  final c = s.c;
  // núi Nghĩa Lĩnh xanh rợp
  pour(
    c,
    svg(
      'M140 300 C250 270 330 176 420 150 Q480 138 540 150 '
      'C630 176 710 270 830 300 Z',
    ),
    [mix(s.land[1], Colors.white, .12), s.land[1], s.land[2]],
  );
  for (final (x, y, h, seed) in const [
    (352.0, 206.0, 66.0, 3),
    (612.0, 206.0, 66.0, 4),
    (306.0, 236.0, 74.0, 5),
    (660.0, 238.0, 74.0, 6),
    (252.0, 262.0, 80.0, 7),
    (712.0, 264.0, 80.0, 8),
    (190.0, 280.0, 78.0, 9),
    (774.0, 282.0, 78.0, 10),
  ]) {
    s.tree(Offset(x, y), h, seed: seed);
  }
  // Đền Thượng trên đỉnh, bậc đá dẫn lên
  s.temple(const Offset(480, 164), 116);
  final path = svg('M450 162 L510 162 L590 320 L370 320 Z');
  pour(c, path, [s.ink(0xFFB9BBD0, 0xFFF4EFE4), s.ink(0xFF7C8099, 0xFFCFC6B4)]);
  for (var i = 0; i < 20; i++) {
    final f = math.pow(i / 20, 1.5).toDouble();
    final y = 162 + 158 * f, half = 30 + 80 * f;
    c.drawLine(
      Offset(480 - half, y),
      Offset(480 + half, y),
      stroke(const Color(0xFF6E6552).thin(.5), .8 + f * 1.4),
    );
  }
  s.hills(292, layer: 2, amp: 3, seed: 2);
  pour(c, svg('M388 288 L572 288 L600 320 L360 320 Z'), [
    s.ink(0xFF9A9EB6, 0xFFE4DCCB),
    s.ink(0xFF7C8099, 0xFFCFC6B4),
  ]);
  for (final (i, x) in const [330.0, 372.0, 584.0, 626.0].indexed) {
    _festivalFlag(s, Offset(x, 296), 96 - (i == 0 || i == 3 ? 0 : 12), 28);
  }
  s
    ..flag(const Offset(262, 300), 104, 56, phase: .2)
    ..flag(const Offset(704, 300), 104, 56, phase: .6);
  // lễ rước: bánh chưng, bánh dày, lư hương và dòng người
  s
    ..table(480, 262, 84, 292)
    ..banhChung(const Offset(458, 261), 24)
    ..banhDay(const Offset(502, 261), 22)
    ..incense(const Offset(480, 258), .62)
    ..person(
      const Offset(414, 306),
      82,
      wear: Wear.robe,
      top: const Color(0xFF2F5FA8),
      trim: const Color(0xFF9FC4F0),
      hat: Hat.turban,
      beard: hairGrey,
      hairColor: hairGrey,
      calm: true,
      look: .6,
      l: const Offset(2, -58),
      r: const Offset(6, -58),
    )
    ..person(
      const Offset(548, 306),
      80,
      wear: Wear.aoDai,
      top: const Color(0xFFC62F3C),
      bottom: Colors.white,
      trim: goldTone,
      hat: Hat.turban,
      hatColor: const Color(0xFFE2A126),
      hair: Hair.bun,
      calm: true,
      look: -.6,
      l: const Offset(-6, -58),
      r: const Offset(-2, -58),
    )
    ..crowd(312, from: 120, to: 356, rows: 2, size: 58, seed: 5, flags: .25)
    ..crowd(312, from: 606, to: 850, rows: 2, size: 58, seed: 8, flags: .25);
}
