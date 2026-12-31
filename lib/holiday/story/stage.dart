import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../holiday_art.dart';
import '../holiday_kit.dart';
import '../kit_tools.dart';

// Sân khấu chung của mọi trang truyện ngày lễ: bầu trời, đất, nước, cây cối.
// Người ở `stage_people.dart`, nhà cửa và đồ vật ở `stage_props.dart`.
//
// Tranh nào cũng chỉ vẽ 1 lần thành ảnh nên được phép nhiều chi tiết.

const storySize = Size(960, 320);
const storyArea = Rect.fromLTWH(0, 0, 960, 320);

/// 1 trang truyện: mốc thời gian + lời kể + tranh.
KitChapter chapter(
  String name,
  String when,
  String what,
  void Function(Stage s) draw,
) => KitChapter(
  when,
  what,
  KitScene(
    name,
    storySize,
    (c, dark) => Stage(c, dark)._frame(draw),
    x: .8, // lệch phải, chừa chỗ cho lời kể ở góc trái dưới
    maxWidth: 1,
    darkAlpha: .94,
    lightAlpha: .97,
  ),
);

/// Thời điểm trong ngày: màu trời (trên → chân trời) và màu đất (xa → gần).
enum Sky {
  dawn(
    [Color(0xFF2C2F66), Color(0xFF95507F), Color(0xFFF0A177)],
    [Color(0xFFA6CDF4), Color(0xFFFCD3D6), Color(0xFFFFE8B8)],
    [Color(0xFF5B4A72), Color(0xFF3D6850), Color(0xFF29523E)],
    [Color(0xFFEFC2BC), Color(0xFFB4CF8E), Color(0xFF82B663)],
  ),
  day(
    [Color(0xFF173058), Color(0xFF2A6092), Color(0xFF6CA9B4)],
    [Color(0xFF74BDF2), Color(0xFFB3DEFA), Color(0xFFF1FAF0)],
    [Color(0xFF2E6173), Color(0xFF2F7150), Color(0xFF23593B)],
    [Color(0xFFAFDADF), Color(0xFF98CF87), Color(0xFF69B457)],
  ),
  gold(
    [Color(0xFF3A2A5C), Color(0xFFA8506A), Color(0xFFF6A95C)],
    [Color(0xFFF7C2B4), Color(0xFFFFD79A), Color(0xFFFFF0C2)],
    [Color(0xFF714A5E), Color(0xFF6E6A42), Color(0xFF465233)],
    [Color(0xFFEDB48E), Color(0xFFD8BC66), Color(0xFFA3A54E)],
  ),
  dusk(
    [Color(0xFF1C1B4A), Color(0xFF4D3A85), Color(0xFFC86F8E)],
    [Color(0xFF6D79C9), Color(0xFFB79AD9), Color(0xFFFFC7B8)],
    [Color(0xFF40386E), Color(0xFF2C4A66), Color(0xFF1F3E4D)],
    [Color(0xFF9C8FCB), Color(0xFF6E88B4), Color(0xFF4F7690)],
  ),
  night(
    [Color(0xFF0E1540), Color(0xFF232F72), Color(0xFF4A5CA6)],
    [Color(0xFF35459A), Color(0xFF5F6EC4), Color(0xFFA9B2EC)],
    [Color(0xFF27366C), Color(0xFF1D4160), Color(0xFF173A48)],
    [Color(0xFF6C7DC4), Color(0xFF4A6FA6), Color(0xFF356479)],
  );

  const Sky(this.air, this.airLight, this.land, this.landLight);

  final List<Color> air, airLight, land, landLight;
}

/// Bút vẽ của 1 trang truyện, giữ sẵn canvas + sáng / tối.
class Stage {
  final Canvas c;
  final bool dark;
  Stage(this.c, this.dark);

  Sky mood = Sky.day;

  Color ink(int d, int l) => Color(dark ? d : l);

