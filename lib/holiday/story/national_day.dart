import 'package:flutter/material.dart';

import 'art.dart';

/// Quốc khánh 2/9: từ mùa thu 1945 tới đất nước hôm nay.
final nationalDayStory = HolidayStory([
  chapter(
    'cachMang',
    '19/8/1945',
    'Hà Nội vùng lên, cờ đỏ sao vàng rợp Quảng trường Nhà hát Lớn',
    _augustRising,
  ),
  chapter(
    'tuyenNgon',
    '2/9/1945',
    'Tuyên ngôn Độc lập vang lên giữa nắng Ba Đình',
    _independence,
  ),
  chapter(
    'binhDan',
    'Bình dân học vụ',
    'Đèn dầu sáng khắp làng quê, cả nước cùng học chữ',
    _nightClass,
  ),
  chapter(
    'vuonMinh',
    'Hôm nay',
    'Đất nước vươn mình với những cây cầu, tuyến tàu, nhà máy mới',
    _rising,
  ),
  chapter(
    'dem29',
    'Đêm 2/9',
    'Pháo hoa rực trời Hồ Gươm, triệu trái tim chung nhịp',
    _fireworksNight,
  ),
]);

/// Nhà hát Lớn Hà Nội: hàng cột, cửa vòm, 2 tháp mái vảy.
void _operaHouse(Stage s, Offset p, double k) => placed(s.c, p, k: k, () {
  final c = s.c;
  const wall = Color(0xFFF7DF9C), roof = Color(0xFF6E8794);
  final w0 = s.dark ? mix(wall, const Color(0xFF4A3F66), .2) : wall;
  s.shadow(Offset.zero, 330);
  for (final (hw, y) in const [(168.0, 0.0), (160.0, -5.0), (152.0, -10.0)]) {
    final r = Rect.fromLTRB(-hw, y - 5, hw, y);
    c.drawRect(r, shade(r, [Colors.white, const Color(0xFFCFC6B2)]));
  }
  const body = Rect.fromLTRB(-146, -92, 146, -15);
  c.drawRect(
    body,
    shade(body, [mix(w0, Colors.white, .2), mix(w0, Colors.black, .1)]),
  );
  // mái giữa + 2 chóp
  pour(c, svg('M-96 -100 C-90 -132 90 -132 96 -100 Z'), [
    mix(roof, Colors.white, .3),
    roof,
  ]);
  for (final x in const [-122.0, 122.0]) {
    final tower = Rect.fromLTRB(x - 26, -108, x + 26, -15);
    c.drawRect(tower, shade(tower, [mix(w0, Colors.white, .3), w0]));
    pour(
      c,
      svg(
        'M${x - 28} -106 C${x - 28} -134 ${x - 10} -140 $x -152 '
        'C${x + 10} -140 ${x + 28} -134 ${x + 28} -106 Z',
      ),
      [mix(roof, Colors.white, .35), roof, mix(roof, Colors.black, .2)],
    );
    c.drawLine(Offset(x, -152), Offset(x, -162), stroke(goldTone, 1.6));
    s.window(
      Rect.fromCenter(center: Offset(x, -82), width: 16, height: 28),
      arch: true,
    );
    s.window(
      Rect.fromCenter(center: Offset(x, -36), width: 16, height: 30),
      arch: true,
    );
  }
  // trán tường tam giác
  pour(c, svg('M-70 -96 L0 -130 L70 -96 Z'), [mix(w0, Colors.white, .4), w0]);
  c.drawPath(svg('M-70 -96 L0 -130 L70 -96 Z'), stroke(Colors.white, 2));
  c.drawCircle(const Offset(0, -108), 7, fill(goldTone));
  c.drawRect(const Rect.fromLTRB(-150, -98, 150, -91), fill(Colors.white));
  for (var i = 0; i < 6; i++) {
    final x = -80.0 + i * 32;
    if (i < 5) {
      s.window(Rect.fromLTWH(x + 9, -80, 14, 34), arch: true);
      s.window(Rect.fromLTWH(x + 9, -40, 14, 25), arch: true);
    }
    final col = Rect.fromLTRB(x - 4, -90, x + 4, -15);
    c.drawRect(
      col,
      shade(col, const [Colors.white, Color(0xFFD9CDB0)], across: true),
    );
    c.drawRect(Rect.fromLTRB(x - 6, -92, x + 6, -87), fill(Colors.white));
  }
  c.drawRect(const Rect.fromLTRB(-92, -46, 92, -42), fill(Colors.white));
});

