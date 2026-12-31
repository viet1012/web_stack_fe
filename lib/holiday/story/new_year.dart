import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// Tết dương lịch: từ buổi làm việc cuối năm tới bình minh ngày 1/1.
final newYearStory = HolidayStory([
  chapter(
    'cuoiNam',
    '31 tháng 12',
    'Cả nhóm khép lại một năm làm việc trọn vẹn',
    _lastWorkday,
  ),
  chapter(
    'tatNien',
    'Chiều 31/12',
    'Bạn bè, đồng nghiệp quây quần bên tiệc tất niên',
    _party,
  ),
  chapter(
    'demNguoc',
    '23:59',
    'Quảng trường rực sáng, triệu người cùng đếm ngược',
    _countdown,
  ),
  chapter(
    'phaoHoa',
    '0:00 ngày 1/1',
    'Pháo hoa bừng nở, nâng ly chúc mừng năm mới!',
    _midnight,
  ),
  chapter(
    'binhMinh',
    'Bình minh đầu năm',
    'Đón tia nắng đầu tiên, thả cánh diều ước mơ',
    _firstSunrise,
  ),
]);

/// Số vẽ bằng nét, không phụ thuộc phông chữ lúc vẽ sẵn. Cao ~20, giữa tại gốc.
const _digits = {
  '0': 'M0 -10 C-8 -10 -8 10 0 10 C8 10 8 -10 0 -10 Z',
  '1': 'M-4 -6 L1 -10 L1 10',
  '3': 'M-6 -9 C2 -13 9 -6 0 -1 C9 3 5 13 -6 9',
};

void _number(Canvas c, String text, Offset p, double k, Color color) {
  final step = 15.0 * k;
  for (final (i, d) in text.split('').indexed) {
    placed(c, p + Offset((i - (text.length - 1) / 2) * step, 0), k: k, () {
      c.drawPath(svg(_digits[d]!), stroke(color, 3));
    });
  }
}

/// Ly sâm panh sủi bọt, tay cầm tại [p].
void _flute(Stage s, Offset p, {double rot = 0, double k = 1}) => placed(
  s.c,
  p,
  rot: rot,
  k: k,
  () {
    final c = s.c;
    halo(c, const Offset(0, -14), 15, const Color(0xFFFFE08A), .7);
    c.drawLine(
      const Offset(0, -4),
      const Offset(0, 7),
      stroke(Colors.white, 1.5),
    );
    c.drawLine(
      const Offset(-4, 7),
      const Offset(4, 7),
      stroke(Colors.white, 1.8),
    );
    final glass = svg('M-4.6 -22 L4.6 -22 Q5 -7 0 -4 Q-5 -7 -4.6 -22 Z');
    pour(c, glass, const [Color(0xFFFFF3C4), Color(0xFFF5B83D)]);
    c.drawPath(glass, stroke(Colors.white.thin(.9), 1));
    for (final o in const [Offset(-1, -12), Offset(1.6, -16), Offset(0, -19)]) {
      c.drawCircle(o, .9, fill(Colors.white));
    }
  },
);

/// Cửa kính lớn nhìn ra phố.
void _cityWindow(Stage s, Rect r, VoidCallback view, {int panes = 4}) {
  final c = s.c;
  final frame = s.ink(0xFF8E93C4, 0xFFFFFFFF);
  inside(c, Path()..addRect(r), view);
  s.mood = Sky.night;
  c.drawRect(r, stroke(frame, 6));
  for (var i = 1; i < panes; i++) {
    final x = r.left + r.width * i / panes;
    c.drawLine(Offset(x, r.top), Offset(x, r.bottom), stroke(frame, 4));
  }
}

/// Giấy kim tuyến bay.
void _confetti(Stage s, int n, int seed, {double y0 = 40, double y1 = 270}) {
  final rnd = math.Random(seed);
  const colors = [
    Color(0xFFFFD54F),
    Color(0xFFFF6B9A),
    Color(0xFF5CE0C8),
    Color(0xFF8F7BFF),
    Color(0xFFFF8A5C),
    Color(0xFF6FC1F0),
  ];
  for (var i = 0; i < n; i++) {
    placed(
      s.c,
      Offset(90 + rnd.nextDouble() * 780, y0 + rnd.nextDouble() * (y1 - y0)),
      rot: rnd.nextDouble() * 6,
      () => s.c.drawRRect(
        RRect.fromLTRBR(-3.2, -1.6, 3.2, 1.6, const Radius.circular(.8)),
        fill(colors[i % 6]),
      ),
    );
  }
}

