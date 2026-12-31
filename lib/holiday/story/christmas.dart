import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// Giáng sinh: từ đêm Bethlehem tới sáng 25/12 ấm áp bên lò sưởi.
final christmasStory = HolidayStory([
  chapter(
    'bethlehem',
    'Đêm Bethlehem',
    'Ngôi sao sáng dẫn đường tới máng cỏ hang đá',
    _nativity,
  ),
  chapter(
    'nicholas',
    'Thánh Nicholas',
    'Vị giám mục lặng lẽ tặng quà trẻ nghèo, nguyên mẫu ông già Noel',
    _saintNicholas,
  ),
  chapter(
    'cayThong',
    'Thế kỷ 16',
    'Những cây thông Noel đầu tiên rực sáng ở nước Đức',
    _firstTree,
  ),
  chapter(
    'tuanLoc',
    'Đêm 24 tháng 12',
    'Cỗ xe tuần lộc chở đầy quà bay qua ngôi làng phủ tuyết',
    _sleigh,
  ),
  chapter(
    'moQua',
    'Sáng 25 tháng 12',
    'Cả nhà quây quần mở quà bên lò sưởi',
    _morning,
  ),
]);

void _snowfall(Stage s, int n, int seed) {
  final rnd = math.Random(seed);
  for (var i = 0; i < n; i++) {
    s.c.drawCircle(
      Offset(rnd.nextDouble() * 960, rnd.nextDouble() * 312),
      .9 + rnd.nextDouble() * 1.7,
      fill(Colors.white.thin(.55 + rnd.nextDouble() * .4)),
    );
  }
}

/// Dải tuyết mềm, xanh nhạt ở bóng.
double Function(double) _snowHill(Stage s, double y, double amp, int seed) =>
    s.hills(
      y,
      amp: amp,
      seed: seed,
      layer: 2,
      tone: s.ink(0xFF9DB2E2, 0xFFE9F1FF),
    );