void _augustRising(Stage s) {
  s
    ..sky(Sky.gold)
    ..sun(const Offset(250, 96), 24)
    ..cloud(const Offset(360, 58), .8)
    ..cloud(const Offset(700, 64), 1);
  s.hills(238, layer: 1, seed: 5, amp: 4);
  for (final (x, h, seed) in const [
    (150.0, 104.0, 2),
    (222.0, 88.0, 3),
    (744.0, 90.0, 4),
    (812.0, 106.0, 5),
  ]) {
    s.tree(Offset(x, 250), h, seed: seed);
  }
  _operaHouse(s, const Offset(480, 252), 1.12);
  final c = s.c;
  // đại kỳ buông từ ban công
  const cloth = Rect.fromLTRB(428, 156, 532, 230);
  c.drawRect(
    cloth,
    shade(cloth, [
      mix(flagRed, Colors.white, .1),
      mix(flagRed, Colors.black, .14),
    ]),
  );
  for (var x = cloth.left + 9; x < cloth.right; x += 17) {
    c.drawRect(
      Rect.fromLTRB(x, cloth.top, x + 6, cloth.bottom),
      fill(Colors.black.thin(.08)),
    );
  }
  placed(
    c,
    cloth.center,
    () => c.drawPath(starShape(27, inner: .42), fill(flagStar)),
  );
  const square = Rect.fromLTRB(0, 254, 960, 320);
  c.drawRect(
    square,
    shade(square, [
      s.ink(0xFF7D6A6A, 0xFFF0DCB8),
      s.ink(0xFF4E4250, 0xFFCDB089),
    ]),
  );
  s
    ..flag(const Offset(330, 268), 96, 60, phase: .2)
    ..flag(const Offset(632, 268), 96, 60, phase: .7)
    ..crowd(270, from: 110, to: 860, rows: 3, size: 52, seed: 19, flags: .55)
    ..crowd(312, from: 90, to: 880, rows: 1, size: 74, seed: 45, flags: .5);
}

void _independence(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(480, 66), 24)
    ..cloud(const Offset(262, 66), 1)
    ..cloud(const Offset(714, 72), 1.1)
    ..hills(226, layer: 1, amp: 4, seed: 9);
  final c = s.c;
  for (var i = 0; i < 12; i++) {
    final x = 96.0 + i * 70;
    if ((x - 480).abs() < 120) continue;
    s.tree(Offset(x, 240), 66 + (i * 17 % 22), seed: i + 2);
  }
  const ground = Rect.fromLTRB(0, 240, 960, 320);
  c.drawRect(
    ground,
    shade(ground, [mix(s.land[2], Colors.white, .15), s.land[2]]),
  );
  // lễ đài gỗ phủ vải trắng, sao vàng
  s.shadow(const Offset(480, 262), 260);
  pour(c, svg('M392 262 L408 176 L552 176 L568 262 Z'), const [
    Color(0xFFFFFFFF),
    Color(0xFFDDE2EC),
  ]);
  for (var i = 1; i < 9; i++) {
    final f = i / 9;
    c.drawLine(
      Offset(408 + 144 * f, 178),
      Offset(392 + 176 * f, 262),
      stroke(const Color(0xFFB5BDCB).thin(.6), 1),
    );
  }
  pour(c, svg('M424 196 L536 196 L532 246 L428 246 Z'), const [
    Color(0xFFE5342C),
    Color(0xFFB81C1C),
  ]);
  placed(
    c,
    const Offset(480, 221),
    () => c.drawPath(starShape(19), fill(flagStar)),
  );
  // những bóng người trên lễ đài, nhìn từ xa
  for (final (x, h, col) in const [
    (426.0, 48.0, Color(0xFFF3F0E6)),
    (450.0, 50.0, Color(0xFFE9E3D2)),
    (510.0, 50.0, Color(0xFFF3F0E6)),
    (534.0, 48.0, Color(0xFFDCE3EC)),
    (480.0, 53.0, Color(0xFFD9C79C)),
  ]) {
    s.person(
      Offset(x, 180),
      h,
      top: col,
      bottom: mix(col, Colors.black, .12),
      calm: true,
      grounded: false,
    );
  }
  const rail = Rect.fromLTRB(400, 160, 560, 178);
  c.drawRect(rail, shade(rail, const [Color(0xFFFFFFFF), Color(0xFFCBD2DF)]));
  s.bunting(const Offset(402, 162), const Offset(558, 162), sag: 3, size: 9);
  // micrô đứng trước lễ đài
  c.drawLine(
    const Offset(480, 162),
    const Offset(480, 145),
    stroke(const Color(0xFF3A3F50), 1.6),
  );
  c.drawCircle(const Offset(480, 143), 3.4, fill(const Color(0xFF3A3F50)));
  // cột cờ chính giữa, 2 hàng cờ dẫn vào
  s.flag(const Offset(590, 262), 190, 92, phase: .15);
  for (var i = 0; i < 4; i++) {
    s
      ..flag(
        Offset(338 - i * 62.0, 262 + i * 7),
        90 + i * 12,
        46 + i * 6,
        phase: i * .3,
      )
      ..flag(
        Offset(690 + i * 58.0, 262 + i * 7),
        90 + i * 12,
        46 + i * 6,
        phase: i * .3 + .1,
      );
  }
  s
    ..crowd(
      276,
      from: 90,
      to: 880,
      rows: 3,
      size: 50,
      seed: 29,
      flags: .22,
      nonLaRate: .4,
    )
    ..crowd(314, from: 90, to: 880, rows: 1, size: 72, seed: 54, flags: .35);
  for (final (x, y, k, left) in const [
    (330.0, 92.0, .8, false),
    (376.0, 112.0, .62, false),
    (640.0, 60.0, .7, true),
  ]) {
    s.dove(Offset(x, y), k, left: left);
  }
}

