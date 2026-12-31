import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Vườn hoa tặng phái đẹp (8/3, 20/10): đồi xanh, ruộng tulip nhiều màu, nhà
/// nhỏ hàng rào trắng, khóm tulip lớn có bướm. Vật chính là chậu tulip đung
/// đưa với bướm bay vòng, bên cạnh hộp quà có thẻ trái tim.
class VuonHoaKit extends HolidayKit {
  const VuonHoaKit();

  @override
  String get id => 'vuonhoa';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    for (final color in const [_pink, _yellow, _purple, _coral])
      KitDrop(
        const Size(10, 16),
        (c, dark) => _petal(c, color),
        weight: 2,
        min: .55,
        max: 1,
      ),
    KitDrop(
      const Size(16, 16),
      (c, dark) => _daisy(c, 7, Colors.white),
      flip: false,
      min: .5,
      max: .9,
    ),
    KitDrop(
      const Size(12, 12),
      (c, dark) => placed(c, Offset.zero, k: 10, () {
        c.drawPath(heartShape, fill(_rose));
      }),
      min: .5,
      max: .9,
    ),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 19000;

  // ---------------------------------------------------------- dây mép trên

  static final _hangs = [
    KitHang(
      const Size(40, 40),
      (c, dark) => halo(c, Offset.zero, 18, _rose, dark ? .45 : .28),
      at: const [(.5, 20, 1)],
      swing: 0,
      centered: true,
      blink: true,
    ),
    KitHang(
      const Size(24, 14),
      _leafPair,
      at: const [
        (.06, 0, 1),
        (.19, 0, .9),
        (.31, 0, 1),
        (.44, 0, .9),
        (.56, 0, .9),
        (.69, 0, 1),
        (.81, 0, .9),
        (.94, 0, 1),
      ],
      swing: .05,
      centered: true,
    ),
    KitHang(
      const Size(20, 20),
      (c, dark) => _daisy(c, 8.5, Colors.white),
      at: const [(.12, 0, 1), (.38, 0, 1), (.62, 0, 1), (.88, 0, 1)],
      swing: .06,
      centered: true,
    ),
    KitHang(
      const Size(20, 20),
      (c, dark) => _daisy(c, 7.5, const Color(0xFFFFC2DA)),
      at: const [(.25, 0, 1), (.75, 0, 1)],
      swing: .06,
      centered: true,
    ),
    KitHang(
      const Size(20, 32),
      _heartCharm,
      at: const [(.5, 0, 1)],
      swing: .15,
    ),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x8091C79A) : const Color(0x996FA477);
  @override
  double get wireWidth => 1.2;

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('vuon', Size(820, 300), _garden, x: .03, lift: 20),
    KitScene(
      'bo',
      Size(450, 330),
      _tulipBed,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .9,
      lightAlpha: .95,
    ),
  ];
  static const _strip = KitStrip(_grassSize, _grass);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- chậu tulip

  /// (gốc x, đầu hoa x, đầu hoa y, màu, cỡ, pha).
  static const _stems = [
    (54.0, 38.0, 46.0, _pink, 10.0, 0.0),
    (57.0, 51.0, 30.0, _rose, 11.0, .3),
    (63.0, 69.0, 26.0, _yellow, 11.0, .6),
    (66.0, 83.0, 42.0, _purple, 10.0, .15),
    (60.0, 61.0, 52.0, _coral, 9.0, .45),
  ];

  @override
  void prop(Canvas c, double v, double k) {
    final stem = stroke(const Color(0xFF4E9A5A), 1.9);
    for (final (bx, hx, hy, color, r, phase) in _stems) {
      final sway = 2.6 * wave(v, 2, phase) + .8 * wave(v, 5, phase);
      final head = Offset(hx + sway, hy + .3 * sway.abs());
      c.drawPath(
        Path()
          ..moveTo(bx, 88)
          ..quadraticBezierTo(
            bx + (hx - bx) * .2,
            (88 + hy) / 2,
            head.dx,
            head.dy + r * .6,
          ),
        stem,
      );
      _tulip(c, head, r, color, rot: sway * .03);
    }
    stampArea(c, 'vuonhoa.pot', const Rect.fromLTRB(22, 56, 98, 118), k, _pot);
    // bướm bay hình số 8
    final a = 2 * math.pi * v;
    _butterfly(
      c,
      Offset(60 + 36 * math.sin(a), 20 + 9 * math.sin(2 * a)),
      .95,
      .3 + .7 * (.5 + .5 * wave(v, 30)),
      tilt: .3 * math.cos(a),
    );
  }

  // ---------------------------------------------------------- hộp quà

  @override
  double get companionWidth => 58;

  @override
  void companion(Canvas c, double v, double k) {
    stampProp(c, 'vuonhoa.gift', companionWidth, k, _gift);
    placed(
      c,
      const Offset(46, 86),
      rot: .22 * wave(v, 2) + .06 * wave(v, 5, .2),
      () {
        c.drawLine(
          Offset.zero,
          const Offset(0, 11),
          stroke(const Color(0xFFB98A4E), .8),
        );
        placed(c, const Offset(0, 17), k: 11, () {
          c.drawPath(heartShape, fill(_rose));
          c.drawPath(heartShape, stroke(const Color(0xFFB0305A), .08));
          c.drawCircle(
            const Offset(-.2, -.22),
            .09,
            fill(Colors.white.thin(.7)),
          );
        });
      },
    );
    for (final (i, p) in const [
      Offset(8, 58),
      Offset(48, 54),
      Offset(28, 46),
    ].indexed) {
      twinkle(
        c,
        p,
        3.2,
        const Color(0xFFFFD36B),
        math.max(0, wave(v, 3, i * .33)),
      );
    }
  }
}