/// Chùm đèn dây nhiều màu từ [a] tới [b].
void _lights(Stage s, Offset a, Offset b, double sag) {
  final c = s.c;
  final wire = Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo((a.dx + b.dx) / 2, a.dy + sag * 2, b.dx, b.dy);
  c.drawPath(wire, stroke(s.ink(0xFFBFC6DC, 0xFF8A7F98), 1.1));
  final m = wire.computeMetrics().first;
  const colors = [
    Color(0xFFFFC94F),
    Color(0xFFFF6B9A),
    Color(0xFF5CE0C8),
    Color(0xFF8F7BFF),
  ];
  var i = 0;
  for (var d = 10.0; d < m.length - 6; d += 21) {
    final p = m.getTangentForOffset(d)!.position;
    final col = colors[i++ % 4];
    halo(c, p + const Offset(0, 9), 13, col, .75);
    placed(c, p, () => glassBulb(c, col));
  }
}

// ------------------------------------------------------------ 31/12

void _lastWorkday(Stage s) {
  s.room(const Color(0xFFDCE4FA), const Color(0xFF9C8CBC));
  final c = s.c;
  _cityWindow(s, const Rect.fromLTRB(150, 44, 640, 206), panes: 5, () {
    s
      ..sky(Sky.dusk, horizon: 206)
      ..sun(const Offset(470, 150), 24)
      ..cloud(const Offset(262, 92), .9)
      ..cloud(const Offset(574, 84), .8)
      ..city(208, 96, seed: 7, from: 146, to: 646);
  });
  // bảng thành tích treo tường
  const board = Rect.fromLTRB(676, 62, 830, 190);
  c.drawRRect(
    RRect.fromRectAndRadius(board, const Radius.circular(8)),
    shade(board, const [Color(0xFF2C3F7A), Color(0xFF1B2750)]),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(board, const Radius.circular(8)),
    stroke(const Color(0xFFA9B6E8), 3),
  );
  const bars = [
    Color(0xFF6FC1F0),
    Color(0xFF8F7BFF),
    Color(0xFF5CE0C8),
    Color(0xFFFF8FB8),
    Color(0xFFFFC94F),
  ];
  for (final (i, col) in bars.indexed) {
    final b = Rect.fromLTRB(
      692 + i * 20.0,
      160 - i * 13.0,
      706 + i * 20.0,
      176,
    );
    c.drawRect(b, shade(b, [mix(col, Colors.white, .3), col]));
  }
  c.drawPath(
    svg('M690 148 L716 132 L736 136 L758 110 L786 88 M774 88 L786 88 L784 100'),
    stroke(Colors.white, 3),
  );
  halo(c, const Offset(806, 90), 24, const Color(0xFF5CE08A), .7);
  c.drawCircle(const Offset(806, 90), 12, fill(const Color(0xFF2FB86A)));
  c.drawPath(svg('M800 90 L804.6 95 L812.6 85'), stroke(Colors.white, 3));
  // chậu cây, đèn thả
  for (final x in const [270.0, 480.0, 700.0]) {
    c.drawLine(
      Offset(x, 0),
      Offset(x, 26),
      stroke(const Color(0xFF7A80A8), 1.6),
    );
    halo(c, Offset(x, 38), 70, const Color(0xFFFFE0A0), .55);
    pour(c, svg('M${x - 17} 38 Q$x 14 ${x + 17} 38 Z'), const [
      Color(0xFFFFC94F),
      Color(0xFFE08A2E),
    ]);
  }
  s.banana(const Offset(142, 288), 104);
  pour(c, svg('M124 270 L160 270 L154 296 L130 296 Z'), const [
    Color(0xFFFFFFFF),
    Color(0xFFB9C0DC),
  ]);
  // người đứng sau bàn
  s
    ..person(
      const Offset(252, 296),
      104,
      top: const Color(0xFF5B8DEF),
      hair: Hair.bob,
      look: .4,
      l: const Offset(-8, -54),
      r: const Offset(18, -56),
    )
    ..person(
      const Offset(398, 296),
      110,
      top: const Color(0xFFF2A93B),
      look: .3,
      l: const Offset(-26, -92),
      r: const Offset(24, -96),
    )
    ..person(
      const Offset(462, 296),
      104,
      top: const Color(0xFFE0568F),
      hair: Hair.long,
      look: -.4,
      l: const Offset(-20, -92),
      r: const Offset(16, -52),
    );
  s.twinkleRing(const Offset(432, 204), 17, n: 8);
  // bàn làm việc dài
  s.shadow(const Offset(376, 310), 470);
  const desk = Rect.fromLTRB(170, 252, 584, 264);
  c.drawRect(desk, shade(desk, const [Color(0xFFE9B47C), Color(0xFFB9783C)]));
  for (final x in const [186.0, 568.0]) {
    c.drawRect(
      Rect.fromLTRB(x - 6, 264, x + 6, 308),
      fill(const Color(0xFF8A5A34)),
    );
  }
  // lịch tờ 31 lật bay
  void leaf(Offset p, double rot, {bool last = false}) =>
      placed(c, p, rot: rot, () {
        const page = Rect.fromLTRB(-20, -22, 20, 22);
        c.drawRRect(
          RRect.fromRectAndRadius(page, const Radius.circular(3)),
          shade(page, const [Colors.white, Color(0xFFE6E9F6)]),
        );
        c.drawRect(
          const Rect.fromLTRB(-20, -22, 20, -11),
          fill(const Color(0xFFE5342C)),
        );
        if (last) {
          _number(c, '31', const Offset(0, 6), .96, const Color(0xFF2B3050));
        } else {
          for (final y in const [-2.0, 5.0, 12.0]) {
            c.drawLine(
              Offset(-12, y),
              Offset(12, y),
              stroke(const Color(0xFFB9C0DC), 2),
            );
          }
        }
      });
  leaf(const Offset(330, 230), 0, last: true);
  leaf(const Offset(312, 156), -.4);
  leaf(const Offset(356, 122), .5);
  // máy tính, ly cà phê, giấy nhớ
  for (final (x, tone) in const [
    (226.0, Color(0xFF5CE0C8)),
    (524.0, Color(0xFFFFC94F)),
  ]) {
    final r = Rect.fromLTRB(x - 32, 212, x + 32, 250);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(4)),
      fill(const Color(0xFF2B3050)),
    );
    c.drawRect(
      r.deflate(4),
      shade(r, const [Color(0xFF2F66B0), Color(0xFF1B2750)]),
    );
    c.drawPath(
      svg('M${x - 22} 240 L${x - 10} 232 L${x + 2} 235 L${x + 20} 220'),
      stroke(tone, 2.6),
    );
    c.drawRRect(
      RRect.fromLTRBR(x - 40, 249, x + 40, 254, const Radius.circular(2)),
      fill(const Color(0xFFC3C9E0)),
    );
  }
  for (final (x, col) in const [
    (284.0, Color(0xFF8F7BFF)),
    (372.0, Color(0xFFFF6B9A)),
    (440.0, Color(0xFF2FA08C)),
  ]) {
    final cup = Rect.fromLTRB(x - 7, 238, x + 7, 252);
    c.drawRRect(
      RRect.fromRectAndRadius(cup, const Radius.circular(3)),
      shade(cup, [mix(col, Colors.white, .4), col]),
    );
    s.smoke(Offset(x, 235), 20);
  }
  // người bắt tay bên phải, thùng quà cuối năm
  s
    ..person(
      const Offset(652, 312),
      110,
      top: const Color(0xFF3B4A86),
      bottom: const Color(0xFF2B3050),
      look: .6,
      r: const Offset(29, -60),
    )
    ..person(
      const Offset(716, 312),
      104,
      wear: Wear.dress,
      top: const Color(0xFF2FA08C),
      hair: Hair.bun,
      look: -.6,
      l: const Offset(-29, -63),
      r: const Offset(18, -54),
    );
  giftBox(
    c,
    const Rect.fromLTRB(770, 278, 814, 312),
    const Color(0xFF8F7BFF),
    const Color(0xFFFFD54F),
    dots: true,
  );
  giftBox(
    c,
    const Rect.fromLTRB(778, 254, 806, 276),
    const Color(0xFFFF6B9A),
    Colors.white,
  );
  _confetti(s, 46, 31, y1: 220);
}

