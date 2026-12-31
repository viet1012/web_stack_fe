import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../backdrop_art.dart';
import '../kit_tools.dart';
import 'stage.dart';

// Nhà cửa, cờ, đèn, đồ vật dùng chung cho các trang truyện.

const flagRed = Color(0xFFDA251D);
const flagStar = Color(0xFFFFE600);
const goldTone = Color(0xFFF6C344);

extension StageProps on Stage {
  // ------------------------------------------------------------------- cờ

  /// Lá cờ phấp phới trên cán cao [h], bề ngang cờ [w]. [phase] đổi nếp gió.
  void flag(
    Offset foot,
    double h,
    double w, {
    double phase = 0,
    double lean = 0,
    Color field = flagRed,
    bool star = true,
    bool left = false,
    Color pole = const Color(0xFFC9B48A),
  }) => placed(c, foot, rot: lean, () {
    final fh = w * 2 / 3;
    c.drawLine(
      Offset.zero,
      Offset(0, -h),
      stroke(pole, math.max(.9, w * .035)),
    );
    if (h > 60) c.drawCircle(Offset(0, -h), w * .035 + .6, fill(goldTone));
    if (left) c.scale(-1, 1);
    c.translate(0, -h + 1);
    double off(double f) =>
        math.sin((f * 1.25 + phase) * 2 * math.pi) * w * .055 * (.25 + f);
    final cloth = Path()..moveTo(0, off(0));
    for (var i = 1; i <= 16; i++) {
      cloth.lineTo(w * i / 16, off(i / 16));
    }
    for (var i = 16; i >= 0; i--) {
      cloth.lineTo(w * i / 16, fh + off(i / 16));
    }
    cloth.close();
    c.drawPath(cloth, fill(field));
    if (star) {
      placed(c, Offset(w / 2, fh / 2 + off(.5)), () {
        c.drawPath(starShape(fh * .3, inner: .39), fill(flagStar));
      });
    }
    // nếp gấp: sáng ở sườn sóng lên, tối ở sườn xuống
    if (w > 12) {
      inside(c, cloth, () {
        final r = Rect.fromLTWH(0, -w * .1, w, fh + w * .2);
        c.drawRect(
          r,
          shade(
            r,
            [
              for (var i = 0; i <= 10; i++)
                (math.cos((i / 10 * 1.25 + phase) * 2 * math.pi) > 0
                        ? Colors.black
                        : Colors.white)
                    .thin(
                      .24 *
                          math.cos((i / 10 * 1.25 + phase) * 2 * math.pi).abs(),
                    ),
            ],
            stops: [for (var i = 0; i <= 10; i++) i / 10],
            across: true,
          ),
        );
      });
    }
  });

  /// Dây cờ đuôi nheo võng từ [a] tới [b].
  void bunting(
    Offset a,
    Offset b, {
    double sag = 18,
    double size = 11,
    List<Color> colors = const [flagRed, goldTone],
  }) {
    final wire = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(
        (a.dx + b.dx) / 2,
        (a.dy + b.dy) / 2 + sag * 2,
        b.dx,
        b.dy,
      );
    c.drawPath(wire, stroke(ink(0xFFBFC6DC, 0xFF8A7F78), .9));
    final m = wire.computeMetrics().first;
    var i = 0;
    for (var d = size; d < m.length - size * .5; d += size * 1.5) {
      final t = m.getTangentForOffset(d)!;
      placed(c, t.position, rot: -t.angle, () {
        final col = colors[i++ % colors.length];
        pour(c, svg('M${-size / 2} 0 L${size / 2} 0 L0 ${size * 1.15} Z'), [
          mix(col, Colors.white, .2),
          col,
        ]);
      });
    }
  }