// ============================================================
// MÀU + HOA + BƯỚM
// ============================================================

const _pink = Color(0xFFF472A6);
const _rose = Color(0xFFE8457A);
const _yellow = Color(0xFFFFC93C);
const _purple = Color(0xFFA77BF3);
const _coral = Color(0xFFFF8A65);
const _leafLight = Color(0xFF7CC48A);
const _leafDeep = Color(0xFF3F9258);

final _petalShape = svg(
  'M0 -7 C4 -6 5 0 3 5 C1.5 7 -1.5 7 -3 5 C-5 0 -4 -6 0 -7 Z',
);

void _petal(Canvas c, Color color) {
  pour(c, _petalShape, [mix(color, Colors.white, .5), color]);
  c.drawLine(
    const Offset(0, -5),
    const Offset(0, 5),
    stroke(mix(color, Colors.black, .2).thin(.35), .6),
  );
}

/// Hoa cúc 12 cánh, tâm gốc toạ độ, bán kính [r].
void _daisy(Canvas c, double r, Color petal) {
  final p = fill(petal);
  final edge = stroke(const Color(0xFFB08A9A).thin(.35), math.max(.3, r * .04));
  for (var i = 0; i < 12; i++) {
    placed(c, Offset.zero, rot: i * math.pi / 6, () {
      final leaf = Rect.fromLTRB(-r * .17, -r, r * .17, -r * .2);
      c.drawOval(leaf, p);
      c.drawOval(leaf, edge);
    });
  }
  c.drawCircle(
    Offset.zero,
    r * .34,
    radial(r * .34, const [Color(0xFFFFE07A), Color(0xFFF2A413)], const [0, 1]),
  );
}

final _leafBlade = svg('M0 0 C3 -3 8 -4 11 0 C8 4 3 3 0 0 Z');

void _leafPair(Canvas c, bool dark) {
  final paint = shade(const Rect.fromLTRB(0, -4, 11, 4), const [
    _leafLight,
    _leafDeep,
  ]);
  for (final (x, rot) in const [(1.0, -.35), (-1.0, math.pi + .35)]) {
    placed(c, Offset(x, 0), rot: rot, () => c.drawPath(_leafBlade, paint));
  }
}

void _heartCharm(Canvas c, bool dark) {
  c.drawLine(
    Offset.zero,
    const Offset(0, 10),
    stroke(const Color(0xFFE9A2BE), .8),
  );
  placed(c, const Offset(0, 19), k: 15, () {
    c.drawPath(
      heartShape,
      shade(const Rect.fromLTRB(-.5, -.5, .5, .5), const [
        Color(0xFFFF9EC4),
        _rose,
      ]),
    );
    c.drawPath(heartShape, stroke(const Color(0xFFB0305A).thin(.6), .06));
    c.drawCircle(const Offset(-.22, -.24), .08, fill(Colors.white.thin(.75)));
  });
}

