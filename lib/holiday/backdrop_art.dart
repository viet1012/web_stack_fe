import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'holiday_art.dart';
import 'holiday_kit.dart';
import 'kit_tools.dart';
import 'vn_holiday.dart';

/// Tranh nền cho các theme không có bộ hình riêng (`kit_*.dart`): Giáng sinh,
/// Hoa hồng, Quốc lễ, Trung thu, Pháo hoa.
///
/// Mỗi hình chỉ vẽ **1 lần** thành ảnh; `holiday_decor.dart` lo dán, lay theo
/// gió, nền sáng / tối.

/// Khung vẽ của 1 góc tranh.
const cornerSize = Size(450, 330);

/// Tranh ở góc trái / phải dưới, lay nhẹ quanh [root].
class BackdropCorner {
  final String name;
  final void Function(Canvas c, bool dark) paint;
  final bool right;

  /// Điểm xoay trong khung [cornerSize]: gốc cành, chỗ mọc.
  final Offset root;

  /// Độ lay so với cành mai đào. 0 = đứng yên (cây thông, cột cờ).
  final double sway;

  /// Độ đậm. 1 = đặc hẳn: tranh nằm đè lên dải chân trang / tranh giữa, hoặc
  /// cần đúng màu (quốc kỳ).
  final double opacity;

  const BackdropCorner(
    this.name,
    this.paint, {
    required this.right,
    required this.root,
    this.sway = 1,
    this.opacity = .92,
  });
}

class Backdrop {
  final List<BackdropCorner> corners;
  final List<KitScene> scenes;
  final KitStrip? strip;

  const Backdrop({this.corners = const [], this.scenes = const [], this.strip});
}

/// Tranh nền của [theme]; null = theme có bộ hình riêng hoặc vẽ ở chỗ khác.
Backdrop? backdropOf(HolidayTheme theme) => switch (theme) {
  HolidayTheme.christmas => _xmas,
  HolidayTheme.roses => _roses,
  HolidayTheme.national => _national,
  HolidayTheme.midAutumn => _midAutumn,
  HolidayTheme.fireworks => _fireworks,
  _ => null,
};

const _xmas = Backdrop(
  corners: [
    BackdropCorner('bough', _xmasBough, right: false, root: Offset(-12, 182)),
    BackdropCorner(
      'tree',
      _xmasTree,
      right: true,
      root: Offset(318, 300),
      sway: 0,
      opacity: 1,
    ),
  ],
  strip: KitStrip(Size(480, 44), _snowDrift),
);

const _roses = Backdrop(
  corners: [
    BackdropCorner('vine', _roseVine, right: false, root: Offset(-8, 326)),
    BackdropCorner(
      'bouquet',
      _roseBouquet,
      right: true,
      root: Offset(330, 324),
      sway: .4,
    ),
  ],
);

const _national = Backdrop(
  corners: [
    BackdropCorner(
      'lotus',
      _lotusPond,
      right: false,
      root: Offset(-6, 322),
      sway: .5,
      opacity: 1,
    ),
    BackdropCorner(
      'flag',
      _flagCorner,
      right: true,
      root: Offset(404, 322),
      sway: 0,
      opacity: 1,
    ),
  ],
  scenes: [
    KitScene(
      'hanoi',
      Size(900, 170),
      _hanoi,
      x: .5,
      maxWidth: .86,
      darkAlpha: .8,
      lightAlpha: .8,
    ),
  ],
);

const _midAutumn = Backdrop(
  corners: [
    BackdropCorner(
      'bamboo',
      _bambooLanterns,
      right: false,
      root: Offset(40, 334),
      sway: .6,
    ),
    BackdropCorner(
      'rabbit',
      _moonRabbit,
      right: true,
      root: Offset(330, 300),
      sway: 0,
    ),
  ],
);

const _fireworks = Backdrop(strip: KitStrip(Size(640, 120), _skyline));

// ============================================================
// DÙNG CHUNG
// ============================================================

/// Đường cong bậc 3 chia [n] đoạn.
List<Offset> _curve(Offset a, Offset b, Offset c, Offset d, [int n = 40]) => [
  for (var i = 0; i <= n; i++)
    () {
      final t = i / n, u = 1 - t;
      return a * (u * u * u) +
          b * (3 * u * u * t) +
          c * (3 * u * t * t) +
          d * (t * t * t);
    }(),
];

/// Cành thon dần [w0] → [w1], có vệt sáng phía trên.
void _stem(
  Canvas c,
  List<Offset> pts,
  double w0,
  double w1,
  Color color,
  Color light,
) {
  final n = pts.length - 1;
  double at(int i) => w0 + (w1 - w0) * i / n;
  for (var i = 0; i < n; i++) {
    c.drawLine(pts[i], pts[i + 1], stroke(color, at(i)));
  }
  for (var i = 0; i < n; i++) {
    final w = at(i);
    final o = Offset(-w * .12, -w * .24);
    c.drawLine(
      pts[i] + o,
      pts[i + 1] + o,
      stroke(light.thin(.55), math.max(.4, w * .25)),
    );
  }
}

/// Lớp tuyết phủ theo đường [pts]: dày ở giữa, mỏng dần 2 đầu, có bóng xanh
/// phía dưới.
void _snowLine(Canvas c, List<Offset> pts, double w, Color snow) {
  final n = pts.length - 1;
  if (n < 1) return;
  for (final (dy, color, k) in [
    (w * .28, const Color(0xFF8FA9C6), 1.0),
    (0.0, snow, .92),
  ]) {
    for (var i = 0; i < n; i++) {
      final t = (i + .5) / n;
      final fat = .35 + .65 * math.sin(math.pi * t);
      final lump = 1 + .18 * math.sin(i * 1.9 + pts.first.dx);
      c.drawLine(
        pts[i] + Offset(0, dy),
        pts[i + 1] + Offset(0, dy),
        stroke(color, w * k * fat * lump),
      );
    }
  }
}

double _angle(Offset d) => math.atan2(d.dy, d.dx);

/// Quả châu thuỷ tinh có móc, vạch trang trí và vệt sáng.
void paintBauble(Canvas c, Offset p, double r, Color color) {
  c.drawRect(
    Rect.fromCenter(
      center: p + Offset(0, -r - r * .1),
      width: r * .55,
      height: r * .36,
    ),
    fill(const Color(0xFFD9BE72)),
  );
  final disk = Rect.fromCircle(center: p, radius: r);
  c.drawCircle(
    p,
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.35, -.4),
        colors: [
          mix(color, Colors.white, .7),
          color,
          mix(color, Colors.black, .48),
        ],
        stops: const [0, .45, 1],
      ).createShader(disk),
  );
  c.drawArc(
    Rect.fromCenter(center: p, width: r * 2, height: r * .8),
    .1,
    math.pi - .2,
    false,
    stroke(Colors.white.thin(.38), r * .12),
  );
  c.drawOval(
    Rect.fromCenter(
      center: p + Offset(-r * .38, -r * .42),
      width: r * .5,
      height: r * .3,
    ),
    fill(Colors.white.thin(.78)),
  );
}

/// Ngôi sao vàng 3D (mỗi cánh 2 mặt sáng / tối) có tia sáng.
void _starTopper(Canvas c, Offset p, double r) {
  halo(c, p, r * 1.9, const Color(0xFFFFD54F), .55);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4 + math.pi / 8;
    c.drawLine(
      p + polar(a, r * 1.05),
      p + polar(a, r * (i.isEven ? 1.6 : 1.35)),
      stroke(const Color(0xFFFFE9A8).thin(.6), 1.1),
    );
  }
  placed(c, p, () {
    final pts = [
      for (var i = 0; i < 10; i++)
        polar(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * .45),
    ];
    for (var i = 0; i < 10; i++) {
      c.drawPath(
        polygon([Offset.zero, pts[i], pts[(i + 1) % 10]]),
        fill(i.isEven ? const Color(0xFFFFE588) : const Color(0xFFE3A522)),
      );
    }
    c.drawPath(polygon(pts), stroke(const Color(0xFFB7791F), r * .05));
  });
}

// ============================================================
// GIÁNG SINH
// ============================================================

List<Color> _pine(bool dark) => dark
    ? const [Color(0xFF3F9160), Color(0xFF226B43), Color(0xFF0F3F27)]
    : const [Color(0xFF55A872), Color(0xFF2F7F50), Color(0xFF175233)];