// ------------------------------------------------------------ tất niên

void _party(Stage s) {
  s.room(
    const Color(0xFFE4D4FA),
    const Color(0xFFA87A5C),
    stripe: const Color(0xFFCBB4F2),
  );
  final c = s.c;
  _cityWindow(s, const Rect.fromLTRB(360, 62, 600, 176), panes: 3, () {
    s
      ..sky(Sky.dusk, horizon: 176)
      ..sun(const Offset(500, 128), 18)
      ..city(178, 74, seed: 21, from: 356, to: 604);
  });
  _lights(s, const Offset(120, 34), const Offset(480, 40), 22);
  _lights(s, const Offset(480, 40), const Offset(840, 34), 22);
  s
    ..bunting(
      const Offset(140, 74),
      const Offset(352, 78),
      sag: 16,
      colors: const [Color(0xFFFF6B9A), Color(0xFFFFC94F), Color(0xFF5CE0C8)],
    )
    ..bunting(
      const Offset(608, 78),
      const Offset(820, 74),
      sag: 16,
      colors: const [Color(0xFF8F7BFF), Color(0xFFFFC94F), Color(0xFFFF6B9A)],
    );
  s.rug(const Offset(480, 306), 640, const Color(0xFF7C5BC0));
  // bóng bay hai bên
  for (final (x, y, r, col, hx) in const [
    (168.0, 122.0, 18.0, Color(0xFFFF6B9A), 190.0),
    (204.0, 108.0, 20.0, Color(0xFFFFC94F), 192.0),
    (232.0, 138.0, 17.0, Color(0xFF5CE0C8), 194.0),
    (736.0, 136.0, 17.0, Color(0xFF6FC1F0), 768.0),
    (766.0, 108.0, 20.0, Color(0xFFFF8A5C), 770.0),
    (800.0, 124.0, 18.0, Color(0xFF8F7BFF), 772.0),
  ]) {
    s.balloon(Offset(x, y), r, col, Offset(hx, 268));
  }
  giftBox(
    c,
    const Rect.fromLTRB(172, 272, 214, 306),
    const Color(0xFF8F7BFF),
    const Color(0xFFFFD54F),
    dots: true,
  );
  giftBox(
    c,
    const Rect.fromLTRB(752, 270, 792, 306),
    const Color(0xFFFF6B9A),
    Colors.white,
  );
  // khách đứng sau bàn
  final a = s.person(
    const Offset(300, 288),
    106,
    top: const Color(0xFF3C78B8),
    look: .5,
    r: const Offset(24, -88),
  );
  final b = s.person(
    const Offset(388, 286),
    102,
    wear: Wear.dress,
    top: const Color(0xFFE5342C),
    hair: Hair.long,
    look: .3,
    r: const Offset(22, -88),
  );
  final d = s.person(
    const Offset(570, 286),
    104,
    top: const Color(0xFF2FA08C),
    look: -.3,
    l: const Offset(-22, -88),
  );
  final e = s.person(
    const Offset(660, 288),
    102,
    wear: Wear.dress,
    top: const Color(0xFFF2A93B),
    hair: Hair.bob,
    look: -.5,
    l: const Offset(-24, -88),
  );
  _flute(s, a.r - const Offset(0, 6), rot: .2);
  _flute(s, b.r - const Offset(0, 6), rot: .15);
  _flute(s, d.l - const Offset(0, 6), rot: -.15);
  _flute(s, e.l - const Offset(0, 6), rot: -.2);
  // bàn tiệc
  s.table(
    480,
    246,
    372,
    304,
    cloth: const Color(0xFFFFF6F0),
    edge: const Color(0xFFE0568F),
  );
  for (final (w, y, h, col) in const [
    (84.0, 246.0, 26.0, Color(0xFFFF9FC0)),
    (58.0, 220.0, 22.0, Color(0xFFFFF0F5)),
    (34.0, 198.0, 17.0, Color(0xFFB9A2F0)),
  ]) {
    final r = Rect.fromLTRB(480 - w / 2, y - h, 480 + w / 2, y);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(4)),
      shade(r, [mix(col, Colors.white, .5), col]),
    );
    for (var x = r.left + 5; x < r.right; x += 9) {
      c.drawCircle(Offset(x, r.top + 2), 4.6, fill(Colors.white));
    }
  }
  for (final x in const [470.0, 480.0, 490.0]) {
    s.candle(Offset(x, 180), 13, wax: const Color(0xFFFF8FB8));
  }
  s
    ..fruits(const Offset(362, 236), .78)
    ..candle(const Offset(410, 246), 20)
    ..candle(const Offset(552, 246), 20);
  // xô đá ủ chai sâm panh
  placed(c, const Offset(598, 246), () {
    placed(c, const Offset(-3, -16), rot: -.2, () {
      pour(
        c,
        svg(
          'M-6 0 L-6 -20 Q-6 -27 -2.4 -30 L-2.4 -42 L2.4 -42 L2.4 -30 Q6 -27 6 -20 L6 0 Z',
        ),
        const [Color(0xFF123F30), Color(0xFF3E9A72), Color(0xFF123F30)],
        across: true,
      );
      c.drawRect(const Rect.fromLTRB(-3, -44, 3, -33), fill(goldTone));
    });
    pour(c, svg('M-19 -28 L19 -28 L13 0 L-13 0 Z'), const [
      Color(0xFFB9C0D4),
      Colors.white,
      Color(0xFF8E97B4),
    ], across: true);
  });
  for (final (x, col) in const [
    (322.0, Color(0xFFFFC94F)),
    (640.0, Color(0xFFFF8A5C)),
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 246), width: 34, height: 8),
      fill(Colors.white),
    );
    for (final o in const [-9.0, 0.0, 9.0]) {
      c.drawCircle(Offset(x + o, 241), 5, fill(col));
    }
  }
  // hai bạn chụp ảnh, ôm nhau phía trước
  final cam = s.person(
    const Offset(244, 314),
    106,
    top: const Color(0xFF8E5BC0),
    hair: Hair.bun,
    look: .5,
    l: const Offset(10, -84),
    r: const Offset(24, -84),
  );
  final phone = Offset.lerp(cam.l, cam.r, .6)! - const Offset(0, 4);
  halo(c, phone, 24, Colors.white, .8);
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: phone, width: 19, height: 11),
      const Radius.circular(2),
    ),
    fill(const Color(0xFF2B3050)),
  );
  s
    ..person(
      const Offset(710, 314),
      108,
      top: const Color(0xFFFF7A5C),
      look: -.4,
      l: const Offset(-24, -94),
      r: const Offset(24, -96),
    )
    ..puppy(const Offset(312, 316), 1.1);
  _confetti(s, 70, 12, y1: 230);
}

