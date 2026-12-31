import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kit_mua_lan.dart';
import 'art.dart';

/// Tết Nguyên Đán theo đúng nếp nhà Việt: tiễn ông Táo → sắm Tết, xin chữ →
/// canh nồi bánh chưng → giao thừa → mùng 1 mừng tuổi.
final tetStory = HolidayStory([
  chapter(
    'ongTao',
    '23 tháng Chạp',
    'Thả cá chép, tiễn ông Công ông Táo về chầu trời',
    _kitchenGods,
  ),
  chapter(
    'choHoa',
    'Những ngày giáp Tết',
    'Chợ hoa rực rỡ, nhà nhà sắm mai đào, xin chữ ông đồ',
    _flowerMarket,
  ),
  chapter(
    'banhChung',
    '28 Tết',
    'Gói bánh, nhóm bếp, cả nhà thức canh nồi bánh chưng',
    _cakePot,
  ),
  chapter(
    'giaoThua',
    'Đêm giao thừa',
    'Pháo hoa rực trời, cả nhà thắp hương đón năm mới',
    _newYearsEve,
  ),
  chapter(
    'mungMot',
    'Mùng 1 Tết',
    'Con cháu chúc thọ ông bà, nhận lì xì đỏ, xem múa lân',
    _firstMorning,
  ),
]);

const _wood = Color(0xFF8A5A34);

/// Cá chép đỏ vàng, đầu sang phải, giữa thân tại [p].
void _carp(Stage s, Offset p, double k, double rot) {
  final c = s.c;
  placed(c, p, rot: rot, k: k, () {
    halo(c, Offset.zero, 52, goldTone, .6);
    pour(
      c,
      svg(
        'M-22 0 C-30 -4 -36 -12 -46 -18 C-40 -5 -40 5 -46 18 '
        'C-36 12 -30 4 -22 0 Z',
      ),
      const [Color(0xFFFFC94F), Color(0xFFE64A19)],
      across: true,
    );
    pour(c, svg('M-10 -10 C-4 -24 8 -22 14 -9 Z'), const [
      Color(0xFFFF8A65),
      Color(0xFFD84315),
    ]);
    c.drawPath(svg('M2 9 C6 19 13 19 15 9 Z'), fill(const Color(0xFFFF8A65)));
    final body = svg(
      'M-26 0 C-18 -15 4 -17 18 -10 C25 -7 30 -2 32 0 '
      'C30 3 25 7 18 10 C4 17 -18 14 -26 0 Z',
    );
    pour(c, body, const [
      Color(0xFFF4511E),
      Color(0xFFFFB300),
      Color(0xFFFFF3C4),
    ]);
    inside(c, body, () {
      final scale = stroke(const Color(0xFFB23C17).thin(.5), .9);
      for (var x = -16.0; x < 15; x += 6) {
        for (var y = -9.0; y < 10; y += 6) {
          c.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: 3.4),
            -math.pi / 2,
            math.pi,
            false,
            scale,
          );
        }
      }
    });
    c.drawCircle(const Offset(22, -3), 2.8, fill(Colors.white));
    c.drawCircle(const Offset(22.8, -3), 1.5, fill(hairInk));
    final whisker = stroke(const Color(0xFFB23C17), 1);
    c.drawPath(svg('M31 1 C35 3 37 7 36 11 M29 3 C31 6 31 9 29 12'), whisker);
  });
}

/// Dê năm Mùi, chân chạm đất tại [p].
void _goat(Stage s, Offset p, double k, {bool left = false, double nod = 0}) =>
    placed(s.c, p, k: k, () {
      if (left) s.c.scale(-1, 1);
      s.c.translate(-60, -96);
      GoatArt.paint(s.c, nod: nod);
    });

/// Cây mai / đào nở rộ cao [h] trồng chậu sứ, đáy chậu tại [p].
void _pottedBloom(
  Stage s,
  Offset p,
  double h,
  Bloom bloom,
  int seed, {
  double size = 6,
  double lean = 0,
}) {
  final c = s.c;
  s.shadow(p, 46);
  halo(
    c,
    p - Offset(0, h * .7),
    h * .6,
    bloom == Bloom.mai ? const Color(0xFFFFE082) : const Color(0xFFFFB3CC),
    .45,
  );
  for (final (i, a) in const [-.26, .2].indexed) {
    paintBranch(
      c,
      from: p - const Offset(0, 20),
      angle: -math.pi / 2 + a + lean,
      length: h * (i == 0 ? .78 : .92),
      width: h * .045,
      seed: seed + i * 13,
      bloom: bloom,
      bloomSize: size,
    );
  }
  pour(
    c,
    svg(
      'M${p.dx - 21} ${p.dy - 24} L${p.dx + 21} ${p.dy - 24} '
      'Q${p.dx + 21} ${p.dy - 4} ${p.dx + 13} ${p.dy} L${p.dx - 13} ${p.dy} '
      'Q${p.dx - 21} ${p.dy - 4} ${p.dx - 21} ${p.dy - 24} Z',
    ),
    const [Color(0xFFF4FAFF), Color(0xFFA9C6E8)],
  );
  c.drawPath(
    svg(
      'M${p.dx - 14} ${p.dy - 11} Q${p.dx - 7} ${p.dy - 20} ${p.dx} '
      '${p.dy - 11} Q${p.dx + 7} ${p.dy - 2} ${p.dx + 14} ${p.dy - 11} '
      'M${p.dx - 19} ${p.dy - 19} L${p.dx + 19} ${p.dy - 19}',
    ),
    stroke(const Color(0xFF2F66B0), 1.8),
  );
}