void _nativity(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(110, 25, maxY: 190);
  final c = s.c;
  // ngôi sao Bethlehem
  const star = Offset(480, 66);
  halo(c, star, 170, const Color(0xFFFFE9A8), .9);
  c.drawPath(
    svg('M480 66 L440 218 L520 218 Z'),
    shade(const Rect.fromLTRB(440, 66, 520, 218), [
      const Color(0xFFFFF3C4).thin(.6),
      const Color(0xFFFFF3C4).thin(0),
    ]),
  );
  placed(c, star, () {
    c.drawPath(
      starShape(40, points: 4, inner: .1),
      fill(const Color(0xFFFFF6D0)),
    );
    placed(c, Offset.zero, rot: math.pi / 4, () {
      c.drawPath(
        starShape(22, points: 4, inner: .16),
        fill(const Color(0xFFFFE08A)),
      );
    });
    c.drawCircle(Offset.zero, 6, fill(Colors.white));
  });
  s
    ..hills(210, layer: 0, seed: 5, amp: 10)
    ..hills(232, layer: 1, seed: 11, amp: 8);
  // thị trấn xa
  for (final (x, w, h) in const [
    (700.0, 30.0, 22.0),
    (734.0, 24.0, 32.0),
    (762.0, 34.0, 20.0),
    (800.0, 26.0, 28.0),
    (830.0, 30.0, 18.0),
  ]) {
    final r = Rect.fromLTWH(x, 226 - h, w, h);
    c.drawRect(
      r,
      shade(r, [s.ink(0xFF6A6CA8, 0xFFB9B4E0), s.ink(0xFF3E447E, 0xFF8488C6)]),
    );
    c.drawArc(
      Rect.fromLTWH(x + 3, 226 - h - w * .36, w - 6, w * .72),
      math.pi,
      math.pi,
      true,
      fill(s.ink(0xFF7E80BC, 0xFFCBC7EC)),
    );
    c.drawRect(
      Rect.fromLTWH(x + w * .4, 226 - h * .7, 5, 7),
      fill(const Color(0xFFFFD98A)),
    );
  }
  s
    ..palm(const Offset(742, 246), 112, lean: .06)
    ..palm(const Offset(866, 250), 134, lean: -.1);
  // ba vua cưỡi lạc đà theo sao
  for (final (i, x) in const [116.0, 182.0, 248.0].indexed) {
    final y = 238.0 + (i == 1 ? -3 : 0);
    s.camel(Offset(x, y), .82, s.ink(0xFFC79A62, 0xFFB98A54));
    final king = s.person(
      Offset(x - 2, y - 38),
      54,
      sit: true,
      grounded: false,
      wear: Wear.robe,
      top: const [Color(0xFF8E3FA0), Color(0xFFC62F3C), Color(0xFF2F7F6A)][i],
      trim: goldTone,
      hat: Hat.crown,
      beard: i == 0 ? Colors.white : hairInk,
      skin: i == 2 ? const Color(0xFF9A6240) : skinTone,
      look: .8,
      r: const Offset(22, -52),
    );
    c.drawRect(
      Rect.fromCenter(
        center: king.r + const Offset(1, -4),
        width: 9,
        height: 8,
      ),
      fill(const Color(0xFFFFD54F)),
    );
  }
  s.hills(262, layer: 2, amp: 4, seed: 7);
  // chuồng gỗ mái rơm
  halo(c, const Offset(480, 256), 210, const Color(0xFFFFC46B), .85);
  c.drawRect(
    const Rect.fromLTRB(394, 206, 566, 296),
    shade(const Rect.fromLTRB(394, 206, 566, 296), const [
      Color(0xFF8A5A34),
      Color(0xFFD9964E),
    ]),
  );
  for (var x = 404.0; x < 566; x += 15) {
    c.drawLine(
      Offset(x, 206),
      Offset(x, 296),
      stroke(const Color(0xFF5E3B20).thin(.5), 1.6),
    );
  }
  final post = stroke(const Color(0xFF6B4527), 8);
  for (final x in const [388.0, 572.0]) {
    c.drawLine(Offset(x, 206), Offset(x, 300), post);
  }
  pour(
    c,
    svg('M352 214 L480 148 L608 214 L598 224 L480 168 L362 224 Z'),
    const [Color(0xFFFFDF94), Color(0xFFC08A3A)],
  );
  for (var i = 0; i < 30; i++) {
    final f = i / 29 * 2 - 1;
    final y = 150 + 62 * f.abs();
    c.drawLine(
      Offset(480 + f * 124, y),
      Offset(480 + f * 134, y + 14),
      stroke(const Color(0xFF8E6224).thin(.7), 1.2),
    );
  }
  // máng cỏ
  c.drawPath(
    svg('M456 300 L468 276 M504 300 L492 276'),
    stroke(const Color(0xFF6B4527), 5),
  );
  pour(c, svg('M448 262 L512 262 L502 284 L458 284 Z'), const [
    Color(0xFFB97F48),
    Color(0xFF7A4E2A),
  ]);
  for (var i = 0; i < 22; i++) {
    c.drawLine(
      Offset(452 + i * 2.7, 264),
      Offset(446 + i * 3.2, 253 + (i * 7 % 6)),
      stroke(const Color(0xFFFFDF82), 1.8),
    );
  }
  halo(c, const Offset(480, 250), 42, const Color(0xFFFFF6D0), .95);
  c.drawOval(const Rect.fromLTRB(462, 244, 504, 262), fill(Colors.white));
  c.drawCircle(const Offset(466, 250), 7, fill(skinTone));
  c.drawPath(
    svg('M463 250 Q464.5 251.6 466 250 M468 250 Q469 251.6 470 250'),
    stroke(hairInk, .9),
  );
  // Mẹ Maria và thánh Giuse
  s
    ..person(
      const Offset(430, 306),
      86,
      wear: Wear.robe,
      top: const Color(0xFF4C86D0),
      trim: Colors.white,
      hat: Hat.scarf,
      hatColor: const Color(0xFF7FB0EC),
      calm: true,
      look: .7,
      l: const Offset(4, -58),
      r: const Offset(9, -58),
    )
    ..person(
      const Offset(536, 306),
      92,
      wear: Wear.robe,
      top: const Color(0xFF9A6238),
      trim: const Color(0xFFE9CB94),
      hair: Hair.long,
      hairColor: const Color(0xFF5A3A24),
      beard: const Color(0xFF5A3A24),
      calm: true,
      look: -.7,
      l: const Offset(-9, -56),
      r: const Offset(18, -58),
    );
  c.drawPath(
    svg('M553 306 L553 226 Q553 216 561 217 Q567 220 563 226'),
    stroke(const Color(0xFF7A4E2A), 3),
  );
  // mục đồng và đàn chiên
  s.person(
    const Offset(648, 308),
    84,
    wear: Wear.tunic,
    top: const Color(0xFFB98A54),
    bottom: const Color(0xFF7A5A3C),
    trim: const Color(0xFF7A3B24),
    hat: Hat.scarf,
    hatColor: const Color(0xFFD9C09A),
    skin: skinTan,
    look: -.7,
    calm: true,
    l: const Offset(-4, -54),
    r: const Offset(4, -54),
  );
  s
    ..sheep(const Offset(604, 312), 1, left: true)
    ..sheep(const Offset(704, 308), 1.1, left: true)
    ..sheep(const Offset(752, 314), .9, left: true)
    ..sheep(const Offset(362, 314), .95)
    ..sheep(const Offset(312, 308), .85);
}

