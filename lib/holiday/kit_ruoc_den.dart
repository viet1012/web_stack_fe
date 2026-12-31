import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Đêm rằm rước đèn: trăng tròn có bóng cây đa, xóm nhỏ, đoàn trẻ em cầm đèn
/// ông sao, đèn cá chép treo cần tre. Vật chính là đèn ông sao đung đưa, bên
/// cạnh đèn kéo quân có bóng ngựa chạy vòng.
class RuocDenKit extends HolidayKit {
  const RuocDenKit();

  @override
  String get id => 'ruocden';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    KitDrop(
      const Size(16, 16),
      (c, dark) => _leaf(c, const Color(0xFFF28C28)),
      weight: 2,
      min: .55,
      max: .95,
    ),
    KitDrop(
      const Size(16, 16),
      (c, dark) => _leaf(c, const Color(0xFFF7C238)),
      weight: 2,
      min: .55,
      max: .95,
    ),
    KitDrop(
      const Size(14, 14),
      (c, dark) => twinkle(
        c,
        Offset.zero,
        4.6,
        dark ? _glow : const Color(0xFFC98510),
        dark ? 1 : .95,
      ),
      weight: 3,
      flip: false,
      min: .5,
      max: 1,
    ),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 22000;

  // ---------------------------------------------------------- dây mép trên

  static final _hangs = [
    KitHang(
      const Size(40, 40),
      (c, dark) => halo(c, Offset.zero, 18, _glow, dark ? .55 : .35),
      at: const [(.17, 19, 1), (.5, 21, 1.15), (.83, 19, 1)],
      swing: 0,
      centered: true,
      blink: true,
    ),
    for (final (x, size, color) in const [
      (.17, 1.0, _red),
      (.5, 1.15, _yellow),
      (.83, 1.0, _pink),
    ])
      KitHang(const Size(34, 44), (c, dark) {
        c.drawLine(Offset.zero, const Offset(0, 6), stroke(_bamboo, .8));
        _starLantern(c, const Offset(0, 19), 13, color);
      }, at: [(x, 0, size)]),
    for (final (x, color) in const [(.335, _blue), (.665, _green)])
      KitHang(
        const Size(18, 32),
        (c, dark) => _roundLantern(c, color),
        at: [(x, 0, 1)],
        swing: .1,
      ),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x80D9B26A) : const Color(0x99A98452);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('trang', Size(820, 300), _moonVillage, x: .04, lift: 24),
    KitScene(
      'cachep',
      Size(450, 330),
      _carpScene,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .9,
      lightAlpha: .94,
    ),
  ];
  static const _strip = KitStrip(_meadowSize, _meadow);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- đèn ông sao

  @override
  void prop(Canvas c, double v, double k) {
    const hub = Offset(66, 44);
    final flick = .5 + .3 * wave(v, 7) + .2 * wave(v, 13, .4);
    final rot = .13 * wave(v, 2) + .04 * wave(v, 5, .3);
    breathe(c, hub, 52, .18 + .1 * flick);
    stampArea(
      c,
      'ruocden.pole',
      const Rect.fromLTRB(18, 40, 82, 118),
      k,
      _pole,
    );
    c.save();
    c.translate(hub.dx, hub.dy);
    c.rotate(rot);
    c.translate(-hub.dx, -hub.dy);
    stampArea(
      c,
      'ruocden.star',
      const Rect.fromLTRB(30, 6, 102, 82),
      k,
      (c) => _starLantern(c, hub, 33, _red, tassels: false),
    );
    c.restore();
    breathe(c, hub, 22, .35 + .25 * flick);
    // tua rua ở 2 cánh dưới, luôn rủ xuống
    for (final s in const [-1.0, 1.0]) {
      final tip = hub + polar(math.pi / 2 - s * .628 + rot, 33);
      placed(c, tip, rot: .22 * wave(v, 3, s * .2) - rot * .5, () {
        _tassel(c, 16, _yellow);
      });
    }
    for (final (i, p) in const [
      Offset(16, 30),
      Offset(108, 20),
      Offset(104, 88),
      Offset(22, 78),
    ].indexed) {
      twinkle(c, p, 3.4, _glow, math.max(0, wave(v, 3, i * .27)));
    }
  }

  // ---------------------------------------------------------- đèn kéo quân

  static final _panel = RRect.fromLTRBR(
    12,
    40,
    54,
    98,
    const Radius.circular(3),
  );

  @override
  double get companionWidth => 66;

  @override
  void companion(Canvas c, double v, double k) {
    final flick = .5 + .3 * wave(v, 6) + .2 * wave(v, 11, .3);
    breathe(c, const Offset(33, 68), 42, .16 + .1 * flick);
    stampProp(c, 'ruocden.keo.back', companionWidth, k, _keoBack);
    breathe(c, const Offset(33, 72), 20, .32 + .2 * flick);
    c.save();
    c.clipRRect(_panel);
    for (var i = 0; i < 3; i++) {
      final t = (v * 2 + i / 3) % 1;
      placed(
        c,
        Offset(2 + t * 62, 88 + 1.4 * wave(v, 12, i * .3)),
        () => _rider(c, wave(v, 24, i * .3)),
      );
    }
    c.restore();
    stampProp(c, 'ruocden.keo.front', companionWidth, k, _keoFront);
  }
}