/// Cây quất trĩu quả trong chậu, đáy chậu tại [p].
void _kumquat(Stage s, Offset p, double h, int seed) {
  final c = s.c;
  s.shadow(p, 42);
  final rnd = math.Random(seed);
  final top = p.dy - h, base = p.dy - 22;
  final cone = svg(
    'M${p.dx} $top C${p.dx + h * .2} ${top + h * .2} ${p.dx + h * .36} '
    '${base - h * .2} ${p.dx + h * .26} $base L${p.dx - h * .26} $base '
    'C${p.dx - h * .36} ${base - h * .2} ${p.dx - h * .2} ${top + h * .2} '
    '${p.dx} $top Z',
  );
  pour(c, cone, const [Color(0xFF5DB55F), Color(0xFF2B7A3D)]);
  inside(c, cone, () {
    for (var i = 0; i < 90; i++) {
      c.drawCircle(
        Offset(
          p.dx + (rnd.nextDouble() - .5) * h * .7,
          top + rnd.nextDouble() * (base - top),
        ),
        4,
        fill(
          (i.isEven ? const Color(0xFF7CCB6A) : const Color(0xFF23693A)).thin(
            .6,
          ),
        ),
      );
    }
  });
  for (var i = 0; i < 30; i++) {
    final f = math.sqrt(rnd.nextDouble());
    final o = Offset(
      p.dx + (rnd.nextDouble() * 2 - 1) * h * .27 * f,
      top + 6 + (base - top - 8) * f,
    );
    c.drawCircle(o, 3.9, fill(const Color(0xFFF07C13)));
    c.drawCircle(o - const Offset(1, 1.2), 1.7, fill(const Color(0xFFFFD27A)));
  }
  pour(
    c,
    svg(
      'M${p.dx - 17} ${p.dy - 23} L${p.dx + 17} ${p.dy - 23} '
      'L${p.dx + 12} ${p.dy} L${p.dx - 12} ${p.dy} Z',
    ),
    const [Color(0xFFE5533D), Color(0xFF9A2A22)],
  );
  ribbonBow(c, p - const Offset(0, 14), goldTone, 9);
}

/// Câu đối đỏ: nét bút vàng phóng khoáng (không phải chữ thật).
void _couplet(Stage s, Rect r, int seed) {
  final c = s.c;
  c.drawRect(r, shade(r, const [Color(0xFFF04438), Color(0xFFC4201F)]));
  c.drawRect(r.deflate(r.width * .09), stroke(goldTone, r.width * .06));
  final rnd = math.Random(seed);
  final n = (r.height / r.width).round();
  final ink = stroke(const Color(0xFFFFE28A), r.width * .1);
  for (var i = 0; i < n; i++) {
    final o = Offset(r.center.dx, r.top + r.height * (i + .5) / n);
    final u = r.width * .24;
    for (var j = 0; j < 4; j++) {
      final a = o + Offset((rnd.nextDouble() * 2 - 1) * u, (j - 1.5) * u * .6);
      c.drawLine(
        a,
        a + Offset((rnd.nextDouble() - .5) * u * 2, rnd.nextDouble() * u),
        ink,
      );
    }
  }
}

/// Lá dong xếp chồng tại [p].
void _leaves(Stage s, Offset p) {
  for (final (i, a) in const [-.16, .05, .2].indexed) {
    placed(s.c, p + Offset(i * 5.0, i * -2.5), rot: a, () {
      pour(s.c, svg('M-26 0 Q0 -13 27 0 Q0 11 -26 0 Z'), [
        const Color(0xFF7CCB5E),
        const Color(0xFF2E7D3A),
      ]);
      s.c.drawLine(
        const Offset(-24, 0),
        const Offset(25, 0),
        stroke(const Color(0xFFD5F0B0), 1),
      );
    });
  }
}

/// Dưa hấu tròn, đáy tại [p].
void _melon(Stage s, Offset p, double r) {
  final c = s.c;
  final o = p - Offset(0, r);
  final disk = Rect.fromCircle(center: o, radius: r);
  c.drawOval(disk, fill(const Color(0xFF2F8A44)));
  inside(c, Path()..addOval(disk), () {
    for (final f in const [-.7, -.25, .25, .7]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx + f * r * .3, o.dy - r)
          ..quadraticBezierTo(
            o.dx + f * r * 1.5,
            o.dy,
            o.dx + f * r * .3,
            o.dy + r,
          ),
        stroke(const Color(0xFF17502A), r * .16),
      );
    }
    c.drawCircle(
      o - Offset(r * .35, r * .4),
      r * .34,
      fill(Colors.white.thin(.25)),
    );
  });
}

/// Phong bao lì xì trong tay [p].
void _envelope(Stage s, Offset p, {double k = 1, double rot = 0}) =>
    placed(s.c, p, k: k, rot: rot, () {
      final c = s.c;
      halo(c, Offset.zero, 13, const Color(0xFFFFE08A), .7);
      final r = Rect.fromCenter(center: Offset.zero, width: 9, height: 13);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1.4)),
        shade(r, const [Color(0xFFFF5A48), Color(0xFFCC1F1F)]),
      );
      c.drawCircle(const Offset(0, -1), 2.3, fill(goldTone));
      c.drawLine(const Offset(-4, 4), const Offset(4, 4), stroke(goldTone, .9));
    });

