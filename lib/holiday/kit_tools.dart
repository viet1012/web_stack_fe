import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_art.dart';

/// Công cụ vẽ dùng chung cho các bộ hình `kit_*.dart`.

/// Sóng sin khép kín: [v] chạy 0 → 1 thì lặp đúng [cycles] vòng.
double wave(double v, int cycles, [double phase = 0]) =>
    math.sin(2 * math.pi * (v * cycles + phase));

Offset polar(double angle, double d) =>
    Offset(math.cos(angle), math.sin(angle)) * d;

Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

extension ThinColor on Color {
  Color thin(double alpha) => withValues(alpha: alpha);
}

Paint fill(Color color) => Paint()..color = color;

Paint stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Tô chuyển màu trong khung [r]: dọc, hoặc ngang nếu [across].
Paint shade(
  Rect r,
  List<Color> colors, {
  List<double>? stops,
  bool across = false,
}) => Paint()
  ..shader = LinearGradient(
    begin: across ? Alignment.centerLeft : Alignment.topCenter,
    end: across ? Alignment.centerRight : Alignment.bottomCenter,
    colors: colors,
    stops: stops,
  ).createShader(r);

/// Tô toả tròn quanh gốc toạ độ.
Paint radial(double r, List<Color> colors, List<double> stops) => Paint()
  ..shader = RadialGradient(
    colors: colors,
    stops: stops,
  ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));

/// Đổ màu chuyển vào hình [shape].
void pour(
  Canvas c,
  Path shape,
  List<Color> colors, {
  List<double>? stops,
  bool across = false,
}) => c.drawPath(
  shape,
  shade(shape.getBounds(), colors, stops: stops, across: across),
);

/// Vẽ trong hệ toạ độ riêng: dời gốc tới [p], xoay [rot], phóng [k] lần.
void placed(
  Canvas c,
  Offset p,
  VoidCallback draw, {
  double rot = 0,
  double k = 1,
}) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  c.scale(k);
  draw();
  c.restore();
}

/// Vẽ gọn trong khuôn [shape], phần tràn ra ngoài bị cắt.
void inside(Canvas c, Path shape, VoidCallback draw) {
  c.save();
  c.clipPath(shape);
  draw();
  c.restore();
}

/// Đường vẽ viết gọn kiểu SVG: M, L, Q, C, Z với toạ độ tuyệt đối.
Path svg(String d) {
  final p = Path();
  for (final m in RegExp('([MLQCZ])([^MLQCZ]*)').allMatches(d)) {
    final n = [
      for (final s in m[2]!.split(' '))
        if (s.isNotEmpty) double.parse(s),
    ];
    switch (m[1]) {
      case 'M':
        p.moveTo(n[0], n[1]);
      case 'L':
        p.lineTo(n[0], n[1]);
      case 'Q':
        p.quadraticBezierTo(n[0], n[1], n[2], n[3]);
      case 'C':
        p.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      case _:
        p.close();
    }
  }
  return p;
}

Path polygon(List<Offset> points) => Path()..addPolygon(points, true);

/// Dán ảnh vẽ sẵn chỉ vừa khung [area] (hệ toạ độ vật đặc trưng, cao 120) →
/// không tốn công tô vùng trống.
void stampArea(
  Canvas c,
  String key,
  Rect area,
  double k,
  void Function(Canvas) paint,
) {
  final fit = area.height / 120;
  placed(c, area.topLeft, k: fit, () {
    stampProp(c, key, area.width / fit, k * fit, (c) {
      c.scale(1 / fit);
      paint(c..translate(-area.left, -area.top));
    });
  });
}

/// Quầng sáng tròn tan dần, tâm [p].
void halo(Canvas c, Offset p, double r, Color color, double alpha) {
  final light = radial(
    r,
    [
      for (final a in const [1, .36, 0]) color.thin(alpha * a),
    ],
    const [0, .5, 1],
  );
  placed(c, p, () => c.drawCircle(Offset.zero, r, light));
}

/// Bóng đổ mềm trên mặt đất y = 118.
void groundShadow(Canvas c, double cx, double w) => c.drawOval(
  Rect.fromCenter(center: Offset(cx, 116.4), width: w, height: 4.2),
  blurPaint(Colors.black.thin(.40), 1.5),
);