// ------------------------------------------------------------ đếm ngược

/// Tháp đồng hồ, chân tại [p], cao [h]; kim chỉ [hour] giờ [minute] phút.
void _clockTower(Stage s, Offset p, double h, double hour, double minute) {
  final c = s.c;
  placed(c, p, k: h / 240, () {
    halo(c, const Offset(0, -168), 120, const Color(0xFFFFE08A), .75);
    s.shadow(Offset.zero, 110);
    const shaft = Rect.fromLTRB(-23, -140, 23, 0);
    const stone = [Color(0xFFE2C8A4), Color(0xFFFFF0D2), Color(0xFFA98A78)];
    c.drawRect(
      const Rect.fromLTRB(-34, -16, 34, 0),
      fill(const Color(0xFFB99A84)),
    );
    c.drawRect(shaft, shade(shaft, stone, across: true));
    for (var y = -124.0; y < -26; y += 28) {
      for (final x in const [-10.0, 10.0]) {
        c.drawRRect(
          RRect.fromLTRBAndCorners(
            x - 5,
            y,
            x + 5,
            y + 18,
            topLeft: const Radius.circular(5),
            topRight: const Radius.circular(5),
          ),
          fill(const Color(0xFFFFC94F)),
        );
      }
    }
    const head = Rect.fromLTRB(-33, -202, 33, -138);
    c.drawRect(head, shade(head, stone, across: true));
    for (final y in const [-138.0, -202.0]) {
      c.drawRRect(
        RRect.fromLTRBR(-38, y - 4, 38, y + 4, const Radius.circular(2)),
        fill(const Color(0xFFD9A55C)),
      );
    }
    pour(c, svg('M-36 -206 L0 -252 L36 -206 Z'), const [
      Color(0xFF6FA8C8),
      Color(0xFF2F5A86),
    ]);
    c.drawLine(
      const Offset(0, -252),
      const Offset(0, -270),
      stroke(goldTone, 3),
    );
    c.drawCircle(const Offset(0, -272), 4, fill(goldTone));
    const o = Offset(0, -170);
    c.drawCircle(o, 27, fill(const Color(0xFFD9A033)));
    c.drawCircle(o, 24, fill(const Color(0xFFFFFDF0)));
    for (var i = 0; i < 12; i++) {
      c.drawLine(
        o + polar(i * math.pi / 6, 19),
        o + polar(i * math.pi / 6, 22.5),
        stroke(const Color(0xFF5E4433), i % 3 == 0 ? 2.6 : 1.3),
      );
    }
    final m = minute / 60 * 2 * math.pi - math.pi / 2;
    final hr = (hour + minute / 60) / 12 * 2 * math.pi - math.pi / 2;
    c.drawLine(o, o + polar(hr, 12), stroke(hairInk, 3.6));
    c.drawLine(o, o + polar(m, 18.5), stroke(hairInk, 2.4));
    c.drawCircle(o, 2.6, fill(const Color(0xFFE5342C)));
  });
}

