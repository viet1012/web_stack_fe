import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';

/// Di sản Việt (Ngày Văn hóa 24/11): mặt trống đồng Đông Sơn, chim Lạc, Khuê
/// Văn Các cùng bia tiến sĩ, thuyền đua Đông Sơn, đàn nguyệt.
class DiSanKit extends HolidayKit {
  const DiSanKit();

  @override
  String get id => 'disan';

  // ---------------------------------------------------------- hạt rơi

  static final _drops = [
    KitDrop(
      const Size(12, 20),
      (c, dark) => lotusPetal(c..translate(0, 9), 18, lotusPink),
      weight: 3,
      max: .9,
    ),
    KitDrop(const Size(18, 18), _sunCoin, weight: 2, flip: false, max: .95),
    KitDrop(
      const Size(9, 9),
      (c, dark) => pour(c, svg('M-3 -2 L2 -3.4 L3.4 1 L-1 3.2 Z'), const [
        Color(0xFFFFE7A6),
        Color(0xFFD79A3A),
      ]),
      weight: 3,
      max: .9,
    ),
  ];

  @override
  List<KitDrop> get drops => _drops;
  @override
  double get density => 21000;

  // ---------------------------------------------------------- dây mép trên

  static final _hangs = [
    KitHang(const Size(24, 18), _miniHat, at: const [(.14, 0, 1), (.86, 0, 1)]),
    for (final (x, color) in const [
      (.32, Color(0xFFE2557A)),
      (.5, _patina),
      (.68, Color(0xFFF0A93A)),
    ])
      KitHang(
        const Size(26, 20),
        (c, dark) => _miniFan(c, color),
        at: [(x, 0, 1)],
        swing: .09,
      ),
    KitHang(
      const Size(10, 18),
      (c, dark) => _knot(c),
      at: const [
        (.01, 0, 1),
        (.23, 0, .9),
        (.41, 0, .9),
        (.59, 0, .9),
        (.77, 0, .9),
      ],
    ),
  ];

  @override
  List<KitHang> get hangs => _hangs;
  @override
  Color wireColor(bool dark) =>
      dark ? const Color(0x80C99B55) : const Color(0x99A87B3C);

  // ---------------------------------------------------------- phong cảnh

  static const _scenes = [
    KitScene('kvc', Size(820, 300), _temple, x: .04, lift: 30, maxWidth: .92),
    KitScene(
      'thuyen',
      Size(450, 330),
      _boatScene,
      x: 1,
      front: true,
      maxWidth: .42,
      darkAlpha: .88,
      lightAlpha: .92,
    ),
  ];
  static const _strip = KitStrip(_bandSize, _band);

  @override
  List<KitScene> get scenes => _scenes;
  @override
  KitStrip get strip => _strip;

  // ---------------------------------------------------------- trống đồng

  @override
  void prop(Canvas c, double v, double k) {
    const o = Offset(60, 55), r = 48.0;
    stampProp(c, 'disan.stand', 120, k, _stand);
    const disc = Rect.fromLTRB(-r - 1, -r - 1, r + 1, r + 1);
    placed(c, o, () {
      stampArea(
        c,
        'disan.face',
        disc,
        k,
        (c) => paintDrumFace(c, r, birds: false),
      );
    });
    // vòng chim Lạc: xoay đúng 1/8 vòng thì trùng lại hình đầu → lặp êm
    placed(c, o, rot: -v * math.pi / 4, () {
      stampArea(c, 'disan.birds', disc, k, (c) => _birdRing(c, r));
    });
    // vệt sáng lướt qua mặt đồng
    final sweep = (v * 2) % 1;
    if (sweep < .3) {
      c.save();
      c.clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)));
      c.translate(-10 + 140 * sweep / .3, 55);
      c.rotate(.42);
      c.drawRect(const Rect.fromLTRB(-9, -70, 9, 70), _gleam);
      c.restore();
    }
    breathe(c, o, 15, .30 + .22 * wave(v, 3));
  }

  // ---------------------------------------------------------- đàn nguyệt

  @override
  double get companionWidth => 58;

  @override
  void companion(Canvas c, double v, double k) {
    groundShadow(c, 27, 42);
    stampProp(c, 'disan.lute', companionWidth, k, _lute);
    // tua lụa ở đầu đàn
    placed(c, const Offset(35.5, 17), rot: .10 * wave(v, 2), () {
      stampArea(c, 'disan.tassel', const Rect.fromLTRB(-5, 0, 5, 30), k, (c) {
        c.drawLine(Offset.zero, const Offset(0, 9), stroke(_gold, .9));
        c.drawCircle(const Offset(0, 10), 2.3, fill(_gold));
        for (var i = -3; i <= 3; i++) {
          c.drawLine(
            Offset(i * .5, 12),
            Offset(i * 1.05, 28 - i.abs() * .5),
            stroke(i.isEven ? _lacquer : const Color(0xFFE2557A), 1),
          );
        }
      });
    });
    // nốt nhạc bay lên
    for (var i = 0; i < 3; i++) {
      final t = (v * 2 + i / 3) % 1;
      final at = Offset(44 + 7 * t + 3 * wave(v, 4, i * .31), 84 - 58 * t);
      _note(c, at, .8 + .25 * t, math.sin(math.pi * t), i.isEven);
    }
  }
}