  /// Trời tối → đèn, cửa sổ, lửa toả sáng mạnh hơn.
  bool get isNight => mood == Sky.night || mood == Sky.dusk;

  List<Color> get land => dark ? mood.land : mood.landLight;

  /// Khung tranh: 2 bên và mép trên tan dần vào nền trang.
  void _frame(void Function(Stage s) draw) {
    c.saveLayer(storyArea, Paint());
    c.clipRect(storyArea);
    draw(this);
    for (final (across, colors, stops) in const [
      (
        true,
        [Color(0x00000000), Colors.black, Colors.black, Color(0x00000000)],
        [0.0, .15, .85, 1.0],
      ),
      (
        false,
        [Color(0x00000000), Color(0xB0000000), Colors.black],
        [0.0, .14, .3],
      ),
    ]) {
      c.drawRect(
        storyArea,
        shade(storyArea, colors, stops: stops, across: across)
          ..blendMode = BlendMode.dstIn,
      );
    }
    c.restore();
  }

  // ---------------------------------------------------------------- trời

  void sky(Sky s, {double horizon = 250}) {
    mood = s;
    final r = Rect.fromLTRB(0, 0, 960, horizon);
    c.drawRect(
      storyArea,
      shade(r, dark ? s.air : s.airLight, stops: const [0, .55, 1]),
    );
  }