void _countdown(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(70, 59, maxY: 150);
  final c = s.c;
  // đèn pha quét trời
  for (final (x, a, col) in const [
    (210.0, .34, Color(0xFF8FD0FF)),
    (330.0, -.16, Color(0xFFFFB3E0)),
    (640.0, .18, Color(0xFFFFE08A)),
    (760.0, -.36, Color(0xFFB79BFF)),
  ]) {
    placed(c, Offset(x, 244), rot: a, () {
      const beam = Rect.fromLTRB(-26, -270, 26, 0);
      c.drawPath(
        svg('M-3 0 L-26 -270 L26 -270 L3 0 Z'),
        shade(beam, [col.thin(0), col.thin(.5)]),
      );
    });
  }
  s
    ..city(250, 128, seed: 5, fade: .3)
    ..city(256, 84, seed: 18, fade: .05);
  // màn hình lớn "10"
  for (final (x, col) in const [
    (262.0, Color(0xFFFF6B9A)),
    (698.0, Color(0xFF5CE0C8)),
  ]) {
    final r = Rect.fromCenter(center: Offset(x, 172), width: 124, height: 74);
    halo(c, r.center, 110, col, .6);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(6)),
      fill(const Color(0xFF141A38)),
    );
    c.drawRect(
      r.deflate(5),
      shade(r, [
        mix(col, const Color(0xFF3A2A8E), .55),
        mix(col, Colors.black, .35),
      ]),
    );
    _number(c, '10', r.center, 2.3, Colors.white);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(6)),
      stroke(const Color(0xFFA9B6E8), 3),
    );
    for (final d in const [-40.0, 40.0]) {
      c.drawRect(
        Rect.fromLTRB(x + d - 3, 209, x + d + 3, 262),
        fill(const Color(0xFF56608E)),
      );
    }
  }
  _lights(s, const Offset(130, 118), const Offset(446, 130), 12);
  _lights(s, const Offset(514, 130), const Offset(830, 118), 12);
  const square = Rect.fromLTRB(0, 256, 960, 320);
  c.drawRect(
    square,
    shade(square, [
      s.ink(0xFF5A4A8E, 0xFF9A8FD0),
      s.ink(0xFF2C2456, 0xFF6C62A8),
    ]),
  );
  _clockTower(s, const Offset(480, 272), 224, 11, 59);
  halo(c, const Offset(480, 290), 300, const Color(0xFFFFC46B), .4);
  s.crowd(
    292,
    from: 60,
    to: 900,
    rows: 3,
    size: 42,
    flags: 0,
    nonLaRate: 0,
    seed: 23,
    clothes: const [
      Color(0xFFE0568F),
      Color(0xFF3C78B8),
      Color(0xFFF2A93B),
      Color(0xFF2FA08C),
      Color(0xFF8E5BC0),
      Color(0xFFE5533D),
    ],
  );
  // điện thoại giơ sáng khắp đám đông
  for (var i = 0; i < 22; i++) {
    final p = Offset(110 + i * 34.5 + (i * 17 % 13), 238 + (i * 29 % 20));
    halo(c, p, 12, Colors.white, .8);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: p, width: 5.4, height: 9),
        const Radius.circular(1.2),
      ),
      fill(const Color(0xFFEAF6FF)),
    );
  }
  // nhóm bạn đứng trước, tay giơ cao
  for (final (i, (x, h, col, hair, dress)) in const [
    (252.0, 92.0, Color(0xFFE5342C), Hair.long, true),
    (316.0, 98.0, Color(0xFF3C78B8), Hair.short, false),
    (390.0, 64.0, Color(0xFFFFB627), Hair.tails, true),
    (570.0, 66.0, Color(0xFF2FA08C), Hair.short, false),
    (644.0, 98.0, Color(0xFF8E5BC0), Hair.short, false),
    (708.0, 92.0, Color(0xFFF2782E), Hair.bob, true),
  ].indexed) {
    final kid = h < 70;
    s.person(
      Offset(x, 316),
      h,
      kid: kid,
      wear: dress ? Wear.dress : Wear.shirt,
      top: col,
      bottom: const Color(0xFF34405C),
      hair: hair,
      look: i < 3 ? .4 : -.4,
      l: Offset(kid ? -20 : -18, kid ? -96 : -104),
      r: Offset(kid ? 20 : 18, kid ? -96 : -106),
    );
  }
}