// ============================================================
// MÀU + ĐỒ NHỎ
// ============================================================

const _patina = Color(0xFF23A094);
const _gold = Color(0xFFF1C76B);
const _lacquer = Color(0xFFB93A3F);
const _bronze = [Color(0xFFF3D28C), Color(0xFFC58B41), Color(0xFF7C5026)];
const _etch = Color(0xFF4B2F14);

final _gleam = shade(const Rect.fromLTRB(-9, 0, 9, 1), across: true, const [
  Color(0x00FFFFFF),
  Color(0x70FFF6DA),
  Color(0x00FFFFFF),
]);

void _sunCoin(Canvas c, bool dark) {
  c.drawCircle(Offset.zero, 7.6, radial(7.6, _bronze, const [0, .6, 1]));
  c.drawPath(_rays(8, 5.4, 2.3), fill(const Color(0xFFFFF0C0)));
  c.drawCircle(Offset.zero, 6.6, stroke(_etch.thin(.6), .6));
}

void _miniHat(Canvas c, bool dark) {
  c.drawLine(Offset.zero, const Offset(0, 3), stroke(_gold, .7));
  final cone = svg('M0 2.5 L11 13 Q0 17 -11 13 Z');
  pour(c, cone, const [Color(0xFFFFF3D0), Color(0xFFDDB774)]);
  inside(c, cone, () {
    for (final t in const [.35, .55, .75]) {
      final y = 2.5 + 11 * t, w = 11 * t;
      c.drawPath(
        svg('M${-w} $y Q0 ${y + 3 * t} $w $y'),
        stroke(const Color(0xFFA87B3C).thin(.6), .6),
      );
    }
  });
  c.drawPath(cone, stroke(const Color(0xFF9A6B2F).thin(.7), .6));
}

void _miniFan(Canvas c, Color color) {
  c.drawLine(Offset.zero, const Offset(0, 4), stroke(_gold, .7));
  // quạt xoè úp xuống: nan toả từ chốt ở trên
  const pivot = Offset(0, 4);
  Offset rim(double a, double d) => pivot + polar(math.pi / 2 + a, d);
  final sheet = Path()..moveTo(rim(-1.1, 5).dx, rim(-1.1, 5).dy);
  for (var i = 0; i <= 10; i++) {
    final p = rim(-1.1 + .22 * i, 13.5);
    sheet.lineTo(p.dx, p.dy);
  }
  for (var i = 10; i >= 0; i--) {
    final p = rim(-1.1 + .22 * i, 5);
    sheet.lineTo(p.dx, p.dy);
  }
  sheet.close();
  pour(c, sheet, [mix(color, Colors.white, .25), color]);
  for (var i = 0; i <= 10; i += 2) {
    c.drawLine(
      pivot,
      rim(-1.1 + .22 * i, 13.2),
      stroke(const Color(0xFF6B4423).thin(.75), .6),
    );
  }
  c.drawPath(sheet, stroke(_gold, .7));
  c.drawCircle(pivot, 1.1, fill(_gold));
}

/// Nút thắt đồng tâm + tua.
void _knot(Canvas c) {
  c.drawLine(Offset.zero, const Offset(0, 3), stroke(_gold, .7));
  placed(c, const Offset(0, 6), rot: math.pi / 4, () {
    c.drawRect(
      const Rect.fromLTRB(-2.6, -2.6, 2.6, 2.6),
      stroke(_lacquer, 1.4),
    );
    c.drawRect(const Rect.fromLTRB(-1, -1, 1, 1), fill(_gold));
  });
  for (final x in const [-1.4, 0.0, 1.4]) {
    c.drawLine(Offset(x * .5, 9.6), Offset(x, 16.5), stroke(_lacquer, .9));
  }
}

void _note(Canvas c, Offset p, double k, double alpha, bool pair) {
  // vàng đậm: đọc được trên cả nền sáng lẫn tối
  final tone = const Color(0xFFDD9A34).thin(alpha);
  final ink = fill(tone), line = stroke(tone, 1.1);
  placed(c, p, k: k, () {
    c.drawOval(const Rect.fromLTRB(-3, -1.8, 1.4, 1.8), ink);
    c.drawLine(const Offset(1, 0), const Offset(1, -10), line);
    if (pair) {
      c.drawOval(const Rect.fromLTRB(4, -3, 8.4, .6), ink);
      c.drawLine(const Offset(8, -1.2), const Offset(8, -11.6), line);
      c.drawLine(const Offset(1, -10), const Offset(8, -11.6), stroke(tone, 2));
    } else {
      c.drawPath(svg('M1 -10 Q2 -7 5.6 -5.6'), line);
    }
  });
}