/// Cây thông trang trí đủ: dây kim tuyến, đèn, quả châu, sao, quà dưới gốc.
void _xmasTree(Canvas c, bool dark) {
  const cx = 318.0;
  final rnd = math.Random(1225);
  final greens = _pine(dark);
  final snow = dark ? const Color(0xFFEAF2FF) : Colors.white;

  halo(
    c,
    const Offset(cx, 180),
    158,
    const Color(0xFFFFC870),
    dark ? .24 : .16,
  );
  final trunk = const Rect.fromLTRB(cx - 11, 258, cx + 11, 306);
  c.drawRect(
    trunk,
    shade(trunk, const [Color(0xFF7A5643), Color(0xFF3E2A22)], across: true),
  );

  final tiers = <(Path, double, double, double, List<Offset>)>[];
  for (var i = 0; i < 6; i++) {
    final yb = 104.0 + i * 33, hw = 36.0 + i * 16.5, top = yb - 62 - i * 4;
    final n = 3 + i;
    final tips = [
      for (var k = 0; k <= n; k++)
        Offset(cx - hw + 2 * hw * k / n, yb + 8 * math.sin(math.pi * k / n)),
    ];
    final p = Path()
      ..moveTo(cx, top)
      ..quadraticBezierTo(
        cx - hw * .35,
        (top + yb) / 2 + 8,
        tips[0].dx,
        tips[0].dy,
      );
    for (var k = 1; k <= n; k++) {
      final a = tips[k - 1], b = tips[k];
      p.quadraticBezierTo(
        (a.dx + b.dx) / 2,
        (a.dy + b.dy) / 2 - 11,
        b.dx,
        b.dy,
      );
    }
    p
      ..quadraticBezierTo(cx + hw * .35, (top + yb) / 2 + 8, cx, top)
      ..close();
    tiers.add((p, top, yb, hw, tips));
  }

  const balls = [
    Color(0xFFD32F2F),
    Color(0xFFF2B233),
    Color(0xFF2F6FD6),
    Color(0xFFD5DDE8),
    Color(0xFFC2185B),
  ];
  const lights = [
    Color(0xFFFFE9A8),
    Color(0xFFFF8A80),
    Color(0xFF90CAF9),
    Color(0xFFFFD180),
  ];
  final light = stroke(mix(greens[0], Colors.white, .22).thin(.75), 1.1);
  final deep = stroke(greens[2].thin(.65), 1.3);
  var o = 0;
  for (var i = 5; i >= 0; i--) {
    final (path, top, yb, hw, tips) = tiers[i];
    c.drawPath(
      path.shift(const Offset(0, 6)),
      blurPaint(Colors.black.thin(dark ? .45 : .28), 5),
    );
    c.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: greens,
        ).createShader(Rect.fromLTRB(cx - hw, top, cx + hw, yb + 8)),
    );
    inside(c, path, () {
      // lá kim
      for (var k = 0; k < 60 + i * 20; k++) {
        final y = top + 12 + rnd.nextDouble() * (yb - top - 6);
        final span = hw * (y - top) / (yb - top);
        final x = cx + (rnd.nextDouble() * 2 - 1) * span;
        final side = x < cx ? -1.0 : 1.0;
        final a = math.pi / 2 - side * (.5 + rnd.nextDouble() * .5);
        final p = Offset(x, y);
        c.drawLine(
          p,
          p + polar(a, 6 + rnd.nextDouble() * 7),
          rnd.nextDouble() < (x < cx ? .62 : .3) ? light : deep,
        );
      }
      // dây kim tuyến vắt chéo
      if (i > 0) {
        final flip = i.isOdd;
        final a = Offset(cx - hw * .8, yb - (flip ? 12 : 30));
        final b = Offset(cx + hw * .8, yb - (flip ? 30 : 12));
        final m = Offset(cx, yb + 8);
        for (var t = 0.0; t <= 1; t += 5.5 / (2 * hw)) {
          final u = 1 - t;
          final p = a * (u * u) + m * (2 * u * t) + b * (t * t);
          c.drawCircle(p, 1.9, fill(const Color(0xFFB9862B)));
          c.drawCircle(
            p + const Offset(-.4, -.5),
            1,
            fill(const Color(0xFFFFE9A8)),
          );
        }
      }
      // đèn nhấp nháy (ảnh tĩnh, quầng ấm)
      for (var k = 0; k < 3 + i; k++) {
        final y = top + 26 + rnd.nextDouble() * (yb - top - 30);
        final span = hw * (y - top) / (yb - top) * .85;
        final p = Offset(cx + (rnd.nextDouble() * 2 - 1) * span, y);
        final col = lights[k % lights.length];
        halo(c, p, 9, col, dark ? .75 : .5);
        c.drawCircle(p, 1.7, fill(mix(col, Colors.white, .5)));
      }
    });
    // tuyết phủ theo mép cành, không tràn khỏi tầng lá
    inside(c, path, () {
      for (var k = 1; k < tips.length; k++) {
        if (rnd.nextDouble() < .22) continue;
        final a = tips[k - 1], b = tips[k];
        final m = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 - 11);
        final from = .06 + rnd.nextDouble() * .2;
        final to = .74 + rnd.nextDouble() * .2;
        _snowLine(
          c,
          [
            for (var j = 0; j <= 10; j++)
              () {
                final t = from + (to - from) * j / 10, u = 1 - t;
                return a * (u * u) +
                    m * (2 * u * t) +
                    b * (t * t) +
                    const Offset(0, -4.5);
              }(),
          ],
          6.5,
          snow,
        );
      }
    });
    // mép lá xơ (2 góc nhọn thì thôi: tua sẽ lơ lửng)
    for (var j = 1; j < tips.length - 1; j++) {
      for (var k = -2; k <= 2; k++) {
        c.drawLine(
          tips[j] + Offset(k * 2.2, -3),
          tips[j] + Offset(k * 3.2, 2.5 + rnd.nextDouble() * 3),
          stroke(k.isEven ? greens[2] : greens[1], 1.4),
        );
      }
    }
    // quả châu treo ở đầu cành
    for (var k = 0; k < tips.length; k++) {
      if (rnd.nextDouble() < .4) continue;
      final r = 5.5 + i * .55 + rnd.nextDouble() * 1.6;
      final ball = tips[k] + Offset(0, 3 + r);
      c.drawLine(tips[k], ball, stroke(const Color(0xFFD9BE72), .7));
      paintBauble(c, ball, r, balls[o++ % balls.length]);
    }
  }
  _starTopper(c, const Offset(cx, 38), 18);

  // gò tuyết + quà
  final mound = Path()
    ..moveTo(130, 332)
    ..cubicTo(200, 300, 260, 294, cx, 294)
    ..cubicTo(390, 294, 420, 300, 460, 304)
    ..lineTo(460, 332)
    ..close();
  pour(
    c,
    mound,
    dark
        ? const [Color(0xFFE6EEF9), Color(0xFFA9BDD6)]
        : const [Colors.white, Color(0xFFD3E0EF)],
  );
  c.drawPath(
    mound,
    stroke((dark ? Colors.white : const Color(0xFFB9CADE)).thin(.6), 1),
  );
  giftBox(
    c,
    const Rect.fromLTRB(214, 288, 262, 320),
    const Color(0xFFC62828),
    const Color(0xFFF2C14E),
  );
  giftBox(
    c,
    const Rect.fromLTRB(258, 300, 292, 324),
    const Color(0xFF1F8A8A),
    const Color(0xFFF6EBD0),
    dots: true,
  );
  giftBox(
    c,
    const Rect.fromLTRB(352, 290, 394, 322),
    const Color(0xFFE2A32C),
    const Color(0xFFB71C3C),
  );
  giftBox(
    c,
    const Rect.fromLTRB(390, 302, 424, 325),
    const Color(0xFF3563B8),
    const Color(0xFFE8EEF5),
    dots: true,
  );
}

/// Cành thông phủ tuyết vươn từ mép trái, treo quả châu, nhựa ruồi, quả thông.
void _xmasBough(Canvas c, bool dark) {
  final rnd = math.Random(2412);
  final greens = _pine(dark);
  final main = _curve(
    const Offset(-12, 182),
    const Offset(80, 150),
    const Offset(200, 126),
    const Offset(330, 146),
    60,
  );
  Offset dirAt(int i) => main[math.min(i + 1, 60)] - main[math.min(i, 59)];
  final twigs = <List<Offset>>[main];
  for (final (t, a, len) in const [
    (.2, -.9, 74.0),
    (.34, .75, 62.0),
    (.52, -.8, 70.0),
    (.68, .8, 54.0),
    (.82, -.65, 50.0),
  ]) {
    final i = (t * 60).round();
    final p = main[i];
    final base = _angle(dirAt(i)) + a;
    final end = p + polar(base, len);
    final m = p + polar(base - a * .35, len * .55);
    twigs.add([
      for (var k = 0; k <= 16; k++)
        () {
          final s = k / 16, u = 1 - s;
          return p * (u * u) + m * (2 * u * s) + end * (s * s);
        }(),
    ]);
  }
  for (final (i, tw) in twigs.indexed) {
    _stem(
      c,
      tw,
      i == 0 ? 6 : 2.6,
      1.2,
      const Color(0xFF5B4032),
      const Color(0xFFA8836A),
    );
  }

  // ornaments treo trước → lá kim phủ lên chỗ buộc
  void hang(double t, double len, double r, Color color) {
    final p = main[(t * 60).round()];
    final q = p + Offset(0, len);
    c.drawLine(p, q, stroke(const Color(0xFFD9BE72), .9));
    paintBauble(c, q + Offset(0, r), r, color);
    ribbonBow(c, q + Offset(0, -2), color, r * .55);
  }

  hang(.36, 44, 15, const Color(0xFFD32F2F));
  hang(.6, 72, 12, const Color(0xFFF2B233));
  hang(.84, 34, 13, const Color(0xFF2F6FD6));

  // lá kim 2 lớp: tối trước, sáng sau
  for (var pass = 0; pass < 2; pass++) {
    for (final (idx, tw) in twigs.indexed) {
      for (var k = 0; k < tw.length - 1; k++) {
        for (final q in const [0.0, .5]) {
          final p = Offset.lerp(tw[k], tw[k + 1], q)!;
          final a = _angle(tw[k + 1] - tw[k]);
          final f = k / tw.length;
          final len =
              (pass == 0 ? 18.0 : 12.0) * (1 - f * (idx == 0 ? .35 : .5)) +
              rnd.nextDouble() * 3;
          for (final s in const [-1.0, 1.0]) {
            c.drawLine(
              p,
              p + polar(a + s * (.7 + rnd.nextDouble() * .4), len),
              stroke(
                pass == 0
                    ? greens[2]
                    : s < 0
                    ? mix(greens[0], Colors.white, .18)
                    : greens[1],
                pass == 0 ? 1.8 : 1.1,
              ),
            );
          }
        }
      }
    }
  }
  // tuyết trên cành
  final snow = dark ? const Color(0xFFEAF2FF) : Colors.white;
  for (final (idx, tw) in twigs.indexed) {
    var k = idx == 0 ? 9 : 4;
    while (k < tw.length - 5) {
      final span = math.min(
        (idx == 0 ? 5 : 4) + rnd.nextInt(idx == 0 ? 6 : 4),
        tw.length - 2 - k,
      );
      _snowLine(
        c,
        [for (var j = k; j <= k + span; j++) tw[j] + const Offset(0, -3.5)],
        idx == 0 ? 7 : 5,
        snow,
      );
      k += span + 2 + rnd.nextInt(3);
    }
  }
  _pineCone(c, main[17] + const Offset(6, 12), 1);
  _pineCone(c, main[19] + const Offset(-8, 16), .82);

  // chùm nhựa ruồi ở gốc cành
  for (final (a, l) in const [(-2.5, 34.0), (-.6, 38.0), (.5, 32.0)]) {
    _hollyLeaf(c, const Offset(34, 168), l, a, dark);
  }
  for (final p in const [Offset(30, 166), Offset(40, 163), Offset(37, 174)]) {
    paintBauble(c, p, 5.6, const Color(0xFFD32F2F));
  }
}