// ------------------------------------------------------------ 0:00

void _midnight(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(50, 1, maxY: 150);
  for (final (x, y, r, col) in const [
    (178.0, 110.0, 48.0, Color(0xFFFF6B9A)),
    (290.0, 72.0, 52.0, Color(0xFFFFC94F)),
    (396.0, 122.0, 34.0, Color(0xFF6FE0D0)),
    (480.0, 74.0, 68.0, Color(0xFFFFD86B)),
    (570.0, 126.0, 34.0, Color(0xFFFF9FCB)),
    (668.0, 72.0, 54.0, Color(0xFF8F9BFF)),
    (778.0, 108.0, 50.0, Color(0xFFFF7A5C)),
    (236.0, 158.0, 24.0, Color(0xFF8FD0FF)),
    (722.0, 160.0, 24.0, Color(0xFFB6F07A)),
  ]) {
    s.firework(Offset(x, y), r, col, (x * 3 + y).round());
  }
  final c = s.c;
  s
    ..city(238, 96, seed: 26, fade: .24)
    ..water(236, 280, seed: 9);
  for (final (x, col) in const [
    (178.0, Color(0xFFFF6B9A)),
    (290.0, Color(0xFFFFC94F)),
    (480.0, Color(0xFFFFD86B)),
    (668.0, Color(0xFF8F9BFF)),
    (778.0, Color(0xFFFF7A5C)),
  ]) {
    s.glitter(x, 238, 278, col);
  }
  // cầu dây văng lên đèn
  c.drawLine(
    const Offset(90, 238),
    const Offset(870, 238),
    stroke(const Color(0xFFFFE0A0), 3.4),
  );
  for (final x in const [360.0, 600.0]) {
    c.drawLine(
      Offset(x, 176),
      Offset(x, 246),
      stroke(const Color(0xFFEAF0FF), 5),
    );
    for (var i = 1; i <= 7; i++) {
      for (final d in const [-1.0, 1.0]) {
        c.drawLine(
          Offset(x, 178 + i * 2.0),
          Offset(x + d * i * 16, 238),
          stroke(const Color(0xFFBFD0FF).thin(.75), 1),
        );
      }
    }
    halo(c, Offset(x, 176), 20, const Color(0xFFFF8FB8), .9);
  }
  for (var x = 100.0; x < 870; x += 22) {
    c.drawCircle(Offset(x, 236), 1.6, fill(Colors.white));
  }
  // sân thượng
  const roof = Rect.fromLTRB(0, 280, 960, 320);
  c.drawRect(
    roof,
    shade(roof, [s.ink(0xFF7A5C94, 0xFFC9AEDC), s.ink(0xFF3F2F62, 0xFF8E78B4)]),
  );
  c.drawLine(
    const Offset(0, 281),
    const Offset(960, 281),
    stroke(goldTone.thin(.7), 2),
  );
  halo(c, const Offset(480, 270), 260, const Color(0xFFFFE08A), .45);
  // ba cặp chạm ly
  Pose guest(
    double x,
    double h,
    Color col, {
    required double side,
    Hair hair = Hair.short,
    bool dress = false,
  }) => s.person(
    Offset(x, 314),
    h,
    wear: dress ? Wear.dress : Wear.shirt,
    top: col,
    bottom: const Color(0xFF2B3050),
    hair: hair,
    look: side * .6,
    l: side < 0 ? const Offset(-25, -84) : const Offset(-15, -46),
    r: side > 0 ? const Offset(25, -84) : const Offset(15, -46),
  );
  for (final (x, colA, colB, hairA, hairB) in const [
    (262.0, Color(0xFF3C78B8), Color(0xFFE0568F), Hair.short, Hair.long),
    (480.0, Color(0xFFE5342C), Color(0xFFF2A93B), Hair.long, Hair.short),
    (698.0, Color(0xFF2FA08C), Color(0xFF8E5BC0), Hair.short, Hair.bob),
  ]) {
    final a = guest(
      x - 34,
      106,
      colA,
      side: 1,
      hair: hairA,
      dress: hairA != Hair.short,
    );
    final b = guest(
      x + 34,
      104,
      colB,
      side: -1,
      hair: hairB,
      dress: hairB != Hair.short,
    );
    _flute(s, a.r - const Offset(0, 6), rot: .16, k: 1.15);
    _flute(s, b.l - const Offset(0, 6), rot: -.16, k: 1.15);
    s.twinkleRing(Offset(x, a.r.dy - 32), 15, n: 7);
  }
  // hai em nhỏ cầm pháo bông que
  for (final (x, col, hair) in const [
    (370.0, Color(0xFFFFB627), Hair.tails),
    (590.0, Color(0xFF6FC1F0), Hair.short),
  ]) {
    final k = s.person(
      Offset(x, 316),
      66,
      kid: true,
      hair: hair,
      wear: hair == Hair.tails ? Wear.dress : Wear.shirt,
      top: col,
      l: const Offset(-22, -92),
      r: const Offset(22, -92),
    );
    for (final hand in [k.l, k.r]) {
      final tip = hand - const Offset(0, 15);
      c.drawLine(hand, tip, stroke(const Color(0xFFD9DCE8), 1.4));
      halo(c, tip, 19, const Color(0xFFFFE08A), .95);
      for (var i = 0; i < 11; i++) {
        c.drawLine(
          tip + polar(i * .571, 2),
          tip + polar(i * .571, i.isEven ? 10 : 6.5),
          stroke(const Color(0xFFFFF3C4), 1.1),
        );
      }
    }
  }
  _confetti(s, 90, 1, y0: 60, y1: 300);
}