// ============================================================
// HOẠ TIẾT ĐÔNG SƠN
// ============================================================

/// Sao [n] cánh nhọn, bán kính ngoài [r], trong [r0].
Path _rays(int n, double r, double r0) => polygon([
  for (var i = 0; i < n * 2; i++)
    polar(-math.pi / 2 + i * math.pi / n, i.isEven ? r : r0),
]);

/// Chim Lạc bay sang phải, dài ~110, gốc toạ độ = giữa thân.
final _bird = svg(
  'M54 -3 L31 -7 C28 -11 23 -12 19 -10 C10 -18 -2 -22 -12 -21 '
  'C-2 -17 7 -11 12 -5 C8 -4 5 -4 2 -5 L-13 -38 C-19 -40 -25 -38 -27 -34 '
  'L-17 -4 L-32 -3 L-58 -11 L-61 1 L-58 12 L-32 6 L-15 7 '
  'L-22 32 C-19 35 -13 35 -10 33 L6 7 C12 6 17 2 20 -1 C25 0 28 -1 31 -3 Z',
);

void paintLacBird(Canvas c, Color color, Color line) {
  c.drawPath(_bird, fill(color));
  // vân cánh, đuôi, mắt
  final cut = stroke(line, 1.8);
  c.drawPath(
    svg(
      'M-18 -33 L-7 -7 M-23 -30 L-13 -7 M-14 29 L-3 9 M-18 27 L-9 10 '
      'M-54 -6 L-35 0 M-55 1 L-35 2 M-54 7 L-35 3',
    ),
    cut,
  );
  c.drawCircle(const Offset(23, -6), 1.8, fill(line));
}

/// Vòng 8 chim Lạc bay ngược chiều kim đồng hồ trên mặt trống bán kính [r].
void _birdRing(Canvas c, double r) {
  for (var i = 0; i < 8; i++) {
    placed(c, Offset.zero, rot: i * math.pi / 4, () {
      placed(c, Offset(0, -r * .615), k: r * .0040, () {
        c.scale(-1, 1);
        paintLacBird(c, _etch.thin(.92), const Color(0xFFF3D28C));
      });
    });
  }
}

/// Mặt trống đồng bán kính [r], tâm tại gốc toạ độ.
void paintDrumFace(Canvas c, double r, {bool birds = true}) {
  c.drawCircle(Offset.zero, r, radial(r, _bronze, const [0, .62, 1]));
  final thin = stroke(_etch.thin(.75), r * .011);
  // nền xanh đồng của vành chim
  c.drawCircle(Offset.zero, r * .615, stroke(_patina.thin(.30), r * .25));

  void ring(double at) => c.drawCircle(Offset.zero, r * at, thin);
  void ticks(double from, double to, int n) {
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      c.drawLine(polar(a, r * from), polar(a, r * to), thin);
    }
  }

  void dots(double at, int n, double size) {
    for (var i = 0; i < n; i++) {
      final p = polar(i * 2 * math.pi / n, r * at);
      c.drawCircle(p, r * size, thin);
      c.drawCircle(p, r * size * .3, fill(_etch.thin(.8)));
    }
  }

  void teeth(double from, double to, int n) {
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n, half = math.pi / n;
      p.addPolygon([
        polar(a - half, r * from),
        polar(a, r * to),
        polar(a + half, r * from),
      ], true);
    }
    c.drawPath(p, fill(_etch.thin(.62)));
  }

  // mặt trời 14 cánh
  c.drawPath(_rays(14, r * .29, r * .115), fill(const Color(0xFFFFF3C9)));
  c.drawPath(_rays(14, r * .29, r * .115), thin);
  c.drawCircle(Offset.zero, r * .10, fill(const Color(0xFFFFFAE6)));
  ring(.31);
  dots(.355, 30, .028);
  ring(.40);
  ticks(.40, .455, 72);
  ring(.455);
  ring(.475);
  ring(.755);
  ring(.775);
  ticks(.775, .825, 108);
  ring(.825);
  dots(.868, 60, .028);
  ring(.91);
  teeth(.915, .965, 60);
  c.drawCircle(Offset.zero, r * .985, stroke(_bronze.first, r * .028));
  c.drawCircle(Offset.zero, r, stroke(_etch.thin(.8), r * .014));
  if (birds) _birdRing(c, r);
}

