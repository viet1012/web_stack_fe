import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/dash_theme.dart';
import '../theme/responsive.dart';
import 'holiday_props.dart';
import 'vn_holiday.dart';

export 'holiday_props.dart' show HolidayPropView, HolidaySidebarScene;

// ============================================================
// HEADER CHIP
// ============================================================

/// Chip lời chúc ngày lễ cạnh tiêu đề. Ngày thường → không chiếm chỗ.
///
/// Bấm chip để bật / tắt hiệu ứng (hạt rơi, dây trang trí); lựa chọn được
/// nhớ trên trình duyệt. Có vệt sáng lướt qua rất nhẹ mỗi ~7 s.
class HolidayBadge extends StatefulWidget {
  /// Màn rất hẹp: chỉ hiện icon.
  final bool compact;

  const HolidayBadge({super.key, this.compact = false});

  @override
  State<HolidayBadge> createState() => _HolidayBadgeState();
}

class _HolidayBadgeState extends State<HolidayBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  bool _hover = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncShine();
  }

  void _syncShine() {
    final run = HolidayController.holiday.value != null &&
        HolidayController.effects.value &&
        !MediaQuery.disableAnimationsOf(context);
    if (run && !_shine.isAnimating) {
      _shine.repeat();
    } else if (!run && _shine.isAnimating) {
      _shine
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        HolidayController.holiday,
        HolidayController.effects,
      ]),
      builder: (context, _) {
        final h = HolidayController.holiday.value;
        if (h == null) return const SizedBox.shrink();
        // Bật / tắt hiệu ứng → chạy / dừng vệt sáng (sau frame, không
        // đổi state giữa lúc build).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _syncShine();
        });
        final on = HolidayController.effects.value;
        final c = context.dash;
        final dark = context.isDark;
        final accent = dark ? Color.lerp(h.primary, Colors.white, .28)! : h.primary;
        final a = (on ? 1.0 : .55) * (_hover ? 1.35 : 1);

        final pill = AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 26,
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 7 : 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              colors: [
                h.primary.withValues(alpha: (dark ? .20 : .11) * a),
                h.secondary.withValues(alpha: (dark ? .14 : .13) * a),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: (dark ? .40 : .32) * a),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                h.icon,
                size: 13.5,
                color: on ? accent : c.muted,
              ),
              if (!widget.compact) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    h.chipLabel(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: displayText(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: on ? c.text : c.muted,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );

        return Tooltip(
          message:
              '${h.greeting}\n${on ? 'Bấm để tắt hiệu ứng trang trí' : 'Bấm để bật hiệu ứng trang trí'}',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: GestureDetector(
              onTap: HolidayController.toggleEffects,
              child: CustomPaint(
                foregroundPainter: _ShinePainter(_shine, on),
                child: pill,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Vệt sáng xiên lướt qua chip trong ~15% đầu chu kỳ, còn lại đứng yên.
class _ShinePainter extends CustomPainter {
  final Animation<double> t;
  final bool on;
  _ShinePainter(this.t, this.on) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    if (!on) return;
    final f = t.value / .15;
    if (f <= 0 || f >= 1) return;
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2));
    canvas.save();
    canvas.clipRRect(rr);
    final x = -30 + (size.width + 60) * Curves.easeInOut.transform(f);
    final band = Rect.fromLTWH(x - 18, 0, 36, size.height);
    canvas.drawRect(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, -.4),
          end: const Alignment(1, .4),
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: .45),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(band),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShinePainter old) => old.on != on || old.t != t;
}

// ============================================================
// LAYERS
// ============================================================

/// Bọc nội dung trang bằng 2 lớp trang trí ngày lễ:
/// - **Phía sau**: quầng màu ngày lễ rất nhạt ở mép trên + trăng rằm
///   (Trung thu) / pháo hoa (năm mới) → chỉ lộ ra ở khoảng trống, không đè
///   lên card.
/// - **Phía trước**: dây trang trí mảnh ở mép trên + hạt rơi thưa, mờ dần
///   khi xuống dưới → không cản việc đọc lưới card.
///
/// Không nhận thao tác chuột. Ngày thường / người dùng tắt hiệu ứng → chỉ
/// trả về [child]. Hệ điều hành bật "giảm chuyển động" → khung tĩnh.
class HolidayLayers extends StatelessWidget {
  final Widget child;

