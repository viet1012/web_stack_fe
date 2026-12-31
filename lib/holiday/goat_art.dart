import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit_tools.dart';

/// Chú dê năm Mùi vẽ bằng hình học (lông xoăn trắng kem, sừng cong, khăn đỏ
/// đeo chuông vàng). Khung [size] = 120 x 100, mặt đất y = 96, quay sang phải.
///
/// Tách thân / đầu / đuôi để vật trang trí cho đầu gật, đuôi vẫy: phần đứng
/// yên đi qua `stampProp`, phần động xoay quanh [neck] / [tailRoot].
abstract final class GoatArt {
  static const size = Size(120, 100);

  /// Chỗ cổ nối thân: xoay [head] quanh điểm này.
  static const neck = Offset(80, 50);

  /// Gốc đuôi: xoay [tail] quanh điểm này.
  static const tailRoot = Offset(25, 50);

  /// Cả con dê, đầu nghiêng [nod] rad (dương = cúi xuống).
  static void paint(
    Canvas c, {
    double nod = 0,
    double wag = 0,
    bool shadow = true,
  }) {
    tail(c, wag);
    body(c, shadow: shadow);
    placed(c, neck, rot: nod, () {
      c.translate(-neck.dx, -neck.dy);
      head(c);
    });
  }

  // ---------------------------------------------------------- thân

  static final _wool = shade(
    const Rect.fromLTRB(18, 34, 98, 84),
    const [Color(0xFFFFFFFF), Color(0xFFF6F0E7), Color(0xFFDDD0BD)],
    stops: const [0, .5, 1],
  );
  static final _woolEdge = stroke(const Color(0xFFC4B49C), 1);

  static final _body = () {
    var p = Path()..addOval(const Rect.fromLTRB(22, 46, 92, 80));
    for (final (x, y, r) in const [
      (31.0, 52.0, 11.0),
      (43.0, 46.0, 12.0),
      (57.0, 45.0, 12.0),
      (71.0, 47.0, 11.5),
      (83.0, 54.0, 10.0),
      (36.0, 75.0, 6.5),
      (50.0, 77.0, 6.5),
      (64.0, 77.0, 6.5),
      (78.0, 74.0, 6.5),
    ]) {
      p = Path.combine(
        PathOperation.union,
        p,
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
      );
    }
    return p;
  }();

  static void _leg(Canvas c, double x, Color color) {
    c.drawRRect(
      RRect.fromLTRBR(x - 2.9, 64, x + 2.9, 92, const Radius.circular(2.9)),
      fill(color),
    );
    c.drawRRect(
      RRect.fromLTRBR(x - 3.3, 89.5, x + 3.3, 95.5, const Radius.circular(1.6)),
      fill(const Color(0xFF6B5444)),
    );
  }