/// Ánh nến: gradient tạo 1 lần, mỗi khung chỉ đổi độ đậm và cỡ.
final _breath = radial(
  1,
  const [Color(0xFFFFF8E0), Color(0x70FFE9B0), Color(0x00FFC46B)],
  const [0, .45, 1],
);

void breathe(Canvas c, Offset p, double r, double alpha) =>
    placed(c, p, k: r, () {
      _breath.color = Colors.white.thin(alpha);
      c.drawCircle(Offset.zero, 1, _breath);
    });

/// Vẽ [draw] rồi làm mờ dần về 0 theo hướng [dir], bắt đầu từ [from] (0..1).
void fading(
  Canvas c,
  Rect area,
  Alignment dir,
  double from,
  VoidCallback draw,
) {
  c.saveLayer(area, Paint());
  draw();
  c.drawRect(
    area,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        begin: -dir,
        end: dir,
        colors: const [Colors.black, Colors.black, Colors.transparent],
        stops: [0, from, 1],
      ).createShader(area),
  );
  c.restore();
}

// ============================================================
// SAO, ĐÈN, QUÀ
// ============================================================

/// Ngôi sao [points] cánh bán kính [r], tâm gốc toạ độ, cánh đầu hướng lên.
Path starShape(double r, {int points = 5, double inner = .42}) => polygon([
  for (var i = 0; i < points * 2; i++)
    polar(-math.pi / 2 + i * math.pi / points, i.isEven ? r : r * inner),
]);

final _sparkle = starShape(1, points: 4, inner: .24);

/// Đốm lấp lánh 4 cánh tại [p], cỡ [r]; [alpha] ≤ 0 → không vẽ.
void twinkle(Canvas c, Offset p, double r, Color color, double alpha) {
  if (alpha <= .01) return;
  halo(c, p, r * 1.7, color, alpha * .45);
  placed(c, p, k: r, () {
    c.drawPath(_sparkle, fill(mix(color, Colors.white, .55).thin(alpha)));
  });
}

/// Bóng đèn thuỷ tinh treo, gốc toạ độ = đầu đui, cao ~14.
void glassBulb(Canvas c, Color color) {
  c.drawRRect(
    RRect.fromLTRBR(-1.8, 0, 1.8, 4.2, const Radius.circular(.6)),
    fill(const Color(0xFF55586A)),
  );
  final glass = Rect.fromCenter(
    center: const Offset(0, 9.4),
    width: 7,
    height: 10,
  );
  c.drawOval(
    glass,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.3, -.35),
        colors: [
          mix(color, Colors.white, .7),
          color,
          mix(color, Colors.black, .25),
        ],
        stops: const [0, .5, 1],
      ).createShader(glass),
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(-1.3, 7.6), width: 1.5, height: 3),
    fill(Colors.white.thin(.7)),
  );
}

final _bowLoop = svg('M0 0 C-.35 -.62 -1 -.78 -1 -.26 C-1 .12 -.5 .14 0 0 Z');
final _bowTail = svg('M-.1 0 L-.55 .8 L-.34 .72 L-.22 .92 L.06 .06 Z');

/// Nơ ruy băng, nút thắt tại [p], ngang ~ 2 * [s].
void ribbonBow(Canvas c, Offset p, Color color, double s) {
  final loop = shade(const Rect.fromLTRB(-1, -.75, 1, .15), [
    mix(color, Colors.white, .35),
    color,
  ]);
  final tail = fill(mix(color, Colors.black, .15));
  placed(c, p, k: s, () {
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.drawPath(_bowTail, tail);
      c.drawPath(_bowLoop, loop);
      c.restore();
    }
    c.drawCircle(Offset.zero, .2, fill(mix(color, Colors.white, .15)));
  });
}