void _nightClass(Stage s) {
  s
    ..sky(Sky.night)
    ..moon(const Offset(760, 72), 22)
    ..stars(56, 8)
    ..peaks(216, 70, seed: 6)
    ..hills(220, layer: 1, seed: 3)
    ..house(const Rect.fromLTRB(120, 214, 216, 262), thatch: true)
    ..bamboo(const Offset(92, 268), 130, seed: 9)
    ..palm(const Offset(876, 270), 160, lean: -.1, slim: true)
    ..palm(const Offset(842, 272), 134, lean: -.02, slim: true)
    ..banana(const Offset(262, 262), 62)
    ..hills(262, layer: 2, amp: 3, seed: 4);
  final c = s.c;
  // lớp học ngoài sân dưới mái lá
  halo(
    c,
    const Offset(500, 220),
    260,
    const Color(0xFFFFB347),
    s.dark ? .42 : .5,
  );
  for (final x in const [330.0, 672.0]) {
    c.drawLine(
      Offset(x, 268),
      Offset(x, 118),
      stroke(const Color(0xFF7D5230), 6),
    );
  }
  pour(c, svg('M280 126 L356 70 L646 70 L722 126 Z'), const [
    Color(0xFFDDB267),
    Color(0xFFB07F3A),
    Color(0xFF7A5324),
  ]);
  for (var i = 0; i <= 34; i++) {
    final f = i / 34;
    c.drawLine(
      Offset(356 + 290 * f, 70),
      Offset(280 + 442 * f, 128),
      stroke(const Color(0xFF6E4A1E).thin(.5), 1),
    );
  }
  // bảng đen: "i – t" như câu vè "i, tờ có móc cả hai"
  c.drawRect(
    const Rect.fromLTRB(408, 142, 548, 222),
    fill(const Color(0xFF8A5A30)),
  );
  const board = Rect.fromLTRB(413, 147, 543, 217);
  c.drawRect(board, shade(board, const [Color(0xFF2F5A4C), Color(0xFF1C3A32)]));
  final chalk = stroke(const Color(0xFFFDFBF0), 3.4);
  c.drawPath(svg('M436 176 L444 170 L444 196 Q445 203 453 198'), chalk);
  c.drawCircle(const Offset(444, 160), 2.4, fill(const Color(0xFFFDFBF0)));
  c.drawPath(
    svg('M478 176 L486 168 L486 196 Q487 203 496 198 M478 178 L496 178'),
    chalk,
  );
  c.drawPath(svg('M486 168 L486 156'), chalk);
  c.drawCircle(const Offset(520, 186), 9.5, chalk);
  c.drawPath(svg('M527 179 Q535 178 533 170 M511 163 L518 170'), chalk);
  s.flag(const Offset(560, 150), 34, 32, phase: .3);
  // cô giáo làng chỉ bảng
  final t = s.person(
    const Offset(590, 280),
    96,
    wear: Wear.aoDai,
    top: const Color(0xFFF3EFE2),
    bottom: Colors.white,
    hair: Hair.bun,
    look: -.6,
    l: const Offset(-32, -84),
    r: const Offset(12, -50),
  );
  c.drawLine(
    t.l + const Offset(6, 3),
    const Offset(534, 184),
    stroke(const Color(0xFFD9A35A), 2),
  );
  // bà con đủ lứa tuổi ngồi học bên đèn dầu
  s
    ..oilLamp(const Offset(390, 290), .9)
    ..oilLamp(const Offset(700, 292), .9)
    ..oilLamp(const Offset(540, 306), .8);
  for (final (x, y, h, col, hair, hat, kid) in const [
    (318.0, 306.0, 90.0, Color(0xFF8E5A3C), hairGrey, Hat.turban, false),
    (440.0, 308.0, 86.0, Color(0xFF7A4FA3), hairInk, Hat.scarf, false),
    (494.0, 312.0, 62.0, Color(0xFFE5533D), hairInk, Hat.none, true),
    (648.0, 308.0, 88.0, Color(0xFF3F7F6C), hairInk, Hat.none, false),
    (758.0, 308.0, 90.0, Color(0xFF6D4C41), hairGrey, Hat.none, false),
  ]) {
    final p = s.person(
      Offset(x, y),
      h,
      sit: true,
      kid: kid,
      top: col,
      bottom: const Color(0xFF2A2834),
      hairColor: hair,
      hair: hat == Hat.none && !kid && x > 700 ? Hair.bun : Hair.short,
      hat: hat,
      hatColor: hat == Hat.scarf ? const Color(0xFF2F2A38) : null,
      look: x < 480 ? .5 : -.5,
      l: const Offset(-9, -48),
      r: const Offset(9, -48),
    );
    s.book(
      Offset.lerp(p.l, p.r, .5)! - const Offset(0, 2),
      kid ? 17 : 22,
      cover: const Color(0xFFB07F3A),
    );
  }
}