// Đầu hoa tulip, khung cao ~1.6, tâm gốc toạ độ.
final _tulipBack = svg('M-.35 -.5 L-.17 -.95 L0 -.6 L.17 -.95 L.35 -.5 Z');
final _tulipSide = svg(
  'M0 .7 C-.55 .65 -.68 .1 -.62 -.38 C-.6 -.7 -.5 -.85 -.42 -.95 '
  'C-.25 -.6 -.05 -.35 0 .1 Z',
);
final _tulipMid = svg(
  'M0 .72 C-.38 .68 -.4 .1 -.34 -.3 C-.3 -.6 -.1 -.8 0 -.9 '
  'C.1 -.8 .3 -.6 .34 -.3 C.4 .1 .38 .68 0 .72 Z',
);

/// Bộ màu của 1 đầu hoa, tạo 1 lần (vật chính vẽ lại mỗi khung).
final _tulipPaints = <Color, List<Paint>>{};

List<Paint> _paintsOf(Color color) => _tulipPaints.putIfAbsent(color, () {
  final light = mix(color, Colors.white, .45);
  final deep = mix(color, Colors.black, .22);
  return [
    fill(deep),
    shade(const Rect.fromLTRB(-.7, -.9, .1, .7), [light, color], across: true),
    shade(const Rect.fromLTRB(-.7, -.9, .1, .7), [
      mix(color, Colors.white, .2),
      deep,
    ], across: true),
    shade(const Rect.fromLTRB(-.4, -.9, .4, .72), [light, color]),
  ];
});

void _tulip(Canvas c, Offset p, double r, Color color, {double rot = 0}) {
  final paints = _paintsOf(color);
  placed(c, p, rot: rot, k: r, () {
    c.drawPath(_tulipBack, paints[0]);
    c.drawPath(_tulipSide, paints[1]);
    c.save();
    c.scale(-1, 1);
    c.drawPath(_tulipSide, paints[2]);
    c.restore();
    c.drawPath(_tulipMid, paints[3]);
  });
}

final _wingUp = svg('M0 -1 C2 -7 9 -9 10 -5 C11 -2 7 1 0 0 Z');
final _wingLow = svg('M0 0 C5 1 8 4 6 7 C4 9 1 6 0 1 Z');

/// Bướm nhìn từ trên, tâm [p]; [flap] = độ xoè cánh (0..1).
void _butterfly(
  Canvas c,
  Offset p,
  double s,
  double flap, {
  double tilt = 0,
  Color upper = _purple,
  Color lower = _yellow,
}) {
  placed(c, p, rot: tilt, k: s, () {
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side * flap, 1);
      c.drawPath(_wingUp, fill(upper));
      c.drawPath(_wingLow, fill(lower));
      c.drawPath(_wingUp, stroke(mix(upper, Colors.black, .35), .6));
      c.drawCircle(const Offset(6.5, -4.5), 1.1, fill(Colors.white.thin(.8)));
      c.restore();
    }
    c.drawOval(
      const Rect.fromLTRB(-.9, -4, .9, 4),
      fill(const Color(0xFF3A2A3A)),
    );
    final feeler = stroke(const Color(0xFF3A2A3A), .5);
    c.drawLine(const Offset(0, -3.5), const Offset(-2.4, -7.5), feeler);
    c.drawLine(const Offset(0, -3.5), const Offset(2.4, -7.5), feeler);
  });
}

// ============================================================
// CHẬU HOA + HỘP QUÀ
// ============================================================

