import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// 27/7 — Ngày Thương binh – Liệt sĩ: người đi, người chờ và lòng biết ơn.
/// Tranh dịu, nhân vật trầm lặng ([StagePeople.person] với `calm`).
final remembranceDayStory = HolidayStory([
  chapter(
    'tienCon',
    'Ngày lên đường',
    'Mẹ tiễn con ra trận nơi cổng làng, dưới tán hoa gạo đỏ',
    _farewell,
  ),
  chapter(
    'truongSon',
    'Giữa đại ngàn',
    'Những đoàn quân lặng lẽ vượt Trường Sơn trong ánh trăng',
    _marchingForest,
  ),
  chapter(
    'meCho',
    'Những đêm dài',
    'Mẹ thắp đèn chờ con, mâm cơm vẫn để phần',
    _waiting,
  ),
  chapter(
    'nam1947',
    '27/7/1947',
    'Ngày Thương binh – Liệt sĩ đầu tiên tại Đại Từ, Thái Nguyên',
    _firstDay,
  ),
  chapter(
    'homNay',
    'Hôm nay',
    'Triệu ngọn nến thắp lên, đời đời nhớ ơn các anh hùng liệt sĩ',
    _candles,
  ),
]);

const _army = Color(0xFF5E7A44), _armyDeep = Color(0xFF48603A);

/// Người lính: mũ cối, ba lô con cóc.
Pose _soldier(
  Stage s,
  Offset p,
  double h, {
  Offset l = const Offset(-14, -42),
  Offset r = const Offset(14, -42),
  double look = 0,
  double walk = 0,
  bool back = false,
  bool pack = true,
  bool calm = true,
}) {
  final k = h / 100;
  void bag() {
    final o = p + Offset(look == 0 ? 0 : -look.sign * 9 * k, -62 * k);
    final r = Rect.fromCenter(center: o, width: 24 * k, height: 27 * k);
    s.c.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(5 * k)),
      shade(r, [
        mix(_armyDeep, Colors.white, .22),
        mix(_armyDeep, Colors.black, .25),
      ]),
    );
    s.c.drawLine(
      r.centerLeft,
      r.centerRight,
      stroke(mix(_armyDeep, Colors.black, .4), 1.4 * k),
    );
  }

  if (pack && !back) bag();
  final pose = s.person(
    p,
    h,
    top: _army,
    bottom: _armyDeep,
    hat: Hat.pith,
    skin: skinTan,
    l: l,
    r: r,
    look: look,
    walk: walk,
    back: back,
    calm: calm,
  );
  if (pack && back) bag();
  return pose;
}