// ============================================================
// MÀU + ĐÈN
// ============================================================

const _red = Color(0xFFE8414F);
const _yellow = Color(0xFFFFC93D);
const _pink = Color(0xFFFF6FA1);
const _green = Color(0xFF45BF85);
const _blue = Color(0xFF4F9BEA);
const _glow = Color(0xFFFFC35C);
const _bamboo = Color(0xFF9C7A3C);
const _shadowInk = Color(0xFF5A2A12);

final _leafShape = svg(
  'M0 -7 C4 -5 6 -1 4 3 C3 5 1 6 0 7 C-1 6 -3 5 -4 3 C-6 -1 -4 -5 0 -7 Z',
);

void _leaf(Canvas c, Color color) {
  pour(c, _leafShape, [
    mix(color, Colors.white, .25),
    mix(color, Colors.black, .15),
  ]);
  c.drawLine(
    const Offset(0, -6),
    const Offset(0, 7),
    stroke(mix(color, Colors.black, .3).thin(.6), .6),
  );
}

/// Đèn ông sao tâm [o]: giấy bóng kính căng trên khung tre, nến ở giữa.
void _starLantern(
  Canvas c,
  Offset o,
  double r,
  Color color, {
  bool tassels = true,
}) {
  final star = starShape(r, inner: .48);
  placed(c, o, () {
    c.drawPath(
      star,
      radial(
        r,
        [
          mix(color, const Color(0xFFFFF3C4), .6),
          color,
          mix(color, Colors.black, .22),
        ],
        const [0, .55, 1],
      ),
    );
    final rib = stroke(
      const Color(0xFF6B4A22).thin(.5),
      math.max(.5, r * .045),
    );
    for (var i = 0; i < 10; i++) {
      c.drawLine(
        Offset.zero,
        polar(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * .48),
        rib,
      );
    }
    c.drawPath(
      star,
      stroke(mix(color, Colors.black, .35), math.max(.6, r * .055)),
    );
    c.drawCircle(Offset.zero, r * .15, fill(const Color(0xFFFFF3C4)));
    if (tassels) {
      for (final s in const [-1.0, 1.0]) {
        placed(c, polar(math.pi / 2 - s * .628, r), () {
          _tassel(c, r * .8, color == _yellow ? _pink : _yellow);
        });
      }
    }
  });
}

/// Tua rua giấy, gốc toạ độ = chỗ buộc.
void _tassel(Canvas c, double len, Color color) {
  c.drawLine(Offset.zero, Offset(0, len * .22), stroke(color, .8));
  c.drawCircle(Offset(0, len * .22), len * .09, fill(color));
  final strand = stroke(color, math.max(.5, len * .05));
  for (var i = -2; i <= 2; i++) {
    c.drawLine(Offset(0, len * .28), Offset(i * len * .07, len), strand);
  }
}

