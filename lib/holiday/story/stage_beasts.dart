import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit_tools.dart';
import 'stage.dart';

// Con vật trong truyện. Tất cả quay đầu sang phải, [left] = lật sang trái; gốc
// toạ độ ở mặt đất giữa thân.

extension StageBeasts on Stage {
  void _beast(Offset p, double k, bool left, VoidCallback draw) =>
      placed(c, p, k: k, () {
        if (left) c.scale(-1, 1);
        draw();
      });

  List<Color> _round(Color col) => [
    mix(col, Colors.white, .28),
    col,
    mix(col, Colors.black, .3),
  ];

  /// Chân trụ từ (x, y) xuống đất.
  void _leg(double x, double y, double w, Color col, {double foot = 0}) =>
      c.drawPath(
        svg(
          'M${x - w * .55} $y L${x + w * .55} $y L${x + w * .42 + foot} 0 '
          'L${x - w * .42 + foot} 0 Z',
        ),
        shade(Rect.fromLTRB(x - w, y, x + w, 0), _round(col), across: true),
      );

  /// Rồng Việt thân uốn khúc, đầu tại [head], đuôi vươn về [tail].
  void dragon(
    Offset head,
    Offset tail, {
    double k = 1,
    double waves = 2.2,
    double amp = 20,
    Color color = const Color(0xFFF2B23A),
    Color fin = const Color(0xFFE2572F),
  }) {
    final d = tail - head;
    final n = Offset(-d.dy, d.dx) / d.distance;
    final flip = d.dx > 0;
    const steps = 150;
    Offset at(double f) =>
        head +
        d * f +
        n * (math.sin(f * waves * 2 * math.pi) * amp * k * math.min(1, f * 5));
    double size(double f) => k * (10.5 - 8 * f * f) * (f < .04 ? .85 : 1);

    // vây lưng chạy dọc thân
    for (var i = 4; i < steps; i += 4) {
      final f = i / steps;
      final p = at(f);
      final v = at(f + .008) - p;
      final up = Offset(v.dy, -v.dx) / math.max(.01, v.distance);
      final o = flip ? up : -up;
      final r = size(f);
      c.drawPath(
        polygon([
          p + o * r * .7 - v / math.max(.01, v.distance) * r * .6,
          p + o * r * 1.75 + v / math.max(.01, v.distance) * r * .5,
          p + o * r * .7 + v / math.max(.01, v.distance) * r * .6,
        ]),
        fill(fin),
      );
    }
    for (var i = steps; i >= 0; i--) {
      final f = i / steps;
      c.drawCircle(at(f), size(f) * 1.08, fill(mix(color, Colors.black, .36)));
    }
    for (var i = steps; i >= 0; i--) {
      final f = i / steps;
      c.drawCircle(at(f), size(f), fill(color));
    }
    for (var i = steps; i >= 0; i -= 3) {
      final f = i / steps;
      final r = size(f);
      c.drawCircle(
        at(f),
        r * .72,
        stroke(mix(color, const Color(0xFF9A4A12), .55).thin(.6), .9 * k),
      );
      c.drawCircle(
        at(f) - Offset(0, r * .35),
        r * .34,
        fill(mix(color, Colors.white, .6).thin(.5)),
      );
    }
    // đuôi lửa
    final end = at(1);
    final dir = (end - at(.96)).direction;
    for (final a in const [-.5, 0.0, .5]) {
      placed(c, end, rot: dir + a, k: k, () {
        pour(c, svg('M-2 -3 C8 -7 16 -4 24 0 C16 3 8 6 -2 3 Z'), [
          mix(fin, Colors.white, .3),
          fin,
        ]);
      });
    }
    // đầu
    placed(c, head, k: k, () {
      if (flip) c.scale(-1, 1);
      for (final (i, a) in const [2.5, 2.9, 3.3, 3.7, 4.05].indexed) {
        placed(c, const Offset(-2, -1), rot: a, () {
          c.drawPath(
            svg('M0 -5 C10 -8 20 -5 28 ${i.isEven ? -3 : 3} C18 4 10 6 0 5 Z'),
            fill(i.isEven ? fin : mix(fin, const Color(0xFFFFC94A), .55)),
          );
        });
      }
      for (final s in const [0.0, 6.0]) {
        c.drawPath(
          svg(
            'M${2 + s} -11 C${-2 + s} -24 ${-12 + s} -26 ${-16 + s} -32 '
            'C${-4 + s} -30 ${8 + s} -24 ${8 + s} -11 Z',
          ),
          fill(const Color(0xFFFFF1CF)),
        );
      }
      // hàm dưới, lưỡi, hàm trên
      c.drawPath(
        svg('M0 4 C10 8 20 9 29 6 C30 12 18 17 4 14 Z'),
        fill(mix(color, Colors.black, .16)),
      );
      c.drawPath(
        svg('M6 5 C16 7 24 5 34 9 C24 10 14 10 6 8 Z'),
        fill(const Color(0xFFD9304C)),
      );
      final skull = svg(
        'M-9 -8 C-2 -16 10 -16 15 -10 C22 -11 32 -10 35 -4 '
        'C35 1 29 3 24 2 C16 5 6 7 -4 10 C-11 6 -12 -2 -9 -8 Z',
      );
      pour(c, skull, [mix(color, Colors.white, .45), color]);
      c.drawPath(skull, stroke(mix(color, Colors.black, .4), .9));
      for (final x in const [16.0, 21.0, 26.0]) {
        c.drawPath(
          svg('M$x 2.6 L${x + 1.6} 7 L${x + 3.2} 2 Z'),
          fill(Colors.white),
        );
      }
      c.drawCircle(const Offset(8, -6), 4, fill(Colors.white));
      c.drawCircle(const Offset(9, -6), 2.2, fill(const Color(0xFF2A1410)));
      c.drawPath(svg('M2 -11 Q8 -14 14 -9'), stroke(fin, 2.4));
      c.drawCircle(
        const Offset(31, -6),
        1.3,
        fill(mix(color, Colors.black, .5)),
      );
      c.drawPath(
        svg('M30 -4 C40 -8 46 -18 42 -26'),
        stroke(const Color(0xFFFFE6A0), 1.4),
      );
      c.drawPath(
        svg('M10 13 C10 20 4 24 -2 26 M5 13 C3 18 -1 20 -6 21'),
        stroke(fin, 2),
      );
    });
  }