void _pot(Canvas c) {
  groundShadow(c, 60, 58);
  // lá tulip
  for (final (x, dx, top) in const [
    (52.0, -16.0, 60.0),
    (68.0, 15.0, 62.0),
    (58.0, -6.0, 66.0),
  ]) {
    final blade = Path()
      ..moveTo(x - 3, 86)
      ..quadraticBezierTo(x + dx * .2, 74, x + dx, top)
      ..quadraticBezierTo(x + dx * .5, 76, x + 4, 86)
      ..close();
    pour(c, blade, const [_leafLight, _leafDeep]);
  }
  final body = svg(
    'M36 88 L84 88 L79 114 C78 116 76 117 74 117 L46 117 C44 117 42 116 41 114 Z',
  );
  pour(
    c,
    body,
    const [Color(0xFFF9C4D4), Color(0xFFE88AA8), Color(0xFFC9608A)],
    stops: const [0, .5, 1],
    across: true,
  );
  inside(c, body, () {
    final dot = fill(Colors.white.thin(.4));
    for (final (x, y) in const [
      (44.0, 106.0),
      (52.0, 112.0),
      (70.0, 108.0),
      (76.0, 113.0),
      (62.0, 113.5),
    ]) {
      c.drawCircle(Offset(x, y), 1.5, dot);
    }
    c.drawRect(
      const Rect.fromLTRB(30, 94, 90, 99),
      fill(const Color(0xFFFFF1F5)),
    );
  });
  final rim = RRect.fromLTRBR(32, 82, 88, 90, const Radius.circular(3));
  c.drawRRect(
    rim,
    shade(rim.outerRect, const [
      Color(0xFFF7B3C8),
      Color(0xFFFFE3EC),
      Color(0xFFD9779A),
    ], across: true),
  );
  ribbonBow(c, const Offset(60, 96.5), _rose, 9);
  placed(c, const Offset(60, 108.5), k: 7, () {
    c.drawPath(heartShape, fill(const Color(0xFFFFF1F5)));
  });
}

void _gift(Canvas c) {
  groundShadow(c, 27, 50);
  giftBox(
    c,
    const Rect.fromLTRB(6, 80, 48, 116),
    _pink,
    const Color(0xFFFFD36B),
    dots: true,
  );
  placed(
    c,
    const Offset(16, 100),
    rot: -.2,
    () => _daisy(c, 4.5, Colors.white),
  );
}

// ============================================================
// VƯỜN HOA
// ============================================================

void _garden(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);
  fading(c, area, Alignment.centerRight, .72, () {
    fading(c, area, Alignment.centerLeft, .76, () {
      // mặt trời sớm (nền tối: trăng non) sau đồi; quầng nằm gọn trong tranh
      const sun = Offset(520, 128);
      halo(c, sun, 126, const Color(0xFFFFD98A), dark ? .3 : .6);
      final disc = Rect.fromCircle(center: sun, radius: 27);
      c.drawOval(
        disc,
        shade(disc, [ink(0xFFFFF1CF, 0xFFFFF0BF), ink(0xFFE8C98A, 0xFFFFC98A)]),
      );
      // mây mỏng
      for (final (x, y, w) in const [
        (150.0, 96.0, 92.0),
        (372.0, 66.0, 70.0),
        (690.0, 88.0, 84.0),
      ]) {
        final cloud = Path()
          ..addRRect(
            RRect.fromLTRBR(x, y, x + w, y + 13, const Radius.circular(7)),
          )
          ..addOval(Rect.fromLTWH(x + w * .18, y - 11, w * .34, 24))
          ..addOval(Rect.fromLTWH(x + w * .42, y - 17, w * .36, 30));
        pour(c, cloud, [
          ink(0x40AFC3DA, 0xFFFFFFFF),
          ink(0x187F95B0, 0xFFE3EBF6),
        ]);
      }
      // đồi xa
      pour(
        c,
        svg(
          'M0 214 C100 176 200 172 290 192 C380 166 480 164 560 186 '
          'C640 166 740 168 820 196 L820 300 L0 300 Z',
        ),
        [ink(0xFF24423C, 0xFFCFE6D2), ink(0xFF1B3530, 0xFFB7D8BC)],
      );
      final crown = [ink(0xFF2E5A45, 0xFF8CC79A), ink(0xFF1F4234, 0xFF5FA474)];
      for (final (x, y, r) in const [
        (80.0, 212.0, 20.0),
        (112.0, 208.0, 26.0),
        (476.0, 188.0, 16.0),
        (704.0, 196.0, 22.0),
        (744.0, 200.0, 30.0),
      ]) {
        c.drawRect(
          Rect.fromLTRB(x - 2, y, x + 2, y + r * .9),
          fill(ink(0xFF3A2E2A, 0xFF8D6E5A)),
        );
        final o = Offset(x, y - r * .2);
        c.drawCircle(o, r, shade(Rect.fromCircle(center: o, radius: r), crown));
      }
      // nền ruộng + các luống hoa xa dần
      pour(c, svg('M0 222 C200 210 600 210 820 222 L820 300 L0 300 Z'), [
        ink(0xFF2C5A3E, 0xFF9FD3A0),
        ink(0xFF1E4430, 0xFF79BC82),
      ]);
      for (final (i, color) in const [
        _purple,
        _yellow,
        _pink,
        _coral,
        _rose,
      ].indexed) {
        final y0 = 222.0 + i * 7 + i * i * 1.3;
        final thick = 3.0 + i * 1.6;
        final band = Path()..moveTo(0, y0);
        for (var x = 0.0; x <= 820; x += 20) {
          band.lineTo(x, y0 + 2.5 * math.sin(x / 130 + i));
        }
        for (var x = 820.0; x >= 0; x -= 20) {
          band.lineTo(x, y0 + thick + 2.5 * math.sin(x / 130 + i));
        }
        band.close();
        c.drawPath(
          band,
          fill(mix(color, Colors.black, dark ? .3 : .05).thin(.85)),
        );
        final head = fill(mix(color, Colors.white, dark ? .05 : .3));
        final step = 9.0 - i;
        for (var x = (i * 3) % step; x < 820; x += step) {
          c.drawCircle(
            Offset(x, y0 + 1 + 2.5 * math.sin(x / 130 + i)),
            .9 + i * .4,
            head,
          );
        }
      }
      _cottage(c, 620, 236, dark);
      // hàng rào trắng
      final fence = fill(ink(0xFFB9C2C8, 0xFFFFFFFF));
      final shadow = stroke(ink(0xFF5D6A70, 0xFFB9C7C0), .8);
      for (var x = 40.0; x < 780; x += 14) {
        final post = polygon([
          Offset(x - 3, 276),
          Offset(x - 3, 260),
          Offset(x, 256),
          Offset(x + 3, 260),
          Offset(x + 3, 276),
        ]);
        c.drawPath(post, fence);
        c.drawPath(post, shadow);
      }
      for (final y in const [263.0, 271.0]) {
        final rail = Rect.fromLTRB(36, y, 784, y + 2.6);
        c.drawRect(rail, fence);
        c.drawRect(rail, shadow);
      }
      for (final (x, y, s) in const [
        (260.0, 120.0, 1.2),
        (330.0, 150.0, .9),
        (436.0, 122.0, 1.0),
      ]) {
        _butterfly(
          c,
          Offset(x, y),
          s,
          .85,
          tilt: .3,
          upper: _pink,
          lower: _yellow,
        );
      }
    });
  });
}