void _farewell(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(640, 132), 28)
    ..cloud(const Offset(420, 66), .9)
    ..cloud(const Offset(800, 74), .9)
    ..peaks(214, 70, seed: 17)
    ..hills(212, layer: 1, seed: 6, amp: 6);
  final c = s.c;
  s
    ..paddy(222, 320, seed: 8)
    ..house(const Rect.fromLTRB(96, 192, 172, 232), thatch: true)
    ..bamboo(const Offset(196, 244), 150, seed: 4, n: 9)
    ..banana(const Offset(84, 240), 62);
  // con đường đất dẫn ra chân trời
  pour(
    c,
    svg(
      'M300 320 C380 280 520 262 610 236 C650 226 676 222 690 218 '
      'L702 219 C690 230 660 246 632 258 C570 284 560 300 566 320 Z',
    ),
    [s.ink(0xFFB98F6A, 0xFFF3D7A8), s.ink(0xFF8B6747, 0xFFD9AF78)],
  );
  // đoàn quân đi xa dần
  for (var i = 0; i < 7; i++) {
    final f = i / 6;
    _soldier(
      s,
      Offset(690 - 74 * f, 222 + 28 * f * f),
      22 + 24 * f,
      back: true,
      walk: .7,
    );
  }
  // cổng làng gạch cổ
  s.shadow(const Offset(330, 292), 170);
  const brick = Color(0xFFCF8A62);
  for (final x in const [274.0, 386.0]) {
    final r = Rect.fromLTRB(x - 17, 148, x + 17, 292);
    c.drawRect(
      r,
      shade(r, [
        mix(brick, Colors.white, .25),
        brick,
        mix(brick, Colors.black, .28),
      ], across: true),
    );
    for (var y = 158.0; y < 290; y += 9) {
      c.drawLine(
        Offset(x - 17, y),
        Offset(x + 17, y),
        stroke(const Color(0xFF7E4630).thin(.35), .8),
      );
    }
    c.drawRect(
      Rect.fromLTRB(x - 21, 284, x + 21, 293),
      fill(const Color(0xFFB9A893)),
    );
  }
  final lintel = Path()
    ..addRect(const Rect.fromLTRB(257, 128, 403, 176))
    ..addOval(const Rect.fromLTRB(290, 150, 370, 214))
    ..fillType = PathFillType.evenOdd;
  inside(c, Path()..addRect(const Rect.fromLTRB(257, 128, 403, 176)), () {
    c.drawPath(lintel, fill(mix(brick, Colors.white, .12)));
  });
  for (final (hw, y, h) in const [(84.0, 132.0, 20.0), (52.0, 104.0, 18.0)]) {
    if (hw < 60) {
      c.drawRect(
        Rect.fromLTRB(330 - 38, y, 330 + 38, y + 12),
        fill(mix(brick, Colors.white, .28)),
      );
    }
    pour(c, roofPath(330, y, hw, h), const [
      Color(0xFFB5695A),
      Color(0xFF7A3B36),
    ]);
  }
  // cây gạo nở đỏ bên cổng
  s.tree(const Offset(462, 262), 172, leaf: const Color(0xFFE0452F), seed: 12);
  final rnd = math.Random(27);
  for (var i = 0; i < 22; i++) {
    final p = Offset(390 + rnd.nextDouble() * 170, 236 + rnd.nextDouble() * 74);
    c.drawOval(
      Rect.fromCenter(center: p, width: 6, height: 3.6),
      fill(const Color(0xFFE8573F).thin(.9)),
    );
  }
  // mẹ già nắm tay con
  final son = _soldier(
    s,
    const Offset(560, 306),
    100,
    look: -.8,
    l: const Offset(-26, -58),
  );
  final mom = s.person(
    const Offset(504, 306),
    86,
    top: const Color(0xFF8A5A3C),
    bottom: const Color(0xFF262330),
    hairColor: hairGrey,
    hair: Hair.bun,
    hat: Hat.scarf,
    hatColor: const Color(0xFF3B3348),
    look: .8,
    calm: true,
    l: const Offset(6, -58),
    r: const Offset(28, -64),
  );
  s.aura((son.l + mom.r) / 2, 20, const Color(0xFFFFE2A0), .7);
  final sis = s.person(
    const Offset(620, 308),
    56,
    kid: true,
    hair: Hair.tails,
    top: const Color(0xFFE0568F),
    bottom: const Color(0xFF2A2834),
    look: -.6,
    calm: true,
    r: const Offset(22, -92),
  );
  // chiếc khăn tay em thêu
  c.drawPath(
    svg(
      'M${sis.r.dx} ${sis.r.dy} Q${sis.r.dx + 14} ${sis.r.dy - 12} '
      '${sis.r.dx + 22} ${sis.r.dy - 2} L${sis.r.dx + 18} ${sis.r.dy + 11} '
      'Q${sis.r.dx + 8} ${sis.r.dy + 2} ${sis.r.dx} ${sis.r.dy} Z',
    ),
    fill(Colors.white),
  );
}