/// Lá nhựa ruồi có gai, cuống tại [p], hướng [rot] (0 = sang phải).
void _hollyLeaf(Canvas c, Offset p, double len, double rot, bool dark) {
  placed(c, p, rot: rot, () {
    const n = 5;
    final w = len * .24;
    final pts = <Offset>[Offset.zero];
    for (final side in const [-1.0, 1.0]) {
      final half = <Offset>[];
      for (var i = 0; i < n; i++) {
        final t = (i + .5) / n;
        final env = math.sin(math.pi * math.pow(t, .8)) * w + 1;
        half
          ..add(Offset(len * (i + .15) / n, side * env * .55))
          ..add(Offset(len * t, side * env));
      }
      if (side < 0) {
        pts
          ..addAll(half)
          ..add(Offset(len, 0));
      } else {
        pts.addAll(half.reversed);
      }
    }
    final leaf = polygon(pts);
    pour(
      c,
      leaf,
      dark
          ? const [Color(0xFF3B8A57), Color(0xFF134A2C)]
          : const [Color(0xFF4FA36C), Color(0xFF1E5F3A)],
    );
    c.drawLine(
      Offset.zero,
      Offset(len * .92, 0),
      stroke(const Color(0xFFB9E0BF).thin(.6), 1),
    );
  });
}

/// Quả thông treo chúc xuống, cuống tại [p].
void _pineCone(Canvas c, Offset p, double k) {
  placed(c, p, k: k, () {
    final body = Path()
      ..moveTo(0, -2)
      ..cubicTo(12, 0, 11, 22, 0, 30)
      ..cubicTo(-11, 22, -12, 0, 0, -2)
      ..close();
    pour(c, body, const [Color(0xFFA9764E), Color(0xFF5B3A24)]);
    inside(c, body, () {
      for (var row = 0; row < 6; row++) {
        for (var x = -2; x <= 2; x++) {
          final o = Offset(x * 5.0 + (row.isOdd ? 2.5 : 0), 2 + row * 5.0);
          c.drawArc(
            Rect.fromCenter(center: o, width: 7, height: 7),
            .2,
            math.pi - .4,
            false,
            stroke(const Color(0xFFE0BC93).thin(.8), 1.1),
          );
        }
      }
    });
    c.drawOval(
      const Rect.fromLTRB(-5, -4, 5, 1),
      fill(const Color(0xFFEAF2FF).thin(.9)),
    );
  });
}

/// Đụn tuyết liền mạch: chu kỳ sóng chia hết bề ngang ô.
void _snowDrift(Canvas c, bool dark) {
  const w = 480.0, h = 44.0;
  double y(double x) =>
      18 +
      5 * math.sin(2 * math.pi * x / w * 2) +
      3 * math.sin(2 * math.pi * x / w * 5 + 1);
  final drift = Path()..moveTo(0, h);
  final crest = Path()..moveTo(0, y(0));
  for (var x = 0.0; x <= w; x += 4) {
    drift.lineTo(x, y(x));
    crest.lineTo(x, y(x));
  }
  drift
    ..lineTo(w, h)
    ..close();
  pour(
    c,
    drift,
    dark
        ? const [Color(0xFFDDE7F4), Color(0xFF8FA6C2)]
        : const [Colors.white, Color(0xFFD6E2F0)],
  );
  c.drawPath(
    crest,
    stroke((dark ? Colors.white : const Color(0xFFB9CADE)).thin(.8), 1.2),
  );
  final rnd = math.Random(5);
  for (var i = 0; i < 26; i++) {
    final x = rnd.nextDouble() * w;
    final p = Offset(x, y(x) + 4 + rnd.nextDouble() * 18);
    c.drawCircle(
      p,
      .8 + rnd.nextDouble() * .8,
      fill(dark ? Colors.white : const Color(0xFFA9BDD6)),
    );
  }
}

// ============================================================
// HOA HỒNG
// ============================================================

/// Bông hồng nở: 3 lớp cánh cuộn chồng nhau, lõi xoáy ốc. [tilt] < 1 = nhìn
/// nghiêng.
void paintRose(
  Canvas c,
  Offset p,
  double r,
  Color col, {
  double rot = 0,
  double tilt = .86,
}) {
  // Tối dần về đỏ rượu (không về đen) → hồng nhạt không bị xám.
  final deep = mix(col, const Color(0xFF7A0F33), .62);
  final light = mix(col, Colors.white, .42);
  placed(c, p, () {
    c.drawOval(
      Rect.fromCenter(
        center: Offset(0, r * .14),
        width: r * 2.1,
        height: r * 2.1 * tilt,
      ),
      blurPaint(const Color(0xFF3A0A1C).thin(.22), r * .1),
    );
    c.scale(1, tilt);
    c.rotate(rot);

    // 1 cánh: gốc tối (khuất dưới lớp trong) → mép ngoài sáng, cuộn nhẹ.
    void petal(double a, double d, double w, double h, double dark) {
      placed(c, Offset.zero, rot: a, () {
        final o = Rect.fromCenter(center: Offset(d, 0), width: w, height: h);
        final shape = Path()
          ..moveTo(o.left, 0)
          ..cubicTo(
            o.left,
            -h * .42,
            d + w * .1,
            -h * .62,
            d + w * .38,
            -h * .4,
          )
          ..cubicTo(d + w * .5, -h * .26, d + w * .54, -h * .1, d + w * .47, 0)
          ..cubicTo(
            d + w * .56,
            h * .12,
            d + w * .5,
            h * .3,
            d + w * .36,
            h * .42,
          )
          ..cubicTo(d + w * .1, h * .6, o.left, h * .42, o.left, 0)
          ..close();
        c.drawPath(
          shape,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(o.left, 0),
              Offset(d + w * .5, 0),
              [
                mix(deep, Colors.black, dark * .3),
                mix(col, deep, dark),
                mix(light, col, dark),
              ],
              const [.1, .62, 1],
            ),
        );
        c.drawPath(shape, stroke(deep.thin(.42), math.max(.4, r * .025)));
      });
    }

    for (var i = 0; i < 6; i++) {
      petal(i * math.pi / 3, r * .5, r * 1.04, r * 1.08, .08);
    }
    for (var i = 0; i < 5; i++) {
      petal(i * 2 * math.pi / 5 + .5, r * .34, r * .8, r * .84, .2);
    }
    for (var i = 0; i < 4; i++) {
      petal(i * math.pi / 2 + .2, r * .2, r * .56, r * .6, .34);
    }
    // lõi: nụ xoáy ốc, nét tối là khe giữa các cánh
    final core = Rect.fromCircle(center: Offset.zero, radius: r * .27);
    c.drawOval(
      core,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.3, -.35),
          colors: [mix(col, light, .35), mix(col, deep, .55)],
        ).createShader(core),
    );
    final spiral = Path();
    for (var i = 0; i <= 40; i++) {
      final q = polar(i * .29, r * (.03 + .23 * i / 40));
      i == 0 ? spiral.moveTo(q.dx, q.dy) : spiral.lineTo(q.dx, q.dy);
    }
    c.drawPath(spiral, stroke(deep.thin(.75), math.max(.5, r * .04)));
  });
}

/// Nụ hồng, cuống tại [p], hướng [rot] (0 = ngửa lên).
void _roseBud(Canvas c, Offset p, double r, double rot, Color col) {
  placed(c, p, rot: rot, () {
    final bud = Path()
      ..moveTo(0, 0)
      ..cubicTo(-r * .8, -r * .3, -r * .5, -r * 1.35, 0, -r * 1.55)
      ..cubicTo(r * .5, -r * 1.35, r * .8, -r * .3, 0, 0)
      ..close();
    pour(c, bud, [
      mix(col, Colors.white, .3),
      col,
      mix(col, Colors.black, .35),
    ], across: true);
    c.drawPath(
      Path()
        ..moveTo(-r * .3, -r * .35)
        ..quadraticBezierTo(r * .05, -r * .95, r * .12, -r * 1.42),
      stroke(mix(col, Colors.black, .4).thin(.6), r * .08),
    );
    for (final a in const [-.75, 0.0, .75]) {
      placed(
        c,
        Offset.zero,
        rot: a,
        () => c.drawPath(
          Path()
            ..moveTo(-r * .2, 0)
            ..quadraticBezierTo(-r * .12, -r * .6, 0, -r * .95)
            ..quadraticBezierTo(r * .12, -r * .6, r * .2, 0)
            ..close(),
          fill(a == 0 ? const Color(0xFF3F7D3A) : const Color(0xFF5C9A4C)),
        ),
      );
    }
  });
}