void _saintNicholas(Stage s) {
  s
    ..sky(Sky.night)
    ..moon(const Offset(746, 78), 34)
    ..stars(64, 6)
    ..peaks(226, 90, seed: 33, snow: true);
  final c = s.c;
  // phố nhỏ mái ngói phủ tuyết
  void home(double x, double w, double h, Color wall, {bool door = true}) {
    final rise = w * (door ? .55 : .4);
    final r = Rect.fromLTWH(x, 276 - h, w, h);
    final w0 = s.dark ? mix(wall, const Color(0xFF2A2F66), .34) : wall;
    c.drawRect(
      r,
      shade(r, [mix(w0, Colors.white, .12), mix(w0, Colors.black, .2)]),
    );
    final roof = svg(
      'M${x - 9} ${r.top + 3} L${x + w / 2} ${r.top - rise} '
      'L${x + w + 9} ${r.top + 3} Z',
    );
    pour(c, roof, const [Color(0xFFB9593F), Color(0xFF7A332C)]);
    pour(
      c,
      svg(
        'M${x - 9} ${r.top + 3} L${x + w / 2} ${r.top - rise - 5} '
        'L${x + w + 9} ${r.top + 3} Q${x + w * .84} ${r.top - 12} ${x + w * .74} '
        '${r.top - 11} Q${x + w * .62} ${r.top - 24} ${x + w / 2} ${r.top - 18} '
        'Q${x + w * .36} ${r.top - 26} ${x + w * .26} ${r.top - 10} '
        'Q${x + w * .14} ${r.top - 14} ${x - 9} ${r.top + 3} Z',
      ),
      const [Colors.white, Color(0xFFD3DFF8)],
    );
    if (door) {
      final d = Rect.fromLTRB(x + w * .16, 276 - 44, x + w * .42, 276);
      c.drawRRect(
        RRect.fromRectAndCorners(
          d,
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
        ),
        shade(d, const [Color(0xFF9A5F34), Color(0xFF5E3820)]),
      );
      s.window(Rect.fromLTWH(x + w * .58, 276 - 42, w * .24, 26), arch: true);
    }
    if (door && h > 74) {
      s.window(Rect.fromLTWH(x + w * .2, r.top + 14, w * .2, 22), arch: true);
      s.window(Rect.fromLTWH(x + w * .6, r.top + 14, w * .2, 22), arch: true);
    }
  }

  home(82, 88, 92, const Color(0xFFE9C79A));
  home(184, 78, 70, const Color(0xFFD9A58C));
  home(706, 84, 78, const Color(0xFFC9B0D8));
  home(804, 92, 96, const Color(0xFFE9B98A));
  // ngôi nhà lớn mở cửa sổ: ba chị em ngủ say, tất treo bên lò
  home(420, 224, 128, const Color(0xFFF2D7A8), door: false);
  const win = Rect.fromLTRB(446, 178, 566, 252);
  halo(c, win.center, 110, const Color(0xFFFFC46B), .8);
  c.drawRect(win, shade(win, const [Color(0xFFFFE9B0), Color(0xFFF2A860)]));
  inside(c, Path()..addRect(win), () {
    // giường + chăn
    c.drawRect(
      const Rect.fromLTRB(446, 226, 566, 254),
      fill(const Color(0xFF9A5F34)),
    );
    for (final (i, x) in const [466.0, 502.0, 538.0].indexed) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 220), width: 32, height: 17),
        fill(Colors.white),
      );
      const locks = [Color(0xFF8A4E2A), Color(0xFFE0B66A), Color(0xFF3A2620)];
      c.drawCircle(Offset(x, 214), 9.6, fill(locks[i]));
      c.drawCircle(Offset(x, 217), 8.4, fill(const Color(0xFFF9D9BC)));
      c.drawArc(
        Rect.fromCircle(center: Offset(x, 214.5), radius: 9),
        math.pi,
        math.pi,
        true,
        fill(locks[i]),
      );
      c.drawPath(
        svg(
          'M${x - 5} 218 Q${x - 3} 220 ${x - 1} 218 M${x + 1} 218 Q${x + 3} 220 ${x + 5} 218',
        ),
        stroke(hairInk, 1),
      );
    }
    pour(c, svg('M446 230 Q506 220 566 230 L566 256 L446 256 Z'), const [
      Color(0xFF7FA8E0),
      Color(0xFF4C70B8),
    ]);
    for (var x = 454.0; x < 566; x += 16) {
      c.drawCircle(Offset(x, 240), 2.4, fill(Colors.white.thin(.8)));
    }
    c.drawLine(
      const Offset(446, 188),
      const Offset(566, 188),
      stroke(const Color(0xFF8A5A34), 2),
    );
    for (final (x, col) in const [
      (472.0, Color(0xFFE5342C)),
      (506.0, Color(0xFF2F9A5E)),
      (540.0, Color(0xFFE5342C)),
    ]) {
      c.drawPath(
        svg(
          'M${x - 4} 188 L${x + 4} 188 L${x + 4} 200 L${x + 10} 204 Q${x + 10} 209 ${x + 3} 208 L${x - 4} 204 Z',
        ),
        fill(col),
      );
      c.drawRect(Rect.fromLTRB(x - 5, 187, x + 5, 191), fill(Colors.white));
    }
  });
  c.drawRect(win, stroke(const Color(0xFF7A4A28), 4.6));
  for (final left in const [true, false]) {
    final r = left
        ? const Rect.fromLTRB(422, 176, 444, 254)
        : const Rect.fromLTRB(568, 176, 590, 254);
    c.drawRect(r, shade(r, const [Color(0xFF4F9A74), Color(0xFF2E6A4E)]));
    for (var y = 184.0; y < 250; y += 8) {
      c.drawLine(
        Offset(r.left + 3, y),
        Offset(r.right - 3, y),
        stroke(const Color(0xFF1F4E38).thin(.6), 1.6),
      );
    }
  }
  c.drawRRect(
    RRect.fromLTRBR(440, 252, 572, 259, const Radius.circular(3)),
    fill(Colors.white),
  );
  s.pine(const Offset(676, 284), 104, snow: true);
  s.pine(const Offset(296, 280), 92, snow: true);
  _snowHill(s, 280, 4, 9);
  // thánh Nicholas đặt túi vàng lên bệ cửa
  halo(c, const Offset(382, 232), 90, const Color(0xFFFFE9A8), .7);
  final n = s.person(
    const Offset(384, 312),
    112,
    wear: Wear.robe,
    top: const Color(0xFFC62F3C),
    trim: goldTone,
    hat: Hat.mitre,
    beard: Colors.white,
    hairColor: Colors.white,
    look: .7,
    l: const Offset(-24, -54),
    r: const Offset(34, -62),
  );
  // gậy giám mục
  c.drawPath(
    svg(
      'M${n.l.dx} 312 L${n.l.dx} ${n.l.dy - 50} C${n.l.dx} ${n.l.dy - 76} '
      '${n.l.dx - 26} ${n.l.dy - 74} ${n.l.dx - 24} ${n.l.dy - 58} '
      'C${n.l.dx - 22} ${n.l.dy - 48} ${n.l.dx - 10} ${n.l.dy - 52} '
      '${n.l.dx - 13} ${n.l.dy - 60}',
    ),
    stroke(goldTone, 4),
  );
  c.drawCircle(n.l, 3.6, fill(skinTone));
  placed(c, const Offset(436, 250), () {
    halo(c, const Offset(0, -8), 30, const Color(0xFFFFE08A), .95);
    pour(
      c,
      svg(
        'M-5 -17 C-14 -10 -15 0 -8 2 L8 2 C15 0 14 -10 5 -17 L8 -23 L-8 -23 Z',
      ),
      const [Color(0xFFD9A25C), Color(0xFF8A5A2C)],
    );
    c.drawLine(
      const Offset(-6, -17),
      const Offset(6, -17),
      stroke(const Color(0xFFE5342C), 2.4),
    );
    for (final o in const [Offset(-11, 0), Offset(12, 0), Offset(17, 1)]) {
      c.drawOval(
        Rect.fromCenter(center: o, width: 9, height: 5),
        fill(const Color(0xFFFFD54F)),
      );
    }
  });
  // dấu chân trên tuyết
  for (var i = 0; i < 9; i++) {
    c.drawOval(
      Rect.fromCenter(
        center: Offset(352 - i * 20.0, 311 - i * 1.4 + (i.isEven ? 3 : -2)),
        width: 9,
        height: 4,
      ),
      fill(const Color(0xFF6F86C4).thin(.55)),
    );
  }
  _snowfall(s, 110, 41);
}