void _roundLantern(Canvas c, Color color) {
  c.drawLine(Offset.zero, const Offset(0, 4), stroke(_bamboo, .8));
  c.drawRect(const Rect.fromLTRB(-3, 4, 3, 6), fill(const Color(0xFF6B4A22)));
  final body = Rect.fromCenter(
    center: const Offset(0, 14),
    width: 14,
    height: 16,
  );
  c.drawOval(
    body,
    Paint()
      ..shader = RadialGradient(
        colors: [
          mix(color, const Color(0xFFFFF3C4), .55),
          color,
          mix(color, Colors.black, .25),
        ],
        stops: const [0, .55, 1],
      ).createShader(body),
  );
  final rib = stroke(Colors.black.thin(.18), .6);
  for (final w in const [4.0, 9.0]) {
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: w, height: 16),
      rib,
    );
  }
  c.drawRect(
    const Rect.fromLTRB(-3, 21.5, 3, 23.5),
    fill(const Color(0xFF6B4A22)),
  );
  placed(c, const Offset(0, 23.5), () => _tassel(c, 8, _yellow));
}

// ============================================================
// CẦN ĐÈN + ĐÈN KÉO QUÂN
// ============================================================

void _pole(Canvas c) {
  groundShadow(c, 42, 40);
  final pole = svg('M40 117 L66 46');
  c.drawPath(pole, stroke(const Color(0xFF6B4A22), 3.8));
  c.drawPath(pole, stroke(const Color(0xFFD6B26A), 1.8));
  for (final t in const [.25, .55, .8]) {
    final p = Offset.lerp(const Offset(40, 117), const Offset(66, 46), t)!;
    c.drawLine(
      p + const Offset(-2.2, -.8),
      p + const Offset(2.2, .8),
      stroke(const Color(0xFF6B4A22), 1.2),
    );
  }
  // khóm cỏ ở chân cần
  final blade = stroke(const Color(0xFF4E9A5A), 1.6);
  for (final (x, dx, h) in const [
    (30.0, -5.0, 12.0),
    (34.0, -2.0, 16.0),
    (38.0, 1.0, 11.0),
    (44.0, 3.0, 15.0),
    (48.0, 6.0, 10.0),
    (52.0, 4.0, 7.0),
  ]) {
    c.drawPath(
      Path()
        ..moveTo(x, 118)
        ..quadraticBezierTo(x + dx * .3, 118 - h * .6, x + dx, 118 - h),
      blade,
    );
  }
}

void _keoBack(Canvas c) {
  groundShadow(c, 33, 56);
  final panel = RuocDenKit._panel;
  c.drawRRect(
    panel,
    shade(panel.outerRect, const [
      Color(0xFFFFE6A8),
      Color(0xFFFFC266),
      Color(0xFFF29A3A),
    ]),
  );
  // hoạ tiết mây mờ trên giấy
  final cloud = stroke(const Color(0xFFE07A2A).thin(.35), .9);
  c.drawPath(svg('M16 52 C20 48 24 48 26 52 C28 48 32 48 34 52'), cloud);
  c.drawPath(svg('M32 60 C36 56 40 56 42 60 C44 56 48 56 50 60'), cloud);
}

void _keoFront(Canvas c) {
  const wood = [Color(0xFFB7372F), Color(0xFF7E1F1B)];
  const goldEdge = Color(0xFFFFD36B);
  // khung trụ
  for (final x in const [10.0, 52.0]) {
    final post = Rect.fromLTRB(x, 36, x + 4, 102);
    c.drawRect(post, shade(post, wood, across: true));
  }
  final rib = stroke(const Color(0xFF7E1F1B).thin(.35), .8);
  c.drawLine(const Offset(25, 40), const Offset(25, 98), rib);
  c.drawLine(const Offset(41, 40), const Offset(41, 98), rib);
  // diềm răng cưa trên giấy
  final fringe = Path()..moveTo(14, 40);
  for (var x = 14.0; x < 52; x += 4) {
    fringe
      ..lineTo(x + 2, 45)
      ..lineTo(x + 4, 40);
  }
  c.drawPath(fringe, fill(goldEdge.thin(.9)));
  // mái cong + chóp
  final roof = svg(
    'M2 38 C8 38 12 34 16 28 L50 28 C54 34 58 38 64 38 L64 42 L2 42 Z',
  );
  pour(c, roof, wood);
  c.drawPath(
    svg('M2 38 C8 38 12 34 16 28 L50 28 C54 34 58 38 64 38'),
    stroke(goldEdge, 1.2),
  );
  c.drawLine(
    const Offset(33, 28),
    const Offset(33, 18),
    stroke(const Color(0xFF7E1F1B), 2),
  );
  c.drawCircle(const Offset(33, 17), 2.8, fill(goldEdge));
  // đế + chân
  final base = Rect.fromLTRB(6, 98, 60, 104);
  c.drawRect(base, shade(base, wood));
  c.drawLine(
    const Offset(6, 99.5),
    const Offset(60, 99.5),
    stroke(goldEdge, 1),
  );
  for (final x in const [12.0, 50.0]) {
    c.drawRect(Rect.fromLTRB(x, 104, x + 4, 116), fill(wood[1]));
  }
  // tua rua 2 góc mái
  for (final x in const [3.0, 63.0]) {
    placed(c, Offset(x, 40), () => _tassel(c, 14, _yellow));
  }
}