  static void body(Canvas c, {bool shadow = true}) {
    if (shadow) {
      c.drawOval(
        const Rect.fromLTRB(22, 93, 96, 99),
        Paint()
          ..color = Colors.black.thin(.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
    }
    for (final x in const [40.0, 76.0]) {
      _leg(c, x, const Color(0xFFD8CBB8));
    }
    for (final x in const [33.0, 69.0]) {
      _leg(c, x, const Color(0xFFF0E8DB));
    }
    c.drawPath(_body, _wool);
    c.drawPath(_body, _woolEdge);
    // lông xoăn
    final curl = stroke(const Color(0xFFD5C7B2), 1.1);
    for (final (x, y, r) in const [
      (36.0, 58.0, 4.0),
      (48.0, 53.0, 4.5),
      (61.0, 54.0, 4.0),
      (44.0, 66.0, 4.0),
      (58.0, 67.0, 4.5),
      (72.0, 61.0, 4.0),
      (32.0, 68.0, 3.5),
    ]) {
      c.drawArc(
        Rect.fromCircle(center: Offset(x, y), radius: r),
        math.pi * .9,
        math.pi * 1.3,
        false,
        curl,
      );
    }
  }

  // ---------------------------------------------------------- đuôi

  static void tail(Canvas c, double wag) {
    placed(c, tailRoot, rot: -.5 + wag, () {
      for (final (x, y, r) in const [(-5.0, -2.0, 5.0), (-9.0, -5.0, 4.0)]) {
        final o = Offset(x, y);
        c.drawCircle(o, r, fill(const Color(0xFFF3ECE1)));
        c.drawCircle(o, r, stroke(const Color(0xFFC4B49C), .8));
      }
    });
  }

  // ---------------------------------------------------------- đầu

  static final _headShape = svg(
    'M84 30 C88 23 98 23 101.5 30 C104 36 108.5 41 108.5 47 '
    'C108.5 53 102 55.5 97 53.5 C92 52 86 48 84 42 C83 38 83 34 84 30 Z',
  );
  static final _headWool = shade(const Rect.fromLTRB(82, 22, 110, 56), const [
    Color(0xFFFFFFFF),
    Color(0xFFF4EDE3),
    Color(0xFFE3D7C5),
  ]);
  static final _hornFar = svg(
    'M86.5 29 C82 19 74 15 67.5 18.5 C72 18.5 76.5 22.5 80.5 31 Z',
  );
  static final _hornNear = svg(
    'M91.5 27.5 C89.5 16 82 10 74.5 12 C79 14 83 19.5 86.5 29 Z',
  );
  static final _hornPaint = shade(const Rect.fromLTRB(66, 10, 92, 31), const [
    Color(0xFFF6E2BC),
    Color(0xFFC79A62),
  ]);

  static void head(Canvas c) {
    // cổ
    c.drawPath(
      polygon(const [
        Offset(70, 52),
        Offset(83, 35),
        Offset(95, 45),
        Offset(86, 62),
        Offset(74, 62),
      ]),
      _wool,
    );
    // sừng
    c.drawPath(_hornFar, fill(const Color(0xFFB98A55)));
    c.drawPath(_hornNear, _hornPaint);
    c.drawPath(_hornNear, stroke(const Color(0xFFA77845), .7));
    final ring = stroke(const Color(0xFFA77845).thin(.7), .7);
    for (final (a, b) in const [
      (Offset(85, 22), Offset(88.5, 20.5)),
      (Offset(81.5, 17), Offset(84, 14.5)),
      (Offset(77.5, 14.5), Offset(78.5, 11.5)),
    ]) {
      c.drawLine(a, b, ring);
    }
    // tai cụp
    placed(c, const Offset(85, 36), rot: -.6, () {
      const ear = Rect.fromLTRB(-11, -3.8, 5, 3.8);
      c.drawOval(ear, fill(const Color(0xFFEDE3D4)));
      c.drawOval(
        const Rect.fromLTRB(-9, -2, 2, 2),
        fill(const Color(0xFFF6C6C0)),
      );
    });
    // đầu + mõm
    c.drawPath(_headShape, _headWool);
    c.drawPath(_headShape, stroke(const Color(0xFFC4B49C), .9));
    c.drawOval(
      Rect.fromCenter(center: const Offset(103, 48), width: 11.5, height: 9),
      fill(const Color(0xFFF7E2D8)),
    );
    final nostril = fill(const Color(0xFF8B6A5A));
    c.drawCircle(const Offset(105.6, 46.6), .85, nostril);
    c.drawCircle(const Offset(102.6, 47.2), .85, nostril);
    c.drawArc(
      Rect.fromCenter(center: const Offset(103.5, 49.5), width: 5, height: 3),
      .3,
      math.pi - .6,
      false,
      stroke(const Color(0xFF8B6A5A), .8),
    );
    // mắt + má hồng
    c.drawOval(
      Rect.fromCenter(center: const Offset(93.5, 37), width: 4.2, height: 5.2),
      fill(const Color(0xFF2E2420)),
    );
    c.drawCircle(const Offset(94.3, 35.9), 1, fill(Colors.white));
    c.drawCircle(const Offset(97.5, 43.5), 3, fill(const Color(0x66FF9AA8)));
    // chỏm lông giữa 2 sừng
    for (final (x, y, r) in const [(86.5, 28.0, 3.0), (90.5, 26.0, 3.2)]) {
      c.drawCircle(Offset(x, y), r, fill(Colors.white));
    }
    // râu
    c.drawPath(
      svg('M97 53 C97.5 57 96.5 60 95.5 63 C98.5 60.5 100.5 57.5 101 54 Z'),
      fill(const Color(0xFFEDE3D4)),
    );
    // khăn đỏ + chuông vàng
    c.drawPath(
      svg('M76 52 C80 57 88 59 94 55.5 L93 60 C87 63.5 79 61.5 75 56.5 Z'),
      shade(const Rect.fromLTRB(75, 52, 94, 63), const [
        Color(0xFFE8394F),
        Color(0xFFB71C33),
      ]),
    );
    const bell = Offset(85.5, 63.5);
    placed(c, bell, () {
      c.drawCircle(Offset.zero, 3.8, _bellPaint);
      c.drawLine(
        const Offset(-2, 1.4),
        const Offset(2, 1.4),
        stroke(const Color(0xFF8A5A14), .7),
      );
    });
  }

  static final _bellPaint = radial(
    3.8,
    const [Color(0xFFFFF1B8), Color(0xFFF2B53A), Color(0xFFB8761A)],
    const [0, .55, 1],
  );
}