/// Cây thông treo táo đỏ, hạt sao, nến thật.
void _candleTree(Stage s, Offset p, double h) {
  final c = s.c;
  halo(c, p - Offset(0, h * .5), h * .75, const Color(0xFFFFD98A), .65);
  s.pine(p, h, leaf: const Color(0xFF237A4C));
  final rnd = math.Random(24);
  for (var row = 0; row < 7; row++) {
    final f = row / 6;
    final y = p.dy - h * (.13 + .7 * f);
    final half = h * (.235 * (1 - f) + .02);
    final n = math.max(1, 6 - row);
    for (var i = 0; i < n; i++) {
      final x =
          p.dx +
          (n == 1 ? 0 : (i / (n - 1) * 2 - 1) * half) +
          rnd.nextDouble() * 4 -
          2;
      final kind = (row + i) % 3;
      if (kind == 0) {
        s.candle(Offset(x, y), h * .042);
      } else {
        paintBauble(
          c,
          Offset(x, y),
          h * .021,
          kind == 1
              ? const Color(0xFFE5342C)
              : const [
                  Color(0xFFFFC93C),
                  Color(0xFF6FC1F0),
                  Color(0xFFFF8FB8),
                ][(row + i) % 3],
        );
      }
    }
  }
  final top = p - Offset(0, h * 1.02);
  halo(c, top, h * .16, const Color(0xFFFFF0B0), .95);
  placed(
    c,
    top,
    () => c.drawPath(
      starShape(h * .058, inner: .45),
      fill(const Color(0xFFFFE066)),
    ),
  );
}