/// Bóng người cưỡi ngựa in trên giấy, chân chạm y = 0, quay sang phải.
void _rider(Canvas c, double gallop) {
  final ink = fill(_shadowInk.thin(.5));
  final leg = stroke(_shadowInk.thin(.5), 1.5);
  final g = 1.6 * gallop;
  c.drawOval(const Rect.fromLTRB(-7, -11, 7, -5), ink);
  c.drawPath(
    polygon(const [
      Offset(4, -10),
      Offset(9, -16),
      Offset(12.5, -15),
      Offset(8, -8),
    ]),
    ink,
  );
  for (final (x, d) in [(-5.0, g), (-2.5, -g), (3.5, -g), (6.0, g)]) {
    c.drawLine(Offset(x, -6), Offset(x + d, 0), leg);
  }
  c.drawLine(const Offset(-6.5, -9.5), Offset(-10, -5 + g * .4), leg);
  c.drawLine(
    const Offset(0, -11),
    const Offset(.5, -17),
    stroke(_shadowInk.thin(.5), 2.6),
  );
  c.drawCircle(const Offset(.8, -19.2), 2, ink);
  c.drawLine(
    const Offset(2, -15),
    const Offset(6, -25),
    stroke(_shadowInk.thin(.5), .9),
  );
}

// ============================================================
// TRĂNG RẰM + XÓM NHỎ + ĐOÀN RƯỚC ĐÈN
// ============================================================

void _moonVillage(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);
  fading(c, area, Alignment.centerRight, .74, () {
    fading(c, area, Alignment.centerLeft, .74, () {
      const moon = Offset(560, 92);
      // bán kính = khoảng cách tới mép trên tranh → quầng không bị cắt ngang
      halo(c, moon, 92, const Color(0xFFFFD98A), dark ? .75 : .8);
      final disc = Rect.fromCircle(center: moon, radius: 58);
      c.drawCircle(
        moon,
        58,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.25, -.3),
            colors: [Color(0xFFFFFBEA), Color(0xFFFFEDB5), Color(0xFFF5CF73)],
            stops: [0, .6, 1],
          ).createShader(disc),
      );
      inside(c, Path()..addOval(disc), () {
        // bóng cây đa trên mặt trăng
        final shadow = fill(const Color(0xFFC79A45).thin(.30));
        c.drawPath(
          svg(
            'M555 142 C557 128 556 116 552 104 L561 104 C559 118 562 130 567 142 Z',
          ),
          shadow,
        );
        for (final (x, y, r) in const [
          (540.0, 100.0, 15.0),
          (558.0, 90.0, 18.0),
          (577.0, 100.0, 14.0),
          (548.0, 112.0, 10.0),
          (570.0, 112.0, 11.0),
        ]) {
          c.drawCircle(Offset(x, y), r, shadow);
        }
        for (final (x, y, r) in const [
          (526.0, 66.0, 7.0),
          (592.0, 72.0, 5.0),
          (600.0, 126.0, 8.0),
        ]) {
          c.drawCircle(
            Offset(x, y),
            r,
            fill(const Color(0xFFE8BE62).thin(.35)),
          );
        }
      });
      // đồi xa
      pour(
        c,
        svg(
          'M0 222 C90 180 180 176 260 198 C340 168 430 170 500 194 '
          'C580 166 680 170 760 196 C790 192 810 198 820 204 L820 300 L0 300 Z',
        ),
        [ink(0xFF27345A, 0xFFD3DCEE), ink(0xFF1C2747, 0xFFBCC8E2)],
      );
      _banyan(c, 132, 248, dark);
      for (final (x, w, h) in const [
        (230.0, 70.0, 30.0),
        (652.0, 80.0, 34.0),
        (720.0, 56.0, 26.0),
      ]) {
        _house(c, x, 248, w, h, dark);
      }
      // đồi gần, đường làng
      pour(
        c,
        svg(
          'M0 250 C120 232 260 236 400 240 C540 244 680 236 820 248 L820 300 L0 300 Z',
        ),
        [ink(0xFF1D2B3E, 0xFFB7C9B4), ink(0xFF142030, 0xFF9DB79C)],
      );
      for (final (i, (x, h, color)) in const [
        (290.0, 30.0, _red),
        (336.0, 26.0, _yellow),
        (378.0, 32.0, _pink),
        (428.0, 28.0, _green),
        (470.0, 34.0, _blue),
        (516.0, 27.0, _yellow),
      ].indexed) {
        _child(c, Offset(x, 252), h, color, dark, i);
      }
    });
  });
}