/// Hộp quà: thân [body] (chưa kể nắp), ruy băng dọc giữa + nơ trên nắp.
void giftBox(
  Canvas c,
  Rect body,
  Color color,
  Color ribbon, {
  bool dots = false,
}) {
  final lidH = math.max(4.0, body.height * .2);
  c.drawRect(
    body,
    shade(body, [
      mix(color, Colors.white, .12),
      mix(color, Colors.black, .22),
    ], across: true),
  );
  if (dots) {
    inside(c, Path()..addRect(body), () {
      final r = body.width * .045;
      final dot = fill(Colors.white.thin(.45));
      for (var y = body.top + r * 4; y < body.bottom; y += r * 5) {
        final odd = ((y - body.top) / (r * 5)).round().isOdd;
        for (
          var x = body.left + (odd ? r * 4.5 : r * 2);
          x < body.right;
          x += r * 5
        ) {
          c.drawCircle(Offset(x, y), r, dot);
        }
      }
    });
  }
  final lid = Rect.fromLTRB(
    body.left - body.width * .05,
    body.top - lidH,
    body.right + body.width * .05,
    body.top + lidH * .25,
  );
  c.drawRect(lid, shade(lid, [mix(color, Colors.white, .3), color]));
  c.drawRect(
    Rect.fromLTRB(body.left, lid.bottom, body.right, lid.bottom + 1.2),
    fill(Colors.black.thin(.14)),
  );
  final w = body.width * .1;
  final band = Rect.fromLTRB(
    body.center.dx - w,
    lid.top,
    body.center.dx + w,
    body.bottom,
  );
  c.drawRect(
    band,
    shade(band, [
      mix(ribbon, Colors.white, .3),
      ribbon,
      mix(ribbon, Colors.black, .18),
    ], across: true),
  );
  ribbonBow(c, Offset(body.center.dx, lid.top), ribbon, body.width * .26);
}

/// Trái tim cao ~1, tâm gốc toạ độ.
final heartShape = svg(
  'M0 .5 C-.2 .3 -.5 .1 -.5 -.15 C-.5 -.38 -.34 -.5 -.2 -.5 '
  'C-.1 -.5 -.03 -.45 0 -.36 C.03 -.45 .1 -.5 .2 -.5 '
  'C.34 -.5 .5 -.38 .5 -.15 C.5 .1 .2 .3 0 .5 Z',
);

// ============================================================
// HOA SEN
// ============================================================

/// Cánh sen dài 1, cuống tại gốc toạ độ, mũi hướng lên.
final _lotusPetal = svg(
  'M0 0 C-.20 -.14 -.33 -.40 -.25 -.62 C-.19 -.78 -.05 -.84 0 -1 '
  'C.05 -.84 .19 -.78 .25 -.62 C.33 -.40 .20 -.14 0 0 Z',
);

/// Hồng sen: gốc cánh → mũi cánh.
const lotusPink = [Color(0xFFFFF1EC), Color(0xFFF9B9CB), Color(0xFFE56A93)];

void lotusPetal(Canvas c, double len, List<Color> tone) =>
    placed(c, Offset.zero, k: len, () {
      pour(c, _lotusPetal, tone.reversed.toList(), stops: const [0, .5, 1]);
      c.drawPath(_lotusPetal, stroke(tone.last.thin(.55), .7 / len));
      final vein = stroke(tone.last.thin(.30), .5 / len);
      c.drawPath(svg('M0 -.12 L0 -.86 M-.08 -.2 Q-.18 -.5 -.09 -.8'), vein);
      c.drawPath(svg('M.08 -.2 Q.18 -.5 .09 -.8'), vein);
    });

/// Bông sen nhìn ngang cỡ [r], gốc toạ độ = đế hoa. [open] = độ nở (0..1).
/// [back] / [front]: chỉ vẽ lớp cánh sau / trước (để đặt nến vào giữa).
void lotus(
  Canvas c,
  double r, {
  double open = 1,
  List<Color> tone = lotusPink,
  bool back = true,
  bool front = true,
}) {
  final deep = [mix(tone[0], tone[2], .35), tone[1], mix(tone[2], tone[1], .1)];
  void ring(List<double> angles, double len, List<Color> tone) {
    for (final a in angles) {
      placed(c, Offset.zero, rot: a * open, () => lotusPetal(c, r * len, tone));
    }
  }

  if (back) {
    ring(const [-.78, .78, -.42, .42, 0], 1, deep);
    ring(const [-.60, .60, -.21, .21], .93, tone);
  }
  if (front) {
    ring(const [-1.42, 1.42, -1.12, 1.12], .96, deep);
    ring(const [-.86, .86, -.48, .48], .78, tone);
    ring(const [-.20, .20], .66, tone);
    ring(const [0], .60, tone);
  }
}