/// Giá gỗ sơn son đỡ mặt trống.
void _stand(Canvas c) {
  groundShadow(c, 60, 92);
  const wood = [Color(0xFFC0494A), Color(0xFF7E1F2A)];
  for (final s in const [-1.0, 1.0]) {
    c.save();
    c.translate(60, 0);
    c.scale(s, 1);
    final leg = svg(
      'M44 40 C56 60 54 88 40 104 L46 112 L30 112 C32 100 44 84 42 62 Z',
    );
    pour(c, leg, wood);
    c.drawPath(svg('M47 50 C54 68 50 90 38 104'), stroke(_gold, 1));
    c.restore();
  }
  final base = RRect.fromLTRBR(14, 108, 106, 117, const Radius.circular(3));
  c.drawRRect(base, shade(base.outerRect, wood));
  c.drawLine(const Offset(18, 111), const Offset(102, 111), stroke(_gold, 1.1));
  final cloud = svg('M42 108 C46 98 54 104 60 97 C66 104 74 98 78 108 Z');
  pour(c, cloud, wood);
  c.drawPath(cloud, stroke(_gold, 1));
}

/// Đàn nguyệt dựng hơi nghiêng.
void _lute(Canvas c) => placed(c, const Offset(27, 116), rot: .09, () {
  c.translate(-27, -116);
  const dark = [Color(0xFF8A4A2B), Color(0xFF5A2A1B), Color(0xFF3B1A12)];
  // cần đàn + phím
  const neck = Rect.fromLTRB(24.2, 14, 29.8, 80);
  c.drawRect(neck, shade(neck, dark, across: true));
  // đầu đàn cong hình lá đề
  final head = svg('M23.5 22 C22 12 23 6 27 2 C31 6 32 12 30.5 22 Z');
  pour(c, head, dark);
  c.drawPath(head, stroke(_gold, .8));
  for (final (y, s) in const [
    (9.5, -1.0),
    (13.5, 1.0),
    (17.5, -1.0),
    (21.5, 1.0),
  ]) {
    c.drawLine(
      Offset(27, y),
      Offset(27 + 9.5 * s, y - .8),
      stroke(dark[1], 1.8),
    );
    c.drawCircle(Offset(27 + 9.5 * s, y - .8), 1.7, fill(_gold));
  }
  for (var i = 0; i < 8; i++) {
    final y = 30.0 + i * 5.6 - i * i * .06;
    c.drawLine(
      Offset(23.4, y),
      Offset(30.6, y),
      stroke(const Color(0xFFF6E3B8), 1.2),
    );
  }
  // bầu đàn tròn như trăng rằm
  const o = Offset(27, 93);
  c.drawCircle(o, 22.5, fill(dark[1]));
  placed(c, o, () {
    const face = [Color(0xFFFFE9B8), Color(0xFFEDC27A), Color(0xFFCB9449)];
    c.drawCircle(Offset.zero, 20.6, radial(21, face, const [0, .62, 1]));
    final grain = stroke(const Color(0xFFB07A35).thin(.35), .6);
    for (final x in const [-14.0, -9.0, -4.5, 4.5, 9.0, 14.0]) {
      final h = math.sqrt(19.5 * 19.5 - x * x);
      c.drawLine(Offset(x, -h), Offset(x, h), grain);
    }
    c.drawCircle(Offset.zero, 18.2, stroke(_lacquer.thin(.55), .8));
    // hoa văn 2 bên + ngựa đàn
    for (final s in const [-1.0, 1.0]) {
      placed(c, Offset(10.5 * s, -3), k: .092, () {
        c.scale(s, 1);
        paintLacBird(c, _lacquer.thin(.8), const Color(0xFFFFE9B8));
      });
    }
    c.drawRRect(
      RRect.fromLTRBR(-7.5, 9.5, 7.5, 12.5, const Radius.circular(1.2)),
      fill(dark[0]),
    );
  });
  for (final dx in const [-1.2, 1.2]) {
    c.drawLine(
      Offset(27 + dx, 10),
      Offset(27 + dx, 104),
      stroke(const Color(0xFFFFFBEF).thin(.9), .55),
    );
  }
});

// ============================================================
// DẢI HOA VĂN CHÂN TRANG
// ============================================================

const _bandSize = Size(96, 66);