  /// Đặt vật đặc trưng (cây thông + ông già Noel, chậu mai…) ở góc phải
  /// dưới. Chỉ dùng ở màn hẹp (không có sidebar dọc) — sidebar rộng có
  /// [HolidaySidebarScene], sidebar thu gọn có `HolidayRailProp`.
  final bool cornerProp;

  const HolidayLayers({super.key, required this.child, this.cornerProp = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        HolidayController.holiday,
        HolidayController.effects,
      ]),
      child: child,
      builder: (context, child) {
        final h = HolidayController.holiday.value;
        if (h == null || !HolidayController.effects.value) return child!;
        return _HolidayStage(holiday: h, cornerProp: cornerProp, child: child!);
      },
    );
  }
}

class _HolidayStage extends StatefulWidget {
  final VnHoliday holiday;
  final bool cornerProp;
  final Widget child;
  const _HolidayStage({
    required this.holiday,
    required this.cornerProp,
    required this.child,
  });

  @override
  State<_HolidayStage> createState() => _HolidayStageState();
}

class _HolidayStageState extends State<_HolidayStage>
    with SingleTickerProviderStateMixin {
  /// 1 vòng lặp; mọi nhịp là số nguyên vòng / chu kỳ → lặp liền mạch.
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 30),
  );

  bool _live = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final live = !MediaQuery.disableAnimationsOf(context);
    _live = live;
    if (live) {
      if (!_ctrl.isAnimating) _ctrl.repeat();
    } else if (_ctrl.isAnimating || _ctrl.value != .37) {
      _ctrl
        ..stop()
        ..value = .37;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BackdropPainter(
                holiday: widget.holiday,
                progress: _ctrl,
                live: _live,
                dark: dark,
              ),
            ),
          ),
        ),
        widget.child,
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _FrontPainter(
                holiday: widget.holiday,
                progress: _ctrl,
                live: _live,
                dark: dark,
              ),
            ),
          ),
        ),
        if (widget.cornerProp)
          Positioned(
            right: 14,
            bottom: 8,
            child: HolidayPropView(
              holiday: widget.holiday,
              height: Bp.isTiny(context) ? 72 : 92,
            ),
          ),
      ],
    );
  }
}

// ============================================================
// helpers
// ============================================================

double _hash(int a, [int b = 0]) =>
    math.Random((a * 7919 + b * 104729 + 17) & 0x3FFFFFFF).nextDouble();

