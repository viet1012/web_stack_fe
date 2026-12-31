import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../holiday_art.dart';
import '../kit_tools.dart';
import 'stage.dart';
import 'stage_props.dart';

// Nhân vật trong truyện ngày lễ: 1 hàm vẽ người duy nhất, đổi trang phục, mũ,
// tóc, tư thế tay → cả bộ truyện cùng 1 nét vẽ.

enum Wear {
  /// Áo + quần (áo bà ba, sơ mi, đồ bảo hộ).
  shirt,

  /// Áo dài quần lụa.
  aoDai,

  /// Váy xoè tới gối.
  dress,

  /// Áo chùng chấm đất (vua, thánh, tiên).
  robe,

  /// Áo ngang đùi thắt lưng (người Lạc Việt, thợ xưa).
  tunic,
}

enum Hat {
  none,
  nonLa,
  quaiThao,

  /// Khăn đóng.
  turban,

  /// Mũ bảo hộ.
  helmet,
  cap,
  santa,
  crown,

  /// Mũ giám mục.
  mitre,

  /// Mũ lông chim Lạc Việt.
  feathers,

  /// Khăn trùm đầu.
  scarf,

  /// Mũ cối.
  pith,
}

enum Hair { short, long, bun, bob, tails, bald }

const skinTone = Color(0xFFF4C9A3);
const skinTan = Color(0xFFDDA577);
const hairInk = Color(0xFF2B2026);
const hairGrey = Color(0xFFDADCE4);

/// Vị trí 2 bàn tay và đầu trên tranh, để đặt đồ vật vào tay.
typedef Pose = ({Offset l, Offset r, Offset head});