void _firstTree(Stage s) {
  s
    ..sky(Sky.dusk)
    ..stars(56, 16, maxY: 140)
    ..peaks(218, 96, seed: 12, snow: true);
  final c = s.c;
  // nhà gỗ khung chéo kiểu Đức
  void timber(double x, double w, double h, Color wall) {
    final r = Rect.fromLTWH(x, 268 - h, w, h);
    final w0 = s.dark ? mix(wall, const Color(0xFF4A3F78), .28) : wall;
    c.drawRect(
      r,
      shade(r, [mix(w0, Colors.white, .2), mix(w0, Colors.black, .1)]),
    );
    final wood = stroke(const Color(0xFF6B3E24), 4);
    c.drawRect(r, wood);
    c.drawLine(Offset(x, r.center.dy), Offset(x + w, r.center.dy), wood);
    for (final f in const [.34, .66]) {
      c.drawLine(Offset(x + w * f, r.top), Offset(x + w * f, r.bottom), wood);
    }
    c.drawPath(
      svg(
        'M$x ${r.center.dy} L${x + w * .34} ${r.bottom} M${x + w} ${r.center.dy} '
        'L${x + w * .66} ${r.bottom} M$x ${r.center.dy} L${x + w * .34} ${r.top} '
        'M${x + w} ${r.center.dy} L${x + w * .66} ${r.top}',
      ),
      stroke(const Color(0xFF6B3E24), 2.6),
    );
    final gable = svg(
      'M${x - 10} ${r.top + 2} L${x + w / 2} ${r.top - w * .68} L${x + w + 10} ${r.top + 2} Z',
    );
    pour(c, gable, [mix(w0, Colors.white, .25), w0]);
    c.drawPath(
      svg('M${x + w / 2} ${r.top - w * .6} L${x + w / 2} ${r.top}'),
      wood,
    );
    s.window(
      Rect.fromCenter(
        center: Offset(x + w / 2, r.top - w * .22),
        width: 14,
        height: 18,
      ),
    );
    c.drawPath(
      svg(
        'M${x - 13} ${r.top + 5} L${x + w / 2} ${r.top - w * .72} L${x + w + 13} ${r.top + 5}',
      ),
      stroke(const Color(0xFF8E3F30), 11),
    );
    c.drawPath(
      svg(
        'M${x - 15} ${r.top + 1} L${x + w / 2} ${r.top - w * .78} L${x + w + 15} ${r.top + 1}',
      ),
      stroke(Colors.white, 7),
    );
    s.window(
      Rect.fromCenter(
        center: Offset(x + w / 2, r.top + h * .25),
        width: w * .22,
        height: h * .28,
      ),
    );
    final d = Rect.fromLTRB(x + w * .39, 268 - h * .4, x + w * .61, 268);
    c.drawRect(d, shade(d, const [Color(0xFFB5432F), Color(0xFF7A271E)]));
    c.drawCircle(
      d.center - Offset(0, h * .06),
      6.6,
      stroke(const Color(0xFF3F9A5E), 3.4),
    );
    c.drawCircle(
      d.center - Offset(0, h * .06 - 6),
      2,
      fill(const Color(0xFFE5342C)),
    );
  }

  timber(92, 92, 86, const Color(0xFFFFF0D0));
  timber(206, 88, 74, const Color(0xFFF7D79A));
  timber(668, 88, 76, const Color(0xFFF2C6A8));
  timber(776, 94, 88, const Color(0xFFFFEBC8));
  s
    ..bunting(
      const Offset(296, 176),
      const Offset(420, 134),
      sag: 14,
      size: 9,
      colors: const [Color(0xFFE5342C), Color(0xFF3F9A5E), Color(0xFFFFD54F)],
    )
    ..bunting(
      const Offset(540, 134),
      const Offset(664, 176),
      sag: 14,
      size: 9,
      colors: const [Color(0xFFE5342C), Color(0xFF3F9A5E), Color(0xFFFFD54F)],
    );
  _snowHill(s, 268, 3, 4);
  halo(c, const Offset(480, 300), 200, const Color(0xFFFFD98A), .55);
  _candleTree(s, const Offset(480, 300), 236);
  // gốc thông: chậu gỗ, quà bọc vải
  pour(c, svg('M452 288 L508 288 L502 310 L458 310 Z'), const [
    Color(0xFFB97F48),
    Color(0xFF6B4527),
  ]);
  c.drawLine(
    const Offset(454, 295),
    const Offset(506, 295),
    stroke(goldTone, 2.4),
  );
  for (final (x, w, col, rib) in const [
    (426.0, 24.0, Color(0xFFE5533D), Color(0xFFFFE08A)),
    (530.0, 28.0, Color(0xFF3F86C9), Color(0xFFFFFFFF)),
    (560.0, 20.0, Color(0xFF8E5BC0), Color(0xFFFFD54F)),
  ]) {
    giftBox(c, Rect.fromLTWH(x - w / 2, 312 - w * .8, w, w * .8), col, rib);
  }
  // dân làng nắm tay quanh cây hát thánh ca
  const folk = [
    (
      252.0,
      92.0,
      Color(0xFF7A4FA3),
      Wear.robe,
      Hat.scarf,
      Color(0xFFE9C4F0),
      false,
    ),
    (
      302.0,
      60.0,
      Color(0xFFE5533D),
      Wear.dress,
      Hat.scarf,
      Color(0xFFFFFFFF),
      true,
    ),
    (
      348.0,
      96.0,
      Color(0xFF3F7F6C),
      Wear.tunic,
      Hat.cap,
      Color(0xFF7A3B24),
      false,
    ),
    (
      396.0,
      58.0,
      Color(0xFFFFB627),
      Wear.shirt,
      Hat.cap,
      Color(0xFF3F7F6C),
      true,
    ),
    (
      606.0,
      58.0,
      Color(0xFF3F86C9),
      Wear.dress,
      Hat.scarf,
      Color(0xFFFFE08A),
      true,
    ),
    (
      652.0,
      92.0,
      Color(0xFFC94F6D),
      Wear.robe,
      Hat.scarf,
      Color(0xFFFFF0DC),
      false,
    ),
    (
      704.0,
      98.0,
      Color(0xFF8A5A3C),
      Wear.tunic,
      Hat.cap,
      Color(0xFF2F4A6E),
      false,
    ),
  ];
  for (final (x, h, col, wear, hat, tint, kid) in folk) {
    final left = x < 480;
    s.person(
      Offset(x, 312),
      h,
      kid: kid,
      wear: wear,
      top: col,
      bottom: const Color(0xFF4A3B34),
      trim: const Color(0xFFFFF0C4),
      hat: hat,
      hatColor: tint,
      hairColor: const Color(0xFF8A5230),
      skin: const Color(0xFFF9D9BC),
      look: left ? .6 : -.6,
      l: Offset(kid ? -22 : -26, kid ? -60 : -56),
      r: Offset(kid ? 22 : 26, kid ? -60 : -56),
    );
  }
  _snowfall(s, 100, 16);
}