/// Dải hoa văn thạp đồng: răng cưa, vòng tròn tiếp tuyến, vạch lược.
void _band(Canvas c, bool dark) {
  const w = 96.0, h = 66.0;
  final area = Offset.zero & _bandSize;
  final line = dark ? const Color(0xFFD9A85A) : const Color(0xFF9A6A2A);
  c.drawRect(
    const Rect.fromLTRB(0, 10, w, h),
    shade(
      area,
      dark
          ? const [Color(0xCC123F3D), Color(0xF20A2524)]
          : const [Color(0xD9CFE9E2), Color(0xF2A9D3C9)],
    ),
  );
  final thin = stroke(line.thin(.85), 1.1)..strokeCap = StrokeCap.butt;
  final soft = fill(line.thin(.62));
  final up = Path(), down = Path();
  for (var x = 0.0; x < w; x += 12) {
    up.addPolygon([Offset(x, 10), Offset(x + 6, 1), Offset(x + 12, 10)], true);
    down.addPolygon([
      Offset(x, 50),
      Offset(x + 6, 58),
      Offset(x + 12, 50),
    ], true);
  }
  c.drawPath(up, soft);
  c.drawPath(down, soft);
  for (final y in const [11.0, 14.5, 45.5, 49.0, 61.0]) {
    c.drawLine(Offset(0, y), Offset(w, y), thin);
  }
  // vòng tròn đồng tâm nối nhau bằng tiếp tuyến
  for (var i = -1; i <= 4; i++) {
    final o = Offset(12 + i * 24.0, 30);
    c.drawCircle(o, 8.6, thin);
    c.drawCircle(o, 5, thin);
    c.drawCircle(o, 1.6, soft);
    c.drawLine(o + const Offset(2, -8.4), o + const Offset(22, 8.4), thin);
  }
  for (var x = 2.0; x < w; x += 4) {
    c.drawLine(Offset(x, 14.5), Offset(x, 18), thin);
    c.drawLine(Offset(x, 42), Offset(x, 45.5), thin);
  }
}

// ============================================================
// KHUÊ VĂN CÁC + BIA TIẾN SĨ
// ============================================================

void _temple(Canvas c, bool dark) {
  const area = Rect.fromLTWH(0, 0, 820, 300);
  Color ink(int d, int l) => Color(dark ? d : l);

  // mặt trống đồng như vầng mặt trời
  halo(
    c,
    const Offset(476, 142),
    142,
    const Color(0xFFFFC76B),
    dark ? .55 : .60,
  );
  fading(c, area, Alignment.bottomCenter, .55, () {
    c.saveLayer(area, Paint()..color = Colors.white.thin(dark ? .72 : .66));
    placed(c, const Offset(476, 142), () => paintDrumFace(c, 128));
    c.restore();
  });
  // đàn chim Lạc bay
  for (final (x, y, k, rot) in const [
    (92.0, 96.0, .52, -.10),
    (166.0, 58.0, .66, -.14),
    (196.0, 118.0, .40, -.06),
    (690.0, 66.0, .56, -.12),
    (756.0, 112.0, .42, -.08),
  ]) {
    placed(c, Offset(x, y), rot: rot, k: k, () {
      paintLacBird(c, ink(0xFFE0AE62, 0xFFA26E2B), ink(0xFF4B2F14, 0xFFFFE9BE));
    });
  }

  for (final (x, r, seed) in const [
    (82.0, 42.0, 3),
    (142.0, 34.0, 5),
    (706.0, 46.0, 8),
    (764.0, 32.0, 2),
  ]) {
    _oldTree(c, Offset(x, 246), r, seed, dark);
  }

  final brick = [ink(0xFFB9674C, 0xFFE2A184), ink(0xFF7B3E30, 0xFFC27A5D)];
  final tile = [ink(0xFFB45F3F, 0xFFD98A62), ink(0xFF6E3426, 0xFFAF5F41)];
  final pale = ink(0xFFE2C9A0, 0xFFFFF6E4);

  // tường thấp + cổng phụ hai bên
  for (final (l, r) in const [(96.0, 222.0), (378.0, 696.0)]) {
    final wall = Rect.fromLTRB(l, 206, r, 252);
    c.drawRect(wall, shade(wall, brick));
    _tiles(c, l - 5, r + 5, 197, 207, 3, tile, pale);
  }
  for (final x in const [150.0, 640.0]) {
    final gate = Rect.fromLTRB(x - 25, 176, x + 25, 252);
    c.drawRect(gate, shade(gate, brick));
    final arch = Path()
      ..moveTo(x - 12, 252)
      ..lineTo(x - 12, 212)
      ..arcToPoint(Offset(x + 12, 212), radius: const Radius.circular(12))
      ..lineTo(x + 12, 252)
      ..close();
    pour(c, arch, [ink(0xFFFFCF7D, 0xFFFFF0CC), ink(0xFFB4672F, 0xFFF0C48A)]);
    c.drawPath(arch, stroke(pale.thin(.8), 1.4));
    _tiles(c, x - 34, x + 34, 158, 178, 8, tile, pale);
  }

  // bia tiến sĩ trên lưng rùa
  for (final (i, x) in const [424.0, 470.0, 516.0, 562.0].indexed) {
    _stele(c, Offset(x, 250), i, dark);
  }

  // Khuê Văn Các: 4 trụ gạch, gác gỗ, 2 tầng mái
  for (final (x, w, y) in const [
    (262.0, 15.0, 244.0),
    (323.0, 15.0, 244.0),
    (232.0, 22.0, 252.0),
    (346.0, 22.0, 252.0),
  ]) {
    final front = w > 20;
    final post = Rect.fromLTRB(x, 156, x + w, y);
    c.drawRect(
      post,
      shade(
        post,
        front ? brick : [for (final b in brick) mix(b, Colors.black, .28)],
      ),
    );
    if (front) {
      c.drawRect(post.deflate(4), stroke(pale.thin(.55), 1.2));
      final cap = Rect.fromLTRB(x - 3, 152, x + w + 3, 158);
      c.drawRect(cap, fill(pale));
    }
  }
  final timber = [ink(0xFFA8483C, 0xFFC9584A), ink(0xFF6A2227, 0xFF94343A)];
  const floor = Rect.fromLTRB(226, 146, 374, 153);
  c.drawRect(floor, shade(floor, timber));
  const room = Rect.fromLTRB(248, 88, 352, 146);
  c.drawRect(room, shade(room, timber));
  // cửa sổ tròn toả tia sao Khuê
  halo(c, const Offset(300, 116), 40, const Color(0xFFFFD27A), dark ? .75 : .5);
  placed(c, const Offset(300, 116), () {
    c.drawCircle(
      Offset.zero,
      20,
      radial(
        20,
        const [Color(0xFFFFF6CF), Color(0xFFFFCB66), Color(0xFFE08C35)],
        const [0, .6, 1],
      ),
    );
    final bar = stroke(timber.last, 2);
    for (var i = 0; i < 12; i++) {
      c.drawLine(polar(i * math.pi / 6, 7), polar(i * math.pi / 6, 19.5), bar);
    }
    c.drawCircle(Offset.zero, 6.6, stroke(timber.last, 2));
    c.drawCircle(Offset.zero, 20, stroke(_gold, 2.4));
  });
  for (final x in const [254.0, 346.0]) {
    c.drawLine(Offset(x, 90), Offset(x, 146), stroke(_gold.thin(.7), 1.4));
  }
  // lan can
  for (var x = 230.0; x <= 370; x += 7) {
    c.drawLine(Offset(x, 136), Offset(x, 146), stroke(timber.first, 1.5));
  }
  c.drawLine(
    const Offset(228, 135),
    const Offset(372, 135),
    stroke(_gold, 1.8),
  );
  _tiles(c, 218, 382, 68, 92, 14, tile, pale);
  const attic = Rect.fromLTRB(268, 56, 332, 70);
  c.drawRect(attic, shade(attic, timber));
  _tiles(c, 244, 356, 32, 58, 12, tile, pale);
  // mặt nguyệt trên nóc
  c.drawCircle(const Offset(300, 26), 6, fill(_gold));
  c.drawPath(
    _rays(10, 11, 6).shift(const Offset(300, 26)),
    fill(_gold.thin(.55)),
  );

  // nền gạch, mờ dần xuống dưới
  const ground = Rect.fromLTRB(20, 250, 800, 300);
  fading(c, ground, Alignment.centerRight, .85, () {
    fading(c, ground, Alignment.centerLeft, .85, () {
      c.drawRect(
        ground,
        shade(ground, [
          ink(0xFF7A5440, 0xFFDDB594),
          ink(0x007A5440, 0x00DDB594),
        ]),
      );
      c.drawLine(ground.topLeft, ground.topRight, stroke(pale.thin(.7), 1.6));
    });
  });
}