extension StagePeople on Stage {
  /// 1 người cao [h] đứng tại [foot]. Toạ độ tay [l] / [r] (trái / phải trên
  /// tranh) tính theo người cao 100, gốc ở bàn chân.
  Pose person(
    Offset foot,
    double h, {
    Color top = const Color(0xFF5B8DEF),
    Color bottom = const Color(0xFF3B4460),
    Color? trim,
    Wear wear = Wear.shirt,
    Hat hat = Hat.none,
    Color? hatColor,
    Hair hair = Hair.short,
    Color hairColor = hairInk,
    Color skin = skinTone,
    Offset l = const Offset(-14.5, -42),
    Offset r = const Offset(14.5, -42),
    double look = 0,
    double walk = 0,
    double lean = 0,
    bool back = false,
    bool kid = false,
    bool sit = false,
    bool calm = false,
    Color? beard,
    bool grounded = true,
  }) {
    final k = h / 100;
    final hr = kid ? 12.8 : 9.4;
    final hc = Offset(0, -100 + hr * 1.1);
    final sy = hc.dy + hr + 3.4;
    final hy = kid ? -33.0 : -43.0;
    final sw = kid ? 9.2 : 10.4;
    final gold = trim ?? mix(top, Colors.white, .5);
    // ngồi: hông sát đất, chân xếp bằng
    final sink = sit ? -hy - 9 : 0.0;

    if (grounded) shadow(foot + Offset(0, 1), h * (sit ? .52 : .34));

    final cloth = [mix(top, Colors.white, .2), top, mix(top, Colors.black, .2)];
    Paint sheet(Color col, Rect r) => shade(r, [
      mix(col, Colors.white, .16),
      col,
      mix(col, Colors.black, .2),
    ], across: true);

    late Offset handL, handR;

    placed(c, foot, k: k, rot: lean, () {
      c.translate(0, sink);

      // ------------------------------------------------ tóc dài phía sau
      final hairPaint = fill(hairColor);
      if (hair == Hair.long && !back) {
        c.drawPath(
          svg(
            'M${-hr} ${hc.dy - 2} C${-hr * 1.5} ${sy + 2} ${-hr * 1.1} '
            '${sy + 16} ${-hr * .7} ${sy + 20} L${hr * .7} ${sy + 20} '
            'C${hr * 1.1} ${sy + 16} ${hr * 1.5} ${sy + 2} $hr ${hc.dy - 2} Z',
          ),
          hairPaint,
        );
      }

      // ------------------------------------------------ chân
      final legs = switch (wear) {
        Wear.dress => skin,
        _ => bottom,
      };
      if (sit) {
        final lap = svg(
          'M-20 ${hy + 8} C-22 ${hy - 2} -8 ${hy - 6} 0 ${hy - 6} '
          'C8 ${hy - 6} 22 ${hy - 2} 20 ${hy + 8} C10 ${hy + 11} '
          '-10 ${hy + 11} -20 ${hy + 8} Z',
        );
        c.drawPath(
          lap,
          sheet(
            wear == Wear.robe || wear == Wear.dress || wear == Wear.aoDai
                ? top
                : bottom,
            const Rect.fromLTRB(-20, -50, 20, -30),
          ),
        );
      } else if (wear != Wear.robe) {
        for (final s in const [-1.0, 1.0]) {
          final fx = s * (4.2 + walk * 8), hx = s * 3.8;
          final up = walk > 0 && s > 0 ? -1.5 : 0.0;
          c.drawPath(
            svg(
              'M${hx - 4.4} ${hy - 2} L${hx + 4.4} ${hy - 2} '
              'L${fx + 3} ${up - 3} L${fx - 3} ${up - 3} Z',
            ),
            sheet(legs, Rect.fromLTRB(hx - 6, hy, hx + 6, 0)),
          );
          c.drawRRect(
            RRect.fromLTRBR(
              fx - 3.4 + look * 1.4,
              up - 4,
              fx + 3.6 + look * 1.4,
              up,
              const Radius.circular(2),
            ),
            fill(mix(bottom, const Color(0xFF2A1D18), .75)),
          );
        }
      }

      // ------------------------------------------------ thân áo
      final body = switch (wear) {
        Wear.shirt => svg(
          'M${-sw} ${sy + 3} Q0 ${sy - 4} $sw ${sy + 3} '
          'L${sw - 1.4} ${hy + 3} Q0 ${hy + 5} ${-sw + 1.4} ${hy + 3} Z',
        ),
        Wear.tunic => svg(
          'M${-sw} ${sy + 3} Q0 ${sy - 4} $sw ${sy + 3} L${sw - 2} ${hy - 5} '
          'L${sw + 1.6} ${hy + 15} Q0 ${hy + 18} ${-sw - 1.6} ${hy + 15} '
          'L${-sw + 2} ${hy - 5} Z',
        ),
        Wear.dress => svg(
          'M${-sw + 1} ${sy + 3} Q0 ${sy - 4} ${sw - 1} ${sy + 3} '
          'L${sw - 3} ${hy - 7} Q${sw + 3} ${hy + 6} ${sw + 5} ${hy + 22} '
          'Q0 ${hy + 27} ${-sw - 5} ${hy + 22} '
          'Q${-sw - 3} ${hy + 6} ${-sw + 3} ${hy - 7} Z',
        ),
        Wear.aoDai => svg(
          'M${-sw + 1} ${sy + 3} Q0 ${sy - 4} ${sw - 1} ${sy + 3} '
          'L${sw - 3.4} ${hy - 7} Q${sw - 1} ${hy + 2} ${sw - 1.6} ${hy + 8} '
          'L${sw + 2 + walk * 4} -11 Q0 -7 ${-sw - 1 - walk * 2} -11 '
          'L${-sw + 1.6} ${hy + 8} Q${-sw + 1} ${hy + 2} ${-sw + 3.4} ${hy - 7} Z',
        ),
        Wear.robe => svg(
          'M${-sw} ${sy + 3} Q0 ${sy - 4} $sw ${sy + 3} L${sw - 1} ${hy - 7} '
          'Q${sw + 4} -20 ${sw + 6} -1 Q0 3 ${-sw - 6} -1 '
          'Q${-sw - 4} -20 ${-sw + 1} ${hy - 7} Z',
        ),
      };
      void drawBody() {
        if (sit) {
          c.save();
          c.clipRect(Rect.fromLTRB(-40, -120, 40, hy + 2));
        }
        pour(c, body, cloth, stops: const [0, .5, 1], across: true);
        inside(c, body, () {
          final fold = stroke(mix(top, Colors.black, .35).thin(.35), .9);
          if (wear == Wear.robe || wear == Wear.aoDai || wear == Wear.dress) {
            for (final x in const [-6.0, 0.0, 6.0]) {
              c.drawLine(Offset(x * .5, hy - 3), Offset(x * 1.5, -4), fold);
            }
          }
          if (wear == Wear.robe) {
            // vạt giao lĩnh, thắt lưng, gấu áo
            if (!back) {
              c.drawPath(
                svg('M-5 ${sy - 3} L1.5 ${sy + 12} L5 ${sy - 3}'),
                stroke(gold, 2.2),
              );
            }
            c.drawRect(Rect.fromLTRB(-20, -4.6, 20, 2), fill(gold));
          }
          if (wear == Wear.robe || wear == Wear.tunic || wear == Wear.dress) {
            c.drawRect(Rect.fromLTRB(-20, hy - 8.5, 20, hy - 4.5), fill(gold));
          }
          if (wear == Wear.tunic) {
            c.drawRect(Rect.fromLTRB(-20, hy + 12.5, 20, hy + 20), fill(gold));
          }
          if (wear == Wear.shirt && !back) {
            c.drawLine(Offset(0, sy), Offset(0, hy + 4), fold);
          }
          if (wear == Wear.aoDai && trim != null) {
            // hoa thêu dọc tà
            for (final (x, y) in const [
              (3.0, -18.0),
              (-3.0, -24.0),
              (2.0, -31.0),
              (-5.0, -15.0),
            ]) {
              c.drawCircle(Offset(x, y), 1.6, fill(trim));
              c.drawCircle(Offset(x, y), .6, fill(Colors.white));
            }
          }
        });
        if (sit) c.restore();
      }

      // ------------------------------------------------ cổ
      void drawNeck() {
        c.drawRect(
          Rect.fromLTRB(-3, hc.dy + hr * .6, 3, sy + 1.4),
          fill(mix(skin, const Color(0xFF9A5B38), .2)),
        );
        if (wear == Wear.aoDai) {
          c.drawRect(Rect.fromLTRB(-3.6, sy - 2.6, 3.6, sy + 1), fill(top));
        }
      }

      drawNeck();
      drawBody();

      // ------------------------------------------------ tay
      final bone = kid ? 12.5 : 16.0;
      Offset arm(double s, Offset want) {
        final a = Offset(s * (sw - 1.8), sy + 4.6);
        // tay tính theo người đứng: khi ngồi giữ nguyên so với vai
        var d = want - a;
        final reach = bone * 2 - .6;
        if (d.distance > reach) d = d / d.distance * reach;
        final hand = a + d;
        final mid = a + d / 2;
        final off = math.sqrt(math.max(0, bone * bone - d.distanceSquared / 4));
        final n = d.distance < .1
            ? const Offset(1, 0)
            : Offset(-d.dy, d.dx) / d.distance;
        final e1 = mid + n * off, e2 = mid - n * off;
        double score(Offset e) => e.dx * s + e.dy * .7;
        final elbow = score(e1) > score(e2) ? e1 : e2;
        final path = Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(elbow.dx, elbow.dy)
          ..lineTo(hand.dx, hand.dy);
        final sleeve = mix(top, Colors.black, s < 0 ? .04 : .12);
        c.drawPath(path, stroke(mix(top, Colors.black, .3), 7.2));
        c.drawPath(path, stroke(sleeve, 6));
        if (wear == Wear.robe) {
          // ống tay thụng
          final u = (hand - elbow) / math.max(1, (hand - elbow).distance);
          final v = Offset(-u.dy, u.dx);
          final droop = const Offset(0, 5);
          c.drawPath(
            polygon([
              elbow + v * 3,
              elbow - v * 3,
              hand - v * 4 + (v.dy < 0 ? droop : Offset.zero),
              hand + v * 4 + (v.dy >= 0 ? droop : Offset.zero),
            ]),
            fill(sleeve),
          );
          c.drawLine(
            hand - v * 4 + (v.dy < 0 ? droop : Offset.zero),
            hand + v * 4 + (v.dy >= 0 ? droop : Offset.zero),
            stroke(gold, 1.6),
          );
        }
        c.drawCircle(hand, 3.1, fill(skin));
        return hand;
      }

      handL = arm(-1, l);
      handR = arm(1, r);

      // ------------------------------------------------ đầu
      placed(c, hc, () {
        final face = Rect.fromCenter(
          center: Offset.zero,
          width: hr * 1.86,
          height: hr * 2.04,
        );
        final tilt = look * hr * .3;
        if (back) {
          c.drawOval(face, fill(skin));
          final cap = Rect.fromCenter(
            center: Offset(0, -hr * .1),
            width: hr * 2.06,
            height: hr * 2.06,
          );
          c.drawOval(
            cap,
            shade(cap, [mix(hairColor, Colors.white, .22), hairColor]),
          );
          if (hair == Hair.long) {
            c.drawPath(
              svg(
                'M${-hr} -1 C${-hr * 1.15} ${hr * 1.4} ${-hr * .8} '
                '${hr * 3} ${-hr * .5} ${hr * 3.2} L${hr * .5} ${hr * 3.2} '
                'C${hr * .8} ${hr * 3} ${hr * 1.15} ${hr * 1.4} $hr -1 Z',
              ),
              fill(hairColor),
            );
          }
        } else {
          for (final s in const [-1.0, 1.0]) {
            c.drawCircle(
              Offset(s * hr * .92 - tilt * .4, hr * .14),
              hr * .2,
              fill(mix(skin, const Color(0xFFB4683F), .16)),
            );
          }
          c.drawOval(
            face,
            Paint()
              ..shader = RadialGradient(
                center: const Alignment(-.25, -.2),
                colors: [mix(skin, Colors.white, .28), skin],
              ).createShader(face),
          );
          // má hồng, mắt, miệng
          for (final s in const [-1.0, 1.0]) {
            final eye = Offset(s * hr * .36 + tilt, hr * .12);
            c.drawCircle(
              Offset(s * hr * .52 + tilt, hr * .42),
              hr * .2,
              fill(const Color(0xFFF07F7F).thin(calm ? .22 : .42)),
            );
            if (calm) {
              c.drawArc(
                Rect.fromCenter(center: eye, width: hr * .36, height: hr * .22),
                .2,
                math.pi - .4,
                false,
                stroke(const Color(0xFF3A2730), hr * .09),
              );
            } else {
              c.drawOval(
                Rect.fromCenter(center: eye, width: hr * .2, height: hr * .28),
                fill(const Color(0xFF32222B)),
              );
              c.drawCircle(
                eye + Offset(hr * .04, -hr * .06),
                hr * .045,
                fill(Colors.white),
              );
            }
            c.drawLine(
              Offset(eye.dx - hr * .14, eye.dy - hr * .3),
              Offset(eye.dx + hr * .14, eye.dy - hr * .3 + s * hr * .02),
              stroke(
                mix(hairColor, skin, hairColor == hairGrey ? .1 : .3),
                hr * .07,
              ),
            );
          }
          if (beard case final b?) {
            c.drawPath(
              svg(
                'M${-hr * .72} ${hr * .3} Q${-hr * .3} ${hr * .5} '
                '$tilt ${hr * .42} Q${hr * .3} ${hr * .5} '
                '${hr * .72} ${hr * .3} Q${hr * .7} ${hr * 1.3} '
                '${tilt * .6} ${hr * 1.75} '
                'Q${-hr * .7} ${hr * 1.3} ${-hr * .72} ${hr * .3} Z',
              ),
              fill(b),
            );
          }
          c.drawArc(
            Rect.fromCenter(
              center: Offset(tilt, hr * (calm ? .56 : .46)),
              width: hr * (calm ? .3 : .5),
              height: hr * (calm ? .12 : .34),
            ),
            .25,
            math.pi - .5,
            false,
            stroke(const Color(0xFFB5443F), hr * .09),
          );
          // tóc mái
          if (hair == Hair.bald) {
            for (final s in const [-1.0, 1.0]) {
              c.drawOval(
                Rect.fromCenter(
                  center: Offset(s * hr * .9, -hr * .05),
                  width: hr * .34,
                  height: hr * .7,
                ),
                fill(hairColor),
              );
            }
          } else {
            final side = hair == Hair.bob || hair == Hair.long;
            final low = side ? hr * .75 : -hr * .02;
            c.drawPath(
              svg(
                'M${-hr * 1.02} $low C${-hr * 1.25} ${-hr * .9} ${-hr * .6} '
                '${-hr * 1.22} 0 ${-hr * 1.2} C${hr * .6} ${-hr * 1.22} '
                '${hr * 1.25} ${-hr * .9} ${hr * 1.02} $low '
                'Q${hr * .8} ${-hr * .1} ${hr * .72} ${-hr * .34} '
                'Q${hr * .2 + tilt} ${-hr * .66} ${-hr * .25 + tilt} '
                '${-hr * .42} Q${-hr * .6} ${-hr * .3} ${-hr * .76} '
                '${-hr * .22} Q${-hr * .84} 0 ${-hr * 1.02} $low Z',
              ),
              shade(Rect.fromLTRB(-hr, -hr * 1.2, hr, hr), [
                mix(hairColor, Colors.white, .2),
                hairColor,
              ]),
            );
          }
        }
        if (hair == Hair.bun && hat == Hat.none) {
          final b = Offset(0, -hr * 1.22);
          c.drawCircle(b, hr * .42, fill(hairColor));
          c.drawCircle(
            b + Offset(-hr * .1, -hr * .1),
            hr * .16,
            fill(mix(hairColor, Colors.white, .25)),
          );
        }
        if (hair == Hair.tails) {
          for (final s in const [-1.0, 1.0]) {
            c.drawPath(
              svg(
                'M${s * hr * .92} ${-hr * .2} C${s * hr * 1.7} ${-hr * .2} '
                '${s * hr * 1.6} ${hr * .9} ${s * hr * 1.25} ${hr * 1.1} '
                'C${s * hr * 1.2} ${hr * .5} ${s * hr} ${hr * .3} '
                '${s * hr * .92} ${-hr * .2} Z',
              ),
              fill(hairColor),
            );
            c.drawCircle(
              Offset(s * hr * 1.02, -hr * .12),
              hr * .16,
              fill(const Color(0xFFE5487A)),
            );
          }
        }
        _hat(hat, hr, look, hatColor, back);
      });
    });

    // đổi toạ độ tay, đầu về tranh
    Offset out(Offset p) {
      final q = (p + Offset(0, sink)) * k;
      final co = math.cos(lean), si = math.sin(lean);
      return foot + Offset(q.dx * co - q.dy * si, q.dx * si + q.dy * co);
    }

    return (l: out(handL), r: out(handR), head: out(hc));
  }