double _smooth(double e0, double e1, double x) {
  final k = ((x - e0) / (e1 - e0)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

Paint _blur(Color color, double sigma) => Paint()
  ..color = color
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

Path _starPath(Offset c, double outer, double inner, [double rot = 0]) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? outer : inner;
    final a = rot - math.pi / 2 + i * math.pi / 5;
    final pt = c + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

/// Giây "đồng hồ" cho hiệu ứng: thời gian thật khi chạy, giả lập khi tĩnh.
double _seconds(Animation<double> progress, bool live) =>
    live ? DateTime.now().millisecondsSinceEpoch / 1000.0 : progress.value * 30;

// ============================================================
// BACKDROP (sau nội dung)
// ============================================================

class _BackdropPainter extends CustomPainter {
  final VnHoliday holiday;
  final Animation<double> progress;
  final bool live;
  final bool dark;

  _BackdropPainter({
    required this.holiday,
    required this.progress,
    required this.live,
    required this.dark,
  }) : super(repaint: holiday == VnHoliday.midAutumn || holiday == VnHoliday.newYear ? progress : null);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _glow(canvas, size);
    final t = _seconds(progress, live);
    switch (holiday) {
      case VnHoliday.midAutumn:
        _moon(canvas, size, t);
      case VnHoliday.newYear:
        if (live) _fireworks(canvas, size, t);
      default:
        break;
    }
  }

  /// Quầng màu ngày lễ ở mép trên (2 vệt chéo, rất nhạt).
  void _glow(Canvas canvas, Size size) {
    final h = math.min(size.height, 340.0);
    final band = Rect.fromLTWH(0, 0, size.width, h);
    final k = dark ? 1.0 : .75;
    canvas.drawRect(
      band,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(.55, -1.25),
          radius: 1.1,
          colors: [
            holiday.primary.withValues(alpha: .10 * k),
            holiday.primary.withValues(alpha: 0),
          ],
        ).createShader(band),
    );
    canvas.drawRect(
      band,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.7, -1.3),
          radius: .9,
          colors: [
            holiday.secondary.withValues(alpha: .09 * k),
            holiday.secondary.withValues(alpha: 0),
          ],
        ).createShader(band),
    );
  }

  void _moon(Canvas c, Size size, double t) {
    final p = Offset(size.width - math.min(120.0, size.width * .18), 104);
    const r = 24.0;
    final a = dark ? 1.0 : .8;
    c.drawCircle(p, r * 2.6, _blur(const Color(0xFFFFE9A8).withValues(alpha: .16 * a), 28));
    c.drawCircle(p, r * 1.35, _blur(const Color(0xFFFFF3C4).withValues(alpha: .32 * a), 10));
    final disk = Rect.fromCircle(center: p, radius: r);
    c.drawCircle(
      p,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.25, -.3),
          colors: [
            const Color(0xFFFFFDF2).withValues(alpha: a),
            const Color(0xFFFFF4C2).withValues(alpha: a),
            const Color(0xFFF5D98A).withValues(alpha: a),
          ],
          stops: const [0, .6, 1],
        ).createShader(disk),
    );
    c.save();
    c.clipPath(Path()..addOval(disk));
    final crater = Paint()..color = const Color(0xFFC9A55A).withValues(alpha: .14);
    for (final (o, cr) in const [
      (Offset(8, -8), 4.5),
      (Offset(12, 6), 3.2),
      (Offset(-4, -12), 2.4),
      (Offset(2, 2), 2.0),
    ]) {
      c.drawCircle(p + o, cr, crater);
    }
    // bóng cây đa + chú Cuội (rất nhạt)
    final shade = Paint()..color = const Color(0xFF8C6B2E).withValues(alpha: .18);
    c.drawLine(p + const Offset(-8, 16), p + const Offset(-8, 5), shade..strokeWidth = 2);
    for (final (o, rr) in const [
      (Offset(-8, 2), 6.0),
      (Offset(-13, 5), 4.4),
      (Offset(-3, 5), 4.4),
      (Offset(-9, -2), 4.0),
    ]) {
      c.drawCircle(p + o, rr, shade);
    }
    c.restore();
    // mây mỏng trôi ngang
    final drift = ((t / 40) % 1.0) * (r * 6) - r * 3;
    for (final (dx, dy, w) in [(0.0, 9.0, 34.0), (14.0, 14.0, 22.0)]) {
      c.drawOval(
        Rect.fromCenter(center: p + Offset(drift + dx, dy), width: w, height: 5),
        _blur((dark ? Colors.white : const Color(0xFFCBD5E1)).withValues(alpha: .22), 2.5),
      );
    }
  }

  void _fireworks(Canvas c, Size size, double t) {
    const slot = 2.6; // giây / 1 quả
    const palette = [
      Color(0xFFFFD54F),
      Color(0xFFFF6E9C),
      Color(0xFF64FFDA),
      Color(0xFF82B1FF),
      Color(0xFFFFAB40),
    ];
    final now = (t / slot).floor();
    final k = dark ? 1.0 : .8;
    for (var s = now - 1; s <= now; s++) {
      if (_hash(s, 1) < .45) continue; // khoảng lặng ngẫu nhiên
      final f = (t - s * slot) / (slot * 1.6);
      if (f < 0 || f > 1) continue;
      final center = Offset(
        size.width * (.30 + .60 * _hash(s, 2)),
        40 + 140 * _hash(s, 3),
      );
      final color = palette[(_hash(s, 4) * palette.length).floor()];
      final radius = 20 + 16 * _hash(s, 5);
      final e = 1 - math.pow(1 - f, 3).toDouble();
      final alpha = math.pow(1 - f, 1.6).toDouble() * k;
      c.drawCircle(center, radius * e * .5, _blur(color.withValues(alpha: .10 * alpha), 10));
      const rays = 18;
      for (var i = 0; i < rays; i++) {
        final a = i * 2 * math.pi / rays + _hash(s, 6) * 2;
        final dir = Offset(math.cos(a), math.sin(a));
        final head = center + dir * radius * e + Offset(0, f * f * 10);
        final tail = center + dir * radius * e * .72 + Offset(0, f * f * 8);
        c.drawLine(
          tail,
          head,
          Paint()
            ..color = color.withValues(alpha: .55 * alpha)
            ..strokeWidth = 1.1
            ..strokeCap = StrokeCap.round,
        );
        c.drawCircle(head, 1.2, Paint()..color = Color.lerp(color, Colors.white, .5)!.withValues(alpha: alpha));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) =>
      old.holiday != holiday || old.live != live || old.dark != dark || old.progress != progress;
}

// ============================================================
// FRONT (hạt rơi + dây trang trí)
// ============================================================

class _Particle {
  final double x, phase, size, sway, rot;
  final int speed, swayFreq, spin, tone;

  const _Particle({
    required this.x,
    required this.phase,
    required this.size,
    required this.sway,
    required this.rot,
    required this.speed,
    required this.swayFreq,
    required this.spin,
    required this.tone,
  });

  static final List<_Particle> pool = () {
    final r = math.Random(20261225);
    return List.generate(
      90,
      (_) => _Particle(
        x: r.nextDouble(),
        phase: r.nextDouble(),
        size: r.nextDouble(),
        sway: .006 + r.nextDouble() * .018,
        rot: r.nextDouble() * math.pi * 2,
        speed: 1 + r.nextInt(2),
        swayFreq: 2 + r.nextInt(3),
        spin: (r.nextBool() ? 1 : -1) * (1 + r.nextInt(2)),
        tone: r.nextInt(1000),
      ),
    );
  }();
}

class _FrontPainter extends CustomPainter {
  final VnHoliday holiday;
  final Animation<double> progress;
  final bool live;
  final bool dark;

  _FrontPainter({
    required this.holiday,
    required this.progress,
    required this.live,
    required this.dark,
  }) : super(repaint: progress);

  static const _confetti = [
    Color(0xFFFFC940),
    Color(0xFF38BDF8),
    Color(0xFFF26D6D),
    Color(0xFF3FB68B),
    Color(0xFFA78BFA),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final v = progress.value;
    _particles(canvas, size, v);
    switch (holiday.garland) {
      case HolidayGarland.bulbs:
        _bulbs(canvas, size, v);
      case HolidayGarland.lanterns:
        _lanternString(canvas, size, v);
      case HolidayGarland.flags:
        _flagString(canvas, size, v);
      case HolidayGarland.none:
        break;
    }
  }

  // ------------------------------------------------------------ particles

  /// Mỗi khung 40 s bốc ngẫu nhiên 1 mức: lác đác / vừa / dày → có nhịp,
  /// không đều đều như máy.
  static const double _slotSeconds = 40;

  static double _slotLevel(int slot, int salt) {
    final r = _hash(slot, 5 + salt * 31);
    if (r < .35) return .35;
    if (r < .80) return .65;
    return 1;
  }

  static double _intensityAt(double t, int salt) {
    final x = t / _slotSeconds;
    final slot = x.floor();
    final k = _smooth(.75, 1, x - slot);
    final a = _slotLevel(slot, salt), b = _slotLevel(slot + 1, salt);
    return a + (b - a) * k;
  }

  void _particles(Canvas canvas, Size size, double v) {
    final kind = holiday.particles;
    final rising = kind == HolidayParticles.lanterns;
    final density = switch (kind) {
      HolidayParticles.snow => 11000.0,
      HolidayParticles.lanterns => 34000.0,
      _ => 17000.0,
    };
    final count = (size.width * size.height / density).clamp(10, _Particle.pool.length).round();
    final t = _seconds(progress, live);
    final loop = t / 30;

    for (var i = 0; i < count; i++) {
      final p = _Particle.pool[i];
      final fall = 34.0 / p.speed; // giây / 1 lần đi hết chiều cao
      final cyc = t / fall + p.phase;
      final round = cyc.floor();
      final travel = cyc - round;

      final spawn = (round - p.phase) * fall;
      final intensity = live ? _intensityAt(spawn, kind.index) : .6;
      if (_hash(i, round) >= intensity) continue;

      final x0 = _hash(i * 3 + 1, round);
      final sway = math.sin(2 * math.pi * (loop * p.swayFreq + p.phase)) * p.sway;
      final xN = x0 + sway + travel * .04;
      final yN = rising ? 1.05 - travel * 1.1 : -.05 + travel * 1.1;
      if (yN < -.05 || yN > 1.05) continue;

      // Mờ dần khi xuống dưới: rõ nhất ở dải tiêu đề, tan hẳn quá ~80%
      // chiều cao → lưới card gần như không bị che.
      final depth = 1 - _smooth(.18, .82, yN);
      final edge = math.min(1.0, math.min(travel, 1 - travel) * 8);
      final fade = depth * edge;
      if (fade <= .02) continue;

      final c = Offset(xN * size.width, yN * size.height);
      final angle = p.rot + 2 * math.pi * loop * p.spin;

      switch (kind) {
        case HolidayParticles.snow:
          _snow(canvas, c, p, fade);
        case HolidayParticles.blossoms:
          _blossom(canvas, c, p, angle, fade);
        case HolidayParticles.confetti:
          _confettiPiece(canvas, c, p, angle, fade, _confetti[p.tone % _confetti.length]);
        case HolidayParticles.lanterns:
          _floatingLantern(canvas, c, p, loop, fade);
        case HolidayParticles.stars:
          if (p.tone % 3 == 0) {
            canvas.drawPath(
              _starPath(c, 3 + p.size * 3, (3 + p.size * 3) * .45, angle),
              Paint()..color = const Color(0xFFFFC400).withValues(alpha: .9 * fade),
            );
          } else {
            _confettiPiece(canvas, c, p, angle, fade * .75, const Color(0xFFE53935));
          }
        case HolidayParticles.petals:
          _petal(canvas, c, p, angle, fade);
      }
    }
  }

  void _snow(Canvas canvas, Offset c, _Particle p, double fade) {
    // Light: tuyết xanh xám nhạt (trắng thuần sẽ biến mất trên nền sáng).
    final base = dark ? Colors.white : const Color(0xFF9FB6CF);
    final r = 1.1 + p.size * 2.2;
    final a = (dark ? .40 + p.size * .45 : .45 + p.size * .40) * fade;
    if (p.tone % 6 == 0) {
      final paint = Paint()
        ..color = base.withValues(alpha: a)
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round;
      final len = r * 2.2;
      for (var k = 0; k < 3; k++) {
        final ang = p.rot + k * math.pi / 3;
        final d = Offset(math.cos(ang), math.sin(ang)) * len;
        canvas.drawLine(c - d, c + d, paint);
      }
      return;
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = base.withValues(alpha: a)
        ..maskFilter = p.size > .6 ? const MaskFilter.blur(BlurStyle.normal, 1.1) : null,
    );
  }

  void _blossom(Canvas canvas, Offset c, _Particle p, double angle, double fade) {
    final mai = p.tone % 5 < 3; // 60% mai vàng, 40% đào hồng
    final petal = mai ? const Color(0xFFFFCA28) : const Color(0xFFF48FB1);
    final heart = mai ? const Color(0xFFE65100) : const Color(0xFFD81B60);
    final r = 2.8 + p.size * 2.6;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final paint = Paint()..color = petal.withValues(alpha: .88 * fade);
    for (var k = 0; k < 5; k++) {
      final a = k * 2 * math.pi / 5;
      canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * r * .55, r * .5, paint);
    }
    canvas.drawCircle(Offset.zero, r * .26, Paint()..color = heart.withValues(alpha: fade));
    canvas.restore();
  }

  void _confettiPiece(Canvas canvas, Offset c, _Particle p, double angle, double fade, Color color) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.scale(1, math.cos(angle * 1.7).abs() * .8 + .2); // lật 3D
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 2.6 + p.size * 2, height: 5.5 + p.size * 3.5),
        const Radius.circular(.8),
      ),
      Paint()..color = color.withValues(alpha: .8 * fade),
    );
    canvas.restore();
  }

  void _petal(Canvas canvas, Offset c, _Particle p, double angle, double fade) {
    final color = p.tone.isEven ? const Color(0xFFF48FB1) : const Color(0xFFF8BBD0);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.scale(1, math.cos(angle * 1.3).abs() * .6 + .4);
    final w = 4.5 + p.size * 3.5;
    final petal = Path()
      ..moveTo(0, -w * .75)
      ..quadraticBezierTo(w * .6, -w * .2, 0, w * .75)
      ..quadraticBezierTo(-w * .6, -w * .2, 0, -w * .75)
      ..close();
    canvas.drawPath(petal, Paint()..color = color.withValues(alpha: .88 * fade));
    canvas.restore();
  }

  void _floatingLantern(Canvas canvas, Offset c, _Particle p, double v, double fade) {
    final w = 6 + p.size * 5;
    final flicker = .75 + .25 * math.sin(2 * math.pi * (v * 9 + p.phase));
    canvas.drawCircle(c, w * 1.4, _blur(const Color(0xFFFFB300).withValues(alpha: .28 * fade * flicker), w * .8));
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: w, height: w * 1.25),
      Radius.circular(w * .35),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: fade),
            const Color(0xFFFF8F00).withValues(alpha: fade),
            const Color(0xFFD84315).withValues(alpha: fade),
          ],
          stops: const [0, .5, 1],
        ).createShader(body.outerRect),
    );
  }

  // ------------------------------------------------------------ garlands
  //
  // Tất cả nằm gọn trong ~16 px mép trên (khoảng đệm trên của header) →
  // không đè lên tiêu đề / nút.

  Color get _wireColor =>
      dark ? Colors.white.withValues(alpha: .22) : const Color(0xFF64748B).withValues(alpha: .35);

  static Offset _sagAt(double x0, double x1, double y, double sag, double t) =>
      Offset(x0 + (x1 - x0) * t, y + sag * 4 * t * (1 - t));

  void _wire(Canvas canvas, double x0, double x1, double y, double sag) {
    canvas.drawPath(
      Path()
        ..moveTo(x0, y)
        ..quadraticBezierTo((x0 + x1) / 2, y + sag * 2, x1, y),
      Paint()
        ..color = _wireColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9,
    );
  }

  /// Dãy bóng đèn mini, chớp tắt xen kẽ nhẹ nhàng (~2 s / nhịp).
  void _bulbs(Canvas canvas, Size size, double v) {
    const colors = [Color(0xFFFF5252), Color(0xFF69F0AE), Color(0xFFFFD740), Color(0xFF40C4FF)];
    final wave = math.sin(2 * math.pi * v * 15);
    const spanW = 150.0, sag = 5.0;
    final spans = (size.width / spanW).ceil();
    final w = size.width / spans;
    var idx = 0;
    for (var s = 0; s < spans; s++) {
      final x0 = s * w, x1 = x0 + w;
      _wire(canvas, x0, x1, -1, sag);
      const n = 5;
      for (var k = 1; k <= n; k++) {
        final at = _sagAt(x0, x1, -1, sag, k / (n + 1));
        final color = colors[idx % colors.length];
        final on = (.5 + (idx.isEven ? wave : -wave) * 1.6).clamp(0.0, 1.0);
        final bulb = at + const Offset(0, 4.5);
        if (on > 0) {
          canvas.drawCircle(bulb, 6, _blur(color.withValues(alpha: (dark ? .55 : .40) * on), 4.5));
        }
        canvas.drawRect(
          Rect.fromCenter(center: at + const Offset(0, 1.2), width: 2.6, height: 2.2),
          Paint()..color = dark ? const Color(0xFF78909C) : const Color(0xFF546E7A),
        );
        final body = Color.lerp(
          Color.lerp(color, dark ? Colors.black : Colors.white, dark ? .5 : .35)!,
          Color.lerp(color, Colors.white, .25)!,
          on,
        )!;
        canvas.drawOval(Rect.fromCenter(center: bulb, width: 4.4, height: 6), Paint()..color = body);
        idx++;
      }
    }
  }

  /// Dãy lồng đèn mini treo đung đưa (Tết: đỏ – vàng; Trung thu: cam).
  void _lanternString(Canvas canvas, Size size, double v) {
    final isTet = holiday == VnHoliday.tet;
    const spanW = 190.0, sag = 5.0;
    final spans = (size.width / spanW).ceil();
    final w = size.width / spans;
    var idx = 0;
    for (var s = 0; s < spans; s++) {
      final x0 = s * w, x1 = x0 + w;
      _wire(canvas, x0, x1, -1, sag);
      const n = 4;
      for (var k = 1; k <= n; k++) {
        final at = _sagAt(x0, x1, -1, sag, k / (n + 1));
        final swing = math.sin(2 * math.pi * (v * 3 + idx * .19)) * .10;
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(swing);
        canvas.drawLine(
          Offset.zero,
          const Offset(0, 2.5),
          Paint()
            ..color = const Color(0xFFFFC940)
            ..strokeWidth = .8,
        );
        final gold = isTet && idx % 3 == 1;
        _miniLantern(canvas, const Offset(0, 2.5), isTet, gold);
        canvas.restore();
        idx++;
      }
    }
  }

  void _miniLantern(Canvas canvas, Offset top, bool isTet, bool gold) {
    const w = 8.0, h = 8.5;
    final body = Rect.fromLTWH(top.dx - w / 2, top.dy + 1.2, w, h);
    canvas.drawOval(body.inflate(3), _blur(const Color(0xFFFF7043).withValues(alpha: dark ? .30 : .18), 3.5));
    final colors = gold
        ? const [Color(0xFFFFF3C4), Color(0xFFFFC940), Color(0xFFC88A00)]
        : isTet
            ? const [Color(0xFFFF8A80), Color(0xFFE53935), Color(0xFF8E0000)]
            : const [Color(0xFFFFF59D), Color(0xFFFF8F00), Color(0xFFBF360C)];
    canvas.drawOval(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.2, -.2),
          colors: colors,
          stops: const [0, .55, 1],
        ).createShader(body),
    );
    final cap = Paint()..color = const Color(0xFFFFC940);
    canvas.drawRect(Rect.fromCenter(center: Offset(top.dx, body.top + .4), width: w * .5, height: 1.4), cap);
    canvas.drawRect(Rect.fromCenter(center: Offset(top.dx, body.bottom - .4), width: w * .5, height: 1.4), cap);
    canvas.drawLine(
      Offset(top.dx, body.bottom),
      Offset(top.dx, body.bottom + 3.5),
      Paint()
        ..color = gold ? const Color(0xFFE53935) : const Color(0xFFFFC940)
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Dây cờ đuôi nheo đỏ – vàng (cờ đỏ có sao vàng), phấp phới nhẹ.
  void _flagString(Canvas canvas, Size size, double v) {
    const spanW = 200.0, sag = 4.0;
    final spans = (size.width / spanW).ceil();
    final w = size.width / spans;
    var idx = 0;
    for (var s = 0; s < spans; s++) {
      final x0 = s * w, x1 = x0 + w;
      _wire(canvas, x0, x1, -1, sag);
      const n = 10;
      for (var k = 1; k <= n; k++) {
        final at = _sagAt(x0, x1, -1, sag, k / (n + 1));
        final flutter = math.sin(2 * math.pi * (v * 6 + idx * .21)) * 1.2;
        final red = idx.isEven;
        final flag = Path()
          ..moveTo(at.dx - 4.5, at.dy)
          ..lineTo(at.dx + 4.5, at.dy)
          ..lineTo(at.dx + flutter, at.dy + 11)
          ..close();
        canvas.drawPath(
          flag,
          Paint()..color = (red ? const Color(0xFFDA251D) : const Color(0xFFFFC400)).withValues(alpha: .92),
        );
        if (red) {
          canvas.drawPath(
            _starPath(at + Offset(flutter * .3, 3.6), 1.9, .85),
            Paint()..color = const Color(0xFFFFEB3B),
          );
        }
        idx++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FrontPainter old) =>
      old.holiday != holiday || old.progress != progress || old.live != live || old.dark != dark;
}