// ------------------------------------------------------------ 23 tháng Chạp

void _kitchenGods(Stage s) {
  s
    ..sky(Sky.dusk)
    ..stars(90, 23, maxY: 190)
    ..peaks(236, 84, karst: true, seed: 17)
    ..hills(246, layer: 1, seed: 8, amp: 6);
  final c = s.c;
  // cổng trời trên mây vàng
  halo(c, const Offset(764, 92), 170, const Color(0xFFFFE08A), .8);
  s.temple(
    const Offset(764, 138),
    108,
    tiers: 3,
    roof: const Color(0xFFE08A2E),
    wall: const Color(0xFFFFF0C4),
  );
  for (final (x, y, k, col) in const [
    (700.0, 150.0, .95, Color(0xFFFFD98A)),
    (826.0, 152.0, 1.0, Color(0xFFFFC9A0)),
    (764.0, 162.0, 1.15, Color(0xFFFFF0C4)),
    (238.0, 86.0, .9, Color(0xFFE9A6D0)),
  ]) {
    s.cloud(Offset(x, y), k, tint: col);
  }
  // làng và bờ sông
  s
    ..hills(262, layer: 2, amp: 4, seed: 31)
    ..bamboo(const Offset(108, 268), 128, seed: 7)
    ..house(const Rect.fromLTRB(142, 204, 268, 268))
    ..palm(const Offset(872, 270), 120, slim: true, lean: -.05);
  _couplet(s, const Rect.fromLTRB(184, 216, 193, 260), 2);
  _couplet(s, const Rect.fromLTRB(217, 216, 226, 260), 5);
  paintLantern(c, const Offset(136, 206), .8, thread: 3);
  paintLantern(c, const Offset(274, 206), .8, thread: 3);
  final river = svg('M424 320 C452 292 520 276 620 270 L960 264 L960 320 Z');
  inside(c, river, () => s.water(262, 320, seed: 12));
  c.drawPath(river, stroke(const Color(0xFFFFE6B0).thin(.4), 2));
  // vệt sáng từ mặt sông lên cổng trời
  final trail = Path()
    ..moveTo(560, 296)
    ..cubicTo(392, 236, 470, 146, 706, 132);
  c.drawPath(
    trail,
    stroke(const Color(0xFFFFE08A).thin(.55), 20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );
  final m = trail.computeMetrics().first;
  for (var i = 0; i < 40; i++) {
    twinkle(
      c,
      m.getTangentForOffset(m.length * i / 40)!.position +
          Offset((i * 37 % 34) - 17.0, (i * 23 % 26) - 13.0),
      1.8 + i % 4 * .8,
      i.isEven ? const Color(0xFFFFE08A) : Colors.white,
      .9,
    );
  }
  // ba vị Táo quân: hai ông một bà
  for (final (f, k, col, trim, lady) in const [
    (.34, 1.12, Color(0xFFD7263D), Color(0xFFFFE08A), false),
    (.60, 1.04, Color(0xFFE0568F), Color(0xFFFFF0C4), true),
    (.81, .92, Color(0xFF3566B8), Color(0xFFFFE08A), false),
  ]) {
    final at = m.getTangentForOffset(m.length * f)!;
    final rot = (-at.angle).clamp(-.62, .3);
    _carp(s, at.position, k * 1.22, rot);
    final p = s.person(
      at.position + Offset(-6 * k, -9 * k),
      64 * k,
      sit: true,
      grounded: false,
      wear: Wear.robe,
      top: col,
      trim: trim,
      hat: lady ? Hat.quaiThao : Hat.turban,
      hatColor: lady ? null : const Color(0xFF2A2232),
      hair: lady ? Hair.long : Hair.short,
      beard: lady ? null : hairInk,
      look: .6,
      l: const Offset(-22, -58),
      r: const Offset(24, -60),
    );
    if (!lady) {
      // cánh chuồn
      final wing = stroke(const Color(0xFF2A2232), 3 * k);
      c.drawLine(
        p.head + Offset(-7 * k, -4 * k),
        p.head + Offset(-17 * k, -7 * k),
        wing,
      );
      c.drawLine(
        p.head + Offset(7 * k, -4 * k),
        p.head + Offset(17 * k, -7 * k),
        wing,
      );
    }
  }
  s.ripple(const Offset(562, 298), 44);
  // mâm cúng
  s
    ..table(330, 258, 96, 300)
    ..fruits(const Offset(330, 248), .72)
    ..incense(const Offset(299, 257), .72)
    ..candle(const Offset(366, 258), 13, wax: const Color(0xFFFF6B5A));
  // bà khấn, bố mẹ và các con thả cá
  s
    ..person(
      const Offset(256, 308),
      88,
      wear: Wear.aoDai,
      top: const Color(0xFF8E3FA0),
      bottom: const Color(0xFFF4EFE6),
      trim: const Color(0xFFFFE08A),
      hat: Hat.turban,
      hatColor: const Color(0xFF6A2E7A),
      hairColor: hairGrey,
      look: .5,
      calm: true,
      l: const Offset(-3, -56),
      r: const Offset(4, -56),
    )
    ..person(
      const Offset(404, 306),
      92,
      top: const Color(0xFF2F8A8C),
      bottom: const Color(0xFF34405C),
      look: .5,
      r: const Offset(26, -56),
    );
  final kid = s.person(
    const Offset(452, 312),
    62,
    kid: true,
    hair: Hair.tails,
    wear: Wear.dress,
    top: const Color(0xFFFFB627),
    look: .6,
    l: const Offset(12, -44),
    r: const Offset(27, -44),
  );
  // chậu cá vàng trên tay
  final bowl = Offset.lerp(kid.l, kid.r, .5)! + const Offset(4, 2);
  c.drawOval(
    Rect.fromCenter(center: bowl, width: 26, height: 12),
    fill(const Color(0xFF9FE0F5)),
  );
  c.drawOval(
    Rect.fromCenter(center: bowl, width: 26, height: 12),
    stroke(Colors.white, 1.4),
  );
  c.drawOval(
    Rect.fromCenter(center: bowl, width: 10, height: 5),
    fill(const Color(0xFFFF6A2B)),
  );
  _carp(s, const Offset(640, 302), .5, -.1);
  _carp(s, const Offset(716, 294), .42, .06);
  _goat(s, const Offset(204, 314), .46, nod: .2);
}

// ------------------------------------------------------------ chợ hoa

/// Sạp hàng mái bạt kẻ sọc, chân tại y = [y].
void _stall(Stage s, double x, double y, double w, Color color) {
  final c = s.c;
  s.shadow(Offset(x + w / 2, y), w);
  for (final px in [x + 4, x + w - 4]) {
    c.drawLine(Offset(px, y - 86), Offset(px, y), stroke(_wood, 4));
  }
  final back = Rect.fromLTRB(x + 4, y - 72, x + w - 4, y - 28);
  c.drawRect(back, shade(back, const [Color(0xFF8A5A3C), Color(0xFFD9A066)]));
  final desk = Rect.fromLTRB(x, y - 32, x + w, y);
  c.drawRect(desk, shade(desk, [color, mix(color, Colors.black, .3)]));
  const n = 7;
  for (var i = 0; i < n; i++) {
    final l = x - 8 + (w + 16) * i / n, r = x - 8 + (w + 16) * (i + 1) / n;
    final t = x + 6 + (w - 12) * i / n, u = x + 6 + (w - 12) * (i + 1) / n;
    pour(
      c,
      svg(
        'M$t ${y - 104} L$u ${y - 104} L$r ${y - 78} '
        'Q${(l + r) / 2} ${y - 66} $l ${y - 78} Z',
      ),
      i.isEven
          ? [mix(color, Colors.white, .3), color]
          : const [Colors.white, Color(0xFFF2E3D0)],
    );
  }
}

void _flowerMarket(Stage s) {
  s
    ..sky(Sky.day)
    ..sun(const Offset(300, 78), 26)
    ..cloud(const Offset(414, 72), .95)
    ..cloud(const Offset(690, 62), 1.1)
    ..hills(218, layer: 1, seed: 12, amp: 6);
  final c = s.c;
  for (final (x, w, h, roof) in const [
    (96.0, 96.0, 58.0, Color(0xFFC8553D)),
    (690.0, 88.0, 54.0, Color(0xFFB5583F)),
    (792.0, 96.0, 60.0, Color(0xFFC8553D)),
  ]) {
    s.house(Rect.fromLTWH(x, 240 - h, w, h), roof: roof);
  }
  s
    ..tree(const Offset(206, 242), 112, seed: 4)
    ..tree(const Offset(676, 242), 104, seed: 8);
  // cổng chợ
  for (final x in const [398.0, 562.0]) {
    final post = Rect.fromLTRB(x - 8, 116, x + 8, 250);
    c.drawRect(
      post,
      shade(post, const [
        Color(0xFFF0624A),
        Color(0xFFD7263D),
        Color(0xFF8E1A22),
      ], across: true),
    );
    _couplet(s, Rect.fromLTRB(x - 6, 140, x + 6, 226), x.round());
  }
  pour(c, roofPath(480, 122, 108, 34), const [
    Color(0xFFFFC94F),
    Color(0xFFE08A2E),
    Color(0xFFA8551A),
  ]);
  c.drawPath(roofPath(480, 122, 108, 34), stroke(goldTone, 1.4));
  paintBloom(c, const Offset(480, 107), 9, 0, Bloom.mai);
  paintBloom(c, const Offset(456, 110), 6.5, .4, Bloom.dao);
  paintBloom(c, const Offset(504, 110), 6.5, -.4, Bloom.dao);
  for (final x in const [420.0, 450.0, 510.0, 540.0]) {
    paintLantern(c, Offset(x, 122), .9, thread: 4);
  }
  s
    ..bunting(const Offset(132, 128), const Offset(390, 122), sag: 14)
    ..bunting(const Offset(570, 122), const Offset(828, 128), sag: 14);
  const ground = Rect.fromLTRB(0, 238, 960, 320);
  c.drawRect(
    ground,
    shade(ground, [
      s.ink(0xFF6E5560, 0xFFF6D9B4),
      s.ink(0xFF4A3A4C, 0xFFE3B98C),
    ]),
  );
  _stall(s, 218, 262, 128, const Color(0xFFE0568F));
  _stall(s, 616, 262, 128, const Color(0xFF2FA08C));
  // hàng trên sạp: bó hoa, dưa, bánh mứt
  for (final x in const [240.0, 268.0, 296.0, 324.0]) {
    s.posy(Offset(x, 232), .72);
  }
  for (final x in const [636.0, 662.0]) {
    _melon(s, Offset(x, 230), 11);
  }
  for (final (i, x) in const [690.0, 708.0, 726.0].indexed) {
    giftBox(
      c,
      Rect.fromLTWH(x - 7, 215, 15, 15),
      const [flagRed, goldTone, Color(0xFFE0568F)][i],
      const Color(0xFFFFF0C4),
    );
  }
  // hàng mai, đào, quất
  _pottedBloom(s, const Offset(150, 300), 128, Bloom.dao, 31);
  _kumquat(s, const Offset(210, 308), 82, 4);
  _pottedBloom(s, const Offset(810, 300), 128, Bloom.mai, 48);
  _kumquat(s, const Offset(748, 308), 82, 9);
  // ông đồ
  c.drawPath(
    svg('M406 284 L556 284 L574 314 L388 314 Z'),
    shade(const Rect.fromLTRB(388, 284, 574, 314), const [
      Color(0xFFFFE9B0),
      Color(0xFFE2B45C),
    ]),
  );
  final master = s.person(
    const Offset(456, 298),
    94,
    sit: true,
    wear: Wear.robe,
    top: const Color(0xFF2E3A5E),
    trim: const Color(0xFFBFD0F0),
    hat: Hat.turban,
    hatColor: const Color(0xFF1C2440),
    hairColor: hairGrey,
    beard: Colors.white,
    look: .5,
    l: const Offset(-16, -46),
    r: const Offset(30, -56),
  );
  _couplet(s, const Rect.fromLTRB(478, 282, 494, 312), 3);
  _couplet(s, const Rect.fromLTRB(500, 282, 516, 312), 7);
  _couplet(s, const Rect.fromLTRB(522, 282, 538, 312), 11);
  c.drawLine(
    master.r + const Offset(-3, -12),
    master.r + const Offset(4, 9),
    stroke(const Color(0xFF7A4A28), 2.6),
  );
  c.drawCircle(
    master.r + const Offset(4.6, 11),
    2.6,
    fill(const Color(0xFF1B1520)),
  );
  // khách: bố vác cành đào, mẹ dắt con, cô gái áo dài
  final dad = s.person(
    const Offset(318, 312),
    98,
    top: const Color(0xFF3C78B8),
    bottom: const Color(0xFF34405C),
    walk: .7,
    look: .5,
    r: const Offset(14, -74),
  );
  placed(c, dad.r + const Offset(2, 0), rot: .32, () {
    paintBranch(
      c,
      from: const Offset(0, 26),
      angle: -math.pi / 2,
      length: 96,
      width: 4.6,
      seed: 21,
      bloom: Bloom.dao,
      bloomSize: 6,
    );
  });
  c.drawCircle(dad.r, 3.4, fill(skinTone));
  s
    ..person(
      const Offset(366, 314),
      58,
      kid: true,
      hair: Hair.tails,
      wear: Wear.dress,
      top: const Color(0xFFE5342C),
      trim: goldTone,
      look: .4,
      r: const Offset(22, -84),
    )
    ..balloon(
      const Offset(392, 196),
      13,
      const Color(0xFFFFB627),
      const Offset(380, 266),
    )
    ..person(
      const Offset(592, 312),
      94,
      wear: Wear.aoDai,
      top: const Color(0xFFE0568F),
      bottom: const Color(0xFFFFF6F0),
      trim: const Color(0xFFFFE08A),
      hair: Hair.long,
      look: -.6,
      l: const Offset(-24, -56),
    );
  final lad = s.person(
    const Offset(660, 314),
    96,
    top: const Color(0xFFF2A93B),
    bottom: const Color(0xFF3B4460),
    look: -.4,
    l: const Offset(-16, -52),
    r: const Offset(16, -52),
  );
  _kumquat(s, Offset.lerp(lad.l, lad.r, .5)! + const Offset(0, 12), 54, 2);
  _goat(s, const Offset(704, 316), .42, left: true);
}

// ------------------------------------------------------------ nồi bánh chưng

void _cakePot(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(110, 28, maxY: 200)
    ..hills(224, layer: 0, seed: 4, amp: 9)
    ..bamboo(const Offset(852, 262), 150, seed: 3, dir: -1)
    ..banana(const Offset(800, 262), 78)
    ..hills(256, layer: 2, amp: 4, seed: 22);
  final c = s.c;
  s
    ..house(const Rect.fromLTRB(134, 168, 318, 266), thatch: true)
    ..smoke(const Offset(280, 104), 60);
  _couplet(s, const Rect.fromLTRB(198, 192, 209, 254), 2);
  _couplet(s, const Rect.fromLTRB(243, 192, 254, 254), 5);
  paintLantern(c, const Offset(146, 170), 1, thread: 4);
  paintLantern(c, const Offset(306, 170), 1, thread: 4);
  _pottedBloom(s, const Offset(352, 276), 96, Bloom.dao, 31, size: 5.4);
  // nồi đồng trên bếp củi
  halo(c, const Offset(480, 270), 230, const Color(0xFFFF8F3D), .75);
  s.shadow(const Offset(480, 304), 170);
  for (final (x, rot) in const [(446.0, .12), (514.0, -.14), (480.0, .02)]) {
    placed(c, Offset(x, 302), rot: rot, () {
      c.drawRRect(
        RRect.fromLTRBR(-36, -5, 36, 5, const Radius.circular(5)),
        fill(const Color(0xFF6B4028)),
      );
      c.drawCircle(const Offset(34, 0), 4.6, fill(const Color(0xFFD9A25C)));
    });
  }
  s
    ..flame(const Offset(450, 300), 13, 40)
    ..flame(const Offset(510, 300), 13, 38)
    ..flame(const Offset(480, 302), 18, 50);
  for (final x in const [428.0, 532.0]) {
    c.drawRRect(
      RRect.fromLTRBR(x - 13, 270, x + 13, 304, const Radius.circular(6)),
      shade(const Rect.fromLTRB(0, 270, 1, 304), const [
        Color(0xFFB5684A),
        Color(0xFF6E3628),
      ]),
    );
  }
  const pot = Rect.fromLTRB(416, 192, 544, 274);
  c.drawRRect(
    RRect.fromRectAndCorners(
      pot,
      bottomLeft: const Radius.circular(26),
      bottomRight: const Radius.circular(26),
    ),
    shade(pot, const [
      Color(0xFF8E5A1C),
      Color(0xFFFFD27A),
      Color(0xFFC98A34),
      Color(0xFF7A4614),
    ], across: true),
  );
  for (final d in const [-1.0, 1.0]) {
    c.drawArc(
      Rect.fromCircle(center: Offset(480 + d * 66, 216), radius: 9),
      d > 0 ? -1.4 : 1.7,
      2.9,
      false,
      stroke(const Color(0xFFA8701F), 4.6),
    );
  }
  c.drawRRect(
    RRect.fromLTRBR(408, 184, 552, 196, const Radius.circular(6)),
    shade(const Rect.fromLTRB(408, 184, 552, 196), const [
      Color(0xFFFFE6A8),
      Color(0xFFC98A34),
    ]),
  );
  // bánh lấp ló trên miệng nồi, hơi nước
  for (final x in const [440.0, 466.0, 492.0, 518.0]) {
    s.banhChung(Offset(x, 187), 22);
  }
  for (final (x, h) in const [(446.0, 74.0), (480.0, 92.0), (512.0, 78.0)]) {
    s.smoke(Offset(x, 166), h);
  }
  // chiếu gói bánh
  c.drawPath(
    svg('M600 278 L806 278 L836 316 L584 316 Z'),
    shade(const Rect.fromLTRB(584, 278, 836, 316), const [
      Color(0xFFFFE9B0),
      Color(0xFFD9A850),
    ]),
  );
  c.drawPath(
    svg('M607 282 L799 282 L823 312 L598 312 Z'),
    stroke(const Color(0xFFE5533D), 2),
  );
  s
    ..person(
      const Offset(646, 294),
      92,
      sit: true,
      wear: Wear.aoDai,
      top: const Color(0xFF8E3FA0),
      hat: Hat.turban,
      hatColor: const Color(0xFF6A2E7A),
      hairColor: hairGrey,
      look: .4,
      l: const Offset(-14, -48),
      r: const Offset(18, -48),
    )
    ..person(
      const Offset(766, 294),
      92,
      sit: true,
      top: const Color(0xFFE0568F),
      bottom: const Color(0xFF34405C),
      hair: Hair.long,
      look: -.5,
      l: const Offset(-22, -48),
      r: const Offset(12, -46),
    );
  _leaves(s, const Offset(706, 288));
  // thau gạo nếp, đậu xanh
  for (final (x, col) in const [
    (684.0, Color(0xFFFFFFFF)),
    (724.0, Color(0xFFFFD54F)),
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 304), width: 32, height: 13),
      fill(const Color(0xFFB9783C)),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 302), width: 26, height: 9),
      fill(col),
    );
  }
  for (final (x, y) in const [(780.0, 312.0), (802.0, 312.0), (791.0, 297.0)]) {
    s.banhChung(Offset(x, y), 20);
  }
  // bố thêm củi, hai con ngồi sưởi, dê con ngủ
  final dad = s.person(
    const Offset(584, 312),
    92,
    sit: true,
    top: const Color(0xFF2F8A5A),
    bottom: const Color(0xFF34405C),
    look: -.6,
    l: const Offset(-30, -46),
  );
  c.drawLine(
    dad.l + const Offset(6, -2),
    dad.l + const Offset(-24, 5),
    stroke(const Color(0xFF8A5A34), 5),
  );
  s
    ..person(
      const Offset(348, 314),
      68,
      kid: true,
      sit: true,
      hair: Hair.tails,
      top: const Color(0xFFFFB627),
      look: .5,
      l: const Offset(-10, -52),
      r: const Offset(22, -60),
    )
    ..person(
      const Offset(396, 314),
      66,
      kid: true,
      sit: true,
      top: const Color(0xFFE5533D),
      look: .4,
      l: const Offset(6, -58),
      r: const Offset(22, -58),
    );
  _goat(s, const Offset(292, 314), .5, nod: .5);
}