void _sleigh(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(80, 24, maxY: 190)
    ..moon(const Offset(330, 104), 66)
    ..peaks(236, 104, seed: 25, snow: true);
  final c = s.c;
  final far = _snowHill(s, 236, 9, 3);
  for (var i = 0; i < 13; i++) {
    final x = 60.0 + i * 70 + (i * 19 % 24);
    s.pine(Offset(x, far(x) + 6), 48 + (i * 13 % 26).toDouble(), snow: true);
  }
  // làng nhỏ sáng đèn, nhà thờ tháp nhọn
  void church(Offset p) {
    final body = Rect.fromLTRB(p.dx - 8, p.dy - 42, p.dx + 62, p.dy);
    c.drawRect(
      body,
      shade(body, [
        s.ink(0xFFC9B9C8, 0xFFFFF3E2),
        s.ink(0xFF8A7F9E, 0xFFE0CDC0),
      ]),
    );
    c.drawPath(
      svg(
        'M${p.dx - 12} ${p.dy - 40} L${p.dx + 6} ${p.dy - 66} L${p.dx + 52} ${p.dy - 66} L${p.dx + 68} ${p.dy - 40} Z',
      ),
      fill(Colors.white),
    );
    final tower = Rect.fromLTRB(p.dx - 24, p.dy - 74, p.dx + 4, p.dy);
    c.drawRect(
      tower,
      shade(tower, [
        s.ink(0xFFD9CBD6, 0xFFFFFFFF),
        s.ink(0xFF9A8FAE, 0xFFE6D6CC),
      ]),
    );
    pour(
      c,
      svg(
        'M${p.dx - 28} ${p.dy - 73} L${p.dx - 10} ${p.dy - 124} L${p.dx + 8} ${p.dy - 73} Z',
      ),
      const [Color(0xFF7FA0C8), Color(0xFF45608E)],
    );
    c.drawPath(
      svg(
        'M${p.dx - 10} ${p.dy - 124} L${p.dx - 10} ${p.dy - 136} M${p.dx - 14} ${p.dy - 131} L${p.dx - 6} ${p.dy - 131}',
      ),
      stroke(goldTone, 2),
    );
    s.window(
      Rect.fromCenter(center: p + const Offset(-10, -52), width: 9, height: 15),
      arch: true,
    );
    s.window(
      Rect.fromCenter(
        center: p + const Offset(-10, -13),
        width: 13,
        height: 26,
      ),
      arch: true,
    );
    for (final x in const [16.0, 34.0, 51.0]) {
      s.window(
        Rect.fromCenter(center: p + Offset(x, -20), width: 9, height: 20),
        arch: true,
      );
    }
  }

  _snowHill(s, 256, 5, 8);
  church(const Offset(596, 276));
  for (final (x, w, h, roof) in const [
    (138.0, 78.0, 40.0, Color(0xFFB5432F)),
    (252.0, 70.0, 36.0, Color(0xFF3F7F9A)),
    (356.0, 82.0, 42.0, Color(0xFFB5432F)),
    (474.0, 68.0, 36.0, Color(0xFF8E5BA0)),
    (704.0, 76.0, 40.0, Color(0xFFB5432F)),
    (804.0, 70.0, 38.0, Color(0xFF3F7F9A)),
  ]) {
    s.house(
      Rect.fromLTWH(x, 284 - h, w, h),
      roof: roof,
      snow: true,
      chimney: true,
    );
  }
  _snowHill(s, 292, 5, 14);
  s
    ..pine(const Offset(104, 312), 78, snow: true)
    ..pine(const Offset(872, 312), 86, snow: true);
  _candleTree(s, const Offset(454, 312), 74);
  // hai em nhỏ đắp người tuyết, ngước nhìn trời
  placed(c, const Offset(556, 314), () {
    s.shadow(Offset.zero, 44);
    for (final (y, r) in const [(-14.0, 16.0), (-37.0, 11.5), (-55.0, 8.5)]) {
      final o = Offset(0, y);
      c.drawCircle(
        o,
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.3, -.4),
            colors: [Colors.white, Color(0xFFC4D3F2)],
          ).createShader(Rect.fromCircle(center: o, radius: r)),
      );
    }
    c.drawPath(svg('M0 -55 L13 -52 L0 -52 Z'), fill(const Color(0xFFFF8A3D)));
    for (final x in const [-3.0, 3.0]) {
      c.drawCircle(Offset(x, -57.5), 1.2, fill(hairInk));
    }
    c.drawPath(
      svg('M-9 -47 Q0 -43 9 -47 M6 -46 L9 -34'),
      stroke(const Color(0xFFE5342C), 4),
    );
    c.drawRect(
      const Rect.fromLTRB(-10, -65, 10, -62),
      fill(const Color(0xFF2A3048)),
    );
    c.drawRect(
      const Rect.fromLTRB(-6.5, -76, 6.5, -63),
      fill(const Color(0xFF2A3048)),
    );
    c.drawPath(
      svg('M-11 -38 L-26 -48 M11 -38 L26 -48'),
      stroke(const Color(0xFF7A4E2A), 2),
    );
  });
  s
    ..person(
      const Offset(516, 316),
      50,
      kid: true,
      hat: Hat.santa,
      top: const Color(0xFF2FA08C),
      look: .5,
      l: const Offset(-22, -94),
    )
    ..person(
      const Offset(602, 316),
      48,
      kid: true,
      hat: Hat.scarf,
      hatColor: const Color(0xFFFF8FB8),
      top: const Color(0xFFE0568F),
      look: -.5,
      r: const Offset(22, -94),
    );
  // xe tuần lộc: vệt sao, dây cương, 4 con
  c.save();
  c.translate(-22, 12);
  final path = Path()
    ..moveTo(150, 214)
    ..cubicTo(260, 200, 330, 150, 420, 132);
  c.drawPath(
    path,
    stroke(const Color(0xFFFFE08A).thin(.55), 16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
  );
  for (final m in path.computeMetrics()) {
    for (var i = 0; i < 26; i++) {
      final f = i / 26;
      twinkle(
        c,
        m.getTangentForOffset(m.length * f)!.position +
            Offset((i * 29 % 20) - 10.0, (i * 47 % 26) - 13.0),
        1.8 + 2.8 * f,
        i.isEven ? const Color(0xFFFFE08A) : Colors.white,
        .35 + .6 * f,
      );
    }
  }
  const team = [
    Offset(560, 126),
    Offset(630, 112),
    Offset(700, 98),
    Offset(770, 84),
  ];
  c.drawPath(
    svg('M474 122 Q560 112 780 48 M474 130 Q600 122 780 58'),
    stroke(const Color(0xFFD7263D), 1.8),
  );
  for (final (i, p) in team.indexed) {
    placed(c, p, rot: -.17, () => s.reindeer(Offset.zero, .92, red: i == 3));
  }
  placed(c, const Offset(436, 134), rot: -.12, () {
    // bao quà
    pour(
      c,
      svg('M-52 -14 C-66 -44 -46 -64 -30 -62 C-10 -62 -6 -36 -14 -12 Z'),
      const [Color(0xFFD9A25C), Color(0xFF8A5A2C)],
    );
    giftBox(
      c,
      const Rect.fromLTRB(-50, -74, -34, -61),
      const Color(0xFF3F9A5E),
      const Color(0xFFFFE08A),
    );
    giftBox(
      c,
      const Rect.fromLTRB(-31, -76, -18, -64),
      const Color(0xFF3F86C9),
      Colors.white,
    );
    final p = s.person(
      const Offset(6, 2),
      80,
      wear: Wear.tunic,
      sit: true,
      grounded: false,
      top: const Color(0xFFD7263D),
      bottom: const Color(0xFFD7263D),
      trim: Colors.white,
      hat: Hat.santa,
      beard: Colors.white,
      hairColor: Colors.white,
      look: .5,
      l: const Offset(-24, -98),
      r: const Offset(28, -60),
    );
    c.drawLine(
      p.r,
      const Offset(46, -14),
      stroke(const Color(0xFF7A3B24), 1.6),
    );
    pour(
      c,
      svg(
        'M-62 -34 C-54 -34 -54 -18 -40 -16 L20 -16 C32 -16 34 -34 44 -36 '
        'C54 -36 54 -24 46 -22 C44 0 36 10 22 10 L-36 10 C-54 10 -58 -10 -62 -34 Z',
      ),
      const [Color(0xFFF0524F), Color(0xFFC01F30), Color(0xFF7E1220)],
    );
    c.drawPath(
      svg('M-58 -20 C-50 -4 -44 -4 -34 -4 L24 -4 C36 -4 40 -14 44 -26'),
      stroke(goldTone, 2.4),
    );
    c.drawPath(
      svg('M-62 22 L36 22 C52 22 58 12 54 2 M-34 10 L-36 22 M20 10 L22 22'),
      stroke(goldTone, 3.4),
    );
  });
  c.restore();
  _snowfall(s, 120, 24);
}