/// Mái ngói cong: bờ nóc ở [top], diềm ở [low], đầu đao hết lên [lift].
void _tiles(
  Canvas c,
  double l,
  double r,
  double top,
  double low,
  double lift,
  List<Color> tone,
  Color ridge,
) {
  final m = (l + r) / 2, inset = (r - l) * .16, sag = (low - top) * .30;
  final roof = Path()
    ..moveTo(l + inset, top)
    ..lineTo(r - inset, top)
    ..quadraticBezierTo(r - inset * .5, low - sag, r, low - lift)
    ..quadraticBezierTo(r - inset * .7, low + 1, m, low)
    ..quadraticBezierTo(l + inset * .7, low + 1, l, low - lift)
    ..quadraticBezierTo(l + inset * .5, low - sag, l + inset, top)
    ..close();
  pour(c, roof, tone);
  inside(c, roof, () {
    for (var x = l; x < r; x += 5) {
      final t = (x - m) / (r - l);
      c.drawLine(
        Offset(m + t * (r - l) * .72, top),
        Offset(m + t * (r - l) * 1.05, low),
        stroke(Colors.black.thin(.22), 1),
      );
    }
  });
  c.drawPath(svg('M${l + inset} $top L${r - inset} $top'), stroke(ridge, 2.6));
  for (final s in const [-1.0, 1.0]) {
    final x = s < 0 ? l : r;
    c.drawPath(
      Path()
        ..moveTo(x - s * inset, top)
        ..quadraticBezierTo(x - s * inset * .5, low - sag, x, low - lift)
        ..quadraticBezierTo(
          x + s * 4,
          low - lift - 3,
          x + s * 3,
          low - lift - 8,
        ),
      stroke(ridge, 1.9),
    );
  }
}