void _marchingForest(Stage s) {
  s
    ..sky(Sky.night)
    ..moon(const Offset(610, 82), 34)
    ..stars(70, 27)
    ..peaks(206, 130, seed: 61)
    ..peaks(232, 90, seed: 22, layer: 1);
  final c = s.c;
  s.cloud(const Offset(700, 120), 1.2, alpha: .5);
  s.cloud(const Offset(420, 142), 1.4, alpha: .45);
  // rừng già lớp xa
  for (var i = 0; i < 16; i++) {
    s.tree(
      Offset(40 + i * 60.0, 236 + (i * 13 % 9)),
      70 + (i * 23 % 34),
      seed: i + 3,
      leaf: mix(s.land[1], const Color(0xFF1E6A5A), .5),
    );
  }
  final ridge = s.hills(252, layer: 2, amp: 9, seed: 13);
  // suối soi trăng
  pour(
    c,
    svg(
      'M560 268 C600 276 566 288 600 298 C640 308 620 316 640 320 '
      'L760 320 C730 308 690 300 668 290 C640 280 640 272 618 266 Z',
    ),
    [s.ink(0xFF9FB8F0, 0xFFE3EAFF), s.ink(0xFF4A68B0, 0xFF93AEEB)],
  );
  // đoàn quân nối nhau vượt sườn núi, cành lá nguỵ trang sau lưng
  for (var i = 0; i < 9; i++) {
    final x = 206.0 + i * 68;
    if (i == 6) continue;
    final p = Offset(x, ridge(x) + 18);
    final h = 74.0 + (i.isEven ? 0 : 4);
    final pose = _soldier(s, p, h, look: .8, walk: 1, r: const Offset(22, -50));
    for (final a in const [-2.2, -1.9, -1.6]) {
      final from = pose.head + const Offset(-6, 8);
      final to = from + polar(a, 21);
      c.drawLine(from, to, stroke(const Color(0xFF3E7A4A), 1.4));
      for (final f in const [.5, .75, 1.0]) {
        c.drawOval(
          Rect.fromCenter(
            center: Offset.lerp(from, to, f)!,
            width: 7,
            height: 4,
          ),
          fill(const Color(0xFF6FB36A)),
        );
      }
    }
    // súng quàng vai: 1 nét gọn
    c.drawLine(
      p + Offset(-13, -h * .74),
      p + Offset(9, -h * .36),
      stroke(const Color(0xFF3A2C24), 2.4),
    );
  }
  // cô thanh niên xung phong soi đường bằng đèn bão
  final girl = s.person(
    Offset(614, ridge(614) + 22),
    72,
    top: const Color(0xFF7E5BB0),
    bottom: const Color(0xFF23212E),
    hat: Hat.nonLa,
    hair: Hair.long,
    look: -.7,
    l: const Offset(-26, -66),
  );
  s.glow(girl.l + const Offset(0, 8), 52);
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: girl.l + const Offset(0, 9),
        width: 8,
        height: 11,
      ),
      const Radius.circular(3),
    ),
    fill(const Color(0xFFFFE08A)),
  );
  c.drawArc(
    Rect.fromCenter(center: girl.l + const Offset(0, 4), width: 9, height: 9),
    math.pi,
    math.pi,
    false,
    stroke(const Color(0xFF4A4050), 1.3),
  );
  // thân cây lớn tiền cảnh + dây leo ôm lấy khung hình
  for (final (x, w, lean) in const [
    (126.0, 40.0, 14.0),
    (842.0, 46.0, -16.0),
  ]) {
    final trunk = svg(
      'M${x - w} 320 Q${x - w * .4} 200 ${x - w * .45 + lean} 0 '
      'L${x + w * .45 + lean} 0 Q${x + w * .4} 200 ${x + w} 320 Z',
    );
    pour(c, trunk, [
      s.ink(0xFF3C4F63, 0xFF6F7FA6),
      s.ink(0xFF1B2838, 0xFF43527C),
    ], across: true);
    for (var i = 0; i < 3; i++) {
      c.drawPath(
        svg(
          'M${x + lean + (i - 1) * 9} 0 C${x + 16 - i * 14} 90 '
          '${x - 18 + i * 14} 190 ${x + (i - 1) * 16} 320',
        ),
        stroke(s.land[1].thin(.6), 2),
      );
    }
    s.bush(Offset(x - 34, 320), 40, seed: 2);
    s.bush(Offset(x + 40, 322), 34, seed: 7);
  }
  final rnd = math.Random(75);
  for (var i = 0; i < 34; i++) {
    final p = Offset(
      170 + rnd.nextDouble() * 620,
      200 + rnd.nextDouble() * 112,
    );
    halo(c, p, 7, const Color(0xFFE6FF9A), .7);
    c.drawCircle(p, 1.2, fill(const Color(0xFFF6FFD0)));
  }
}