// ------------------------------------------------------------ giao thừa

void _newYearsEve(Stage s) {
  s
    ..sky(Sky.night)
    ..stars(70, 30, maxY: 170);
  for (final (x, y, r, col) in const [
    (196.0, 92.0, 46.0, Color(0xFFFF6B9A)),
    (318.0, 66.0, 40.0, Color(0xFFFFC94F)),
    (470.0, 78.0, 62.0, Color(0xFFFFD54F)),
    (612.0, 62.0, 42.0, Color(0xFF6FE0D0)),
    (716.0, 104.0, 54.0, Color(0xFFFF7A5C)),
    (806.0, 70.0, 36.0, Color(0xFFB79BFF)),
    (394.0, 140.0, 28.0, Color(0xFF8FD0FF)),
    (566.0, 142.0, 28.0, Color(0xFFFF9FCB)),
  ]) {
    s.firework(Offset(x, y), r, col, (x * 7).round());
  }
  s.city(236, 64, seed: 11, fade: .22);
  final c = s.c;
  s.water(234, 268, seed: 6);
  for (final (x, col) in const [
    (196.0, Color(0xFFFF6B9A)),
    (470.0, Color(0xFFFFD54F)),
    (716.0, Color(0xFFFF7A5C)),
  ]) {
    s.glitter(x, 236, 266, col);
  }
  // sân nhà
  const yard = Rect.fromLTRB(0, 264, 960, 320);
  c.drawRect(
    yard,
    shade(yard, [s.ink(0xFF7E5064, 0xFFD9A0A8), s.ink(0xFF452F55, 0xFFA9789A)]),
  );
  halo(c, const Offset(480, 270), 260, const Color(0xFFFFC46B), .5);
  // cây nêu
  c.drawPath(
    svg('M806 306 C806 230 804 170 796 132 Q790 108 768 112'),
    stroke(const Color(0xFF8FB04A), 5),
  );
  for (var y = 160.0; y < 300; y += 26) {
    c.drawLine(
      Offset(801, y),
      Offset(810, y),
      stroke(const Color(0xFFDDEB9A), 1.6),
    );
  }
  paintLantern(c, const Offset(768, 112), 1.05, thread: 8);
  for (final (i, y) in const [138.0, 156.0, 174.0].indexed) {
    placed(c, Offset(800 + i * 2, y), () {
      pour(c, svg('M0 0 Q14 -6 26 2 Q18 6 20 13 Q8 8 0 11 Z'), [
        const Color(0xFFFFE08A),
        i.isEven ? flagRed : const Color(0xFF2FA08C),
      ]);
    });
  }
  _pottedBloom(s, const Offset(182, 302), 142, Bloom.mai, 48, size: 6.6);
  _pottedBloom(s, const Offset(744, 300), 118, Bloom.dao, 31);
  // bàn thờ giao thừa
  s.table(480, 236, 216, 292);
  s
    ..fruits(const Offset(480, 226), 1.12)
    ..incense(const Offset(428, 235), 1, n: 3)
    ..candle(const Offset(392, 236), 24, wax: const Color(0xFFFF5A48))
    ..candle(const Offset(568, 236), 24, wax: const Color(0xFFFF5A48))
    ..banhChung(const Offset(526, 236), 22)
    ..banhChung(const Offset(546, 236), 22)
    ..banhChung(const Offset(536, 220), 22);
  // cả nhà chắp tay
  s
    ..person(
      const Offset(344, 310),
      98,
      wear: Wear.robe,
      top: const Color(0xFFC62828),
      trim: goldTone,
      hat: Hat.turban,
      hatColor: const Color(0xFF8E1A1A),
      hairColor: hairGrey,
      beard: Colors.white,
      look: .6,
      calm: true,
      l: const Offset(2, -60),
      r: const Offset(8, -60),
    )
    ..person(
      const Offset(286, 310),
      92,
      wear: Wear.aoDai,
      top: const Color(0xFF8E3FA0),
      bottom: const Color(0xFFF4EFE6),
      trim: const Color(0xFFFFE08A),
      hat: Hat.turban,
      hatColor: const Color(0xFF6A2E7A),
      hairColor: hairGrey,
      look: .6,
      calm: true,
      l: const Offset(2, -58),
      r: const Offset(8, -58),
    )
    ..person(
      const Offset(618, 310),
      98,
      wear: Wear.aoDai,
      top: const Color(0xFF2F66B0),
      bottom: const Color(0xFFF4EFE6),
      trim: const Color(0xFFFFE08A),
      look: -.6,
      calm: true,
      l: const Offset(-8, -60),
      r: const Offset(-2, -60),
    )
    ..person(
      const Offset(672, 310),
      92,
      wear: Wear.aoDai,
      top: const Color(0xFFE0568F),
      bottom: const Color(0xFFFFF6F0),
      trim: const Color(0xFFFFE08A),
      hair: Hair.long,
      look: -.6,
      calm: true,
      l: const Offset(-8, -58),
      r: const Offset(-2, -58),
    )
    ..person(
      const Offset(404, 316),
      62,
      kid: true,
      hair: Hair.tails,
      wear: Wear.aoDai,
      top: const Color(0xFFFFB627),
      bottom: const Color(0xFFFFF6F0),
      look: .3,
      l: const Offset(-22, -94),
      r: const Offset(22, -94),
    )
    ..person(
      const Offset(558, 316),
      64,
      kid: true,
      wear: Wear.aoDai,
      top: const Color(0xFFE5342C),
      bottom: const Color(0xFFFFF6F0),
      trim: goldTone,
      look: -.3,
      l: const Offset(-24, -96),
    );
  _goat(s, const Offset(236, 316), .5, nod: -.12);
}