void _cottage(Canvas c, double x, double y, bool dark) {
  Color ink(int d, int l) => Color(dark ? d : l);
  const w = 74.0, h = 36.0;
  final wall = Rect.fromLTRB(x, y - h, x + w, y);
  c.drawRect(
    wall,
    shade(wall, [ink(0xFFCFC4C0, 0xFFFFF8F2), ink(0xFFA89C98, 0xFFF1E3D8)]),
  );
  final door = Rect.fromLTRB(x + w * .42, y - h * .62, x + w * .58, y);
  c.drawRRect(
    RRect.fromRectAndCorners(
      door,
      topLeft: const Radius.circular(5),
      topRight: const Radius.circular(5),
    ),
    fill(ink(0xFF6A4E5E, 0xFFB07A93)),
  );
  for (final cx in const [.2, .8]) {
    final win = Rect.fromCenter(
      center: Offset(x + w * cx, y - h * .58),
      width: 12,
      height: 10,
    );
    c.drawRect(
      win,
      fill(dark ? const Color(0xFFFFD27A) : const Color(0xFFBFE3F5)),
    );
    c.drawRect(win, stroke(ink(0xFF8A7C78, 0xFFFFFFFF), 1.2));
    for (var i = 0; i < 4; i++) {
      c.drawCircle(
        Offset(win.left + 1.5 + i * 3, win.bottom + 2),
        1.7,
        fill(i.isEven ? _pink : _yellow),
      );
    }
  }
  final roof = polygon([
    Offset(x - 8, y - h + 2),
    Offset(x + w / 2, y - h - 30),
    Offset(x + w + 8, y - h + 2),
  ]);
  pour(c, roof, [ink(0xFFB0577A, 0xFFF29BB8), ink(0xFF7E3A57, 0xFFD9668E)]);
  c.drawPath(roof, stroke(ink(0xFF7E3A57, 0xFFC4557C), 1));
  c.drawCircle(
    Offset(x + w / 2, y - h - 12),
    5,
    fill(ink(0xFF8A7C78, 0xFFFFF1F5)),
  );
}