/// Lá hồng mép răng cưa, cuống tại [p], hướng [rot] (0 = lên trên).
void _roseLeaf(Canvas c, Offset p, double len, double rot, bool dark) {
  placed(c, p, rot: rot, () {
    final w = len * .34;
    const n = 20;
    Offset at(int i, double side) {
      final t = i / n;
      final half =
          w * math.sin(math.pi * math.pow(t, .75)) * (i.isOdd ? 1 : .92);
      return Offset(side * half, -len * t);
    }

    final leaf = polygon([
      for (var i = 0; i <= n; i++) at(i, -1),
      for (var i = n - 1; i > 0; i--) at(i, 1),
    ]);
    pour(
      c,
      leaf,
      dark
          ? const [Color(0xFF3F8246), Color(0xFF1D4B28)]
          : const [Color(0xFF6BB062), Color(0xFF2F7536)],
      across: true,
    );
    final vein = const Color(0xFFBFE3A6);
    c.drawLine(
      Offset.zero,
      Offset(0, -len * .94),
      stroke(vein.thin(.7), len * .03),
    );
    for (final t in const [.28, .46, .64]) {
      for (final s in const [-1.0, 1.0]) {
        c.drawLine(
          Offset(0, -len * t),
          Offset(s * w * .66, -len * (t + .14)),
          stroke(vein.thin(.4), len * .018),
        );
      }
    }
  });
}

const _rosePalette = [
  Color(0xFFD32F4F),
  Color(0xFFE8658F),
  Color(0xFFB71C4A),
  Color(0xFFF3A6BC),
];

/// Bó hồng gói giấy, buộc nơ, nghiêng nhẹ.
void _roseBouquet(Canvas c, bool dark) {
  final rnd = math.Random(83);
  placed(c, const Offset(330, 324), rot: -.14, () {
    // giấy lót phía sau
    final back = Path()
      ..moveTo(-20, 0)
      ..lineTo(-128, -188)
      ..quadraticBezierTo(-70, -246, 0, -238)
      ..quadraticBezierTo(74, -246, 128, -188)
      ..lineTo(20, 0)
      ..close();
    c.drawPath(
      back.shift(const Offset(0, 5)),
      blurPaint(Colors.black.thin(.18), 6),
    );
    pour(
      c,
      back,
      dark
          ? const [Color(0xFFF2C9D4), Color(0xFFD08DA0)]
          : const [Color(0xFFFFEEF2), Color(0xFFF1BFCC)],
    );
    c.drawPath(back, stroke(const Color(0xFFC97A90).thin(.5), 1));
    for (final x in const [-66.0, -24.0, 24.0, 66.0]) {
      c.drawLine(
        Offset(x * .16, -6),
        Offset(x * 1.5, -204),
        stroke(const Color(0xFFC97A90).thin(.22), 1),
      );
    }
    // lá xanh xoè quanh
    for (var i = 0; i < 16; i++) {
      final a = -math.pi / 2 + (i / 15 - .5) * 1.9;
      final d = 122 + rnd.nextDouble() * 34;
      _roseLeaf(
        c,
        Offset(0, -92) + polar(a, d),
        34 + rnd.nextDouble() * 12,
        a + math.pi / 2 + (rnd.nextDouble() - .5) * .5,
        dark,
      );
    }
    // hoa baby
    for (var i = 0; i < 70; i++) {
      final a = -math.pi / 2 + (rnd.nextDouble() - .5) * 1.9;
      final d = 70 + rnd.nextDouble() * 78;
      final p = Offset(0, -92) + polar(a, d);
      c.drawCircle(p, 2.2, fill(const Color(0xFFD7B7C2).thin(.6)));
      c.drawCircle(p, 1.8, fill(Colors.white));
      c.drawCircle(p, .7, fill(const Color(0xFFFFE082)));
    }
    for (final (x, y, r, k) in const [
      (0.0, -226.0, 22.0, 1),
      (-58.0, -214.0, 20.0, 2),
      (56.0, -216.0, 20.0, 3),
      (-88.0, -172.0, 21.0, 3),
      (88.0, -174.0, 21.0, 0),
      (-34.0, -188.0, 25.0, 0),
      (32.0, -190.0, 25.0, 2),
      (0.0, -160.0, 28.0, 1),
      (-58.0, -146.0, 24.0, 2),
      (58.0, -146.0, 24.0, 1),
      (-22.0, -126.0, 22.0, 3),
      (26.0, -124.0, 22.0, 0),
    ]) {
      paintRose(
        c,
        Offset(x, y),
        r,
        _rosePalette[k],
        rot: rnd.nextDouble() * 6,
        tilt: .9,
      );
    }
    // giấy gói phía trước, 2 mép gấp chồng
    for (final (pts, tone) in const [
      (
        [Offset(-20, 0), Offset(-122, -170), Offset(-34, -120), Offset(14, 0)],
        [Color(0xFFFFF7F2), Color(0xFFE9C2CC)],
      ),
      (
        [Offset(20, 0), Offset(124, -166), Offset(24, -112), Offset(-14, 0)],
        [Color(0xFFFFFBF8), Color(0xFFE2B3BF)],
      ),
    ]) {
      final sheet = polygon(pts);
      c.drawPath(sheet, blurPaint(Colors.black.thin(.16), 4));
      pour(
        c,
        sheet,
        dark
            ? [for (final t in tone) mix(t, const Color(0xFFB07A8A), .22)]
            : tone,
      );
      c.drawPath(sheet, stroke(const Color(0xFFC97A90).thin(.45), 1));
    }
    // dây ruy băng + nơ
    final band = Path()
      ..moveTo(-24, -46)
      ..quadraticBezierTo(0, -36, 24, -46)
      ..lineTo(21, -34)
      ..quadraticBezierTo(0, -24, -21, -34)
      ..close();
    pour(c, band, const [Color(0xFFF06A8E), Color(0xFFB71C4A)]);
    for (final (x, y) in const [(-26.0, 6.0), (18.0, 12.0)]) {
      c.drawPath(
        Path()
          ..moveTo(0, -38)
          ..quadraticBezierTo(x * .2, -16, x, y),
        stroke(const Color(0xFFD23C66), 5),
      );
    }
    ribbonBow(c, const Offset(0, -40), const Color(0xFFE0457B), 26);
  });
}

/// Giàn hồng leo uốn từ góc trái, có nụ, gai, cánh rơi.
void _roseVine(Canvas c, bool dark) {
  final rnd = math.Random(208);
  final green = dark ? const Color(0xFF4E7F42) : const Color(0xFF5E8F4C);
  final greenLight = const Color(0xFFB6D89A);
  final main = _curve(
    const Offset(-10, 330),
    const Offset(40, 214),
    const Offset(150, 118),
    const Offset(306, 134),
    60,
  );
  _stem(c, main, 7, 3, green, greenLight);
  // gai
  for (var i = 5; i < 56; i += 6) {
    final d = main[i + 1] - main[i];
    final a = _angle(d) + (i.isEven ? -1.3 : 1.3);
    final p = main[i];
    c.drawPath(
      polygon([
        p + polar(_angle(d), 2.4),
        p - polar(_angle(d), 2.4),
        p + polar(a, 7),
      ]),
      fill(const Color(0xFF8A5140)),
    );
  }

  // nhánh phụ: (vị trí, hướng lệch, dài, hoa?, cỡ, màu)
  const shoots = [
    (.16, -.95, 58.0, false, 11.0, 1),
    (.3, .85, 56.0, true, 19.0, 3),
    (.42, -.9, 64.0, true, 22.0, 1),
    (.56, .9, 52.0, false, 10.0, 0),
    (.68, -.85, 58.0, true, 24.0, 0),
    (.84, .85, 50.0, true, 17.0, 2),
  ];
  final flowers = <VoidCallback>[];
  for (final (t, off, len, open, r, col) in shoots) {
    final i = (t * 60).round();
    final p = main[i];
    final a = _angle(main[i + 1] - main[i]) + off;
    final end = p + polar(a, len);
    final m = p + polar(a - off * .4, len * .55);
    final twig = [
      for (var k = 0; k <= 12; k++)
        () {
          final s = k / 12, u = 1 - s;
          return p * (u * u) + m * (2 * u * s) + end * (s * s);
        }(),
    ];
    _stem(c, twig, 3, 1.8, green, greenLight);
    // lá kép 3 lá chét
    for (final (k, side) in const [(5, 1.0), (8, -1.0)]) {
      final q = twig[k];
      final la = _angle(twig[k + 1] - q);
      final node = q + polar(la + side * 1.0, 10);
      c.drawLine(q, node, stroke(green, 1.4));
      for (final da in const [-.9, 0.0, .9]) {
        _roseLeaf(
          c,
          node,
          22 + rnd.nextDouble() * 6,
          la + side * 1.0 + da + math.pi / 2,
          dark,
        );
      }
    }
    final tipA = _angle(twig.last - twig[twig.length - 3]);
    if (open) {
      flowers.add(
        () =>
            paintRose(c, end, r, _rosePalette[col], rot: rnd.nextDouble() * 6),
      );
    } else {
      flowers.add(
        () => _roseBud(c, end, r, tipA + math.pi / 2, _rosePalette[col]),
      );
    }
  }
  // lá dọc thân
  for (var i = 8; i < 58; i += 7) {
    final d = _angle(main[i + 1] - main[i]);
    final side = i.isEven ? 1.0 : -1.0;
    _roseLeaf(
      c,
      main[i],
      26 + rnd.nextDouble() * 8,
      d + side * 1.1 + math.pi / 2,
      dark,
    );
  }
  final bud = main[50] + const Offset(16, -38);
  c.drawPath(
    Path()
      ..moveTo(main[50].dx, main[50].dy)
      ..quadraticBezierTo(main[50].dx + 2, bud.dy + 16, bud.dx, bud.dy),
    stroke(green, 2),
  );
  _roseBud(c, bud, 11, .45, _rosePalette[1]);
  for (final f in flowers) {
    f();
  }
  paintRose(c, main.last, 27, _rosePalette[2], rot: .6);

  // cánh rơi
  for (final (x, y, a, k) in const [
    (196.0, 236.0, .5, 1),
    (250.0, 262.0, 2.1, 0),
    (312.0, 226.0, 1.2, 3),
    (350.0, 282.0, 2.8, 1),
    (276.0, 304.0, .2, 2),
  ]) {
    placed(c, Offset(x, y), rot: a, () {
      final petal = petalPath(11);
      pour(c, petal, [
        mix(_rosePalette[k], Colors.white, .35),
        _rosePalette[k],
      ]);
      c.drawPath(
        petal,
        stroke(mix(_rosePalette[k], Colors.black, .3).thin(.4), .7),
      );
    });
  }
}