// ------------------------------------------------------------ mùng 1

void _firstMorning(Stage s) {
  s
    ..sky(Sky.dawn)
    ..sun(const Offset(480, 74), 32)
    ..cloud(const Offset(282, 70), 1)
    ..cloud(const Offset(690, 64), 1.05)
    ..peaks(214, 80, karst: true, seed: 5)
    ..hills(222, layer: 1, seed: 16, amp: 7);
  final c = s.c;
  const yard = Rect.fromLTRB(0, 250, 960, 320);
  c.drawRect(
    yard,
    shade(yard, [s.ink(0xFF7C5560, 0xFFFBD9BC), s.ink(0xFF503A50, 0xFFEBB58C)]),
  );
  // nhà ngói đỏ, câu đối, đèn lồng
  s.house(const Rect.fromLTRB(326, 156, 548, 262));
  _couplet(s, const Rect.fromLTRB(402, 176, 416, 250), 2);
  _couplet(s, const Rect.fromLTRB(458, 176, 472, 250), 5);
  for (final x in const [332.0, 542.0]) {
    paintLantern(c, Offset(x, 158), 1.2, thread: 4);
  }
  _pottedBloom(s, const Offset(176, 296), 190, Bloom.mai, 48, size: 8.6);
  _pottedBloom(s, const Offset(812, 294), 176, Bloom.dao, 31, size: 8.2);
  // ông bà ngồi sập gụ
  s.shadow(const Offset(330, 306), 170);
  final bed = Rect.fromLTRB(258, 274, 404, 286);
  c.drawRect(bed, shade(bed, const [Color(0xFFC4743E), Color(0xFF7A3E1C)]));
  for (final x in const [268.0, 394.0]) {
    c.drawPath(
      svg(
        'M${x - 7} 286 L${x + 7} 286 Q${x + 2} 296 ${x + 7} 306 L${x - 7} 306 '
        'Q${x - 2} 296 ${x - 7} 286 Z',
      ),
      fill(const Color(0xFF7A3E1C)),
    );
  }
  final grandpa = s.person(
    const Offset(368, 278),
    96,
    sit: true,
    grounded: false,
    wear: Wear.robe,
    top: const Color(0xFFC62828),
    trim: goldTone,
    hat: Hat.turban,
    hatColor: const Color(0xFF8E1A1A),
    hairColor: hairGrey,
    beard: Colors.white,
    look: .6,
    l: const Offset(-14, -46),
    r: const Offset(32, -52),
  );
  s.person(
    const Offset(298, 278),
    92,
    sit: true,
    grounded: false,
    wear: Wear.robe,
    top: const Color(0xFF8E3FA0),
    trim: const Color(0xFFFFE08A),
    hat: Hat.turban,
    hatColor: const Color(0xFF6A2E7A),
    hairColor: hairGrey,
    look: .5,
    l: const Offset(-12, -46),
    r: const Offset(12, -46),
  );
  _envelope(s, grandpa.r + const Offset(4, -5), k: 1.15, rot: .2);
  // khay bánh mứt giữa ông bà
  s.banhChung(const Offset(332, 274), 17);
  // các cháu khoanh tay chúc Tết
  s
    ..person(
      const Offset(434, 312),
      64,
      kid: true,
      hair: Hair.tails,
      wear: Wear.aoDai,
      top: const Color(0xFFE0568F),
      bottom: const Color(0xFFFFF6F0),
      trim: const Color(0xFFFFE08A),
      look: -.6,
      l: const Offset(-22, -58),
      r: const Offset(-8, -52),
    )
    ..person(
      const Offset(480, 314),
      72,
      kid: true,
      wear: Wear.aoDai,
      top: const Color(0xFF2F66B0),
      bottom: const Color(0xFFFFF6F0),
      trim: const Color(0xFFFFE08A),
      hat: Hat.turban,
      hatColor: const Color(0xFF22407A),
      look: -.6,
      l: const Offset(-8, -50),
      r: const Offset(5, -50),
    );
  final mom = s.person(
    const Offset(534, 310),
    98,
    wear: Wear.aoDai,
    top: const Color(0xFFF2A93B),
    bottom: const Color(0xFFFFF6F0),
    trim: const Color(0xFFE5342C),
    hair: Hair.long,
    look: -.5,
    l: const Offset(-16, -52),
    r: const Offset(16, -52),
  );
  s.posy(Offset.lerp(mom.l, mom.r, .5)! + const Offset(0, 4), .8);
  _goat(s, const Offset(246, 316), .62, nod: .1);
  // múa lân mừng xuân
  placed(c, const Offset(214, 156), k: .96, () => paintLeapingLion(c));
  final boy = s.person(
    const Offset(730, 314),
    72,
    kid: true,
    top: const Color(0xFFE5342C),
    bottom: const Color(0xFF2B3554),
    trim: goldTone,
    look: -.5,
    l: const Offset(-22, -84),
    r: const Offset(22, -60),
  );
  _envelope(s, boy.l + const Offset(-2, -5), rot: -.2);
  // cánh hoa bay
  final rnd = math.Random(2027);
  for (var i = 0; i < 34; i++) {
    paintBloom(
      c,
      Offset(150 + rnd.nextDouble() * 660, 96 + rnd.nextDouble() * 200),
      2.6 + rnd.nextDouble() * 2,
      rnd.nextDouble() * 6,
      i.isEven ? Bloom.mai : Bloom.dao,
    );
  }
}