// ------------------------------------------------------------ bình minh

/// Diều hình thoi đuôi nơ, dây về tay [hand].
void _kite(Stage s, Offset p, Offset hand, Color a, Color b, {double k = 1}) {
  final c = s.c;
  c.drawPath(
    Path()
      ..moveTo(p.dx, p.dy)
      ..quadraticBezierTo(
        p.dx + (hand.dx - p.dx) * .2,
        hand.dy - 14,
        hand.dx,
        hand.dy,
      ),
    stroke(s.ink(0xFFF0E6F5, 0xFF8A7F98), .9),
  );
  placed(c, p, k: k, rot: .3, () {
    c.drawPath(
      svg('M0 24 C-10 36 10 46 0 58 C-8 68 6 76 -2 86'),
      stroke(a, 1.6),
    );
    for (final (x, y, col) in [
      (-3.0, 38.0, b),
      (3.0, 54.0, a),
      (-2.0, 72.0, b),
    ]) {
      ribbonBow(c, Offset(x, y), col, 7);
    }
    c.drawPath(svg('M0 -28 L20 -4 L0 24 Z'), fill(mix(a, Colors.black, .06)));
    c.drawPath(svg('M0 -28 L-20 -4 L0 24 Z'), fill(mix(a, Colors.white, .25)));
    c.drawPath(svg('M-20 -4 L0 -28 L0 -4 Z'), fill(mix(b, Colors.white, .2)));
    c.drawPath(svg('M20 -4 L0 24 L0 -4 Z'), fill(b));
    c.drawPath(
      svg('M0 -28 L0 24 M-20 -4 L20 -4'),
      stroke(Colors.white.thin(.8), 1.2),
    );
  });
}