// ============================================================
// QUỐC LỄ
// ============================================================

/// Lá cờ đỏ sao vàng tung bay trên cột cao.
void _flagCorner(Canvas c, bool dark) {
  halo(
    c,
    const Offset(290, 116),
    112,
    const Color(0xFFFFD54F),
    dark ? .22 : .26,
  );
  const px = 404.0, top = 38.0, w = 238.0, h = 158.0;
  double dy(double f) =>
      math.sin(f * 2.3 * math.pi - .3) * 11 * f + f * f * 10 + 3 * f;
  Offset at(double f, double v) =>
      Offset(px - 2 - w * f, top + h * v + dy(f) * (1 + v * .12) + 4 * f * v);
  const n = 48;
  final flag = polygon([
    for (var i = 0; i <= n; i++) at(i / n, 0),
    for (var i = n; i >= 0; i--) at(i / n, 1),
  ]);
  c.drawPath(
    flag.shift(const Offset(-3, 7)),
    blurPaint(Colors.black.thin(dark ? .4 : .2), 6),
  );
  pour(c, flag, const [
    Color(0xFFE93A2F),
    Color(0xFFDA251D),
    Color(0xFFBC1C15),
  ]);
  // nếp gấp: vệt sáng / tối theo độ dốc của sóng
  inside(c, flag, () {
    const m = 24;
    c.drawRect(
      const Rect.fromLTRB(px - w - 8, 0, px, 330),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(px - 2, 0),
          const Offset(px - 2 - w, 0),
          [
            for (var i = 0; i <= m; i++)
              () {
                final f = i / m;
                final slope = math.cos(f * 2.3 * math.pi - .3);
                return (slope > 0 ? Colors.white : Colors.black).thin(
                  slope.abs() * (slope > 0 ? .13 : .2) * (.25 + f * .75),
                );
              }(),
          ],
          [for (var i = 0; i <= m; i++) i / m],
        ),
    );
    c.drawPath(flag, stroke(Colors.white.thin(.22), 2));
  });
  // sao vẽ sau nếp gấp → giữ đúng màu vàng
  placed(
    c,
    at(.5, .5),
    () => c.drawPath(
      starShape(h * .3, inner: .382),
      fill(const Color(0xFFFFFF00)),
    ),
  );

  // cột cờ
  final pole = const Rect.fromLTRB(px - 3.6, 26, px + 3.6, 316);
  c.drawRect(
    pole,
    shade(pole, const [
      Color(0xFFF7F9FB),
      Color(0xFFB4BEC9),
      Color(0xFF6D7886),
    ], across: true),
  );
  for (final v in const [.02, .97]) {
    c.drawCircle(
      at(0, v) + const Offset(2, 0),
      2.4,
      fill(const Color(0xFFD9BE72)),
    );
  }
  c.drawPath(
    polygon([
      const Offset(px, 4),
      const Offset(px - 4, 20),
      const Offset(px + 4, 20),
    ]),
    fill(const Color(0xFFF2B233)),
  );
  paintBauble(c, const Offset(px, 23), 6.5, const Color(0xFFF2B233));
  // bệ đá
  for (final (l, t, r, b) in const [
    (384.0, 312.0, 424.0, 321.0),
    (374.0, 320.0, 434.0, 332.0),
  ]) {
    final step = Rect.fromLTRB(l, t, r, b);
    c.drawRect(step, shade(step, const [Color(0xFFE2E6EB), Color(0xFF97A2AE)]));
    c.drawLine(Offset(l, t), Offset(r, t), stroke(Colors.white.thin(.7), 1));
  }
}

/// Đầm sen: lá đứng, lá nổi, 2 bông nở, nụ, gương sen, chuồn chuồn.
void _lotusPond(Canvas c, bool dark) {
  final water = const Rect.fromLTRB(-160, 262, 400, 390);
  c.drawOval(
    water,
    Paint()
      ..shader = RadialGradient(
        colors: [
          (dark ? const Color(0xFF2D6870) : const Color(0xFF86C5BE)).thin(.6),
          (dark ? const Color(0xFF2D6870) : const Color(0xFF86C5BE)).thin(0),
        ],
      ).createShader(water),
  );
  for (final (x, y, w) in const [
    (84.0, 316.0, 90.0),
    (230.0, 304.0, 70.0),
    (300.0, 322.0, 54.0),
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: w * .16),
      stroke(Colors.white.thin(dark ? .16 : .5), 1),
    );
  }
  _lotusPad(c, const Offset(206, 312), 96, 5.2, dark);
  _lotusPad(c, const Offset(280, 302), 62, 4.4, dark);
  _lotusPad(c, const Offset(66, 322), 120, 5.6, dark);

  final stemColor = dark ? const Color(0xFF557F41) : const Color(0xFF6E9E4A);
  void stem(Offset from, Offset to, double bend) {
    c.drawPath(
      Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(
          (from.dx + to.dx) / 2 + bend,
          (from.dy + to.dy) / 2,
          to.dx,
          to.dy,
        ),
      stroke(stemColor, 4),
    );
    c.drawPath(
      Path()
        ..moveTo(from.dx - 1, from.dy)
        ..quadraticBezierTo(
          (from.dx + to.dx) / 2 + bend - 1,
          (from.dy + to.dy) / 2,
          to.dx - 1,
          to.dy,
        ),
      stroke(Colors.white.thin(.22), 1),
    );
  }

  stem(const Offset(182, 312), const Offset(190, 116), -10);
  stem(const Offset(276, 304), const Offset(284, 190), 6);
  stem(const Offset(40, 320), const Offset(44, 120), -6);
  stem(const Offset(226, 316), const Offset(236, 236), 8);
  _lotusLeaf(c, const Offset(108, 176), 136, -.14, const Offset(98, 318), dark);

  // gương sen
  placed(c, const Offset(236, 236), rot: .35, () {
    final cone = Path()
      ..moveTo(-15, -15)
      ..lineTo(15, -15)
      ..quadraticBezierTo(9, 0, 3, 3)
      ..lineTo(-3, 3)
      ..quadraticBezierTo(-9, 0, -15, -15)
      ..close();
    pour(c, cone, const [Color(0xFFA8BF5E), Color(0xFF6C8A3C)]);
    final face = const Rect.fromLTRB(-15, -20, 15, -10);
    c.drawOval(face, shade(face, const [Color(0xFFD3DB7F), Color(0xFFA7B452)]));
    for (final (x, y) in const [
      (0.0, -15.0),
      (-7.0, -16.0),
      (7.0, -16.0),
      (-3.5, -13.0),
      (4.0, -13.0),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 4, height: 2.4),
        fill(const Color(0xFF5E6E2C)),
      );
    }
  });
  placed(c, const Offset(190, 118), rot: .05, () => lotus(c, 54));
  placed(c, const Offset(284, 192), rot: .14, () => lotus(c, 35, open: .8));
  placed(c, const Offset(44, 122), rot: -.08, () => lotus(c, 36, open: .24));

  // chuồn chuồn đậu trên nụ
  placed(c, const Offset(46, 80), rot: -.35, () {
    for (final (x, a) in const [
      (2.0, -1.2),
      (8.0, -1.05),
      (2.0, 1.2),
      (8.0, 1.05),
    ]) {
      placed(c, Offset(x, 0), rot: a, () {
        final wing = const Rect.fromLTRB(0, -3.4, 25, 3.4);
        c.drawOval(wing, fill(const Color(0xFFBFE6F2).thin(.55)));
        c.drawOval(wing, stroke(const Color(0xFF5E8FA3).thin(.7), .6));
      });
    }
    c.drawLine(
      Offset.zero,
      const Offset(34, 0),
      stroke(const Color(0xFFD0453B), 2.6),
    );
    c.drawCircle(const Offset(-2, 0), 3.2, fill(const Color(0xFF8E2B25)));
  });
}

List<Color> _lotusGreens(bool dark) => dark
    ? const [Color(0xFF5E9C55), Color(0xFF34703A), Color(0xFF1F4C2A)]
    : const [Color(0xFF94CB7E), Color(0xFF55985A), Color(0xFF34703F)];

/// Lá sen xoè trên cuống, nhìn hơi từ trên xuống.
void _lotusLeaf(
  Canvas c,
  Offset p,
  double w,
  double rot,
  Offset from,
  bool dark,
) {
  final g = _lotusGreens(dark);
  c.drawPath(
    Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(from.dx - 6, (from.dy + p.dy) / 2, p.dx, p.dy + 6),
    stroke(g[1], w * .045),
  );
  placed(c, p, rot: rot, () {
    final h = w * .32;
    final top = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final under = Path()
      ..addArc(
        Rect.fromCenter(center: Offset.zero, width: w, height: h * 2.1),
        0,
        math.pi,
      )
      ..close();
    pour(c, under, [mix(g[0], const Color(0xFFDCE8A8), .3), g[1]]);
    c.drawOval(
      top,
      Paint()
        ..shader = RadialGradient(
          colors: [g[0], g[1], g[2]],
          stops: const [0, .6, 1],
        ).createShader(top),
    );
    for (var k = 0; k < 14; k++) {
      final a = k * 2 * math.pi / 14 + .2;
      c.drawLine(
        Offset(0, h * .04),
        Offset(math.cos(a) * w * .47, math.sin(a) * h * .47),
        stroke(mix(g[0], Colors.white, .5).thin(.5), .9),
      );
    }
    c.drawOval(
      Rect.fromCenter(
        center: Offset(0, h * .04),
        width: w * .07,
        height: h * .1,
      ),
      fill(const Color(0xFFDDE7A6)),
    );
    c.drawOval(top, stroke(mix(g[0], Colors.white, .35).thin(.8), 1.2));
  });
}