  void sun(Offset p, double r, {Color color = const Color(0xFFFFB03A)}) {
    halo(c, p, r * 7, mix(color, Colors.white, .35), dark ? .5 : .75);
    c.drawCircle(
      p,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0xFFFFFBE6), mix(color, Colors.white, .2)],
        ).createShader(Rect.fromCircle(center: p, radius: r)),
    );
  }

  /// Trăng tròn có vân mờ.
  void moon(Offset p, double r) {
    halo(c, p, r * 4, const Color(0xFFFFE9A8), dark ? .55 : .7);
    final disk = Rect.fromCircle(center: p, radius: r);
    c.drawCircle(
      p,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.25, -.3),
          colors: [Color(0xFFFFFDF0), Color(0xFFFFF0B8), Color(0xFFF7D272)],
          stops: [0, .6, 1],
        ).createShader(disk),
    );
    inside(c, Path()..addOval(disk), () {
      for (final (x, y, k) in const [
        (-.42, -.1, .24),
        (.3, -.42, .17),
        (.42, .3, .28),
        (-.1, .5, .2),
      ]) {
        c.drawCircle(
          p + Offset(x, y) * r,
          r * k,
          blurPaint(const Color(0xFFD9A94A).thin(.3), r * .05 + .4),
        );
      }
    });
  }

  void stars(int n, int seed, {double maxY = 150}) {
    final rnd = math.Random(seed);
    for (var i = 0; i < n; i++) {
      final p = Offset(
        40 + rnd.nextDouble() * 880,
        10 + rnd.nextDouble() * (maxY - 10),
      );
      final a = .45 + rnd.nextDouble() * .5;
      if (i % 4 == 0) {
        twinkle(c, p, 2 + rnd.nextDouble() * 2.4, const Color(0xFFFFF3C9), a);
      } else {
        c.drawCircle(p, .7 + rnd.nextDouble() * .6, fill(Colors.white.thin(a)));
      }
    }
  }

  /// Mây bồng bềnh, đáy phẳng, rộng ~100 * [k].
  void cloud(Offset p, double k, {double alpha = 1, Color? tint}) {
    final shape = Path()
      ..addRRect(RRect.fromLTRBR(-50, -12, 50, 4, const Radius.circular(8)));
    var out = shape;
    for (final (x, y, r) in const [
      (-30.0, -12.0, 13.0),
      (-10.0, -22.0, 18.0),
      (14.0, -18.0, 16.0),
      (32.0, -10.0, 12.0),
    ]) {
      out = Path.combine(
        PathOperation.union,
        out,
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
      );
    }
    final base =
        tint ??
        mix(
          Colors.white,
          (dark ? mood.air : mood.airLight)[1],
          dark ? .5 : .08,
        );
    placed(c, p, k: k, () {
      pour(c, out, [
        mix(base, Colors.white, .5).thin((dark ? .75 : .95) * alpha),
        base.thin((dark ? .35 : .6) * alpha),
      ]);
    });
  }

  // ----------------------------------------------------------------- đất

  /// Dải đồi lượn quanh y = [y]; [layer] 0 = xa, 1 = giữa, 2 = gần. Trả về hàm
  /// độ cao để đặt cây, nhà lên đồi.
  double Function(double x) hills(
    double y, {
    double amp = 14,
    int seed = 1,
    int layer = 1,
    Color? tone,
  }) {
    final rnd = math.Random(seed);
    final a = rnd.nextDouble() * 6.3, b = rnd.nextDouble() * 6.3;
    double top(double x) =>
        y +
        amp *
            (.62 * math.sin(x / 960 * 8.2 + a) +
                .38 * math.sin(x / 960 * 18 + b));
    final p = Path()..moveTo(0, 320);
    for (var x = 0.0; x <= 960; x += 12) {
      p.lineTo(x, top(x));
    }
    p
      ..lineTo(960, 320)
      ..close();
    final col = tone ?? land[layer];
    c.drawPath(
      p,
      shade(
        Rect.fromLTRB(0, y - amp, 960, 320),
        [
          mix(col, dark ? const Color(0xFFFFE2A8) : Colors.white, .16),
          col,
          mix(col, Colors.black, dark ? .28 : .1),
        ],
        stops: const [0, .35, 1],
      ),
    );
    return top;
  }

  /// Dãy núi nhọn (hoặc núi đá vôi tròn đỉnh nếu [karst]).
  void peaks(
    double y,
    double h, {
    int seed = 1,
    int layer = 0,
    bool karst = false,
    bool snow = false,
    Color? tone,
  }) {
    final rnd = math.Random(seed);
    final col = tone ?? land[layer];
    final mist = mix(col, (dark ? mood.air : mood.airLight).last, .45);
    c.drawRect(Rect.fromLTRB(0, y - 1, 960, 320), fill(mist));
    var x = -30.0;
    while (x < 960) {
      final w = karst
          ? 46 + rnd.nextDouble() * 60
          : 150 + rnd.nextDouble() * 120;
      final ph = h * (.55 + .45 * rnd.nextDouble());
      final cx = x + w / 2;
      final shape = karst
          ? svg(
              'M$x $y C${x + w * .1} ${y - ph * .5} ${x + w * .12} '
              '${y - ph * .98} ${x + w * .42} ${y - ph} '
              'C${x + w * .74} ${y - ph * 1.02} ${x + w * .8} ${y - ph * .72} '
              '${x + w * .86} ${y - ph * .5} Q${x + w * .9} ${y - ph * .2} '
              '${x + w} $y Z',
            )
          : svg(
              'M${x - w * .15} $y Q${x + w * .25} ${y - ph * .45} $cx ${y - ph} '
              'Q${x + w * .7} ${y - ph * .4} ${x + w * 1.15} $y Z',
            );
      final box = shape.getBounds();
      c.drawPath(
        shape,
        shade(
          box,
          [mix(col, Colors.white, dark ? .2 : .35), col, mist],
          stops: const [0, .45, 1],
        ),
      );
      if (snow) {
        inside(c, shape, () {
          c.drawPath(
            svg(
              'M${cx - w} ${y - ph - 4} L${cx + w} ${y - ph - 4} '
              'L${cx + w * .22} ${y - ph * .66} L${cx + w * .1} ${y - ph * .74} '
              'L$cx ${y - ph * .6} L${cx - w * .1} ${y - ph * .74} '
              'L${cx - w * .22} ${y - ph * .64} Z',
            ),
            fill(Colors.white.thin(dark ? .7 : .92)),
          );
        });
      }
      x += w * (karst ? .62 + rnd.nextDouble() * .5 : .62);
    }
  }

  /// Bụi cỏ rải trong dải y từ [y0] tới [y1].
  void tufts(int n, double y0, double y1, int seed, {Color? tone}) {
    final rnd = math.Random(seed);
    final col = tone ?? land[2];
    for (var i = 0; i < n; i++) {
      final p = Offset(
        rnd.nextDouble() * 960,
        y0 + rnd.nextDouble() * (y1 - y0),
      );
      final pen = stroke(
        mix(col, i.isEven ? Colors.white : Colors.black, i.isEven ? .22 : .16),
        1.2,
      );
      for (var k = -1; k <= 1; k++) {
        c.drawPath(
          Path()
            ..moveTo(p.dx + k * 1.5, p.dy)
            ..quadraticBezierTo(
              p.dx + k * 2,
              p.dy - 5,
              p.dx + k * 4.5,
              p.dy - 8,
            ),
          pen,
        );
      }
    }
  }

  /// Hoa dại 5 cánh.
  void flowers(int n, double y0, double y1, int seed, List<Color> colors) {
    final rnd = math.Random(seed);
    for (var i = 0; i < n; i++) {
      final p = Offset(
        rnd.nextDouble() * 960,
        y0 + rnd.nextDouble() * (y1 - y0),
      );
      final r = 1.6 + 1.5 * (p.dy - y0) / math.max(1, y1 - y0);
      c.drawLine(p, p + Offset(0, r * 3), stroke(land[1], 1));
      final petal = fill(colors[i % colors.length]);
      for (var k = 0; k < 5; k++) {
        c.drawCircle(p + polar(k * 1.2566, r), r * .72, petal);
      }
      c.drawCircle(p, r * .55, fill(const Color(0xFFFFE082)));
    }
  }

  /// Ruộng lúa nhìn xa dần: từng luống ngang, chia bờ.
  void paddy(double y0, double y1, {bool ripe = false, int seed = 3}) {
    final base = ripe
        ? [ink(0xFFB58A3A, 0xFFF3CF63), ink(0xFF7C5E28, 0xFFDDA93A)]
        : [ink(0xFF3F8F5A, 0xFFA8DB6E), ink(0xFF25603F, 0xFF69B348)];
    final r = Rect.fromLTRB(0, y0, 960, y1);
    c.drawRect(r, shade(r, base));
    final rnd = math.Random(seed);
    final rows = ((y1 - y0) / 7).round();
    for (var i = 0; i < rows; i++) {
      final f = i / rows;
      final y = y0 + (y1 - y0) * f * (.6 + .4 * f) + 4;
      final step = 5 + 7 * f, up = 3 + 7 * f;
      final lit = stroke(mix(base[0], Colors.white, .3).thin(.8), .9 + f * .5);
      final low = stroke(mix(base[1], Colors.black, .2).thin(.6), .9 + f * .5);
      for (var x = rnd.nextDouble() * step; x < 960; x += step) {
        final sway = rnd.nextDouble() * 3 - .6;
        c.drawLine(
          Offset(x, y),
          Offset(x + sway, y - up),
          rnd.nextBool() ? lit : low,
        );
      }
    }
    final dyke = stroke(
      mix(base[1], const Color(0xFF6B4A2A), .4).thin(.7),
      2.4,
    );
    for (final (a, b) in const [(.3, .16), (.52, .5), (.74, .86)]) {
      c.drawLine(Offset(960 * a, y0), Offset(960 * b, y1), dyke);
    }
  }

  // ----------------------------------------------------------------- nước

  void water(double y0, double y1, {List<Color>? tone, int seed = 4}) {
    final air = dark ? mood.air : mood.airLight;
    final warm = mood != Sky.day && mood != Sky.night;
    final col =
        tone ??
        (warm
            // bình minh, hoàng hôn: nước soi màu trời ấm
            ? [
                mix(air.last, air[1], .35),
                dark
                    ? mix(air.first, const Color(0xFF2A5C9A), .5)
                    : const Color(0xFF8CC0E2),
              ]
            : [
                mix(air.last, const Color(0xFF3FA7C9), dark ? .35 : .4),
                mix(air.first, const Color(0xFF1C6E9C), dark ? .45 : .5),
              ]);
    final r = Rect.fromLTRB(0, y0, 960, y1);
    c.drawRect(r, shade(r, col));
    final rnd = math.Random(seed);
    for (var i = 0; i < (y1 - y0) * 1.1; i++) {
      final f = rnd.nextDouble();
      final y = y0 + 2 + (y1 - y0 - 3) * f;
      final x = rnd.nextDouble() * 960;
      final w = 8 + f * 26 * rnd.nextDouble();
      c.drawLine(
        Offset(x, y),
        Offset(x + w, y),
        stroke(
          mix(
            air.last,
            Colors.white,
            .5,
          ).thin((dark ? .3 : .6) * (.5 + .5 * f)),
          .8 + f * .7,
        ),
      );
    }
  }

  /// Vệt sáng mặt trời / trăng / đèn loang trên mặt nước dưới [x].
  void glitter(double x, double y0, double y1, Color color, {double w = 26}) {
    final rnd = math.Random(x.round());
    c.drawPath(
      svg(
        'M${x - w * .5} $y0 L${x + w * .5} $y0 L${x + w * 1.3} $y1 '
        'L${x - w * 1.3} $y1 Z',
      ),
      shade(Rect.fromLTRB(x - w, y0, x + w, y1), [
        color.thin(.5),
        color.thin(0),
      ])..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .25),
    );
    for (var y = y0 + 1; y < y1; y += 2.2 + (y - y0) * .05) {
      final f = (y - y0) / (y1 - y0);
      final reach = w * (.5 + .9 * f);
      final cx = x + (rnd.nextDouble() * 2 - 1) * reach * .6;
      final half = reach * (.15 + .4 * rnd.nextDouble());
      c.drawLine(
        Offset(cx - half, y),
        Offset(cx + half, y),
        stroke(mix(color, Colors.white, .4).thin(.8 * (1 - f * .7)), 1.5),
      );
    }
  }

  // ----------------------------------------------------------------- cây

  /// Bóng đổ mềm dưới chân vật tại [p], rộng [w].
  void shadow(Offset p, double w) => c.drawOval(
    Rect.fromCenter(center: p, width: w, height: math.min(w * .16 + 2, 22)),
    blurPaint(Colors.black.thin(dark ? .4 : .22), 2),
  );

  /// Cây tán tròn cao [h], gốc tại [p].
  void tree(Offset p, double h, {Color? leaf, int seed = 1}) {
    final rnd = math.Random(seed);
    final col = leaf ?? mix(land[1], const Color(0xFF2E8B4B), .45);
    shadow(p, h * .5);
    final w = h * .055;
    pour(
      c,
      svg(
        'M${p.dx - w * 1.5} ${p.dy} Q${p.dx - w * .5} ${p.dy - h * .2} '
        '${p.dx - w * .6} ${p.dy - h * .55} L${p.dx + w * .6} ${p.dy - h * .55} '
        'Q${p.dx + w * .5} ${p.dy - h * .2} ${p.dx + w * 1.5} ${p.dy} Z',
      ),
      [const Color(0xFF8A5E3C), const Color(0xFF54361F)],
      across: true,
    );
    final o = p - Offset(0, h * .66);
    // tán: từng cụm lá sáng dần về phía trên bên trái
    const sunlit = Color(0xFFFFF3B0);
    for (final (n, spread, r, tone, shift) in [
      (12, 1.0, .16, mix(col, Colors.black, .3), Offset.zero),
      (11, .86, .13, mix(col, Colors.black, .1), const Offset(-.02, -.03)),
      (12, .8, .095, mix(col, sunlit, .1), const Offset(-.045, -.06)),
      (13, .72, .06, mix(col, sunlit, .26), const Offset(-.065, -.09)),
      (12, .62, .032, mix(col, sunlit, .46), const Offset(-.085, -.115)),
    ]) {
      if (r > .12) c.drawCircle(o + shift * h, h * .23 * spread, fill(tone));
      for (var i = 0; i < n; i++) {
        final a = i * 2 * math.pi / n + rnd.nextDouble() * .5;
        final far = r > .12 ? .8 + rnd.nextDouble() * .3 : rnd.nextDouble();
        c.drawCircle(
          o +
              Offset(math.cos(a) * .27, math.sin(a) * .21) *
                  (h * spread * math.sqrt(far)) +
              shift * h,
          h * r * (.8 + rnd.nextDouble() * .4),
          fill(tone),
        );
      }
    }
  }

  /// Dừa (hoặc cau nếu [slim]) cao [h], ngả [lean].
  void palm(Offset p, double h, {double lean = .1, bool slim = false}) {
    final top = p + Offset(h * lean, -h * .82);
    final w = h * (slim ? .02 : .034);
    shadow(p, h * .22);
    final trunk = Path()
      ..moveTo(p.dx - w * 1.6, p.dy)
      ..quadraticBezierTo(p.dx - w, p.dy - h * .5, top.dx - w * .7, top.dy)
      ..lineTo(top.dx + w * .7, top.dy)
      ..quadraticBezierTo(p.dx + w * 1.2, p.dy - h * .5, p.dx + w * 1.6, p.dy)
      ..close();
    pour(c, trunk, const [Color(0xFFB08B62), Color(0xFF6E4E31)], across: true);
    inside(c, trunk, () {
      for (var y = p.dy - 4; y > top.dy; y -= h * .035) {
        c.drawLine(
          Offset(p.dx - h * .1, y),
          Offset(p.dx + h * .3, y - 1.5),
          stroke(const Color(0xFF54391F).thin(.4), .9),
        );
      }
    });
    final leaf = mix(land[1], const Color(0xFF2F9A4C), .55);
    final len = h * (slim ? .24 : .34);
    for (final (i, a) in const [
      -3.0,
      -.15,
      -2.6,
      -.55,
      -2.1,
      -1.05,
      -1.6,
    ].indexed) {
      final tone = mix(
        leaf,
        i.isEven ? Colors.black : const Color(0xFFFFF3B0),
        i.isEven ? .16 : .2,
      );
      final mid = top + polar(a, len * .6) - Offset(0, len * .16);
      final end = top + polar(a, len) + Offset(0, len * .34);
      final rib = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
      c.drawPath(rib, stroke(tone, 1.6));
      final m = rib.computeMetrics().first;
      for (var d = m.length * .14; d < m.length; d += h * .017 + .7) {
        final t = m.getTangentForOffset(d)!;
        final f = d / m.length;
        final l = len * .3 * math.sin(math.pi * (.2 + .75 * f));
        for (final s in const [-1.0, 1.0]) {
          final dir = polar(-t.angle + s * 1.0, l);
          c.drawLine(
            t.position,
            t.position + dir + Offset(0, l * .5),
            stroke(tone, 1.3),
          );
        }
      }
    }
    if (!slim) {
      for (final d in const [Offset(-3, 4), Offset(4, 5), Offset(0, 7)]) {
        c.drawCircle(
          top + d * (h / 120),
          h * .026,
          fill(const Color(0xFF8A6A32)),
        );
      }
    } else {
      for (var i = -4; i <= 4; i++) {
        c.drawCircle(
          top + Offset(i * 1.5, 5 + (4 - i.abs()) * 1.2),
          1.5,
          fill(const Color(0xFFE58A2E)),
        );
      }
    }
  }

  /// Khóm tre cao [h] với [n] thân.
  void bamboo(Offset p, double h, {int n = 7, int seed = 2, double dir = 1}) {
    final rnd = math.Random(seed);
    final col = mix(land[1], const Color(0xFF6FAE3E), .6);
    shadow(p, h * .3);
    for (var i = 0; i < n; i++) {
      final f = (i + .5) / n - .5;
      final ph = h * (.72 + rnd.nextDouble() * .28);
      final root = p + Offset(f * h * .2, 0);
      final bend = (f * 1.1 + .16 * dir) * h * .55;
      final culm = Path()
        ..moveTo(root.dx, root.dy)
        ..quadraticBezierTo(
          root.dx + bend * .12,
          root.dy - ph * .6,
          root.dx + bend,
          root.dy - ph,
        );
      final tone = mix(col, i.isEven ? Colors.black : Colors.white, .16);
      c.drawPath(culm, stroke(tone, h * .02 + .4));
      final m = culm.computeMetrics().first;
      for (var d = h * .07; d < m.length; d += h * .085) {
        final t = m.getTangentForOffset(d)!;
        c.drawCircle(
          t.position,
          h * .012 + .3,
          fill(mix(tone, Colors.white, .4)),
        );
        if (d < m.length * .34) continue;
        for (var k = 0; k < 6; k++) {
          final a = rnd.nextDouble() * math.pi * 2;
          placed(
            c,
            t.position + polar(a, h * .05),
            rot: a,
            k: h * .085,
            () => c.drawPath(
              _leaf,
              fill(
                mix(
                  col,
                  k.isEven ? const Color(0xFF14532D) : const Color(0xFFFFF3B0),
                  .3,
                ),
              ),
            ),
          );
        }
      }
    }
  }

  static final _leaf = svg('M0 0 Q.45 -.2 1 0 Q.45 .2 0 0 Z');

  /// Thông / linh sam cao [h]; [snow] phủ tuyết từng tầng.
  void pine(Offset p, double h, {bool snow = false, Color? leaf}) {
    final col = leaf ?? mix(land[2], const Color(0xFF1E6B4A), .6);
    shadow(p, h * .42);
    c.drawRect(
      Rect.fromCenter(
        center: p - Offset(0, h * .06),
        width: h * .07,
        height: h * .14,
      ),
      fill(const Color(0xFF5E4028)),
    );
    for (var i = 0; i < 4; i++) {
      final base = p.dy - h * (.1 + i * .19);
      final w = h * (.27 - i * .052), th = h * (.36 - i * .02);
      final tier = svg(
        'M${p.dx} ${base - th} Q${p.dx + w * .35} ${base - th * .4} '
        '${p.dx + w} ${base + 1} Q${p.dx + w * .5} ${base + h * .035} '
        '${p.dx} ${base + h * .02} Q${p.dx - w * .5} ${base + h * .035} '
        '${p.dx - w} ${base + 1} Q${p.dx - w * .35} ${base - th * .4} '
        '${p.dx} ${base - th} Z',
      );
      pour(
        c,
        tier,
        [mix(col, Colors.white, .22), col, mix(col, Colors.black, .3)],
        stops: const [0, .4, 1],
        across: true,
      );
      if (snow) {
        inside(c, tier, () {
          c.drawPath(
            svg(
              'M${p.dx - w} ${base - th} L${p.dx + w} ${base - th} '
              'L${p.dx + w * .5} ${base - th * .36} '
              'Q${p.dx + w * .3} ${base - th * .52} ${p.dx + w * .16} '
              '${base - th * .3} Q${p.dx} ${base - th * .55} '
              '${p.dx - w * .2} ${base - th * .28} Q${p.dx - w * .34} '
              '${base - th * .5} ${p.dx - w * .52} ${base - th * .34} Z',
            ),
            fill(Colors.white.thin(.92)),
          );
        });
      }
    }
  }

  /// Bụi chuối: lá to rủ.
  void banana(Offset p, double h) {
    final col = mix(land[1], const Color(0xFF4FAF4A), .6);
    shadow(p, h * .4);
    c.drawPath(
      svg(
        'M${p.dx - h * .05} ${p.dy} L${p.dx - h * .03} ${p.dy - h * .5} '
        'L${p.dx + h * .03} ${p.dy - h * .5} L${p.dx + h * .05} ${p.dy} Z',
      ),
      fill(const Color(0xFF9CB36A)),
    );
    for (final (a, k) in const [
      (-2.75, .9),
      (-.4, .9),
      (-2.2, 1.0),
      (-.95, 1.0),
      (-1.6, .95),
    ]) {
      placed(c, p - Offset(0, h * .46), rot: a, k: h * .56 * k, () {
        final leaf = svg('M0 0 C.2 -.22 .75 -.2 1 .12 C.7 .16 .3 .16 0 0 Z');
        pour(c, leaf, [
          mix(col, Colors.white, .25),
          mix(col, Colors.black, .2),
        ]);
        c.drawPath(
          svg('M0 0 Q.5 -.06 1 .12'),
          stroke(const Color(0xFFE6F5B8).thin(.8), .022),
        );
      });
    }
  }

  /// Bụi cây thấp.
  void bush(Offset p, double r, {Color? leaf, Color? bloom, int seed = 5}) {
    final rnd = math.Random(seed);
    final col = leaf ?? mix(land[1], const Color(0xFF2E8B4B), .5);
    for (final (n, k, tone) in [
      (7, .5, mix(col, Colors.black, .2)),
      (6, .4, col),
      (4, .22, mix(col, const Color(0xFFFFF3B0), .3)),
    ]) {
      for (var i = 0; i < n; i++) {
        final f = (i + .5) / n * 2 - 1;
        c.drawCircle(
          p + Offset(f * r * .9, -r * (.25 + .4 * (1 - f * f)) * (1.4 - k)),
          r * k,
          fill(tone),
        );
      }
    }
    if (bloom != null) {
      for (var i = 0; i < 9; i++) {
        final o =
            p +
            Offset(
              (rnd.nextDouble() * 2 - 1) * r,
              -r * (.15 + rnd.nextDouble() * .6),
            );
        c.drawCircle(o, r * .1 + .6, fill(bloom));
        c.drawCircle(o, r * .035 + .3, fill(const Color(0xFFFFF3B0)));
      }
    }
  }

  // ------------------------------------------------------------- pháo hoa

  void firework(Offset o, double r, Color color, int seed) {
    final rnd = math.Random(seed);
    halo(c, o, r * 1.5, color, dark ? .42 : .4);
    final tip = mix(color, Colors.white, .6);
    for (final (rays, k) in const [(26, 1.0), (18, .62), (11, .34)]) {
      for (var i = 0; i < rays; i++) {
        final a = i * 2 * math.pi / rays + rnd.nextDouble() * .14;
        final len = r * k * (.84 + .16 * rnd.nextDouble());
        final drop = Offset(0, len * len / r * .16);
        final to = o + polar(a, len) + drop;
        final mid = o + polar(a, len * .62);
        c.drawPath(
          Path()
            ..moveTo((o + polar(a, len * .22)).dx, (o + polar(a, len * .22)).dy)
            ..quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy),
          stroke(mix(color, Colors.white, k < .5 ? .5 : .1).thin(.85), 1.5),
        );
        c.drawCircle(to, 1.7, fill(tip));
      }
    }
    c.drawCircle(o, 3, blurPaint(Colors.white, 1.2));
  }

  /// Sáng [r] quanh ngọn đèn: mạnh khi trời tối.
  void glow(Offset p, double r, {Color color = const Color(0xFFFFC46B)}) =>
      halo(c, p, r, color, isNight ? (dark ? .7 : .75) : .3);
}