  /// Biểu ngữ vải (không chữ, chỉ sao + kẻ) căng giữa 2 người.
  void banner(Offset a, Offset b, double h, Color color, {bool star = true}) {
    final sag = h * .16;
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final cloth = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(mid.dx, mid.dy + sag * 2, b.dx, b.dy)
      ..lineTo(b.dx, b.dy + h)
      ..quadraticBezierTo(mid.dx, mid.dy + h + sag * 2, a.dx, a.dy + h)
      ..close();
    pour(c, cloth, [
      mix(color, Colors.white, .12),
      mix(color, Colors.black, .12),
    ]);
    final line = stroke(goldTone, h * .1);
    for (final f in const [.18, .82]) {
      final x = a.dx + (b.dx - a.dx) * f;
      c.drawLine(
        Offset(x - h * .7, mid.dy + h * .5 + sag * .6),
        Offset(x + h * .7, mid.dy + h * .5 + sag * .6),
        line,
      );
    }
    if (star) {
      placed(c, mid + Offset(0, h * .5 + sag), () {
        c.drawPath(starShape(h * .34, inner: .4), fill(flagStar));
      });
    }
  }

  // ------------------------------------------------------------------ nhà

  /// Cửa sổ sáng đèn.
  void window(Rect r, {bool arch = false, bool lit = true}) {
    final shape = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          r,
          topLeft: Radius.circular(arch ? r.width / 2 : 1),
          topRight: Radius.circular(arch ? r.width / 2 : 1),
        ),
      );
    if (lit && isNight) glow(r.center, r.width * 1.8);
    pour(
      c,
      shape,
      lit && isNight
          ? const [Color(0xFFFFF0B5), Color(0xFFFFB74D)]
          : [ink(0xFF8FC1DC, 0xFFBFE4F5), ink(0xFF4F7FA0, 0xFF7FB8D8)],
    );
    final bar = stroke(const Color(0xFF6B4A35), math.max(.7, r.width * .07));
    c.drawLine(r.topCenter, r.bottomCenter, bar);
    c.drawLine(r.centerLeft, r.centerRight, bar);
    c.drawPath(shape, bar);
  }

  /// Nhà mái dốc, sân tại y = [r].bottom. [thatch] = mái tranh.
  void house(
    Rect r, {
    Color wall = const Color(0xFFF6E3C0),
    Color roof = const Color(0xFFC8553D),
    bool thatch = false,
    bool snow = false,
    bool chimney = false,
  }) {
    shadow(Offset(r.center.dx, r.bottom), r.width * 1.2);
    final w0 = dark
        ? mix(wall, const Color(0xFF2A2F55), isNight ? .5 : .25)
        : wall;
    if (chimney) {
      final ch = Rect.fromLTWH(
        r.right - r.width * .3,
        r.top - r.height * .72,
        r.width * .12,
        r.height * .5,
      );
      c.drawRect(ch, fill(const Color(0xFF9A5B45)));
      if (snow) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(ch.left - 2, ch.top - 3, ch.width + 4, 5),
            const Radius.circular(3),
          ),
          fill(Colors.white),
        );
      }
      smoke(ch.topCenter - const Offset(0, 4), r.height * .7);
    }
    c.drawRect(r, shade(r, [w0, mix(w0, Colors.black, .14)]));
    final rh = r.height * (thatch ? .85 : .66), eave = r.width * .11;
    final top = svg(
      thatch
          ? 'M${r.left - eave} ${r.top + 5} Q${r.left + r.width * .16} '
                '${r.top - rh * .55} ${r.left + r.width * .3} ${r.top - rh} '
                'L${r.right - r.width * .3} ${r.top - rh} Q${r.right - r.width * .16} '
                '${r.top - rh * .55} ${r.right + eave} ${r.top + 5} Z'
          : 'M${r.left - eave} ${r.top + 3} L${r.left + r.width * .17} '
                '${r.top - rh} L${r.right - r.width * .17} ${r.top - rh} '
                'L${r.right + eave} ${r.top + 3} Z',
    );
    final tone = thatch ? const Color(0xFFC79A4E) : roof;
    pour(c, top, [
      mix(tone, Colors.white, .22),
      tone,
      mix(tone, Colors.black, .22),
    ]);
    inside(c, top, () {
      final line = stroke(mix(tone, Colors.black, .35).thin(.45), .9);
      for (var i = 0; i <= 14; i++) {
        final f = i / 14;
        c.drawLine(
          Offset(r.left + r.width * (.17 + .66 * f), r.top - rh),
          Offset(r.left - eave + (r.width + eave * 2) * f, r.top + 5),
          line,
        );
      }
      if (!thatch) {
        for (var y = r.top - rh; y < r.top + 3; y += rh / 5) {
          c.drawLine(Offset(r.left - eave, y), Offset(r.right + eave, y), line);
        }
      }
    });
    if (snow) {
      c.drawPath(
        svg(
          'M${r.left - eave} ${r.top + 3} L${r.left + r.width * .17} '
          '${r.top - rh - 4} L${r.right - r.width * .17} ${r.top - rh - 4} '
          'L${r.right + eave} ${r.top + 3} Q${r.right - r.width * .1} '
          '${r.top - rh * .2} ${r.right - r.width * .2} ${r.top - rh * .3} '
          'Q${r.center.dx + r.width * .1} ${r.top - rh * .05} ${r.center.dx} '
          '${r.top - rh * .35} Q${r.left + r.width * .3} ${r.top - rh * .05} '
          '${r.left + r.width * .16} ${r.top - rh * .3} Z',
        ),
        shade(Rect.fromLTRB(r.left, r.top - rh, r.right, r.top), const [
          Colors.white,
          Color(0xFFDCE9F8),
        ]),
      );
    }
    final dw = r.width * .17, dh = r.height * .66;
    final door = Rect.fromLTRB(
      r.center.dx - dw / 2,
      r.bottom - dh,
      r.center.dx + dw / 2,
      r.bottom,
    );
    c.drawRect(door, shade(door, const [Color(0xFF9A5F38), Color(0xFF6B3E22)]));
    for (final s in const [-1.0, 1.0]) {
      window(
        Rect.fromCenter(
          center: Offset(
            r.center.dx + s * r.width * .3,
            r.top + r.height * .48,
          ),
          width: r.width * .15,
          height: r.height * .34,
        ),
      );
    }
  }

  /// Trong nhà: tường giấy, chân tường, sàn gỗ từ y = [floorY].
  void room(Color wall, Color floor, {double floorY = 256, Color? stripe}) {
    mood = Sky.night;
    // nền tối: cùng tông màu, chỉ hạ sáng → phòng ấm, không ngả xám
    Color dim(Color col) {
      if (!dark) return col;
      final h = HSLColor.fromColor(col);
      return h
          .withLightness(h.lightness * .46)
          .withSaturation(math.min(h.saturation, .46))
          .toColor();
    }

    final w0 = dim(wall), f0 = dim(floor);
    final up = Rect.fromLTRB(0, 0, 960, floorY);
    c.drawRect(
      up,
      shade(up, [mix(w0, Colors.black, .06), mix(w0, Colors.white, .1)]),
    );
    if (stripe != null) {
      for (var x = 0.0; x < 960; x += 34) {
        c.drawRect(
          Rect.fromLTRB(x, 0, x + 11, floorY),
          fill(dim(stripe).thin(.4)),
        );
      }
    }
    final down = Rect.fromLTRB(0, floorY, 960, 320);
    c.drawRect(
      down,
      shade(down, [mix(f0, Colors.black, .1), mix(f0, Colors.white, .14)]),
    );
    final seam = stroke(mix(f0, Colors.black, .3).thin(.5), 1);
    for (var x = -480.0; x <= 1440; x += 62) {
      c.drawLine(Offset(480 + (x - 480) * .74, floorY), Offset(x, 320), seam);
    }
    final skirt = Rect.fromLTRB(0, floorY - 8, 960, floorY);
    c.drawRect(skirt, fill(mix(w0, Colors.white, .5)));
  }

  /// Tấm thảm bầu dục có viền tua.
  void rug(Offset p, double w, Color color) {
    final r = Rect.fromCenter(center: p, width: w, height: w * .15 + 6);
    c.drawOval(r, fill(mix(color, Colors.black, .22)));
    c.drawOval(r.deflate(2.4), fill(color));
    c.drawOval(
      r.deflate(8),
      stroke(mix(color, Colors.white, .6).thin(.8), 1.6),
    );
  }

  /// Khói bếp cuộn lên từ [p].
  void smoke(Offset p, double h) => c.drawPath(
    Path()
      ..moveTo(p.dx, p.dy)
      ..cubicTo(
        p.dx - h * .16,
        p.dy - h * .35,
        p.dx + h * .3,
        p.dy - h * .6,
        p.dx + h * .1,
        p.dy - h,
      ),
    stroke(Colors.white.thin(dark ? .28 : .7), h * .09)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * .04 + .5),
  );

  /// Đền, đình mái cong [tiers] tầng, sân tại [p], rộng [w].
  void temple(
    Offset p,
    double w, {
    int tiers = 2,
    Color roof = const Color(0xFFB8432F),
    Color wall = const Color(0xFFF2D7A0),
  }) {
    final u = w / 100;
    shadow(p, w * 1.25);
    for (final (i, hw) in const [(0, 58.0), (1, 53.0), (2, 48.0)]) {
      final step = Rect.fromLTRB(
        p.dx - hw * u,
        p.dy - (i + 1) * 4 * u,
        p.dx + hw * u,
        p.dy - i * 4 * u,
      );
      c.drawRect(
        step,
        shade(step, [ink(0xFF8C8FA8, 0xFFEDE6DA), ink(0xFF5F6480, 0xFFC5BBA9)]),
      );
    }
    var y = p.dy - 12 * u;
    var hw = 40.0;
    for (var t = 0; t < tiers; t++) {
      final bh = (t == 0 ? 26.0 : 11.0) * u;
      final body = Rect.fromLTRB(p.dx - hw * u, y - bh, p.dx + hw * u, y);
      final w0 = dark ? mix(wall, const Color(0xFF332B55), .3) : wall;
      c.drawRect(body, shade(body, [mix(w0, Colors.black, .2), w0]));
      if (t == 0) {
        c.drawRect(
          Rect.fromCenter(
            center: Offset(p.dx, y - bh * .44),
            width: 17 * u,
            height: bh * .88,
          ),
          shade(body, const [Color(0xFF6E1F18), Color(0xFFA5382A)]),
        );
        glow(Offset(p.dx, y - bh * .4), 20 * u);
      }
      for (var i = 0; i <= 5; i++) {
        if (t > 0 && i.isOdd) continue;
        final x = body.left + body.width * i / 5;
        c.drawRect(
          Rect.fromCenter(
            center: Offset(x, body.center.dy),
            width: 3.2 * u,
            height: bh,
          ),
          shade(body, const [Color(0xFFD9483A), Color(0xFF8E2218)]),
        );
      }
      final rh = (t == tiers - 1 ? 20.0 : 13.0) * u;
      final roofShape = roofPath(p.dx, y - bh + 2 * u, (hw + 9) * u, rh);
      pour(c, roofShape, [
        mix(roof, Colors.white, .2),
        roof,
        mix(roof, Colors.black, .25),
      ]);
      inside(c, roofShape, () {
        for (var i = 0; i <= 22; i++) {
          final f = i / 22 * 2 - 1;
          c.drawLine(
            Offset(p.dx + f * hw * .6 * u, y - bh - rh),
            Offset(p.dx + f * (hw + 14) * u, y - bh + 3 * u),
            stroke(mix(roof, Colors.black, .4).thin(.45), .7 * u),
          );
        }
      });
      c.drawPath(roofShape, stroke(goldTone.thin(.75), .8 * u));
      y -= bh + rh * .82;
      hw *= .62;
    }
    // bờ nóc + đao
    c.drawLine(
      Offset(p.dx - hw * u, y),
      Offset(p.dx + hw * u, y),
      stroke(mix(roof, Colors.black, .2), 3 * u),
    );
    halo(c, Offset(p.dx, y - 3 * u), 9 * u, goldTone, .6);
    c.drawCircle(Offset(p.dx, y - 3 * u), 2.4 * u, fill(goldTone));
  }

  /// Nhà sàn mái cong hình thuyền thời Văn Lang, sân tại [p].
  void stiltHouse(Offset p, double w) {
    final u = w / 100;
    shadow(p, w * .95);
    for (final x in const [-34.0, -12.0, 12.0, 34.0]) {
      c.drawLine(
        p + Offset(x * u, 0),
        p + Offset(x * u, -20 * u),
        stroke(const Color(0xFF6B4527), 3 * u),
      );
    }
    final wall = Rect.fromLTRB(
      p.dx - 38 * u,
      p.dy - 38 * u,
      p.dx + 38 * u,
      p.dy - 18 * u,
    );
    c.drawRect(wall, shade(wall, const [Color(0xFF9C6B3C), Color(0xFFC48E54)]));
    for (var x = wall.left + 4 * u; x < wall.right; x += 6 * u) {
      c.drawLine(
        Offset(x, wall.top),
        Offset(x, wall.bottom),
        stroke(const Color(0xFF6B4527).thin(.5), .8 * u),
      );
    }
    c.drawRect(
      Rect.fromLTRB(p.dx - 7 * u, wall.top + 3 * u, p.dx + 7 * u, wall.bottom),
      fill(isNight ? const Color(0xFFFFB74D) : const Color(0xFF54331C)),
    );
    // cầu thang
    final rail = stroke(const Color(0xFF7D5230), 1.8 * u);
    c.drawLine(p + Offset(-4 * u, -18 * u), p + Offset(-13 * u, 0), rail);
    c.drawLine(p + Offset(4 * u, -18 * u), p + Offset(-5 * u, 0), rail);
    for (var i = 1; i < 5; i++) {
      final f = i / 5;
      c.drawLine(
        p + Offset((-4 - 9 * f) * u, (-18 + 18 * f) * u),
        p + Offset((4 - 9 * f) * u, (-18 + 18 * f) * u),
        rail,
      );
    }
    final roof = svg(
      'M-62 -72 Q-40 -58 0 -58 Q40 -58 62 -72 Q56 -46 46 -32 '
      'Q0 -38 -46 -32 Q-56 -46 -62 -72 Z',
    );
    placed(c, p, k: u, () {
      pour(c, roof, const [
        Color(0xFFE2B764),
        Color(0xFFB9843D),
        Color(0xFF855A28),
      ]);
      inside(c, roof, () {
        for (var i = -14; i <= 14; i++) {
          c.drawLine(
            Offset(i * 4.2, -74),
            Offset(i * 3.7, -30),
            stroke(const Color(0xFF6E4A1E).thin(.45), .9),
          );
        }
      });
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(
          svg('M${s * 62} -72 Q${s * 68} -78 ${s * 64} -82'),
          stroke(const Color(0xFF855A28), 2.4),
        );
      }
    });
  }

  /// Phố nhà cao tầng hiện đại, chân tại y = [y].
  void city(
    double y,
    double maxH, {
    int seed = 7,
    double from = 0,
    double to = 960,
    double fade = .3,
  }) {
    final rnd = math.Random(seed);
    final air = (dark ? mood.air : mood.airLight).last;
    var x = from;
    while (x < to) {
      final w = 22 + rnd.nextDouble() * 30;
      final f = (x - from) / (to - from);
      final h =
          maxH *
          (.35 + .65 * rnd.nextDouble()) *
          (.6 + .4 * math.sin(f * math.pi));
      final r = Rect.fromLTWH(x, y - h, w, h);
      final col = mix(
        isNight
            ? ink(0xFF2E3A78, 0xFF5365B4)
            : const [
                Color(0xFF7FB2D8),
                Color(0xFFE9B58C),
                Color(0xFF9CC7C9),
                Color(0xFFC9B4DC),
              ][rnd.nextInt(4)],
        air,
        fade,
      );
      c.drawRect(
        r,
        shade(r, [mix(col, Colors.white, .22), mix(col, Colors.black, .12)]),
      );
      for (var wy = r.top + 5; wy < y - 5; wy += 7) {
        for (var wx = r.left + 4; wx < r.right - 4; wx += 6) {
          final on = rnd.nextDouble();
          if (on < .35) continue;
          c.drawRect(
            Rect.fromLTWH(wx, wy, 3, 3.8),
            fill(
              isNight
                  ? (on > .6
                        ? const Color(0xFFFFE39A)
                        : const Color(0xFF9FC1FF).thin(.5))
                  : Colors.white.thin(.5),
            ),
          );
        }
      }
      if (rnd.nextInt(3) == 0) {
        c.drawLine(
          r.topCenter,
          r.topCenter - Offset(0, 10 + rnd.nextDouble() * 8),
          stroke(col, 1.4),
        );
      }
      x += w + rnd.nextDouble() * 5;
    }
  }

  // ----------------------------------------------------------------- lửa

  void flame(Offset base, double w, double h, {bool glows = true}) {
    if (glows) {
      glow(base - Offset(0, h * .4), h * 2.2, color: const Color(0xFFFF9A3D));
    }
    for (final (k, colors) in const [
      (1.0, [Color(0xFFFFA726), Color(0xFFE64A19)]),
      (.66, [Color(0xFFFFE082), Color(0xFFFFA726)]),
      (.34, [Color(0xFFFFFDE7), Color(0xFFFFF176)]),
    ]) {
      final a = w * k, b = h * k;
      pour(
        c,
        svg(
          'M${base.dx - a} ${base.dy - b * .2} '
          'C${base.dx - a} ${base.dy - b * .55} ${base.dx - a * .2} '
          '${base.dy - b * .6} ${base.dx + a * .1} ${base.dy - b} '
          'C${base.dx + a * .2} ${base.dy - b * .65} ${base.dx + a} '
          '${base.dy - b * .5} ${base.dx + a} ${base.dy - b * .2} '
          'Q${base.dx} ${base.dy + b * .12} ${base.dx - a} '
          '${base.dy - b * .2} Z',
        ),
        colors,
      );
    }
  }

  void candle(Offset p, double h, {Color wax = const Color(0xFFFFF3DC)}) {
    final w = h * .26 + .6;
    final r = Rect.fromLTRB(p.dx - w / 2, p.dy - h, p.dx + w / 2, p.dy);
    c.drawRect(r, shade(r, [mix(wax, const Color(0xFFFFB74D), .4), wax]));
    halo(c, p - Offset(0, h * 1.3), h * 1.5 + 5, const Color(0xFFFFC46B), .7);
    flame(p - Offset(0, h), w * .5, h * .55 + 2.5, glows: false);
  }

  /// Đèn dầu.
  void oilLamp(Offset p, double k) => placed(c, p, k: k, () {
    halo(c, const Offset(0, -20), 90, const Color(0xFFFFC46B), .75);
    c.drawPath(
      svg('M-7 0 L7 0 L4 -4 Q9 -8 5 -12 L-5 -12 Q-9 -8 -4 -4 Z'),
      shade(const Rect.fromLTRB(-8, -12, 8, 0), const [
        Color(0xFFD9A441),
        Color(0xFF8A5A1C),
      ]),
    );
    flame(const Offset(0, -13), 2.4, 10, glows: false);
    final glass = svg(
      'M-4 -12 C-9 -20 -4 -26 -3 -34 L3 -34 C4 -26 9 -20 4 -12 Z',
    );
    c.drawPath(glass, fill(const Color(0xFFFFF7DC).thin(.3)));
    c.drawPath(glass, stroke(Colors.white.thin(.75), .8));
  });

  /// Lư hương + [n] nén nhang nghi ngút.
  void incense(Offset p, double k, {int n = 3}) => placed(c, p, k: k, () {
    for (var i = 0; i < n; i++) {
      final x = (i - (n - 1) / 2) * 4;
      final tip = Offset(x * 1.5, -40);
      c.drawLine(Offset(x, -10), tip, stroke(const Color(0xFFB8402F), 1.3));
      halo(c, tip, 6, const Color(0xFFFF7A3D), .8);
      c.drawCircle(tip, 1.4, fill(const Color(0xFFFFB27A)));
      c.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..cubicTo(
            tip.dx - 9,
            tip.dy - 14,
            tip.dx + 9,
            tip.dy - 24,
            tip.dx + x * .8,
            tip.dy - 44,
          ),
        stroke(Colors.white.thin(dark ? .35 : .7), 2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
      );
    }
    final urn = svg(
      'M-13 -14 Q0 -10 13 -14 Q15 -2 7 -1 L9 2 L-9 2 L-7 -1 Q-15 -2 -13 -14 Z',
    );
    pour(c, urn, const [
      Color(0xFFFFE08A),
      Color(0xFFD9A033),
      Color(0xFF8A5C16),
    ]);
  });

  /// Chim câu trắng bay sang phải (hoặc [left]).
  void dove(Offset p, double k, {bool left = false}) => placed(c, p, () {
    if (left) c.scale(-1, 1);
    paintDove(
      c,
      Offset.zero,
      k,
      Colors.white,
      dark ? const Color(0x00000000) : const Color(0xFF9FB2C8).thin(.7),
    );
  });

  /// Bàn / bệ phủ khăn, mặt tại y = [top].
  void table(
    double cx,
    double top,
    double w,
    double ground, {
    Color cloth = const Color(0xFFC62828),
    Color? edge,
  }) {
    shadow(Offset(cx, ground), w * 1.1);
    final front = Rect.fromLTRB(cx - w / 2, top + 5, cx + w / 2, ground);
    c.drawRect(front, shade(front, [cloth, mix(cloth, Colors.black, .28)]));
    final lid = Rect.fromLTRB(cx - w / 2 - 4, top, cx + w / 2 + 4, top + 7);
    c.drawRRect(
      RRect.fromRectAndRadius(lid, const Radius.circular(2)),
      fill(mix(cloth, Colors.white, .24)),
    );
    final gold = edge ?? goldTone;
    c.drawLine(
      Offset(front.left, top + 9),
      Offset(front.right, top + 9),
      stroke(gold, 1.4),
    );
    for (var x = front.left + 7; x < front.right - 2; x += 14) {
      c.drawPath(
        svg('M${x - 7} ${top + 9} Q$x ${top + 20} ${x + 7} ${top + 9}'),
        stroke(gold.thin(.8), 1),
      );
    }
  }

  /// Mâm quả tròn đầy trên đĩa tại [p], rộng ~60 * [k].
  void fruits(Offset p, double k) => placed(c, p, k: k, () {
    c.drawPath(
      svg('M-30 -4 Q0 2 30 -4 Q22 7 8 7 L10 12 L-10 12 L-8 7 Q-22 7 -30 -4 Z'),
      shade(const Rect.fromLTRB(-30, -4, 30, 12), const [
        Color(0xFFFFE9A8),
        Color(0xFFC98A2A),
      ]),
    );
    for (var i = 0; i < 7; i++) {
      placed(c, Offset(-24 + i * 8.0, -3), rot: -.8 + i * .27, () {
        pour(c, svg('M-4 0 C-5 -12 -3 -22 2 -27 C3 -18 4 -8 4 0 Z'), const [
          Color(0xFFFFE45C),
          Color(0xFFA6C23A),
        ]);
      });
    }
    for (final (x, y, r, col) in const [
      (-17.0, -9.0, 8.0, Color(0xFFE53935)),
      (17.0, -9.0, 8.0, Color(0xFFFF8F1F)),
      (-1.0, -8.0, 8.5, Color(0xFFFFA726)),
      (-9.0, -20.0, 8.0, Color(0xFFFF8F1F)),
      (9.0, -20.0, 8.0, Color(0xFFD84343)),
      (0.0, -31.0, 9.5, Color(0xFFB7D24A)),
    ]) {
      final o = Offset(x, y);
      c.drawCircle(
        o,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.35, -.4),
            colors: [
              mix(col, Colors.white, .6),
              col,
              mix(col, Colors.black, .2),
            ],
            stops: const [0, .5, 1],
          ).createShader(Rect.fromCircle(center: o, radius: r)),
      );
    }
  });

  /// Bánh chưng vuông nhìn nghiêng, cạnh [s], đáy giữa tại [p].
  void banhChung(Offset p, double s) => placed(c, p, k: s / 20, () {
    final front = const Rect.fromLTRB(-10, -14, 10, 0);
    c.drawRect(
      front,
      shade(front, const [Color(0xFF58A04A), Color(0xFF2C6B2E)]),
    );
    c.drawPath(
      svg('M-10 -14 L-6 -19 L14 -19 L10 -14 Z'),
      fill(const Color(0xFF7FC465)),
    );
    c.drawPath(
      svg('M10 -14 L14 -19 L14 -5 L10 0 Z'),
      fill(const Color(0xFF24572A)),
    );
    final tie = stroke(const Color(0xFFF7E8B0), 1.1);
    for (final x in const [-3.5, 3.5]) {
      c.drawLine(Offset(x, 0), Offset(x, -14), tie);
      c.drawLine(Offset(x, -14), Offset(x + 4, -19), tie);
    }
    for (final y in const [-4.5, -9.5]) {
      c.drawLine(Offset(-10, y), Offset(10, y), tie);
    }
  });

  /// Chồng bánh dày trắng tròn.
  void banhDay(Offset p, double s) => placed(c, p, k: s / 20, () {
    for (final (x, y) in const [(-7.0, -4.0), (7.0, -4.0), (0.0, -10.0)]) {
      final r = Rect.fromCenter(center: Offset(x, y), width: 16, height: 9);
      c.drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.3, -.6),
            colors: [Colors.white, Color(0xFFE6DFD0)],
          ).createShader(r),
      );
    }
  });

  /// Quả bóng bay buộc dây về [hand].
  void balloon(Offset p, double r, Color color, Offset hand) {
    c.drawPath(
      Path()
        ..moveTo(p.dx, p.dy + r * 1.2)
        ..quadraticBezierTo(
          p.dx + r * .5,
          (p.dy + hand.dy) / 2,
          hand.dx,
          hand.dy,
        ),
      stroke(ink(0xFFDDE3F5, 0xFF8A93A8), .8),
    );
    final box = Rect.fromCenter(center: p, width: r * 1.8, height: r * 2.2);
    c.drawPath(
      polygon([
        p + Offset(-r * .2, r * 1.28),
        p + Offset(r * .2, r * 1.28),
        p + Offset(0, r),
      ]),
      fill(color),
    );
    c.drawOval(
      box,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.45),
          colors: [
            mix(color, Colors.white, .75),
            color,
            mix(color, Colors.black, .2),
          ],
          stops: const [0, .45, 1],
        ).createShader(box),
    );
  }

  /// Sóng lăn tăn quanh vật nổi tại [p].
  void ripple(Offset p, double w) {
    for (var i = 0; i < 3; i++) {
      c.drawArc(
        Rect.fromCenter(
          center: p,
          width: w * (1 + i * .35),
          height: 6.0 + i * 3,
        ),
        .15,
        math.pi - .3,
        false,
        stroke(Colors.white.thin(.6 - i * .16), 1.2),
      );
    }
  }

  /// Thuyền gỗ mũi cong dài [w], mớn nước tại [p].
  void boat(
    Offset p,
    double w, {
    Color wood = const Color(0xFF9A5F34),
  }) => placed(c, p, k: w / 100, () {
    final hull = svg(
      'M-52 -13 Q-36 -2 0 -2 Q36 -2 52 -13 Q40 9 22 9 L-22 9 Q-40 9 -52 -13 Z',
    );
    pour(c, hull, [
      mix(wood, Colors.white, .3),
      wood,
      mix(wood, Colors.black, .35),
    ]);
    c.drawPath(
      svg('M-49 -8 Q-32 3 0 3 Q32 3 49 -8'),
      stroke(mix(wood, Colors.white, .45).thin(.8), 1.2),
    );
    c.drawPath(svg('M-46 10 Q0 14 46 10'), stroke(Colors.white.thin(.55), 1.4));
  });
}