/// Lá sen nổi sát mặt nước, khuyết 1 góc.
void _lotusPad(Canvas c, Offset p, double w, double notch, bool dark) {
  final g = _lotusGreens(dark);
  final r = Rect.fromCenter(center: p, width: w, height: w * .24);
  final pad = Path()
    ..moveTo(p.dx, p.dy)
    ..arcTo(r, notch, 2 * math.pi - .36, false)
    ..close();
  c.drawPath(pad.shift(const Offset(0, 3)), fill(Colors.black.thin(.16)));
  pour(c, pad, [g[0], g[1], g[2]]);
  for (var k = 1; k < 10; k++) {
    final a = notch + k * (2 * math.pi - .36) / 10;
    c.drawLine(
      p,
      p + Offset(math.cos(a) * w * .46, math.sin(a) * w * .11),
      stroke(mix(g[0], Colors.white, .45).thin(.45), .8),
    );
  }
  c.drawPath(pad, stroke(mix(g[0], Colors.white, .3).thin(.6), 1));
}

/// Bờ hồ Hà Nội dưới bình minh: Cột cờ, Khuê Văn Các, chùa Một Cột, Tháp Rùa,
/// chim câu.
void _hanoi(Canvas c, bool dark) {
  const ground = 138.0;
  final far = dark ? const Color(0xFF2B3757) : const Color(0xFFE9DCE4);
  final near = dark ? const Color(0xFF3B4870) : const Color(0xFFCFB9C8);
  final lit = dark ? const Color(0xFFFFD27A) : const Color(0xFFFFF4DE);

  // mặt trời + quầng
  halo(c, const Offset(472, 96), 92, const Color(0xFFFFB74D), dark ? .35 : .4);
  c.drawCircle(
    const Offset(472, 98),
    30,
    Paint()
      ..shader =
          RadialGradient(
            colors: dark
                ? const [Color(0xFFFFE0A0), Color(0xFFF2A85A)]
                : const [Color(0xFFFFF1C9), Color(0xFFFFC27A)],
          ).createShader(
            Rect.fromCircle(center: const Offset(472, 98), radius: 30),
          ),
  );

  // hàng cây xa: các tán tròn chồng nhau
  final rnd = math.Random(29);
  final trees = Path()..addRect(const Rect.fromLTRB(30, 128, 870, ground));
  for (var x = 40.0; x < 870; x += 13 + rnd.nextDouble() * 10) {
    final edge = math.min(1.0, math.min(x - 30, 870 - x) / 120);
    trees.addOval(
      Rect.fromCircle(
        center: Offset(x, 128 - rnd.nextDouble() * 6 * edge),
        radius: (9 + rnd.nextDouble() * 9) * (.4 + .6 * edge),
      ),
    );
  }
  fading(c, const Rect.fromLTRB(0, 0, 900, 170), Alignment.centerRight, .8, () {
    fading(
      c,
      const Rect.fromLTRB(0, 0, 900, 170),
      Alignment.centerLeft,
      .8,
      () => c.drawPath(trees, fill(far)),
    );
  });

  // mặt nước
  final water = const Rect.fromLTRB(0, ground, 900, 170);
  fading(c, water, Alignment.centerRight, .75, () {
    fading(c, water, Alignment.centerLeft, .75, () {
      c.drawRect(water, shade(water, [far.thin(.8), far.thin(0)]));
      for (var i = 0; i < 44; i++) {
        final y = ground + 3 + rnd.nextDouble() * 24;
        final x = rnd.nextDouble() * 880;
        final sun = (x - 472).abs() < 60;
        c.drawLine(
          Offset(x, y),
          Offset(x + 10 + rnd.nextDouble() * 22, y),
          stroke(
            (sun ? const Color(0xFFFFC27A) : Colors.white).thin(
              dark ? (sun ? .5 : .14) : (sun ? .7 : .6),
            ),
            1,
          ),
        );
      }
    });
  });

  // bóng nước rồi tới công trình
  c.saveLayer(
    const Rect.fromLTRB(0, ground, 900, 170),
    Paint()..color = Colors.white.thin(.2),
  );
  c.translate(0, 2 * ground);
  c.scale(1, -1);
  _landmarks(c, near, lit);
  c.restore();
  _landmarks(c, near, lit);

  final dove = dark ? const Color(0xFFE8ECF5) : Colors.white;
  final doveEdge = dark ? const Color(0x00000000) : const Color(0xFFB7A6B6);
  paintDove(c, const Offset(318, 34), 1.0, dove, doveEdge);
  paintDove(c, const Offset(362, 20), .74, dove, doveEdge);
  paintDove(c, const Offset(640, 30), .86, dove, doveEdge);
}

/// Mái ngói đầu đao cong: tâm [cx], mép dưới [y], nửa rộng [hw], cao [h].
Path roofPath(double cx, double y, double hw, double h) {
  final t = math.min(9.0, hw * .3);
  return Path()
    ..moveTo(cx - hw - t, y - t * .7)
    ..quadraticBezierTo(cx - hw, y + 1, cx - hw + t, y)
    ..lineTo(cx + hw - t, y)
    ..quadraticBezierTo(cx + hw, y + 1, cx + hw + t, y - t * .7)
    ..quadraticBezierTo(cx + hw * .75, y - h * .35, cx + hw * .55, y - h)
    ..lineTo(cx - hw * .55, y - h)
    ..quadraticBezierTo(cx - hw * .75, y - h * .35, cx - hw - t, y - t * .7)
    ..close();
}

void _landmarks(Canvas c, Color ink, Color lit) {
  const g = 138.0;
  final body = fill(ink);
  final roof = fill(mix(ink, const Color(0xFF9C4A3C), .35));
  final glow = fill(lit.thin(.85));
  final line = stroke(mix(ink, Colors.white, .35).thin(.7), .8);

  // Cột cờ Hà Nội
  c.save();
  c.translate(96, 0);
  for (final (l, t, r) in const [
    (96.0, 122.0, 204.0),
    (112.0, 108.0, 188.0),
    (126.0, 94.0, 174.0),
  ]) {
    c.drawRect(Rect.fromLTRB(l, t, r, t + 16), body);
    c.drawLine(Offset(l, t), Offset(r, t), line);
  }
  c.drawPath(
    polygon(const [
      Offset(138, 94),
      Offset(162, 94),
      Offset(158, 40),
      Offset(142, 40),
    ]),
    body,
  );
  for (final y in const [54.0, 68.0, 82.0]) {
    c.drawRect(
      Rect.fromCenter(center: Offset(150, y), width: 4, height: 6),
      glow,
    );
  }
  c.drawRect(const Rect.fromLTRB(138, 34, 162, 41), body);
  c.drawRect(const Rect.fromLTRB(144, 24, 156, 34), body);
  c.drawLine(const Offset(150, 24), const Offset(150, 2), stroke(ink, 1.6));
  c.drawPath(
    Path()
      ..moveTo(150, 3)
      ..quadraticBezierTo(158, 0, 164, 4)
      ..quadraticBezierTo(170, 7, 176, 4)
      ..lineTo(176, 18)
      ..quadraticBezierTo(170, 21, 164, 18)
      ..quadraticBezierTo(158, 14, 150, 17)
      ..close(),
    fill(const Color(0xFFDA251D)),
  );
  placed(
    c,
    const Offset(163, 11),
    () => c.drawPath(starShape(4.2), fill(const Color(0xFFFFFF00))),
  );

  c.restore();

  // Khuê Văn Các: 4 trụ gạch, gác vuông có cửa sổ tròn toả tia, 2 tầng mái
  c.save();
  c.translate(44, 0);
  c.drawRect(const Rect.fromLTRB(286, 130, 374, g), body);
  for (final x in const [294.0, 314.0, 336.0, 356.0]) {
    c.drawRect(Rect.fromLTWH(x, 98, 10, 34), body);
  }
  c.drawRect(const Rect.fromLTRB(292, 94, 368, 101), body);
  c.drawPath(roofPath(330, 96, 42, 9), roof);
  c.drawRect(const Rect.fromLTRB(304, 66, 356, 88), body);
  c.drawPath(roofPath(330, 67, 36, 15), roof);
  c.drawRect(const Rect.fromLTRB(312, 48, 348, 53), roof);
  c.drawCircle(const Offset(330, 77), 8.5, glow);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    c.drawLine(
      const Offset(330, 77) + polar(a, 3),
      const Offset(330, 77) + polar(a, 8.5),
      stroke(ink, 1),
    );
  }
  c.drawCircle(const Offset(330, 77), 3, stroke(ink, 1));

  c.restore();

  // Chùa Một Cột
  c.drawRect(const Rect.fromLTRB(555, 104, 565, g), body);
  for (final s in const [-1.0, 1.0]) {
    c.drawLine(
      Offset(560 + s * 4, 120),
      Offset(560 + s * 20, 104),
      stroke(ink, 3),
    );
  }
  c.drawRect(const Rect.fromLTRB(532, 99, 588, 105), body);
  c.drawRect(const Rect.fromLTRB(540, 78, 580, 99), body);
  c.drawRect(const Rect.fromLTRB(552, 82, 568, 99), glow);
  c.drawLine(const Offset(560, 82), const Offset(560, 99), stroke(ink, 1));
  c.drawPath(roofPath(560, 80, 28, 20), roof);
  c.drawLine(
    const Offset(548, 59),
    const Offset(572, 59),
    stroke(roof.color, 2.4),
  );

  // Tháp Rùa trên gò cỏ
  c.save();
  c.translate(-48, 0);
  c.drawOval(const Rect.fromLTRB(686, 128, 796, 146), body);
  c.drawCircle(const Offset(704, 122), 11, body);
  c.drawCircle(const Offset(716, 126), 9, body);
  for (final (l, t, r, b, arches) in const [
    (722.0, 104.0, 760.0, 134.0, 3),
    (727.0, 80.0, 755.0, 102.0, 3),
    (733.0, 62.0, 749.0, 78.0, 1),
  ]) {
    c.drawRect(Rect.fromLTRB(l, t, r, b), body);
    final step = (r - l) / arches;
    for (var i = 0; i < arches; i++) {
      final cx = l + step * (i + .5);
      final w = step * .5;
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(cx - w / 2, t + (b - t) * .35, cx + w / 2, b - 2),
          topLeft: Radius.circular(w / 2),
          topRight: Radius.circular(w / 2),
        ),
        glow,
      );
    }
    c.drawPath(roofPath((l + r) / 2, t + 2, (r - l) / 2 + 2, 7), roof);
  }
  c.drawLine(const Offset(741, 58), const Offset(741, 48), stroke(ink, 2));
  c.restore();
}