void _rising(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(480, 142), 34)
    ..cloud(const Offset(236, 62), 1)
    ..cloud(const Offset(734, 60), 1.1)
    ..city(226, 120, seed: 23, from: 60, to: 420, fade: .4)
    ..city(226, 128, seed: 28, from: 560, to: 900, fade: .4);
  final c = s.c;
  // hai toà tháp biểu tượng
  final glass = [s.ink(0xFFBCD8F5, 0xFFEAF6FF), s.ink(0xFF4F7FB8, 0xFF7FB6E0)];
  for (final (i, w, h) in const [
    (0, 44.0, 96.0),
    (1, 32.0, 134.0),
    (2, 20.0, 166.0),
  ]) {
    final r = Rect.fromLTRB(706 - w / 2, 226 - h, 706 + w / 2, 226);
    c.drawRect(
      r,
      shade(r, i.isEven ? glass : glass.reversed.toList(), across: true),
    );
    for (var x = r.left + 4; x < r.right; x += 6) {
      c.drawLine(
        Offset(x, r.top),
        Offset(x, r.bottom),
        stroke(Colors.white.thin(.35), .8),
      );
    }
  }
  c.drawLine(
    const Offset(706, 60),
    const Offset(706, 32),
    stroke(glass[1], 2.4),
  );
  pour(
    c,
    svg('M262 226 C252 150 270 90 292 66 C312 92 326 150 316 226 Z'),
    glass,
    across: true,
  );
  c.drawOval(const Rect.fromLTRB(300, 104, 336, 114), fill(glass[0]));
  for (var y = 96.0; y < 222; y += 8) {
    c.drawLine(
      Offset(266, y + 6),
      Offset(316, y),
      stroke(Colors.white.thin(.3), .8),
    );
  }
  s
    ..water(224, 320, seed: 9)
    ..glitter(480, 226, 306, const Color(0xFFFFE2A0), w: 40);
  // cầu dây văng Nhật Tân 5 nhịp
  const deckY = 232.0;
  final cable = stroke(s.ink(0xFFFFE6B8, 0xFFFFFFFF).thin(.9), 1.1);
  for (final x in const [250.0, 480.0, 710.0]) {
    for (var i = 1; i <= 9; i++) {
      for (final side in const [-1.0, 1.0]) {
        c.drawLine(
          Offset(x, 122 + i * 5.5),
          Offset(x + side * (12 + i * 11.4), deckY),
          cable,
        );
      }
    }
    final leg = stroke(const Color(0xFFE5533D), 5);
    c.drawPath(
      svg(
        'M${x - 13} 268 L${x - 11} 214 L$x 112 L${x + 11} 214 '
        'L${x + 13} 268',
      ),
      leg,
    );
    halo(c, Offset(x, 110), 16, const Color(0xFFFFD98A), .9);
  }
  const deck = Rect.fromLTRB(0, 230, 960, 240);
  c.drawRect(deck, shade(deck, const [Color(0xFFF4F1EA), Color(0xFF9FA7BC)]));
  // tàu metro chạy trên cầu
  for (var i = 0; i < 4; i++) {
    final r = Rect.fromLTWH(330.0 + i * 58, 212, 56, 18);
    c.drawRRect(
      RRect.fromRectAndCorners(
        r,
        topLeft: const Radius.circular(4),
        topRight: Radius.circular(i == 3 ? 13 : 4),
        bottomRight: Radius.circular(i == 3 ? 5 : 1),
        bottomLeft: const Radius.circular(1),
      ),
      shade(r, const [Colors.white, Color(0xFFC9D6EA)]),
    );
    c.drawRect(
      Rect.fromLTRB(r.left, r.top + 12, r.right - (i == 3 ? 3 : 0), r.top + 15),
      fill(const Color(0xFF1FA06A)),
    );
    for (var w = 0; w < 4; w++) {
      c.drawRRect(
        RRect.fromLTRBR(
          r.left + 4 + w * 13,
          r.top + 4,
          r.left + 14 + w * 13,
          r.top + 10.5,
          const Radius.circular(1.5),
        ),
        fill(const Color(0xFF35507F)),
      );
    }
  }
  // cánh quạt gió ngoài khơi
  for (final (x, y, k, rot) in const [
    (846.0, 226.0, .9, .3),
    (884.0, 232.0, 1.1, .9),
    (116.0, 230.0, 1.0, .6),
  ]) {
    placed(c, Offset(x, y), k: k, () {
      c.drawPath(svg('M-2.4 0 L-1 -78 L1 -78 L2.4 0 Z'), fill(Colors.white));
      for (var i = 0; i < 3; i++) {
        placed(c, const Offset(0, -78), rot: rot + i * 2.0944, () {
          c.drawPath(
            svg('M-1 0 Q3 -16 0 -38 Q-3 -14 -1 0 Z'),
            fill(Colors.white),
          );
        });
      }
      c.drawCircle(const Offset(0, -78), 2.4, fill(const Color(0xFFE5533D)));
    });
  }
  // du thuyền + công viên ven sông
  s
    ..boat(const Offset(580, 284), 100, wood: const Color(0xFFF2F4FA))
    ..bunting(const Offset(544, 262), const Offset(616, 262), sag: 3, size: 7);
  c.drawPath(
    svg('M0 320 L0 284 Q200 270 420 306 L450 320 Z'),
    shade(const Rect.fromLTRB(0, 276, 450, 320), [
      mix(s.land[2], Colors.white, .15),
      s.land[2],
    ]),
  );
  s.tree(const Offset(140, 296), 76, seed: 4);
  final dad = s.person(
    const Offset(224, 306),
    84,
    top: const Color(0xFF3C78B8),
    back: true,
    r: const Offset(30, -80),
  );
  s
    ..flag(dad.r + const Offset(0, 8), 44, 32, phase: .2)
    ..person(
      const Offset(262, 308),
      52,
      kid: true,
      back: true,
      hair: Hair.long,
      wear: Wear.dress,
      top: const Color(0xFFFFB627),
      l: const Offset(-22, -54),
      r: const Offset(22, -54),
    )
    ..person(
      const Offset(298, 308),
      80,
      back: true,
      wear: Wear.dress,
      top: const Color(0xFFE0568F),
      hair: Hair.long,
      l: const Offset(-26, -44),
    );
}