void _firstSunrise(Stage s) {
  s.sky(Sky.dawn);
  final c = s.c;
  // tia nắng đầu tiên
  const sun = Offset(480, 180);
  for (var i = 0; i < 17; i++) {
    final a = math.pi + math.pi * i / 16;
    c.drawPath(
      polygon([
        sun + polar(a - .045, 60),
        sun + polar(a + .045, 60),
        sun + polar(a + .07, 330),
        sun + polar(a - .07, 330),
      ]),
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE9A8).thin(.6),
            const Color(0xFFFFE9A8).thin(0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: 330)),
    );
  }
  s
    ..cloud(const Offset(236, 84), 1.05)
    ..cloud(const Offset(742, 74), 1.1)
    ..sun(sun, 48)
    ..peaks(226, 44, karst: true, seed: 40)
    ..water(222, 272, seed: 2)
    ..glitter(480, 224, 270, const Color(0xFFFFE08A), w: 44);
  for (final (x, y, w) in const [(330.0, 248.0, 58.0), (640.0, 242.0, 48.0)]) {
    placed(c, Offset(x + w * .06, y - w * .1), k: w / 60, () {
      pour(c, svg('M0 -4 L0 -52 Q28 -26 22 -6 Z'), const [
        Color(0xFFFFF6E6),
        Color(0xFFF2A87A),
      ]);
      pour(c, svg('M-3 -4 L-3 -42 Q-20 -22 -18 -6 Z'), const [
        Color(0xFFFFE0C0),
        Color(0xFFE08A5C),
      ]);
    });
    s
      ..boat(Offset(x, y), w)
      ..ripple(Offset(x, y + w * .1), w * .9);
  }
  s
    ..bird(const Offset(556, 120), 1, Colors.white)
    ..bird(const Offset(584, 106), .8, Colors.white)
    ..bird(const Offset(606, 126), .7, Colors.white);
  // đồi hoa ven biển
  final hill = svg(
    'M0 262 C140 238 300 246 430 276 C560 300 700 268 960 250 L960 320 L0 320 Z',
  );
  pour(c, hill, [s.ink(0xFF4F8A5E, 0xFFB9E09A), s.ink(0xFF23513F, 0xFF6FB868)]);
  s
    ..tree(const Offset(148, 262), 116, leaf: const Color(0xFFFF9FBF), seed: 6)
    ..tree(const Offset(822, 268), 124, leaf: const Color(0xFFFFB3CC), seed: 11)
    ..tufts(50, 284, 316, 3)
    ..flowers(60, 280, 316, 12, const [
      Color(0xFFFF7BA5),
      Color(0xFFFFD54F),
      Colors.white,
      Color(0xFFB79BFF),
    ]);
  // cả nhà đón nắng, trẻ thả diều
  final boy = s.person(
    const Offset(286, 304),
    68,
    kid: true,
    top: const Color(0xFFE5533D),
    bottom: const Color(0xFF34405C),
    walk: .9,
    look: .5,
    l: const Offset(-22, -60),
    r: const Offset(22, -92),
  );
  _kite(
    s,
    const Offset(376, 112),
    boy.r,
    const Color(0xFFFF6B9A),
    const Color(0xFFFFC94F),
  );
  final girl = s.person(
    const Offset(664, 304),
    66,
    kid: true,
    hair: Hair.tails,
    wear: Wear.dress,
    top: const Color(0xFF8E5BC0),
    walk: .8,
    look: .4,
    r: const Offset(22, -92),
  );
  _kite(
    s,
    const Offset(740, 134),
    girl.r,
    const Color(0xFF5CC8F0),
    const Color(0xFF8F7BFF),
    k: .86,
  );
  s
    ..person(
      const Offset(444, 312),
      98,
      top: const Color(0xFF3C78B8),
      bottom: const Color(0xFF34405C),
      look: .2,
      l: const Offset(-24, -98),
      r: const Offset(22, -56),
    )
    ..person(
      const Offset(494, 312),
      92,
      wear: Wear.dress,
      top: const Color(0xFFF2A93B),
      hair: Hair.long,
      look: -.2,
      l: const Offset(-22, -60),
      r: const Offset(24, -100),
    )
    ..puppy(const Offset(228, 308), 1.15)
    ..person(
      const Offset(560, 314),
      90,
      top: const Color(0xFF2FA08C),
      bottom: const Color(0xFF34405C),
      hairColor: hairGrey,
      look: -.3,
    )
    ..person(
      const Offset(602, 314),
      86,
      wear: Wear.dress,
      top: const Color(0xFFE0568F),
      hair: Hair.bun,
      hairColor: hairGrey,
      look: -.3,
    );
}