/// Chim câu bay sang phải, cỡ [s] (1 = dài ~30).
void paintDove(Canvas c, Offset p, double s, Color color, Color edge) {
  placed(c, p, k: s, () {
    final far = Path()
      ..moveTo(2, -2)
      ..quadraticBezierTo(6, -14, 16, -20)
      ..quadraticBezierTo(14, -8, 8, -1)
      ..close();
    final body = Path()
      ..moveTo(-16, 5)
      ..lineTo(-11, 0)
      ..quadraticBezierTo(0, -5, 11, -4)
      ..quadraticBezierTo(16, -5, 17, -2)
      ..lineTo(20, -1)
      ..lineTo(17, 0)
      ..quadraticBezierTo(10, 5, 0, 5)
      ..quadraticBezierTo(-6, 5, -11, 3)
      ..close();
    final wing = Path()
      ..moveTo(5, -2)
      ..quadraticBezierTo(-2, -14, -14, -20)
      ..quadraticBezierTo(-11, -8, -4, 1)
      ..close();
    for (final (shape, tone) in [
      (far, mix(color, const Color(0xFF8FA0BD), .35)),
      (body, color),
      (wing, color),
    ]) {
      c.drawPath(shape, fill(tone));
      c.drawPath(shape, stroke(edge, .8));
    }
    c.drawCircle(const Offset(14, -2.4), .7, fill(const Color(0xFF2A3042)));
  });
}

// ============================================================
// TRUNG THU
// ============================================================

/// Khóm tre treo đèn lồng, đèn ông sao.
void _bambooLanterns(Canvas c, bool dark) {
  final rnd = math.Random(815);
  _culm(c, const Offset(96, 340), const Offset(140, 26), 11, dark);
  _culm(c, const Offset(18, 340), const Offset(30, 40), 9, dark);
  _culm(c, const Offset(58, 340), const Offset(78, 22), 13, dark);

  // nhánh vươn ngang để treo đèn
  final branch = _curve(
    const Offset(134, 76),
    const Offset(200, 38),
    const Offset(300, 42),
    const Offset(392, 82),
  );
  _stem(
    c,
    branch,
    4.5,
    1.6,
    dark ? const Color(0xFF4F7D48) : const Color(0xFF5E9A52),
    const Color(0xFFC4E3A8),
  );

  void leaves(Offset p, double a, int n, double len) {
    for (var i = 0; i < n; i++) {
      final rot = a + (i - (n - 1) / 2) * .42 + (rnd.nextDouble() - .5) * .2;
      _bambooLeaf(c, p, len * (.8 + rnd.nextDouble() * .4), rot, dark);
    }
  }

  // tán lá ở ngọn và mắt tre: chúc xuống
  for (final (x, y, a, n) in const [
    (140.0, 28.0, 2.2, 5),
    (30.0, 44.0, 2.4, 5),
    (78.0, 30.0, 2.0, 5),
    (74.0, 130.0, 2.0, 4),
    (24.0, 160.0, 2.3, 3),
    (118.0, 190.0, 1.9, 4),
    (30.0, 262.0, 1.4, 3),
  ]) {
    leaves(Offset(x, y), a, n, 50);
  }
  for (var i = 10; i <= 40; i += 6) {
    leaves(branch[i], 2.4, 3, 38);
  }
  leaves(branch.last, 1.9, 5, 44);

  paintLantern(c, branch[14], 2.1, thread: 26);
  paintStarLantern(c, branch[25], 34, 46, dark);
  paintLantern(c, branch[36], 1.6, thread: 20);
}

/// Thân tre [a] → [b], có đốt.
void _culm(Canvas c, Offset a, Offset b, double w, bool dark) {
  final d = b - a;
  final len = d.distance;
  final u = d / len;
  final nrm = Offset(-u.dy, u.dx) * (w / 2);
  final tone = dark
      ? const [Color(0xFF6E9C62), Color(0xFF3C6B3C), Color(0xFF1F3F24)]
      : const [Color(0xFFA8D38F), Color(0xFF5E9E52), Color(0xFF35703A)];
  c.drawPath(
    polygon([
      a - nrm,
      b - u * 40 - nrm * .8,
      b,
      b - u * 40 + nrm * .8,
      a + nrm,
    ]),
    Paint()
      ..shader = ui.Gradient.linear(a - nrm, a + nrm, tone, const [0, .45, 1]),
  );
  for (var s = 30.0; s < len - 36; s += 46) {
    final p = a + u * s;
    final n = nrm * (1.12 - .2 * s / len);
    c.drawLine(p - n, p + n, stroke(tone[2], 2.2));
    c.drawLine(
      p - n + u * 2.2,
      p + n + u * 2.2,
      stroke(mix(tone[0], Colors.white, .4).thin(.8), 1.2),
    );
  }
}

/// Lá tre thon dài, cuống tại [p], hướng [rot] (0 = sang phải).
void _bambooLeaf(Canvas c, Offset p, double len, double rot, bool dark) {
  placed(c, p, rot: rot, () {
    final w = len * .085;
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * .3, -w * 1.7, len, 0)
      ..quadraticBezierTo(len * .3, w * 1.7, 0, 0)
      ..close();
    pour(
      c,
      leaf,
      dark
          ? const [Color(0xFF6E9C62), Color(0xFF2B5230)]
          : const [Color(0xFF8CC57A), Color(0xFF3F7F40)],
    );
    c.drawLine(
      Offset.zero,
      Offset(len * .9, 0),
      stroke(const Color(0xFFDDF0C4).thin(.45), .7),
    );
  });
}