void _stele(Canvas c, Offset foot, int i, bool dark) {
  final stone = dark
      ? const [Color(0xFFA9B5AE), Color(0xFF5F6D68)]
      : const [Color(0xFFDCE5DF), Color(0xFFA3B3AB)];
  placed(c, foot, () {
    // rùa
    final shell = svg('M-19 0 C-18 -13 18 -13 19 0 Z');
    pour(c, shell, stone);
    c.drawPath(svg('M17 -3 C24 -10 30 -8 28 -3 Q24 0 17 -1 Z'), fill(stone[0]));
    c.drawPath(svg('M-10 -1 L-4 -8 L4 -8 L10 -1'), stroke(stone[1], 1.2));
    // bia
    final slab = svg('M-13 -9 L-14 -52 C-13 -66 13 -66 14 -52 L13 -9 Z');
    pour(c, slab, stone);
    c.drawPath(slab, stroke(stone[0], 1.2));
    c.drawCircle(const Offset(0, -53), 4, stroke(stone[1], 1.3));
    c.drawPath(
      svg('M-9 -53 Q-6 -57 -4.5 -53 M9 -53 Q6 -57 4.5 -53'),
      stroke(stone[1], 1.1),
    );
    final text = stroke(stone[1].thin(.9), 1.2);
    for (var k = 0; k < 5; k++) {
      final x = -8.0 + k * 4;
      for (var y = -43.0; y < -14; y += 4) {
        if ((k * 7 + y.toInt() + i * 3) % 5 == 0) continue;
        c.drawLine(Offset(x, y), Offset(x, y + 2), text);
      }
    }
  });
}

/// Cây cổ thụ tán tròn, gốc tại [foot].
void _oldTree(Canvas c, Offset foot, double r, int seed, bool dark) {
  final leaf = dark
      ? const [Color(0xFF17433D), Color(0xFF20605A), Color(0xFF2F8073)]
      : const [Color(0xFF5FA68F), Color(0xFF82C2A9), Color(0xFFA9DCC5)];
  placed(c, foot, () {
    final bark = svg(
      'M-9 0 C-4 -20 -7 -40 -4 -${r * 1.2} L5 -${r * 1.2} C7 -40 5 -20 11 0 Z',
    );
    pour(c, bark, const [Color(0xFF8A6146), Color(0xFF4E3426)]);
    c.drawOval(
      Rect.fromCenter(
        center: Offset(0, -r * 1.55),
        width: r * 1.9,
        height: r * 1.3,
      ),
      fill(leaf[0]),
    );
    final rnd = math.Random(seed);
    for (final (n, spread, tone, size) in [
      (13, 1.0, leaf[0], .46),
      (13, .82, leaf[1], .36),
      (12, .66, leaf[2], .22),
    ]) {
      for (var i = 0; i < n; i++) {
        final a = i * 2 * math.pi / n + rnd.nextDouble() * .5;
        final d = r * spread * (.55 + .45 * rnd.nextDouble());
        c.drawCircle(
          Offset(math.cos(a) * d * 1.15, -r * 1.55 + math.sin(a) * d * .72),
          r * size,
          fill(tone.thin(n == 12 ? .75 : 1)),
        );
      }
    }
  });
}

// ============================================================
// THUYỀN ĐÔNG SƠN
// ============================================================