void _banyan(Canvas c, double x, double y, bool dark) {
  final trunk = Color(dark ? 0xFF2A2230 : 0xFF8D7A72);
  final crown = dark
      ? const [Color(0xFF26453E), Color(0xFF17302B)]
      : const [Color(0xFF8FBF9A), Color(0xFF6A9F7A)];
  placed(c, Offset(x, y), () {
    c.drawPath(
      svg('M-14 0 C-10 -30 -6 -50 -4 -80 L6 -80 C8 -50 12 -30 18 0 Z'),
      fill(trunk),
    );
    final limb = stroke(trunk, 5);
    c.drawPath(svg('M0 -60 C-20 -74 -40 -80 -60 -82'), limb);
    c.drawPath(svg('M2 -66 C22 -80 44 -84 64 -84'), limb);
    final root = stroke(trunk.thin(.8), 1.2);
    for (final (dx, end) in const [
      (-52.0, -30.0),
      (-40.0, -18.0),
      (-30.0, -40.0),
      (34.0, -26.0),
      (46.0, -44.0),
      (56.0, -22.0),
    ]) {
      c.drawLine(Offset(dx, -80), Offset(dx + 2, end), root);
    }
    for (final (cx, cy, r) in const [
      (-56.0, -92.0, 26.0),
      (-28.0, -110.0, 32.0),
      (6.0, -118.0, 36.0),
      (40.0, -106.0, 30.0),
      (64.0, -90.0, 24.0),
      (-10.0, -92.0, 30.0),
      (24.0, -88.0, 28.0),
    ]) {
      final o = Offset(cx, cy);
      c.drawCircle(o, r, shade(Rect.fromCircle(center: o, radius: r), crown));
    }
  });
}

void _house(Canvas c, double x, double y, double w, double h, bool dark) {
  Color ink(int d, int l) => Color(dark ? d : l);
  final wall = Rect.fromLTRB(x, y - h, x + w, y);
  c.drawRect(
    wall,
    shade(wall, [ink(0xFF3B3A55, 0xFFF1E6CF), ink(0xFF2C2B42, 0xFFE2D3B5)]),
  );
  for (var i = 0; i < 2; i++) {
    final d = Rect.fromLTWH(
      x + w * (.2 + i * .42),
      y - h * .62,
      w * .18,
      h * .5,
    );
    halo(c, d.center, w * .25, const Color(0xFFFFB347), dark ? .5 : .35);
    c.drawRect(d, fill(const Color(0xFFFFD27A).thin(dark ? .9 : .8)));
  }
  final ridge = y - h - h * .62;
  final roof = polygon([
    Offset(x - 8, y - h + 2),
    Offset(x + w * .18, ridge),
    Offset(x + w * .82, ridge),
    Offset(x + w + 8, y - h + 2),
  ]);
  pour(c, roof, [ink(0xFF6B3A3A, 0xFFC4746A), ink(0xFF4A2626, 0xFFA65A50)]);
  final tile = stroke(Colors.black.thin(.16), .8);
  for (var t = .3; t < 1; t += .3) {
    final yy = ridge + (y - h + 2 - ridge) * t;
    c.drawLine(
      Offset(x - 8 * t + w * .18 * (1 - t), yy),
      Offset(x + w + 8 * t - w * .18 * (1 - t), yy),
      tile,
    );
  }
}