void _morning(Stage s) {
  s.room(
    const Color(0xFFF7D9B0),
    const Color(0xFFB5764A),
    stripe: const Color(0xFFF0BE94),
  );
  final c = s.c;
  // cửa sổ tuyết trắng ngoài trời
  const win = Rect.fromLTRB(178, 70, 288, 170);
  inside(c, Path()..addRect(win), () {
    s.sky(Sky.day, horizon: 170);
    s.peaks(156, 46, seed: 4, snow: true);
    s
      ..hills(156, layer: 2, amp: 4, seed: 2, tone: const Color(0xFFEFF5FF))
      ..pine(const Offset(206, 168), 48, snow: true)
      ..pine(const Offset(262, 170), 58, snow: true);
  });
  s.mood = Sky.night;
  c.drawRect(win, stroke(Colors.white, 6));
  c.drawLine(win.topCenter, win.bottomCenter, stroke(Colors.white, 3.6));
  c.drawLine(win.centerLeft, win.centerRight, stroke(Colors.white, 3.6));
  for (final d in const [-1.0, 1.0]) {
    pour(
      c,
      svg(
        'M${233 + d * 16} 60 L${233 + d * 74} 60 L${233 + d * 70} 186 '
        'Q${233 + d * 52} 150 ${233 + d * 16} 60 Z',
      ),
      const [Color(0xFFE5533D), Color(0xFFA82A2A)],
    );
  }
  c.drawLine(const Offset(150, 60), const Offset(316, 60), stroke(goldTone, 4));
  // lò sưởi gạch
  halo(c, const Offset(480, 236), 240, const Color(0xFFFFA347), .6);
  const mantel = Rect.fromLTRB(378, 130, 582, 282);
  c.drawRect(
    mantel,
    shade(mantel, const [Color(0xFFCF6F52), Color(0xFF8E3F34)]),
  );
  for (var y = 138.0; y < 282; y += 12) {
    c.drawLine(
      Offset(378, y),
      Offset(582, y),
      stroke(const Color(0xFFFFD9BC).thin(.4), 1.2),
    );
    final odd = ((y - 138) / 12).round().isOdd;
    for (var x = 378.0 + (odd ? 14 : 0); x < 582; x += 28) {
      c.drawLine(
        Offset(x, y),
        Offset(x, y + 12),
        stroke(const Color(0xFFFFD9BC).thin(.4), 1.2),
      );
    }
  }
  pour(c, svg('M412 282 L412 206 Q480 160 548 206 L548 282 Z'), const [
    Color(0xFF2A1A1C),
    Color(0xFF6E2A1C),
  ]);
  for (final (x, y, rot) in const [
    (456.0, 276.0, .1),
    (504.0, 276.0, -.12),
    (480.0, 268.0, .04),
  ]) {
    placed(c, Offset(x, y), rot: rot, () {
      c.drawRRect(
        RRect.fromLTRBR(-30, -6, 30, 6, const Radius.circular(6)),
        fill(const Color(0xFF7A4A28)),
      );
      c.drawCircle(const Offset(28, 0), 5, fill(const Color(0xFFD9A25C)));
    });
  }
  s
    ..flame(const Offset(456, 270), 13, 38)
    ..flame(const Offset(506, 270), 13, 34)
    ..flame(const Offset(480, 270), 19, 56);
  c.drawRect(
    const Rect.fromLTRB(362, 118, 598, 132),
    shade(const Rect.fromLTRB(362, 118, 598, 132), const [
      Color(0xFFD9965A),
      Color(0xFF8A5230),
    ]),
  );
  // vòng lá, nến, tất treo
  for (var i = 0; i <= 24; i++) {
    final x = 368 + i * 9.3;
    final y = 132 + 8 * math.sin(i / 24 * math.pi * 3).abs();
    c.drawCircle(
      Offset(x, y),
      6,
      fill(i.isEven ? const Color(0xFF2F8A55) : const Color(0xFF3FA068)),
    );
    if (i % 4 == 2) {
      c.drawCircle(Offset(x, y + 1), 3, fill(const Color(0xFFE5342C)));
    }
  }
  for (final (x, col) in const [
    (404.0, Color(0xFFE5342C)),
    (442.0, Color(0xFF3F9A5E)),
    (518.0, Color(0xFFE5342C)),
    (556.0, Color(0xFF3F86C9)),
  ]) {
    pour(
      c,
      svg(
        'M${x - 7} 142 L${x + 7} 142 L${x + 7} 166 L${x + 19} 173 Q${x + 20} 184 ${x + 8} 182 L${x - 7} 175 Z',
      ),
      [mix(col, Colors.white, .2), col],
    );
    c.drawRRect(
      RRect.fromLTRBR(x - 9, 138, x + 9, 147, const Radius.circular(4)),
      fill(Colors.white),
    );
  }
  s
    ..candle(const Offset(386, 118), 18)
    ..candle(const Offset(574, 118), 18);
  placed(c, const Offset(480, 88), () {
    for (var i = 0; i < 20; i++) {
      final a = i * math.pi / 10;
      c.drawCircle(
        polar(a, 24),
        7,
        fill(i.isEven ? const Color(0xFF2F8A55) : const Color(0xFF4FB07A)),
      );
    }
    for (var i = 0; i < 6; i++) {
      c.drawCircle(
        polar(i * math.pi / 3 + .3, 24),
        3,
        fill(const Color(0xFFE5342C)),
      );
    }
    ribbonBow(c, const Offset(0, 24), const Color(0xFFE5342C), 13);
  });
  s.rug(const Offset(480, 306), 520, const Color(0xFFB5384A));
  // cây thông + quà
  _candleTree(s, const Offset(706, 288), 212);
  pour(c, svg('M684 276 L728 276 L722 298 L690 298 Z'), const [
    Color(0xFFE5533D),
    Color(0xFF9A2A2A),
  ]);
  for (final (x, w, h, col, rib, dots) in const [
    (642.0, 34.0, 26.0, Color(0xFF3F86C9), Color(0xFFFFFFFF), true),
    (764.0, 40.0, 30.0, Color(0xFF8E5BC0), Color(0xFFFFD54F), false),
    (802.0, 26.0, 38.0, Color(0xFFE5342C), Color(0xFFFFE9A8), true),
    (734.0, 26.0, 20.0, Color(0xFF3F9A5E), Color(0xFFFF8FB8), false),
  ]) {
    giftBox(c, Rect.fromLTWH(x - w / 2, 308 - h, w, h), col, rib, dots: dots);
  }
  // gia đình: ông bà, bố mẹ, các con
  s
    ..person(
      const Offset(300, 312),
      104,
      top: const Color(0xFF2F7F5A),
      bottom: const Color(0xFF3B4460),
      hat: Hat.santa,
      look: .5,
      l: const Offset(-16, -44),
      r: const Offset(28, -58),
    )
    ..person(
      const Offset(356, 314),
      98,
      wear: Wear.dress,
      top: const Color(0xFFD7263D),
      trim: Colors.white,
      hair: Hair.long,
      look: .3,
      l: const Offset(-24, -56),
      r: const Offset(16, -48),
    );
  final girl = s.person(
    const Offset(430, 316),
    72,
    kid: true,
    sit: true,
    hair: Hair.tails,
    top: const Color(0xFFFFB627),
    look: .4,
    l: const Offset(-22, -72),
    r: const Offset(22, -72),
  );
  // hộp quà mở, sao bay ra
  halo(c, const Offset(486, 292), 48, const Color(0xFFFFE9A8), .9);
  giftBox(
    c,
    const Rect.fromLTRB(466, 292, 506, 316),
    const Color(0xFFE0568F),
    const Color(0xFFFFE08A),
  );
  s.twinkleRing(const Offset(486, 266), 28, n: 9);
  c.drawCircle(girl.r, 2.6, fill(skinTone));
  s
    ..person(
      const Offset(544, 316),
      74,
      kid: true,
      sit: true,
      hat: Hat.santa,
      top: const Color(0xFF3F86C9),
      look: -.5,
      l: const Offset(-26, -58),
      r: const Offset(22, -88),
    )
    ..puppy(const Offset(602, 316), 1.15, left: true);
  // ông ngồi ghế bành đọc truyện
  placed(c, const Offset(196, 314), () {
    s.shadow(Offset.zero, 110);
    pour(
      c,
      svg('M-44 -8 C-52 -60 -40 -104 0 -106 C40 -104 52 -60 44 -8 Z'),
      const [Color(0xFF5E9A8C), Color(0xFF2F5E58)],
    );
    pour(c, svg('M-52 -46 C-52 -58 -34 -58 -32 -46 L-30 -4 L-50 -4 Z'), const [
      Color(0xFF7FB8AA),
      Color(0xFF3B7068),
    ]);
    pour(c, svg('M52 -46 C52 -58 34 -58 32 -46 L30 -4 L50 -4 Z'), const [
      Color(0xFF7FB8AA),
      Color(0xFF3B7068),
    ]);
  });
  final gran = s.person(
    const Offset(196, 304),
    98,
    sit: true,
    grounded: false,
    top: const Color(0xFFB5673C),
    bottom: const Color(0xFF4A3F55),
    beard: Colors.white,
    hairColor: Colors.white,
    look: .3,
    l: const Offset(-9, -50),
    r: const Offset(9, -50),
  );
  s.book(
    Offset.lerp(gran.l, gran.r, .5)! - const Offset(0, 3),
    26,
    cover: const Color(0xFF2F6FA8),
  );
}