void _waiting(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(60, 31)
    ..moon(const Offset(700, 92), 44);
  final c = s.c;
  // trong vầng trăng, mẹ thấy bóng con đang trở về
  s.ghost(s.dark ? .55 : .5, () {
    halo(c, const Offset(700, 150), 120, const Color(0xFFFFF1C4), .55);
    _soldier(
      s,
      const Offset(700, 214),
      100,
      look: -.6,
      r: const Offset(24, -92),
    );
  });
  s
    ..cloud(const Offset(640, 206), 1.5, alpha: .6)
    ..cloud(const Offset(770, 212), 1.4, alpha: .6)
    ..hills(228, layer: 1, seed: 9, amp: 6)
    ..palm(const Offset(556, 262), 196, slim: true, lean: .02)
    ..palm(const Offset(598, 264), 164, slim: true, lean: .06)
    ..bamboo(const Offset(836, 270), 150, seed: 6)
    ..hills(262, layer: 2, amp: 3, seed: 3);
  // hiên nhà tranh
  const wall = Rect.fromLTRB(150, 164, 420, 270);
  s.shadow(const Offset(285, 272), 340);
  final clay = s.ink(0xFF8A6A58, 0xFFE9C79C);
  c.drawRect(wall, shade(wall, [clay, mix(clay, Colors.black, .22)]));
  const door = Rect.fromLTRB(218, 184, 292, 270);
  c.drawRect(door, shade(door, const [Color(0xFFFFD98A), Color(0xFFE58B3A)]));
  halo(c, const Offset(256, 230), 130, const Color(0xFFFFB347), .6);
  // trong nhà: bàn thờ nhỏ với nén hương
  c.drawRect(
    const Rect.fromLTRB(236, 232, 276, 237),
    fill(const Color(0xFF7A3B24)),
  );
  s.incense(const Offset(256, 231), .55);
  s.window(const Rect.fromLTRB(334, 194, 378, 230));
  pour(c, svg('M112 174 L182 96 L392 96 L462 174 Q286 160 112 174 Z'), const [
    Color(0xFFD8AF66),
    Color(0xFFA87A3A),
    Color(0xFF6E4C22),
  ]);
  for (var i = 0; i <= 36; i++) {
    final f = i / 36;
    c.drawLine(
      Offset(182 + 210 * f, 96),
      Offset(112 + 350 * f, 173 - 8 * math.sin(f * math.pi)),
      stroke(const Color(0xFF5E4018).thin(.5), 1),
    );
  }
  for (final x in const [132.0, 440.0]) {
    c.drawLine(
      Offset(x, 170),
      Offset(x, 276),
      stroke(const Color(0xFF6B4527), 5),
    );
  }
  // chõng tre, mâm cơm để phần, đèn dầu
  const bed = Rect.fromLTRB(318, 274, 520, 282);
  c.drawRect(bed, shade(bed, const [Color(0xFFDDB574), Color(0xFF9A7038)]));
  for (final x in const [328.0, 510.0]) {
    c.drawLine(
      Offset(x, 282),
      Offset(x, 304),
      stroke(const Color(0xFF9A7038), 5),
    );
  }
  s.person(
    const Offset(372, 278),
    96,
    sit: true,
    top: const Color(0xFF7B5A8E),
    bottom: const Color(0xFF231F2C),
    hairColor: hairGrey,
    hair: Hair.bun,
    look: .9,
    calm: true,
    grounded: false,
    l: const Offset(-4, -52),
    r: const Offset(12, -52),
  );
  c.drawOval(
    const Rect.fromLTRB(416, 266, 484, 279),
    fill(const Color(0xFFC98A3A)),
  );
  c.drawOval(
    const Rect.fromLTRB(420, 265, 480, 275),
    fill(const Color(0xFFF0C274)),
  );
  for (final (x, col) in const [
    (434.0, Color(0xFFFFFFFF)),
    (450.0, Color(0xFF7FBF5A)),
    (466.0, Color(0xFFE58B4A)),
  ]) {
    c.drawPath(
      svg('M${x - 7} 262 Q$x 276 ${x + 7} 262 Z'),
      fill(const Color(0xFFF7F5EE)),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 262), width: 13, height: 5),
      fill(col),
    );
  }
  c.drawLine(
    const Offset(456, 257),
    const Offset(486, 268),
    stroke(const Color(0xFF7A4A24), 1.6),
  );
  s
    ..oilLamp(const Offset(502, 273), 1)
    ..bush(const Offset(600, 300), 22, bloom: const Color(0xFFFF6F7D))
    ..bush(const Offset(172, 296), 24, bloom: const Color(0xFFFFFFFF))
    ..tufts(30, 288, 318, 5);
}