void _fireworksNight(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(40, 17)
    ..city(212, 92, seed: 41, fade: .35);
  for (final (x, y, r, col, seed) in const [
    (300.0, 92.0, 56.0, Color(0xFFFF4D6A), 1),
    (480.0, 74.0, 66.0, Color(0xFFFFC93C), 2),
    (668.0, 90.0, 56.0, Color(0xFF4FC3F7), 3),
    (398.0, 136.0, 32.0, Color(0xFF7CE38B), 4),
    (580.0, 142.0, 34.0, Color(0xFFFF8A3D), 5),
    (212.0, 134.0, 30.0, Color(0xFFC792FF), 6),
    (768.0, 132.0, 32.0, Color(0xFFFF7EB6), 7),
  ]) {
    s.firework(Offset(x, y), r, col, seed);
  }
  s
    ..hills(214, layer: 0, amp: 4, seed: 5)
    ..water(222, 320, seed: 14)
    ..glitter(480, 224, 300, const Color(0xFFFFD98A), w: 40)
    ..glitter(300, 224, 290, const Color(0xFFFF8FA0), w: 24)
    ..glitter(668, 224, 290, const Color(0xFF9ADCFF), w: 24);
  final c = s.c;
  // Tháp Rùa giữa hồ
  c.drawOval(const Rect.fromLTRB(420, 238, 540, 256), fill(s.land[2]));
  s
    ..bush(const Offset(438, 246), 13)
    ..bush(const Offset(524, 246), 12);
  const stone = Color(0xFFE8D4A6);
  for (final (hw, t, b, n) in const [
    (34.0, 204.0, 242.0, 3),
    (25.0, 172.0, 200.0, 3),
    (14.0, 150.0, 170.0, 1),
  ]) {
    final r = Rect.fromLTRB(480 - hw, t, 480 + hw, b);
    s.glow(r.center, hw * 1.8);
    c.drawRect(r, shade(r, [stone, mix(stone, const Color(0xFF7A5A6E), .4)]));
    final step = hw * 2 / n;
    for (var i = 0; i < n; i++) {
      s.window(
        Rect.fromCenter(
          center: Offset(r.left + step * (i + .5), r.center.dy + 3),
          width: step * .48,
          height: (b - t) * .62,
        ),
        arch: true,
      );
    }
    pour(c, roofPath(480, t + 2, hw + 4, 9), const [
      Color(0xFFD9705A),
      Color(0xFF8E3B30),
    ]);
  }
  c.drawLine(
    const Offset(480, 142),
    const Offset(480, 130),
    stroke(goldTone, 2),
  );
  // cầu Thê Húc cong đỏ rực
  final arch = Path()
    ..moveTo(560, 262)
    ..quadraticBezierTo(680, 218, 830, 254);
  for (final m in arch.computeMetrics()) {
    for (var d = 6.0; d < m.length; d += 17) {
      final p = m.getTangentForOffset(d)!.position;
      c.drawLine(p, Offset(p.dx, 278), stroke(const Color(0xFFA3211C), 3));
      c.drawLine(
        p,
        p - const Offset(0, 14),
        stroke(const Color(0xFFE5342C), 2.4),
      );
    }
  }
  c.drawPath(arch, stroke(const Color(0xFFE5342C), 6));
  c.drawPath(
    arch.shift(const Offset(0, -14)),
    stroke(const Color(0xFFFF5A48), 3),
  );
  for (final x in const [600.0, 660.0, 720.0, 780.0]) {
    s.glow(Offset(x, 228), 16);
    c.drawCircle(Offset(x, 228), 2.6, fill(const Color(0xFFFFF0B5)));
  }
  // người dân ven hồ ngước nhìn
  pour(c, svg('M0 292 Q240 280 480 292 Q720 304 960 290 L960 320 L0 320 Z'), [
    mix(s.land[2], Colors.white, .1),
    mix(s.land[2], Colors.black, .3),
  ]);
  for (final (x, h, col, dress, kid, up) in const [
    (206.0, 84.0, Color(0xFF3C78B8), false, false, false),
    (244.0, 52.0, Color(0xFFFFB627), true, true, true),
    (282.0, 80.0, Color(0xFFE0568F), true, false, false),
    (352.0, 86.0, Color(0xFF2FA37C), false, false, true),
    (394.0, 82.0, Color(0xFFF2763C), true, false, false),
    (590.0, 84.0, Color(0xFF8E5BC0), true, false, false),
    (630.0, 56.0, Color(0xFFE5533D), false, true, true),
    (668.0, 88.0, Color(0xFF4C6A8E), false, false, false),
  ]) {
    final p = s.person(
      Offset(x, 314),
      h,
      back: true,
      kid: kid,
      wear: dress ? Wear.dress : Wear.shirt,
      hair: dress ? Hair.long : Hair.short,
      top: col,
      r: up ? const Offset(24, -96) : const Offset(20, -48),
      l: const Offset(-20, -48),
    );
    if (up) s.flag(p.r + const Offset(0, 6), h * .5, h * .38, phase: x % 1);
  }
}