  /// Voi chiến cao ~92, phủ bành đỏ.
  void elephant(
    Offset p,
    double k, {
    bool left = false,
    Color cloth = const Color(0xFFC62828),
  }) {
    shadow(p, 130 * k);
    _beast(p, k, left, () {
      const hide = Color(0xFF8F93A6);
      const gold = Color(0xFFF6C344);
      _leg(-12, -36, 17, mix(hide, Colors.black, .28));
      _leg(16, -36, 17, mix(hide, Colors.black, .28));
      c.drawPath(
        svg('M-50 -58 C-60 -50 -58 -36 -60 -26'),
        stroke(mix(hide, Colors.black, .2), 2.6),
      );
      final body = svg(
        'M-52 -34 C-58 -66 -36 -82 -4 -80 C18 -82 36 -76 40 -58 L36 -26 '
        'C14 -18 -28 -18 -48 -26 Z',
      );
      pour(c, body, _round(hide), stops: const [0, .45, 1]);
      _leg(-38, -36, 20, hide);
      _leg(28, -36, 19, hide);
      for (final x in const [-38.0, 28.0]) {
        for (final dx in const [-5.0, 0.0, 5.0]) {
          c.drawCircle(Offset(x + dx, -1.6), 2, fill(const Color(0xFFE9E4DA)));
        }
      }
      final blanket = svg('M-34 -80 Q-4 -84 22 -80 L26 -42 Q-4 -34 -38 -42 Z');
      pour(c, blanket, [mix(cloth, Colors.white, .15), cloth]);
      c.drawPath(svg('M25 -48 Q-4 -40 -37.5 -48'), stroke(gold, 2.4));
      for (var x = -36.0; x <= 26; x += 5.6) {
        final y = -42 + 7 * (1 - math.pow((x + 5) / 32, 2)) * .9;
        c.drawLine(Offset(x, y), Offset(x, y + 5), stroke(gold, 1.6));
      }
      placed(c, const Offset(-5, -62), () {
        c.drawCircle(Offset.zero, 9, fill(gold));
        c.drawPath(starShape(7, points: 8, inner: .5), fill(cloth));
      });
      // vòi, ngà, đầu, tai
      final trunk = svg(
        'M54 -82 C74 -76 78 -52 72 -32 C70 -22 76 -18 82 -24 L86 -20 '
        'C80 -8 62 -10 62 -28 C64 -44 62 -54 54 -58 Z',
      );
      pour(c, trunk, _round(hide), across: true);
      for (var i = 0; i < 6; i++) {
        final y = -62 + i * 6.0;
        c.drawLine(
          Offset(64.5 - i * .3, y),
          Offset(73 + math.sin(i * .5) * 2, y - 1),
          stroke(mix(hide, Colors.black, .35).thin(.6), .9),
        );
      }
      final skull = const Rect.fromLTRB(28, -96, 68, -50);
      c.drawOval(
        skull,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(.1, -.6),
            colors: _round(hide),
            stops: const [0, .55, 1],
          ).createShader(skull),
      );
      pour(
        c,
        svg('M58 -56 C68 -46 82 -46 92 -56 C86 -38 66 -36 54 -50 Z'),
        const [Color(0xFFFFFDF2), Color(0xFFE2D4B2)],
      );
      final ear = svg('M42 -90 C18 -98 6 -64 22 -46 C34 -40 46 -58 46 -78 Z');
      pour(c, ear, [
        mix(hide, Colors.white, .16),
        mix(hide, Colors.black, .22),
      ]);
      c.drawPath(ear, stroke(mix(hide, Colors.black, .4), .9));
      c.drawCircle(const Offset(57, -76), 2.4, fill(const Color(0xFF241C22)));
      c.drawCircle(const Offset(57.8, -76.8), .8, fill(Colors.white));
      c.drawPath(
        svg('M40 -92 Q54 -98 66 -84 L62 -80 Q52 -90 42 -87 Z'),
        fill(cloth),
      );
      c.drawCircle(const Offset(56, -90), 3, fill(gold));
    });
  }

  /// Trâu cao ~52.
  void buffalo(Offset p, double k, {bool left = false}) {
    shadow(p, 90 * k);
    _beast(p, k, left, () {
      const hide = Color(0xFF6B6472);
      final far = mix(hide, Colors.black, .32);
      _leg(-20, -22, 8, far, foot: 3);
      _leg(16, -22, 8, far, foot: -3);
      c.drawPath(svg('M-39 -38 C-46 -30 -42 -22 -45 -14'), stroke(far, 2));
      final body = svg(
        'M-40 -26 C-44 -46 -26 -54 -4 -50 C14 -54 32 -50 34 -38 '
        'C34 -26 28 -18 20 -16 C0 -10 -26 -12 -36 -18 Z',
      );
      pour(c, body, _round(hide), stops: const [0, .45, 1]);
      _leg(-30, -22, 9.5, hide);
      _leg(24, -22, 9.5, hide);
      for (final s in const [0.0, 1.0]) {
        c.drawPath(
          svg(
            'M${36 + s * 6} -50 C${28 + s * 4} -66 ${8 + s * 6} -68 '
            '${2 + s * 6} -60 C${12 + s * 6} -61 ${22 + s * 6} -56 '
            '${30 + s * 6} -44 Z',
          ),
          fill(s == 0 ? const Color(0xFF3E3844) : const Color(0xFF57505E)),
        );
      }
      final head = svg(
        'M26 -46 C36 -54 48 -50 54 -36 C60 -30 58 -22 50 -23 '
        'C42 -24 32 -28 26 -36 Z',
      );
      pour(c, head, _round(hide), stops: const [0, .5, 1]);
      c.drawPath(
        svg('M30 -44 C22 -46 17 -42 15 -38 C22 -36 28 -38 31 -41 Z'),
        fill(far),
      );
      c.drawCircle(const Offset(42, -40), 1.7, fill(const Color(0xFF17121A)));
      c.drawCircle(const Offset(54, -28), 1.1, fill(const Color(0xFF17121A)));
    });
  }

  /// Tuần lộc đang phi, cao ~70 cả sừng.
  void reindeer(Offset p, double k, {bool left = false, bool red = false}) =>
      _beast(p, k, left, () {
        const hide = Color(0xFFA9714A);
        final far = stroke(mix(hide, Colors.black, .3), 3.6);
        c.drawPath(svg('M-18 -26 L-30 -16 L-40 -18'), far);
        c.drawPath(svg('M12 -26 L24 -22 L30 -30'), far);
        pour(
          c,
          svg(
            'M-26 -32 C-28 -42 -14 -44 0 -42 C8 -42 14 -46 18 -54 L26 -50 '
            'C24 -38 20 -26 10 -24 C-4 -20 -22 -22 -26 -32 Z',
          ),
          _round(hide),
          stops: const [0, .5, 1],
        );
        final near = stroke(hide, 4);
        c.drawPath(svg('M-20 -26 L-26 -12 L-36 -8'), near);
        c.drawPath(svg('M12 -26 L22 -14 L32 -18'), near);
        c.drawPath(svg('M-26 -36 L-33 -40 L-28 -32 Z'), fill(Colors.white));
        final horn = stroke(const Color(0xFFEAD3A6), 1.9);
        c.drawPath(
          svg(
            'M20 -60 C14 -68 14 -76 20 -82 M16 -72 L8 -76 M15.5 -68 L9 -68 '
            'M25 -61 C24 -70 28 -76 34 -80 M25 -70 L20 -78 M26 -68 L34 -70',
          ),
          horn,
        );
        pour(
          c,
          svg(
            'M15 -56 C16 -64 26 -64 30 -58 C36 -57 41 -53 39 -50 '
            'C36 -47 28 -48 24 -48 C18 -48 15 -52 15 -56 Z',
          ),
          [mix(hide, Colors.white, .25), hide],
        );
        c.drawPath(svg('M17 -58 L9 -61 L15 -53 Z'), fill(hide));
        c.drawCircle(const Offset(27, -56), 1.4, fill(const Color(0xFF1F1410)));
        if (red) halo(c, const Offset(39, -52), 9, const Color(0xFFFF4B4B), .9);
        c.drawCircle(
          const Offset(39, -52),
          2.1,
          fill(red ? const Color(0xFFFF3B3B) : const Color(0xFF3A2620)),
        );
        final strap = stroke(const Color(0xFFD7263D), 2.4);
        c.drawPath(svg('M16 -47 Q20 -42 25 -43 M4 -43 Q8 -32 4 -23'), strap);
        c.drawCircle(const Offset(20, -41), 1.8, fill(const Color(0xFFFFD54F)));
      });

  /// Cừu cao ~34.
  void sheep(Offset p, double k, {bool left = false}) {
    shadow(p, 46 * k);
    _beast(p, k, left, () {
      const face = Color(0xFF4B4048);
      for (final x in const [-12.0, -5.0, 6.0, 12.0]) {
        c.drawLine(Offset(x, -10), Offset(x, 0), stroke(face, 3));
      }
      for (final (dy, tone) in const [
        (0.0, Color(0xFFCFD3E0)),
        (-2.0, Color(0xFFFBFBFF)),
      ]) {
        for (final (x, y, r) in const [
          (-13.0, -18.0, 7.5),
          (-5.0, -23.0, 8.5),
          (6.0, -23.0, 8.5),
          (13.0, -18.0, 7.5),
          (0.0, -14.0, 9.0),
          (-9.0, -13.0, 7.0),
          (9.0, -13.0, 7.0),
        ]) {
          c.drawCircle(Offset(x, y + dy), r, fill(tone));
        }
      }
      c.drawOval(const Rect.fromLTRB(13, -32, 26, -16), fill(face));
      c.drawPath(svg('M15 -29 L8 -28 L14 -24 Z'), fill(face));
      c.drawCircle(const Offset(19, -31), 5, fill(const Color(0xFFFBFBFF)));
      c.drawCircle(const Offset(21, -25), 1.1, fill(Colors.white));
    });
  }

  /// Lạc đà (bóng xa) cao ~70.
  void camel(
    Offset p,
    double k,
    Color col, {
    bool left = false,
  }) => _beast(p, k, left, () {
    for (final (x, f) in const [
      (-20.0, -3.0),
      (-13.0, 3.0),
      (12.0, -3.0),
      (19.0, 4.0),
    ]) {
      c.drawPath(
        svg(
          'M${x - 2.6} -30 L${x + 2.6} -30 L${x + f + 1.6} 0 '
          'L${x + f - 1.6} 0 Z',
        ),
        fill(col),
      );
    }
    c.drawPath(
      svg(
        'M-26 -30 C-28 -44 -14 -44 -8 -48 C-4 -60 6 -60 9 -47 '
        'C16 -44 22 -42 26 -46 C30 -52 30 -60 34 -68 C40 -72 48 -68 49 -63 '
        'C44 -60 40 -60 39 -58 C38 -46 34 -34 24 -28 C8 -22 -14 -24 -26 -30 Z',
      ),
      fill(col),
    );
  });

  /// Chim Lạc / hạc trắng nhỏ bay xa.
  void bird(Offset p, double k, Color col, {bool left = false}) =>
      _beast(p, k, left, () {
        c.drawPath(
          svg('M-12 0 Q-6 -9 0 -1 Q6 -10 13 -3 Q6 -5 1 3 Q-5 -4 -12 0 Z'),
          fill(col),
        );
      });

  /// Chó con vẫy đuôi, cao ~26.
  void puppy(
    Offset p,
    double k, {
    bool left = false,
    Color col = const Color(0xFFD9924E),
  }) {
    shadow(p, 34 * k);
    _beast(p, k, left, () {
      c.drawPath(svg('M-12 -14 C-20 -18 -20 -26 -15 -28'), stroke(col, 3));
      for (final x in const [-9.0, -4.0, 6.0, 10.0]) {
        _leg(x, -10, 4, x < -5 || x > 8 ? col : mix(col, Colors.black, .2));
      }
      pour(
        c,
        svg('M-14 -12 C-14 -20 4 -20 12 -18 L12 -7 L-12 -7 Z'),
        _round(col),
      );
      final head = const Rect.fromLTRB(6, -29, 22, -14);
      c.drawOval(head, fill(col));
      c.drawOval(
        const Rect.fromLTRB(15, -21, 25, -14),
        fill(mix(col, Colors.white, .6)),
      );
      c.drawPath(
        svg('M9 -28 C2 -28 2 -18 6 -16 C10 -18 12 -24 12 -28 Z'),
        fill(mix(col, Colors.black, .3)),
      );
      c.drawCircle(const Offset(16, -23), 1.4, fill(const Color(0xFF231815)));
      c.drawCircle(const Offset(24, -19), 1.6, fill(const Color(0xFF231815)));
      c.drawRect(
        const Rect.fromLTRB(5, -16, 13, -13.6),
        fill(const Color(0xFFE53935)),
      );
    });
  }
}