void _firstDay(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(300, 76), 22)
    ..cloud(const Offset(460, 62), .9)
    ..cloud(const Offset(760, 70), 1)
    ..peaks(214, 96, seed: 35)
    ..hills(216, layer: 1, seed: 10, amp: 10)
    ..palm(const Offset(118, 252), 118, lean: .04)
    ..palm(const Offset(164, 256), 94, lean: .1)
    ..palm(const Offset(852, 254), 124, lean: -.08)
    ..stiltHouse(const Offset(772, 252), 120);
  final c = s.c;
  // cây đa làng Bàn Cờ che mát buổi gặp mặt
  s.tree(const Offset(392, 262), 214, seed: 27);
  for (final dx in const [-26.0, -14.0, 13.0, 25.0]) {
    c.drawPath(
      svg('M${392 + dx * 1.5} 176 Q${392 + dx * 1.2} 220 ${392 + dx} 262'),
      stroke(const Color(0xFF6E4A2C), 2.2),
    );
  }
  s.hills(260, layer: 2, amp: 3, seed: 2);
  // sân khấu nhỏ: cờ, bàn hoa
  s
    ..flag(const Offset(556, 272), 160, 84, phase: .25)
    ..table(482, 246, 92, 282, cloth: const Color(0xFFC62828))
    ..posy(
      const Offset(482, 242),
      1.2,
      colors: const [Color(0xFFFF8FAB), Color(0xFFFFFFFF), Color(0xFFFFD166)],
    )
    ..crowd(
      284,
      from: 80,
      to: 344,
      rows: 2,
      size: 60,
      seed: 27,
      flags: 0,
      nonLaRate: .45,
    )
    ..crowd(
      284,
      from: 700,
      to: 890,
      rows: 2,
      size: 60,
      seed: 47,
      flags: 0,
      nonLaRate: .45,
    );
  // thương binh chống nạng, băng trắng trên trán
  final vet = s.person(
    const Offset(590, 312),
    98,
    top: _army,
    bottom: _armyDeep,
    skin: skinTan,
    look: -.6,
    l: const Offset(-24, -56),
    r: const Offset(18, -56),
  );
  c.drawPath(
    svg(
      'M${vet.head.dx - 9.4} ${vet.head.dy - 4.4} Q${vet.head.dx} '
      '${vet.head.dy - 8} ${vet.head.dx + 9.4} ${vet.head.dy - 4.4}',
    ),
    stroke(Colors.white, 4),
  );
  c.drawPath(
    svg(
      'M${vet.r.dx - 7} ${vet.r.dy - 16} L${vet.r.dx + 9} ${vet.r.dy - 16} '
      'M${vet.r.dx + 1} ${vet.r.dy - 16} L${vet.r.dx + 5} 312',
    ),
    stroke(const Color(0xFF9A6A3C), 3.4),
  );
  final mate = _soldier(
    s,
    const Offset(646, 310),
    98,
    look: -.6,
    pack: false,
    l: const Offset(-22, -66),
  );
  s.aura(mate.head, 4, Colors.white, 0);
  // các em nhỏ tặng hoa, cô gái đưa thư
  final kid = s.person(
    const Offset(528, 314),
    58,
    kid: true,
    hair: Hair.tails,
    wear: Wear.dress,
    top: const Color(0xFFE5533D),
    look: .7,
    l: const Offset(10, -62),
    r: const Offset(26, -66),
  );
  s.posy(kid.r + const Offset(2, -2), .9);
  final boy = s.person(
    const Offset(470, 314),
    60,
    kid: true,
    top: const Color(0xFF3C78B8),
    look: .7,
    r: const Offset(26, -62),
  );
  s.posy(
    boy.r + const Offset(2, -2),
    .8,
    colors: const [Color(0xFFFFD166), Color(0xFFFFFFFF), Color(0xFFFF9F6B)],
  );
  s.person(
    const Offset(412, 312),
    88,
    top: const Color(0xFF7A4FA3),
    bottom: const Color(0xFF26242E),
    hat: Hat.nonLa,
    hair: Hair.long,
    look: .6,
    l: const Offset(-2, -56),
    r: const Offset(8, -56),
  );
  s
    ..dove(const Offset(640, 96), .9, left: true)
    ..dove(const Offset(690, 122), .7, left: true);
}

/// Mộ liệt sĩ nhỏ: bia trắng, sao đỏ, 1 ngọn nến.
void _grave(Stage s, Offset p, double k) => placed(s.c, p, k: k, () {
  final c = s.c;
  final stone = svg('M-10 0 L-10 -20 Q0 -28 10 -20 L10 0 Z');
  pour(c, stone, const [Color(0xFFFFFFFF), Color(0xFFC9CFE0)]);
  placed(
    c,
    const Offset(0, -15),
    () => c.drawPath(starShape(5), fill(const Color(0xFFDA251D))),
  );
  c.drawRect(
    const Rect.fromLTRB(-13, -2, 13, 3),
    fill(const Color(0xFFDDE1EC)),
  );
  s
    ..candle(const Offset(-6, 7), 7)
    ..candle(const Offset(7, 7), 6);
});