/// Khóm tulip lớn góc phải + hoa cúc + bướm.
void _tulipBed(Canvas c, bool dark) {
  final leaf = dark
      ? const [Color(0xFF3E8A5C), Color(0xFF1F5A3B)]
      : const [_leafLight, _leafDeep];
  pour(
    c,
    svg('M120 330 C200 304 320 300 450 306 L450 330 Z'),
    dark
        ? const [Color(0xFF2C5A3E), Color(0xFF1E4430)]
        : const [Color(0xFF9FD3A0), Color(0xFF79BC82)],
  );
  const tulips = [
    (300.0, 252.0, 140.0, _rose, 24.0),
    (332.0, 318.0, 104.0, _pink, 27.0),
    (362.0, 380.0, 132.0, _yellow, 25.0),
    (394.0, 422.0, 176.0, _purple, 22.0),
    (270.0, 204.0, 190.0, _yellow, 22.0),
    (322.0, 290.0, 200.0, _purple, 24.0),
    (372.0, 350.0, 196.0, _coral, 23.0),
    (246.0, 178.0, 244.0, _pink, 20.0),
    (420.0, 434.0, 246.0, _rose, 20.0),
  ];
  final stemColor = Color(dark ? 0xFF3E8A5C : 0xFF4E9A5A);
  for (final (i, (bx, hx, hy, _, r)) in tulips.indexed) {
    final side = i.isEven ? 1.0 : -1.0;
    final blade = Path()
      ..moveTo(bx - 5, 332)
      ..quadraticBezierTo(bx + side * 46, 296, bx + side * 34, 226 + i * 8.0)
      ..quadraticBezierTo(bx + side * 16, 292, bx + 5, 332)
      ..close();
    pour(c, blade, leaf);
    c.drawPath(
      Path()
        ..moveTo(bx, 332)
        ..quadraticBezierTo(bx, (hy + 332) / 2, hx, hy + r * .6),
      stroke(stemColor, r * .16),
    );
  }
  for (final (_, hx, hy, color, r) in tulips) {
    _tulip(c, Offset(hx, hy), r, color, rot: (hx - 320) * .002);
  }
  for (final (x, y, r) in const [
    (180.0, 302.0, 10.0),
    (222.0, 318.0, 12.0),
    (262.0, 322.0, 9.0),
    (352.0, 320.0, 11.0),
    (410.0, 308.0, 10.0),
  ]) {
    placed(c, Offset(x, y), rot: x * .01, () => _daisy(c, r, Colors.white));
  }
  _butterfly(c, const Offset(170, 140), 1.5, .9, tilt: -.3);
}

// ============================================================
// THẢM CỎ
// ============================================================

const _grassSize = Size(360, 56);

void _grass(Canvas c, bool dark) {
  final area = Offset.zero & _grassSize;
  c.drawRect(
    area,
    shade(
      area,
      dark
          ? const [Color(0x00173226), Color(0xCC1B3A2B), Color(0xF0132A1F)]
          : const [Color(0x00D8EED8), Color(0xCCBFE2BF), Color(0xF0A5D3A5)],
      stops: const [0, .4, 1],
    ),
  );
  final rnd = math.Random(21);
  final blade = stroke(Color(dark ? 0xFF2F6A48 : 0xFF5FA36A), 1.2);
  for (var i = 0; i < 100; i++) {
    final x = rnd.nextDouble() * 360;
    final base = 34 + rnd.nextDouble() * 24;
    final h = 4 + rnd.nextDouble() * 9;
    final lean = (rnd.nextDouble() - .5) * 5;
    for (final dx in const [-360.0, 0.0, 360.0]) {
      c.drawLine(Offset(x + dx, base), Offset(x + dx + lean, base - h), blade);
    }
  }
  const colors = [_pink, _yellow, Colors.white, _purple];
  for (var i = 0; i < 22; i++) {
    final p = Offset(rnd.nextDouble() * 360, 28 + rnd.nextDouble() * 24);
    final color = colors[i % 4];
    for (final dx in const [-360.0, 0.0, 360.0]) {
      final o = p + Offset(dx, 0);
      for (var j = 0; j < 5; j++) {
        c.drawCircle(
          o + polar(j * 2 * math.pi / 5, 1.6),
          1.2,
          fill(color.thin(.9)),
        );
      }
      c.drawCircle(o, .9, fill(const Color(0xFFF2A413)));
    }
  }
}