/// Bóng 1 em bé cầm đèn ông sao, chân tại [foot], cao [h].
void _child(Canvas c, Offset foot, double h, Color lantern, bool dark, int i) {
  final ink = Color(dark ? 0xFF121829 : 0xFF707A99);
  final step = i.isEven ? 1.0 : -1.0;
  final hip = foot - Offset(0, h * .42);
  final leg = stroke(ink, h * .1);
  c.drawLine(hip, foot + Offset(-3 * step, 0), leg);
  c.drawLine(hip, foot + Offset(3 * step, 0), leg);
  c.drawPath(
    polygon([
      hip + Offset(-h * .17, 0),
      foot - Offset(h * .07, h * .80),
      foot - Offset(-h * .07, h * .80),
      hip + Offset(h * .17, 0),
    ]),
    fill(ink),
  );
  c.drawCircle(foot - Offset(0, h * .9), h * .12, fill(ink));
  final hand = foot - Offset(-h * .12, h * .66);
  final lamp = foot + Offset(h * .5, -h * 1.32);
  c.drawLine(hand, lamp, stroke(ink, 1));
  halo(c, lamp, h * .6, _glow, dark ? .75 : .55);
  _starLantern(c, lamp, h * .22, lantern, tassels: false);
}

// ============================================================
// ĐÈN CÁ CHÉP
// ============================================================

void _carpScene(Canvas c, bool dark) {
  // gò cỏ
  pour(
    c,
    svg('M140 330 C220 302 330 296 450 304 L450 330 Z'),
    dark
        ? const [Color(0xFF1F3A34), Color(0xFF132622)]
        : const [Color(0xFFA8CFA0), Color(0xFF86B980)],
  );
  // cần tre
  final pole = svg('M436 332 C424 250 400 160 330 96');
  c.drawPath(pole, stroke(const Color(0xFF7A5A2A), 6));
  c.drawPath(pole, stroke(const Color(0xFFC9A25A), 3));
  final metric = pole.computeMetrics().first;
  for (final t in const [.2, .45, .7]) {
    final at = metric.getTangentForOffset(metric.length * t)!;
    final n = Offset(-at.vector.dy, at.vector.dx) * 4;
    c.drawLine(
      at.position - n,
      at.position + n,
      stroke(const Color(0xFF7A5A2A), 1.6),
    );
  }
  c.drawLine(
    const Offset(331, 98),
    const Offset(331, 136),
    stroke(const Color(0xFF6B4A22), 1.2),
  );
  halo(c, const Offset(300, 172), 130, _glow, dark ? .45 : .35);
  placed(c, const Offset(300, 172), k: 1.15, () => _carp(c));
  // đom đóm
  for (final (x, y) in const [
    (170.0, 270.0),
    (214.0, 300.0),
    (380.0, 286.0),
    (250.0, 250.0),
    (420.0, 250.0),
  ]) {
    halo(c, Offset(x, y), 7, const Color(0xFFD7F26B), dark ? .9 : .6);
  }
  // cỏ
  final rnd = math.Random(8);
  final blade = stroke(Color(dark ? 0xFF2F5A48 : 0xFF5E9A62), 1.6);
  for (var i = 0; i < 40; i++) {
    final x = 160 + rnd.nextDouble() * 290;
    final h = 8 + rnd.nextDouble() * 16;
    final lean = (rnd.nextDouble() - .5) * 10;
    c.drawPath(
      Path()
        ..moveTo(x, 331)
        ..quadraticBezierTo(x + lean * .3, 331 - h * .6, x + lean, 331 - h),
      blade,
    );
  }
}

final _carpBody = svg(
  'M-88 2 C-86 -22 -50 -38 -6 -34 C30 -31 56 -16 70 0 '
  'C56 14 30 30 -6 32 C-50 36 -86 24 -88 2 Z',
);
final _carpTail = svg(
  'M64 0 C78 -8 94 -32 114 -38 C104 -16 104 16 114 38 C94 32 78 8 64 0 Z',
);
final _carpFinTop = svg(
  'M-34 -32 C-18 -56 18 -54 42 -24 C20 -30 -6 -33 -34 -32 Z',
);
final _carpFinLow = svg('M-20 28 C-14 46 6 50 16 44 C10 38 2 32 -20 28 Z');