  void _hat(Hat hat, double hr, double look, Color? tint, bool back) {
    switch (hat) {
      case Hat.none:
        break;
      case Hat.nonLa:
        nonLa(Offset(0, -hr * .32), hr * 1.95);
      case Hat.quaiThao:
        final disc = Rect.fromCenter(
          center: Offset(0, -hr * .78),
          width: hr * 4.1,
          height: hr * .95,
        );
        c.drawOval(disc.translate(0, hr * .1), fill(const Color(0xFF9A7433)));
        c.drawOval(
          disc,
          shade(disc, const [Color(0xFFFBE8B4), Color(0xFFD9B25F)]),
        );
        c.drawOval(
          disc.deflate(hr * .2),
          stroke(const Color(0xFFB98B3A).thin(.6), .5),
        );
        for (final s in const [-1.0, 1.0]) {
          for (var i = -1; i <= 1; i++) {
            c.drawLine(
              Offset(s * hr * 1.5 + i * .9, -hr * .5),
              Offset(s * hr * 1.5 + i * 1.6, hr * 1.5),
              stroke(const Color(0xFFE05A7A), .8),
            );
          }
        }
      case Hat.turban:
        final col = tint ?? const Color(0xFF2B3A78);
        for (final (y, w) in const [(-.44, 1.02), (-.68, 1.06), (-.92, .98)]) {
          final band = Rect.fromCenter(
            center: Offset(0, hr * y),
            width: hr * 2.1 * w,
            height: hr * .5,
          );
          c.drawOval(
            band,
            shade(band, [
              mix(col, Colors.white, .28),
              mix(col, Colors.black, .2),
            ]),
          );
        }
      case Hat.helmet:
        final col = tint ?? const Color(0xFFFFC21A);
        final dome = svg(
          'M${-hr * 1.05} ${-hr * .38} C${-hr * 1.05} ${-hr * 1.5} '
          '${hr * 1.05} ${-hr * 1.5} ${hr * 1.05} ${-hr * .38} Z',
        );
        pour(c, dome, [mix(col, Colors.white, .5), col]);
        c.drawRRect(
          RRect.fromLTRBR(
            -hr * 1.25,
            -hr * .5,
            hr * 1.25,
            -hr * .28,
            Radius.circular(hr * .1),
          ),
          fill(mix(col, Colors.black, .14)),
        );
        c.drawRect(
          Rect.fromLTRB(-hr * .12, -hr * 1.24, hr * .12, -hr * .5),
          fill(mix(col, Colors.white, .5)),
        );
      case Hat.cap:
        final col = tint ?? const Color(0xFF3E4C6E);
        final side = look < 0 ? -1.0 : 1.0;
        c.drawPath(
          svg(
            'M${-hr * 1.04} ${-hr * .4} C${-hr * 1.1} ${-hr * 1.4} '
            '${hr * 1.1} ${-hr * 1.4} ${hr * 1.04} ${-hr * .4} Z',
          ),
          shade(Rect.fromLTRB(-hr, -hr * 1.3, hr, -hr * .3), [
            mix(col, Colors.white, .25),
            col,
          ]),
        );
        if (!back) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(side * hr * .45, -hr * .4),
              width: hr * 1.7,
              height: hr * .34,
            ),
            fill(mix(col, Colors.black, .3)),
          );
        }
      case Hat.santa:
        final side = look < 0 ? 1.0 : -1.0;
        pour(
          c,
          svg(
            'M${-hr * 1.05} ${-hr * .45} C${-hr * .9} ${-hr * 1.7} '
            '${side * hr * .7} ${-hr * 2} ${side * hr * 1.6} ${-hr * .85} '
            'C${side * hr * 1.0} ${-hr * 1.1} ${hr * .9} ${-hr * .9} '
            '${hr * 1.05} ${-hr * .45} Z',
          ),
          const [Color(0xFFF0524F), Color(0xFFB71C2B)],
        );
        c.drawRRect(
          RRect.fromLTRBR(
            -hr * 1.2,
            -hr * .72,
            hr * 1.2,
            -hr * .28,
            Radius.circular(hr * .22),
          ),
          fill(Colors.white),
        );
        c.drawCircle(
          Offset(side * hr * 1.62, -hr * .74),
          hr * .3,
          fill(Colors.white),
        );
      case Hat.crown:
        const gold = Color(0xFFFFC93C);
        pour(
          c,
          svg(
            'M${-hr * .95} ${-hr * .55} L${-hr * 1.05} ${-hr * 1.45} '
            'L${-hr * .5} ${-hr * 1.05} L0 ${-hr * 1.75} L${hr * .5} '
            '${-hr * 1.05} L${hr * 1.05} ${-hr * 1.45} L${hr * .95} '
            '${-hr * .55} Q0 ${-hr * .8} ${-hr * .95} ${-hr * .55} Z',
          ),
          [mix(gold, Colors.white, .5), gold, const Color(0xFFC98718)],
        );
        for (final x in const [-.5, 0.0, .5]) {
          c.drawCircle(
            Offset(hr * x, -hr * .82),
            hr * .12,
            fill(const Color(0xFFE53950)),
          );
        }
      case Hat.mitre:
        final col = tint ?? const Color(0xFFB3202C);
        final shape = svg(
          'M${-hr * .92} ${-hr * .5} L${-hr * 1.05} ${-hr * 1.35} '
          'L0 ${-hr * 2.5} L${hr * 1.05} ${-hr * 1.35} L${hr * .92} '
          '${-hr * .5} Q0 ${-hr * .75} ${-hr * .92} ${-hr * .5} Z',
        );
        pour(c, shape, [mix(col, Colors.white, .25), col], across: true);
        inside(c, shape, () {
          const g = Color(0xFFFFD66B);
          c.drawRect(Rect.fromLTRB(-hr * .14, -hr * 2.6, hr * .14, 0), fill(g));
          c.drawRect(
            Rect.fromLTRB(-hr * .6, -hr * 1.6, hr * .6, -hr * 1.34),
            fill(g),
          );
          c.drawRect(Rect.fromLTRB(-hr * 2, -hr * .82, hr * 2, 0), fill(g));
        });
      case Hat.feathers:
        final col = tint ?? const Color(0xFFF2A93B);
        for (var i = -4; i <= 4; i++) {
          placed(c, Offset(i * hr * .19, -hr * .7), rot: i * .17, k: hr, () {
            final f = svg('M-.13 0 Q-.2 -.9 0 -1.75 Q.2 -.9 .13 0 Z');
            final tone = i.isEven ? col : mix(col, const Color(0xFFD6402F), .7);
            pour(c, f, [mix(tone, Colors.white, .4), tone]);
            c.drawLine(
              Offset.zero,
              const Offset(0, -1.5),
              stroke(mix(tone, Colors.black, .35), .05),
            );
          });
        }
        c.drawRRect(
          RRect.fromLTRBR(
            -hr,
            -hr * .78,
            hr,
            -hr * .44,
            Radius.circular(hr * .15),
          ),
          fill(const Color(0xFFC9402F)),
        );
        for (var i = -2; i <= 2; i++) {
          c.drawCircle(
            Offset(i * hr * .36, -hr * .61),
            hr * .09,
            fill(const Color(0xFFFFE08A)),
          );
        }
      case Hat.scarf:
        final col = tint ?? const Color(0xFFE5714E);
        pour(
          c,
          svg(
            'M${-hr * 1.08} ${hr * .5} C${-hr * 1.35} ${-hr * 1.0} '
            '${-hr * .6} ${-hr * 1.32} 0 ${-hr * 1.3} C${hr * .6} '
            '${-hr * 1.32} ${hr * 1.35} ${-hr * 1.0} ${hr * 1.08} ${hr * .5} '
            'Q${hr * .85} ${-hr * .5} 0 ${-hr * .62} Q${-hr * .85} '
            '${-hr * .5} ${-hr * 1.08} ${hr * .5} Z',
          ),
          [mix(col, Colors.white, .28), col],
        );
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(
            Offset(s * hr, hr * .45),
            Offset(s * hr * .12, hr * 1.12),
            stroke(col, hr * .2),
          );
        }
      case Hat.pith:
        final col = tint ?? const Color(0xFF7D8A55);
        c.drawOval(
          Rect.fromCenter(
            center: Offset(0, -hr * .42),
            width: hr * 2.9,
            height: hr * .62,
          ),
          fill(mix(col, Colors.black, .24)),
        );
        final dome = svg(
          'M${-hr * 1.02} ${-hr * .45} C${-hr} ${-hr * 1.6} $hr ${-hr * 1.6} '
          '${hr * 1.02} ${-hr * .45} Q0 ${-hr * .2} ${-hr * 1.02} '
          '${-hr * .45} Z',
        );
        pour(c, dome, [mix(col, Colors.white, .3), col]);
        if (!back) {
          placed(
            c,
            Offset(0, -hr * .82),
            () =>
                c.drawPath(starShape(hr * .24), fill(const Color(0xFFFFD54F))),
          );
        }
    }
  }

  /// Nón lá, vành tại [p], nửa bề ngang [w].
  void nonLa(Offset p, double w) => placed(c, p, k: w, () {
    final cone = svg('M-1 0 Q0 .24 1 0 Q.45 -.42 0 -.84 Q-.45 -.42 -1 0 Z');
    c.drawPath(
      cone,
      shade(const Rect.fromLTRB(-1, -.84, 1, .2), const [
        Color(0xFFFFF6D6),
        Color(0xFFF3DA98),
        Color(0xFFC79F54),
      ], across: true),
    );
    inside(c, cone, () {
      final ring = stroke(const Color(0xFFB0853F).thin(.5), .025);
      for (var i = 1; i < 6; i++) {
        final f = i / 6;
        c.drawPath(
          Path()
            ..moveTo(-f, -.84 + .84 * f)
            ..quadraticBezierTo(0, -.84 + 1.1 * f, f, -.84 + .84 * f),
          ring,
        );
      }
    });
  });

  /// Đám đông nhìn từ sau lưng, càng gần càng to. [flags] = tỉ lệ người giơ cờ.
  void crowd(
    double y, {
    double from = 0,
    double to = 960,
    int rows = 3,
    double size = 46,
    int seed = 9,
    double flags = .3,
    double nonLaRate = .3,
    List<Color> clothes = const [
      Color(0xFFF1EDE4),
      Color(0xFF8E5A3C),
      Color(0xFF4D5E8C),
      Color(0xFFB8C4D8),
      Color(0xFF6D4C41),
      Color(0xFF2F3B57),
    ],
  }) {
    final rnd = math.Random(seed);
    for (var j = 0; j < rows; j++) {
      final f = rows == 1 ? 1.0 : j / (rows - 1);
      final h = size * (.62 + .38 * f);
      final base = y + j * size * .3;
      final step = h * .46;
      for (var x = from + rnd.nextDouble() * step; x < to; x += step) {
        final p = Offset(
          x + rnd.nextDouble() * 5 - 2.5,
          base + rnd.nextDouble() * 4 - 2,
        );
        final col = mix(
          clothes[rnd.nextInt(clothes.length)],
          land[2],
          .34 * (1 - f),
        );
        final hr = h * .125;
        final head = p - Offset(0, h * .62);
        final up = rnd.nextDouble() < flags;
        if (up) {
          final hand = head + Offset(h * .17, -h * .24);
          c.drawLine(
            p + Offset(h * .13, -h * .4),
            hand,
            stroke(mix(col, Colors.black, .12), h * .08),
          );
          c.drawCircle(hand, h * .042, fill(skinTone));
          flag(
            hand + Offset(0, h * .08),
            h * .5,
            h * .34,
            phase: rnd.nextDouble(),
          );
        }
        c.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(
              p.dx - h * .17,
              p.dy - h * .47,
              p.dx + h * .17,
              p.dy + h * .3,
            ),
            topLeft: Radius.circular(h * .12),
            topRight: Radius.circular(h * .12),
          ),
          shade(
            Rect.fromLTRB(p.dx - h * .17, p.dy - h * .5, p.dx + h * .17, p.dy),
            [mix(col, Colors.white, .14), mix(col, Colors.black, .14)],
          ),
        );
        c.drawCircle(head + Offset(0, hr * .5), hr * .7, fill(skinTan));
        if (rnd.nextDouble() < nonLaRate) {
          nonLa(head + Offset(0, hr * .1), hr * 1.9);
        } else {
          c.drawCircle(
            head,
            hr,
            fill(mix(hairInk, Colors.white, rnd.nextDouble() * .14)),
          );
        }
      }
    }
  }

  /// Vòng đốm lấp lánh quanh [p].
  void twinkleRing(Offset p, double r, {int n = 7, Color? color}) {
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n - math.pi / 2;
      twinkle(
        c,
        p + polar(a, r * (i.isEven ? 1 : .8)),
        2.4 + (i % 3) * 1.1,
        color ?? const Color(0xFFFFE08A),
        .95,
      );
    }
  }

  /// Bó hoa gói giấy, miệng bó tại [p] (chỗ tay cầm ngay dưới).
  void posy(
    Offset p,
    double k, {
    List<Color> colors = const [
      Color(0xFFE8436F),
      Color(0xFFFF8FAB),
      Color(0xFFFFD166),
    ],
    Color paper = const Color(0xFFFFF1F4),
    double rot = 0,
  }) => placed(c, p, k: k, rot: rot, () {
    pour(c, svg('M-11 -10 Q0 -6 11 -10 L3 9 L-3 9 Z'), [
      paper,
      mix(paper, const Color(0xFFD48AA0), .4),
    ]);
    for (final (i, o) in const [
      Offset(-10, -12),
      Offset(10, -12),
      Offset(-5, -18),
      Offset(5, -18),
      Offset(0, -12),
      Offset(0, -23),
    ].indexed) {
      c.drawCircle(o + const Offset(0, 2), 5.4, fill(const Color(0xFF4E9A57)));
      final col = colors[i % colors.length];
      c.drawCircle(o, 5, fill(mix(col, Colors.black, .12)));
      for (var j = 0; j < 5; j++) {
        c.drawCircle(o + polar(j * 1.2566 + i, 2.6), 2.5, fill(col));
      }
      c.drawCircle(o, 1.7, fill(mix(col, Colors.white, .55)));
    }
    ribbonBow(c, const Offset(0, 1), colors.first, 5);
  });

  /// Quyển sách mở.
  void book(
    Offset p,
    double w, {
    Color cover = const Color(0xFFC0392B),
  }) => placed(c, p, k: w / 20, () {
    c.drawPath(svg('M-11 -5 L0 -3 L11 -5 L11 5 L0 7 L-11 5 Z'), fill(cover));
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        svg('M0 -4 Q${s * 5} -8 ${s * 10} -6 L${s * 10} 3 Q${s * 5} 1 0 5 Z'),
        fill(s < 0 ? Colors.white : const Color(0xFFF1EBDC)),
      );
      for (var i = 0; i < 3; i++) {
        c.drawLine(
          Offset(s * 2, -2.6 + i * 2.4),
          Offset(s * 8, -4 + i * 2.4),
          stroke(const Color(0xFF9AA0B0).thin(.7), .5),
        );
      }
    }
  });

  /// Bóng mờ của [draw] (kẻ ở xa, ký ức) với độ đậm [alpha].
  void ghost(double alpha, VoidCallback draw) {
    c.saveLayer(storyArea, Paint()..color = Colors.white.thin(alpha));
    draw();
    c.restore();
  }

  /// Vầng sáng ấm quanh nhân vật chính.
  void aura(Offset p, double r, Color color, [double alpha = .5]) =>
      c.drawCircle(p, r * .6, blurPaint(color.thin(alpha), r * .3));
}