/// Thuyền đua với hình người đội mũ lông chim, khắc theo thạp đồng Đào Thịnh.
void _boatScene(Canvas c, bool dark) {
  final body = dark ? const Color(0xFFD9A556) : const Color(0xFFA8712C);
  final cut = dark ? const Color(0xFF3A2612) : const Color(0xFFFFF0CF);
  const area = Rect.fromLTWH(0, 0, 450, 330);
  halo(
    c,
    const Offset(240, 220),
    190,
    const Color(0xFFFFC76B),
    dark ? .20 : .28,
  );

  for (final (x, y, k) in const [
    (146.0, 72.0, .60),
    (262.0, 36.0, .78),
    (372.0, 92.0, .56),
  ]) {
    placed(c, Offset(x, y), rot: .10, k: k, () {
      c.scale(-1, 1);
      paintLacBird(c, body, cut);
    });
  }

  for (var i = 0; i < 6; i++) {
    _rower(c, Offset(126.0 + i * 42, 256), body, cut, tall: i == 0 || i == 5);
  }

  // thân thuyền: mũi hình đầu chim, đuôi lông chim cong
  final hull = svg(
    'M22 176 C28 168 42 168 48 178 L30 184 C44 190 56 210 74 236 '
    'C120 254 330 254 372 236 C396 220 410 196 410 158 '
    'C424 172 430 190 428 206 C440 198 446 200 448 206 '
    'C436 250 404 282 352 290 C270 300 170 300 104 288 '
    'C62 276 40 234 34 200 C30 190 24 186 22 176 Z',
  );
  pour(c, hull, [
    mix(body, Colors.white, .18),
    body,
    mix(body, Colors.black, .28),
  ]);
  c.drawPath(hull, stroke(mix(body, Colors.white, .35), 1.6));
  c.drawCircle(const Offset(38, 177), 3, fill(cut));
  // hoa văn thân thuyền
  final line = stroke(cut.thin(.85), 1.8);
  c.drawPath(svg('M66 246 C130 266 320 266 384 244'), line);
  c.drawPath(svg('M92 276 C150 288 300 288 358 276'), line);
  for (var i = 0; i < 11; i++) {
    final x = 104.0 + i * 24.4;
    final y = 268 + 5 * math.sin(math.pi * i / 10);
    c.drawCircle(Offset(x, y), 6, line);
    c.drawCircle(Offset(x, y), 1.8, fill(cut));
  }
  c.drawPath(svg('M412 178 Q420 200 408 222 M420 196 Q420 214 404 236'), line);
  // mái chèo vắt qua mạn thuyền
  for (var i = 0; i < 6; i++) {
    final x = 126.0 + i * 42;
    final top = Offset(x - 9, 214), low = Offset(x - 34, 292);
    c.drawLine(top, low, stroke(mix(body, Colors.black, .45), 5));
    c.drawLine(top, low, stroke(mix(body, Colors.white, .28), 3));
    placed(c, low, rot: .31, () {
      final blade = svg('M-2 -14 C-7 -6 -7 8 0 14 C7 8 7 -6 2 -14 Z');
      c.drawPath(blade, fill(mix(body, Colors.white, .28)));
      c.drawPath(blade, stroke(mix(body, Colors.black, .45), 1.2));
    });
  }
  // sóng quanh thuyền
  fading(c, area, Alignment.centerLeft, .7, () {
    final foam = stroke(
      dark ? const Color(0xFF6FD0C2) : const Color(0xFF2C8C80),
      2.2,
    );
    for (final (y, from, to) in const [(310.0, 0.0, 450.0)]) {
      final p = Path()..moveTo(from, y);
      for (var x = from; x < to; x += 28) {
        p.quadraticBezierTo(x + 7, y - 7, x + 14, y);
        p.quadraticBezierTo(x + 21, y + 5, x + 28, y);
      }
      c.drawPath(p, foam);
    }
  });
}

/// Người chèo thuyền nhìn nghiêng sang trái, mũ lông chim xoè rộng.
void _rower(Canvas c, Offset at, Color body, Color cut, {bool tall = false}) =>
    placed(c, at, k: tall ? 1.14 : 1, () {
      final deep = mix(body, Colors.black, .30),
          pale = mix(body, Colors.white, .25);
      // mũ: 7 lông chim xoè như cánh quạt
      for (var i = 0; i < 7; i++) {
        placed(c, const Offset(1, -50), rot: -.95 + i * .36, () {
          final plume = svg(
            'M-2 -5 C-5.5 -14 -5 -24 0 -31 C5 -24 5.5 -14 2 -5 Z',
          );
          pour(c, plume, [pale, i.isEven ? body : deep]);
          c.drawLine(
            const Offset(0, -8),
            const Offset(0, -26),
            stroke(cut.thin(.75), 1),
          );
        });
      }
      // mình trần, khố lông xoè
      pour(
        c,
        svg(
          'M-5 -40 C2 -43 9 -41 11 -34 C13 -24 10 -16 9 -8 L-6 -8 '
          'C-7 -20 -8 -32 -5 -40 Z',
        ),
        [body, deep],
      );
      pour(c, svg('M-6 -10 L9 -10 L17 8 L-12 8 Z'), [body, deep]);
      c.drawPath(
        svg('M-6 -9 L9 -9 M-3 -6 L-7 6 M1 -6 L0 6 M5 -6 L9 6'),
        stroke(cut.thin(.8), 1.2),
      );
      // cổ, đầu, mặt nghiêng
      c.drawRect(const Rect.fromLTRB(-2, -45, 5, -38), fill(deep));
      final face = svg(
        'M8 -52 C8 -60 -6 -62 -8 -54 L-11 -49.5 L-8 -48.5 C-8 -44 -5 -42 0 -42 '
        'C5 -42 8 -46 8 -52 Z',
      );
      c.drawPath(face, fill(pale));
      c.drawPath(face, stroke(deep, .9));
      c.drawCircle(const Offset(-4, -51.5), 1.2, fill(cut));
      c.drawPath(svg('M-8 -55.5 Q0 -58 8.4 -54'), stroke(cut, 2.4));
      // 2 tay nắm cán chèo
      for (final d in const ['M5 -35 Q0 -25 -9 -33', 'M7 -31 Q4 -16 -14 -20']) {
        c.drawPath(svg(d), stroke(deep, 5));
        c.drawPath(svg(d), stroke(pale, 3.4));
      }
    });