/// Đèn ông sao giấy kiếng, treo ở đỉnh, cỡ [r].
void paintStarLantern(
  Canvas c,
  Offset top,
  double r,
  double thread,
  bool dark,
) {
  c.drawLine(top, top + Offset(0, thread), stroke(const Color(0xFFFFCB57), 1));
  placed(c, top + Offset(0, thread + r), () {
    halo(c, Offset.zero, r * 2, const Color(0xFFFFB74D), dark ? .6 : .4);
    // tua 2 cánh dưới
    for (final i in const [2, 3]) {
      final tip = polar(-math.pi / 2 + i * 2 * math.pi / 5, r);
      for (var k = -2; k <= 2; k++) {
        c.drawLine(
          tip,
          tip + Offset(k * 1.5, 20 - k.abs() * 1.5),
          stroke(
            k.isEven ? const Color(0xFFFFC940) : const Color(0xFFE5487A),
            1,
          ),
        );
      }
    }
    final star = starShape(r, inner: .46);
    c.drawPath(
      star,
      Paint()
        ..shader = RadialGradient(
          colors: const [
            Color(0xFFFFF6CF),
            Color(0xFFFF8A50),
            Color(0xFFD32F2F),
          ],
          stops: const [0, .5, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    // nan tre
    final frame = stroke(const Color(0xFFFFD98A).thin(.8), 1);
    for (var i = 0; i < 10; i++) {
      c.drawLine(
        Offset.zero,
        polar(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * .46),
        frame,
      );
    }
    c.drawPath(star, stroke(const Color(0xFFFFC940), 2));
    c.drawCircle(Offset.zero, r * .16, fill(Colors.white.thin(.85)));
  });
}

/// Thỏ ngọc ngồi trên đồi ngắm trăng, bên đĩa bánh.
void _moonRabbit(Canvas c, bool dark) {
  final rnd = math.Random(1508);
  double hill(double x) => 332 - 72 * math.sin((x - 120) / 330 * math.pi / 2);
  final mound = Path()..moveTo(120, 332);
  for (var x = 120.0; x <= 460; x += 6) {
    mound.lineTo(x, hill(x));
  }
  mound
    ..lineTo(460, 332)
    ..close();
  final grass = dark
      ? const [Color(0xFF3E6148), Color(0xFF1D3226)]
      : const [Color(0xFFA9CF92), Color(0xFF6E9F66)];
  void blades(int n, Color color, double up) {
    for (var i = 0; i < n; i++) {
      final x = 140 + rnd.nextDouble() * 316;
      final p = Offset(x, hill(x) + 2 + rnd.nextDouble() * up);
      c.drawPath(
        Path()
          ..moveTo(p.dx, p.dy)
          ..quadraticBezierTo(
            p.dx + 1,
            p.dy - 7,
            p.dx + (rnd.nextDouble() - .4) * 10,
            p.dy - 9 - rnd.nextDouble() * 8,
          ),
        stroke(color, 1.3),
      );
    }
  }

  blades(60, grass[0], 0);
  pour(c, mound, grass);

  // đĩa bánh trung thu + chén trà
  c.drawOval(
    const Rect.fromLTRB(368, 262, 448, 278),
    fill(dark ? const Color(0xFFC9D3E4) : const Color(0xFFE6ECF4)),
  );
  c.drawOval(
    const Rect.fromLTRB(374, 262, 442, 273),
    fill(dark ? const Color(0xFF9FB0C9) : const Color(0xFFFFFFFF)),
  );
  paintMooncake(c, const Offset(392, 254), 17);
  paintMooncake(c, const Offset(424, 255), 17);
  paintMooncake(c, const Offset(408, 242), 17);

  paintRabbit(c, Offset(300, hill(300) + 4), dark);

  blades(70, mix(grass[0], grass[1], .4), 20);
  // hoa cúc dại nhỏ trong cỏ
  for (var i = 0; i < 9; i++) {
    final x = 170 + rnd.nextDouble() * 270;
    final p = Offset(x, hill(x) + 10 + rnd.nextDouble() * 30);
    for (var k = 0; k < 6; k++) {
      c.drawCircle(p + polar(k * math.pi / 3, 2.2), 1.5, fill(Colors.white));
    }
    c.drawCircle(p, 1.3, fill(const Color(0xFFFFC940)));
  }
}

/// Bánh nướng nhìn nghiêng: thành múi khế, mặt in hoa.
void paintMooncake(Canvas c, Offset p, double r) {
  final side = Path()
    ..moveTo(p.dx - r, p.dy)
    ..lineTo(p.dx - r, p.dy + r * .55)
    ..quadraticBezierTo(p.dx, p.dy + r * 1.05, p.dx + r, p.dy + r * .55)
    ..lineTo(p.dx + r, p.dy)
    ..close();
  pour(c, side, const [Color(0xFFC27A33), Color(0xFF8A4E1C)]);
  for (var i = -3; i <= 3; i++) {
    final x = p.dx + i * r * .28;
    c.drawLine(
      Offset(x, p.dy + r * .2),
      Offset(x, p.dy + r * .8),
      stroke(const Color(0xFF7A4418).thin(.55), 1),
    );
  }
  final top = Rect.fromCenter(center: p, width: r * 2, height: r * .8);
  c.drawOval(
    top,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.2, -.3),
        colors: [Color(0xFFF6C77A), Color(0xFFDD9443), Color(0xFFB66E2A)],
        stops: [0, .6, 1],
      ).createShader(top),
  );
  final print = stroke(const Color(0xFF8A4E1C).thin(.7), 1);
  c.drawOval(top.deflate(r * .16), print);
  c.save();
  c.translate(p.dx, p.dy);
  c.scale(1, .4);
  for (var k = 0; k < 6; k++) {
    c.drawCircle(polar(k * math.pi / 3, r * .36), r * .2, print);
  }
  c.drawCircle(Offset.zero, r * .14, fill(const Color(0xFF8A4E1C).thin(.7)));
  c.restore();
}

/// Thỏ trắng ngồi, chân đặt tại [p], ngẩng nhìn lên bên phải.
void paintRabbit(Canvas c, Offset p, bool dark) {
  placed(c, p, k: 1.25, () {
    c.drawOval(
      const Rect.fromLTRB(-34, -4, 34, 5),
      blurPaint(Colors.black.thin(.25), 2.5),
    );
    final outline = stroke(
      dark ? const Color(0xFF9FA9C4).thin(.6) : const Color(0xFF9AA3B8),
      1,
    );
    Paint fur(Rect r) => Paint()
      ..shader = const RadialGradient(
        center: Alignment(.4, -.6),
        colors: [Colors.white, Color(0xFFF1F2F8), Color(0xFFCBD0DF)],
        stops: [0, .6, 1],
      ).createShader(r);
    void blob(Rect r) {
      c.drawOval(r, outline);
      c.drawOval(r, fur(r));
    }

    void ear(Offset at, double rot) => placed(c, at, rot: rot, () {
      final shell = Path()
        ..moveTo(-4, 0)
        ..cubicTo(-9, -14, -6, -36, 0, -38)
        ..cubicTo(6, -36, 9, -14, 4, 0)
        ..close();
      c.drawPath(shell, outline);
      c.drawPath(shell, fur(const Rect.fromLTRB(-8, -38, 8, 0)));
      c.drawPath(
        Path()
          ..moveTo(-1.6, -5)
          ..cubicTo(-4.5, -15, -3, -30, 0, -32)
          ..cubicTo(3, -30, 4.5, -15, 1.6, -5)
          ..close(),
        fill(const Color(0xFFF7B6C6)),
      );
    });

    blob(const Rect.fromLTRB(-34, -18, -20, -5)); // đuôi
    ear(const Offset(12, -52), -.5);
    // thân + đùi
    final body = Path()
      ..moveTo(-26, 0)
      ..cubicTo(-32, -24, -14, -44, 8, -44)
      ..cubicTo(26, -42, 27, -14, 23, 0)
      ..close();
    c.drawPath(body, outline);
    c.drawPath(body, fur(const Rect.fromLTRB(-28, -44, 26, 0)));
    final haunch = const Rect.fromLTRB(-25, -26, 7, 1);
    c.drawOval(haunch, fur(haunch));
    c.drawArc(haunch, 3.4, 2.6, false, outline);
    blob(const Rect.fromLTRB(-14, -5, 11, 2)); // bàn chân sau
    blob(const Rect.fromLTRB(12, -5, 27, 2)); // chân trước
    // đầu ngẩng
    placed(c, const Offset(17, -49), rot: -.3, () {
      final head = const Rect.fromLTRB(-15, -13, 17, 13);
      blob(head);
      c.drawCircle(const Offset(6, -2.4), 2.7, fill(const Color(0xFF3A2430)));
      c.drawCircle(const Offset(6.9, -3.3), .9, fill(Colors.white));
      c.drawOval(
        const Rect.fromLTRB(1, 3, 8, 7),
        fill(const Color(0xFFF7A9BC).thin(.65)),
      );
      c.drawOval(
        const Rect.fromLTRB(14.4, -.6, 18, 2),
        fill(const Color(0xFFE77A95)),
      );
      c.drawArc(
        const Rect.fromLTRB(9, 1, 16, 6),
        .3,
        1.8,
        false,
        stroke(const Color(0xFFB08A96), .9),
      );
    });
    ear(const Offset(18, -58), -.16);
  });
}

// ============================================================
// PHÁO HOA
// ============================================================

/// Thành phố về đêm chờ pháo hoa: 2 lớp nhà, cửa sổ sáng đèn. Ô lặp ngang.
void _skyline(Canvas c, bool dark) {
  const w = 640.0, h = 120.0;
  final rnd = math.Random(31);
  void row(double minH, double maxH, List<Color> tone, double lit) {
    var x = 0.0;
    while (x < w) {
      var bw = 26 + rnd.nextDouble() * 34;
      if (w - x - bw < 22) bw = w - x;
      final bh = minH + rnd.nextDouble() * (maxH - minH);
      final r = Rect.fromLTRB(x, h - bh, x + bw, h);
      c.drawRect(r, shade(const Rect.fromLTRB(0, h * .1, w, h), tone));
      // nóc nhà: bậc thang, ăng-ten
      final kind = rnd.nextInt(4);
      final mid = r.center.dx;
      if (kind == 0) {
        c.drawRect(
          Rect.fromLTRB(mid - bw * .28, r.top - 7, mid + bw * .28, r.top),
          fill(tone[0]),
        );
      } else if (kind == 2 && bh > maxH * .7) {
        // tháp nhọn dần
        c.drawPath(
          polygon([
            Offset(mid - bw * .3, r.top),
            Offset(mid - bw * .1, r.top - 12),
            Offset(mid, r.top - 20),
            Offset(mid + bw * .1, r.top - 12),
            Offset(mid + bw * .3, r.top),
          ]),
          fill(tone[0]),
        );
      } else if (kind == 1) {
        c.drawLine(
          Offset(mid, r.top),
          Offset(mid, r.top - 16),
          stroke(tone[0], 1.6),
        );
        c.drawCircle(
          Offset(mid, r.top - 16),
          1.5,
          fill(const Color(0xFFFF6B6B)),
        );
      }
      // ánh pháo hoa hắt lên mép nóc
      c.drawLine(
        r.topLeft,
        r.topRight,
        stroke(const Color(0xFFFFC870).thin(dark ? .4 : .55), 1),
      );
      if (lit > 0) {
        for (var wy = r.top + 7; wy < h - 6; wy += 9) {
          for (var wx = r.left + 6; wx < r.right - 7; wx += 8) {
            final on = rnd.nextDouble() < lit;
            c.drawRect(
              Rect.fromLTWH(wx, wy, 3, 4),
              fill(
                on
                    ? (rnd.nextDouble() < .8
                              ? const Color(0xFFFFD27A)
                              : const Color(0xFF9ED8FF))
                          .thin(dark ? .85 : .95)
                    : (dark ? Colors.black : Colors.white).thin(
                        dark ? .18 : .4,
                      ),
              ),
            );
          }
        }
      }
      x += bw;
    }
  }

  row(
    50,
    98,
    dark
        ? const [Color(0xFF222C4C), Color(0xFF182039)]
        : const [Color(0xFFE1E7F1), Color(0xFFD3DCE9)],
    0,
  );
  row(
    22,
    70,
    dark
        ? const [Color(0xFF2D3960), Color(0xFF1A2342)]
        : const [Color(0xFFC9D3E3), Color(0xFFB5C2D6)],
    .4,
  );
}