void _candles(Stage s) {
  s
    ..sky(Sky.dusk)
    ..stars(36, 72, maxY: 110)
    ..cloud(const Offset(230, 84), 1, alpha: .7)
    ..cloud(const Offset(742, 78), 1.1, alpha: .7)
    ..peaks(222, 80, seed: 71)
    ..hills(222, layer: 1, seed: 4, amp: 5);
  final c = s.c;
  for (final (i, x) in const [
    128.0,
    196.0,
    262.0,
    700.0,
    766.0,
    834.0,
  ].indexed) {
    s.pine(Offset(x, 238), 96 - (i % 3) * 8);
  }
  // đài tưởng niệm toả sáng
  halo(c, const Offset(480, 150), 210, const Color(0xFFFFD98A), .65);
  s.shadow(const Offset(480, 250), 260);
  const stone = [Color(0xFFFFF7E6), Color(0xFFC7B6A8)];
  for (final (hw, t, b) in const [
    (120.0, 240.0, 252.0),
    (92.0, 229.0, 241.0),
    (64.0, 218.0, 230.0),
  ]) {
    final r = Rect.fromLTRB(480 - hw, t, 480 + hw, b);
    c.drawRect(r, shade(r, stone));
  }
  pour(c, svg('M452 219 L462 72 L480 54 L498 72 L508 219 Z'), const [
    Color(0xFFD8CABF),
    Color(0xFFFFFAEE),
    Color(0xFFBFAFA6),
  ], across: true);
  c.drawPath(svg('M480 54 L480 219'), stroke(Colors.white.thin(.6), 1));
  halo(c, const Offset(480, 96), 34, const Color(0xFFFFE08A), .9);
  placed(
    c,
    const Offset(480, 96),
    () => c.drawPath(starShape(15), fill(const Color(0xFFE5342C))),
  );
  c.drawRect(
    const Rect.fromLTRB(466, 124, 494, 206),
    fill(const Color(0xFFB5863C).thin(.32)),
  );
  // đỉnh lửa trước đài
  pour(c, svg('M462 226 L498 226 L492 238 L468 238 Z'), const [
    Color(0xFFE9B864),
    Color(0xFF8A5C16),
  ]);
  s.flame(const Offset(480, 227), 11, 26);
  s.hills(256, layer: 2, amp: 2, seed: 7);
  // hàng mộ trắng, mỗi mộ một ngọn nến
  for (var row = 0; row < 3; row++) {
    final k = .62 + row * .22;
    final n = 13 - row * 2;
    for (var i = 0; i < n; i++) {
      final x = 480 + (i - (n - 1) / 2) * 58 * (1 + row * .2);
      if ((x - 480).abs() < 34 + row * 10) continue;
      _grave(s, Offset(x, 264 + row * 20.0), k);
    }
  }
  // tuổi trẻ hôm nay cúi đầu, tay nâng nến và sen
  for (final (x, h, col, dress) in const [
    (424.0, 80.0, Color(0xFFFFFFFF), true),
    (462.0, 84.0, Color(0xFF3F6FB5), false),
    (500.0, 84.0, Color(0xFF3F6FB5), false),
    (538.0, 80.0, Color(0xFFFFFFFF), true),
  ]) {
    s.person(
      Offset(x, 316),
      h,
      back: true,
      wear: dress ? Wear.aoDai : Wear.shirt,
      top: col,
      bottom: dress ? Colors.white : const Color(0xFF2B3554),
      hair: dress ? Hair.long : Hair.short,
      l: const Offset(-13, -58),
      r: const Offset(13, -58),
    );
    s.candle(Offset(x + (x < 480 ? -13 : 13), 270), 11);
  }
  for (final x in const [448.0, 512.0]) {
    placed(c, Offset(x, 262), () => lotus(c, 12));
  }
  for (final (x, y, k, left) in const [
    (330.0, 96.0, .9, false),
    (374.0, 126.0, .66, false),
    (620.0, 92.0, .85, true),
    (580.0, 128.0, .62, true),
  ]) {
    s.dove(Offset(x, y), k, left: left);
  }
}