/// Đèn cá chép quay đầu sang trái, tâm thân tại gốc toạ độ.
void _carp(Canvas c) {
  const fin = [Color(0xFFFFD25E), Color(0xFFFF8A3D), Color(0xFFE5394D)];
  pour(c, _carpTail, fin, across: true);
  final vein = stroke(const Color(0xFFB0302A).thin(.35), 1);
  for (final y in const [-30.0, -16.0, 0.0, 16.0, 30.0]) {
    c.drawLine(const Offset(68, 0), Offset(110, y), vein);
  }
  pour(c, _carpFinTop, const [Color(0xFFFF8A3D), Color(0xFFE5394D)]);
  pour(c, _carpFinLow, const [Color(0xFFFF8A3D), Color(0xFFE5394D)]);
  pour(
    c,
    _carpBody,
    const [Color(0xFFFFC94A), Color(0xFFFF7A3D), Color(0xFFE23B4E)],
    stops: const [0, .5, 1],
  );
  inside(c, _carpBody, () {
    final scale = stroke(const Color(0xFFFFE6A0).thin(.7), 1.1);
    for (var col = 0; col < 9; col++) {
      for (var row = -3; row <= 3; row++) {
        final o = Offset(-40 + col * 12.0, row * 10.0 + (col.isOdd ? 5 : 0));
        c.drawArc(
          Rect.fromCircle(center: o, radius: 6.5),
          -math.pi / 2,
          math.pi,
          false,
          scale,
        );
      }
    }
    final frame = stroke(const Color(0xFF6B2A1A).thin(.18), 1);
    for (var x = -60.0; x < 70; x += 22) {
      c.drawLine(Offset(x, -40), Offset(x, 40), frame);
    }
    halo(c, const Offset(-4, 0), 60, const Color(0xFFFFF0B0), .45);
  });
  c.drawPath(_carpBody, stroke(const Color(0xFFB0302A).thin(.7), 1.4));
  c.drawPath(
    svg('M-58 -24 C-50 -10 -50 12 -58 24'),
    stroke(const Color(0xFFFFE6A0), 2),
  );
  c.drawCircle(const Offset(-72, -6), 7, fill(Colors.white));
  c.drawCircle(const Offset(-73, -6), 3.6, fill(const Color(0xFF1E1A1A)));
  c.drawCircle(const Offset(-74.5, -7.5), 1.2, fill(Colors.white));
  final whisker = stroke(const Color(0xFFFFD25E), 1.4);
  c.drawPath(svg('M-84 8 C-96 14 -100 24 -94 32'), whisker);
  c.drawPath(svg('M-80 12 C-86 22 -84 30 -78 36'), whisker);
  for (final (x, y) in const [(-14.0, 33.0), (30.0, 28.0)]) {
    placed(c, Offset(x, y), () => _tassel(c, 24, _yellow));
  }
}

// ============================================================
// BÃI CỎ ĐOM ĐÓM
// ============================================================

const _meadowSize = Size(360, 64);

void _meadow(Canvas c, bool dark) {
  final area = Offset.zero & _meadowSize;
  c.drawRect(
    area,
    shade(
      area,
      dark
          ? const [Color(0x00142030), Color(0xCC17283A), Color(0xF0101C2A)]
          : const [Color(0x00DCE8D8), Color(0xCCC5DCC0), Color(0xF0AFCDA9)],
      stops: const [0, .4, 1],
    ),
  );
  final rnd = math.Random(15);
  final blade = stroke(Color(dark ? 0xFF2F5A48 : 0xFF6FA477), 1.3);
  for (var i = 0; i < 110; i++) {
    final x = rnd.nextDouble() * 360;
    final base = 40 + rnd.nextDouble() * 26;
    final h = 5 + rnd.nextDouble() * 10;
    final lean = (rnd.nextDouble() - .5) * 6;
    for (final dx in const [-360.0, 0.0, 360.0]) {
      c.drawLine(Offset(x + dx, base), Offset(x + dx + lean, base - h), blade);
    }
  }
  for (var i = 0; i < 9; i++) {
    final p = Offset(rnd.nextDouble() * 360, 18 + rnd.nextDouble() * 34);
    for (final dx in const [-360.0, 0.0, 360.0]) {
      halo(c, p + Offset(dx, 0), 6, const Color(0xFFD7F26B), dark ? .85 : .55);
    }
  }
}
