import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../calendar/work_calendar.dart';
import '../theme/dash_theme.dart';
import '../widgets/work_calendar_panel.dart'
    show showWorkYearDialog, workCalendarTooltip;
import 'holiday_art.dart';
import 'holiday_clock.dart';
import 'holiday_kit.dart';
import 'holiday_quality.dart';
import 'vn_holiday.dart';

/// Vật đặc trưng ngày lễ (vẽ tay bằng Canvas, không cần asset):
/// - Noel: cây thông (đèn nhấp nháy, ngôi sao) + hộp quà + **ông già Noel**
///   vẫy tay
/// - Tết: chậu mai vàng sứ xanh trắng treo lì xì + bánh chưng + **bình đào**
/// - Múa lân, phố hội, làng quê: xem các file `kit_*.dart`
/// - Bình minh: kadomatsu trước mặt trời đỏ, thẻ gỗ ema ghi năm +
///   **daruma** lắc lư
/// - Trung thu: bánh trung thu + ấm trà + **đèn ông sao**
/// - Lễ quốc gia: cột cờ tung bay + chậu sen
/// - 8/3, 20/10: bình hoa hồng + hộp quà
/// - Tết dương lịch: chùm bóng bay + số năm mạ vàng

// ============================================================
// WIDGETS
// ============================================================

/// Bạn đồng hành đứng cạnh vật chính (null = không có); width theo thiết kế
/// cao 120.
({double width, CustomPainter Function(Animation<double>) painter})?
_companionOf(HolidayTheme t) => switch (t) {
  HolidayTheme.japan => (width: 60, painter: _DarumaPainter.new),
  HolidayTheme.maiDao => (width: 76, painter: _PeachVasePainter.new),
  HolidayTheme.midAutumn => (width: 64, painter: _StarLanternPainter.new),
  HolidayTheme.christmas => (width: 80, painter: _SantaPainter.new),
  HolidayTheme(:final kit?) => (
    width: kit.companionWidth,
    painter: (p) => _KitCompanionPainter(kit, p),
  ),
  _ => null,
};

class _KitCompanionPainter extends CustomPainter {
  final HolidayKit kit;
  final Animation<double> progress;
  _KitCompanionPainter(this.kit, this.progress) : super(repaint: progress);

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final k = size.height / 120;
    c.save();
    c.scale(k);
    kit.companion(c, progress.value, k);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _KitCompanionPainter old) =>
      old.kit != kit || old.progress != progress;
}

/// Nhịp chuyển động của vật trang trí (12 s / vòng, ~15 khung/giây). Đứng yên
/// khi hệ điều hành bật "giảm chuyển động", máy quá chậm hoặc có dialog che.
Animation<double> _propProgress(BuildContext context) {
  const loop = HolidayLoop(12);
  if (Motion.reduced(context) || HolidayQuality.still) {
    return const AlwaysStoppedAnimation(.2);
  }
  return ModalRoute.isCurrentOf(context) ?? true
      ? loop
      : AlwaysStoppedAnimation(loop.value);
}

/// Vật chính + bạn đồng hành, cao [height], chuyển động nhẹ.
class HolidayPropView extends StatelessWidget {
  final HolidayTheme theme;
  final double height;

  const HolidayPropView({super.key, required this.theme, required this.height});

  @override
  Widget build(BuildContext context) {
    final companion = _companionOf(theme);
    final progress = _propProgress(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox.square(
              dimension: height,
              child: CustomPaint(
                painter: HolidayPropPainter(theme: theme, progress: progress),
              ),
            ),
            if (companion != null)
              SizedBox(
                width: height * companion.width / 120,
                height: height,
                child: CustomPaint(painter: companion.painter(progress)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vùng bấm mở lịch làm việc cả năm: rê chuột / focus → phóng nhẹ, nhấn → lún
/// xuống. [builder] nhận `hot` = đang rê chuột hoặc focus bằng bàn phím.
class _CalendarTap extends StatefulWidget {
  final String message;
  final double hoverScale;
  final Widget Function(BuildContext context, bool hot) builder;

  const _CalendarTap({
    required this.message,
    required this.hoverScale,
    required this.builder,
  });

  @override
  State<_CalendarTap> createState() => _CalendarTapState();
}

class _CalendarTapState extends State<_CalendarTap> {
  bool _hover = false;
  bool _focus = false;
  bool _down = false;

  void _open() => showWorkYearDialog(context);

  @override
  Widget build(BuildContext context) {
    final hot = _hover || _focus;
    return Tooltip(
      message: widget.message,
      preferBelow: false,
      child: Semantics(
        button: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (v) => setState(() => _hover = v),
          onShowFocusHighlight: (v) => setState(() => _focus = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _open(),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _open,
            onTapDown: (_) => setState(() => _down = true),
            onTapUp: (_) => setState(() => _down = false),
            onTapCancel: () => setState(() => _down = false),
            child: AnimatedScale(
              duration: Motion.of(context, Motion.fast),
              curve: Motion.curve,
              scale: _down ? .97 : (hot ? widget.hoverScale : 1),
              child: widget.builder(context, hot),
            ),
          ),
        ),
      ),
    );
  }
}

/// Thẻ "khung cảnh ngày lễ" ở cuối sidebar (khoảng trống dưới danh sách
/// phòng ban): tên lễ + lời chúc + vật đặc trưng. Bấm → lịch làm việc cả năm.
/// Màn thấp (< 700 px), ngày thường hoặc đã tắt hiệu ứng → ẩn.
class HolidaySidebarScene extends StatelessWidget {
  const HolidaySidebarScene({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: HolidayController.changes,
      builder: (context, _) {
        final h = HolidayController.activeScene;
        if (h == null || MediaQuery.sizeOf(context).height < 700) {
          return const SizedBox.shrink();
        }
        final c = context.dash;
        final dark = context.isDark;
        final accent = h.theme.accent(dark);
        final now = DateTime.now();
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: _CalendarTap(
            message: workCalendarTooltip(now),
            hoverScale: 1.02,
            builder: (context, hot) => AnimatedContainer(
              duration: Motion.of(context, Motion.fast),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    h.theme.primary.withValues(
                      alpha: (dark ? .14 : .07) * (hot ? 1.8 : 1),
                    ),
                    h.theme.secondary.withValues(alpha: hot ? .18 : .10),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(
                    alpha: hot ? .75 : (dark ? .28 : .20),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Row(
                      children: [
                        Icon(h.theme.icon, size: 13.5, color: accent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            h.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: displayText(
                              size: 13,
                              weight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 3, 12, 0),
                    child: Text(
                      h.greeting,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.muted,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 2),
                    child: Center(
                      child: AnimatedScale(
                        duration: Motion.of(context),
                        curve: Motion.curve,
                        alignment: Alignment.bottomCenter,
                        scale: hot ? 1.06 : 1,
                        child: HolidayPropView(theme: h.theme, height: 112),
                      ),
                    ),
                  ),
                  // Dòng gợi ý luôn hiện → màn cảm ứng cũng biết là bấm được.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 9),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.calendarDays,
                          size: 13,
                          color: hot ? c.text : c.muted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Xem lịch ${WorkCalendar.yearFor(now).year}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: hot ? c.text : c.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        AnimatedSlide(
                          duration: Motion.of(context, Motion.fast),
                          curve: Motion.curve,
                          offset: Offset(hot ? .25 : 0, 0),
                          child: Icon(
                            LucideIcons.chevronRight,
                            size: 14,
                            color: hot ? c.text : c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Vật trang trí mini cho sidebar **thu gọn** (rail 64px): ô bo tròn nền
/// ám màu ngày lễ, vật chính và bạn đồng hành (ông già Noel, đèn ông sao)
/// thay nhau hiện, chuyển mờ nhẹ mỗi 6 s. Tooltip = tên lễ + lời chúc.
/// Bấm → lịch làm việc cả năm.
/// Màn thấp (< 600 px), ngày thường hoặc đã tắt hiệu ứng → ẩn.
class HolidayRailProp extends StatelessWidget {
  const HolidayRailProp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: HolidayController.changes,
      builder: (context, _) {
        final h = HolidayController.activeScene;
        if (h == null || MediaQuery.sizeOf(context).height < 600) {
          return const SizedBox.shrink();
        }
        final dark = context.isDark;
        final accent = h.theme.accent(dark);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _CalendarTap(
            message:
                '${h.label}\n${h.greeting}\n'
                '${workCalendarTooltip(DateTime.now())}',
            hoverScale: 1.08,
            builder: (context, hot) => AnimatedContainer(
              duration: Motion.of(context, Motion.fast),
              width: 48,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    h.theme.primary.withValues(alpha: dark ? .12 : .06),
                    h.theme.secondary.withValues(alpha: dark ? .12 : .12),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(
                    alpha: hot ? .75 : (dark ? .26 : .18),
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(3, 4, 3, 2),
              child: _RailProp(theme: h.theme),
            ),
          ),
        );
      },
    );
  }
}

class _RailProp extends StatelessWidget {
  final HolidayTheme theme;
  const _RailProp({required this.theme});

  @override
  Widget build(BuildContext context) {
    final companion = _companionOf(theme);
    final progress = _propProgress(context);
    final main = CustomPaint(
      size: Size.infinite,
      painter: HolidayPropPainter(theme: theme, progress: progress),
    );
    if (companion == null) {
      return IgnorePointer(child: RepaintBoundary(child: main));
    }

    final buddy = LayoutBuilder(
      builder: (context, cons) {
        final h = cons.maxHeight;
        return Center(
          child: SizedBox(
            width: h * companion.width / 120,
            height: h,
            child: CustomPaint(painter: companion.painter(progress)),
          ),
        );
      },
    );

    // Nửa đầu vòng 12 s: vật chính; nửa sau: bạn đồng hành; chuyển mờ 0,6 s.
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, _) {
            final v = progress.value;
            final f = _smoothStep(.45, .5, v) - _smoothStep(.95, 1, v);
            return Stack(
              fit: StackFit.expand,
              children: [
                Opacity(opacity: 1 - f, child: main),
                Opacity(opacity: f, child: buddy),
              ],
            );
          },
        ),
      ),
    );
  }
}

double _smoothStep(double e0, double e1, double x) {
  final k = ((x - e0) / (e1 - e0)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

// ============================================================
// ÔNG GIÀ NOEL (thiết kế 80 x 120, mặt đất y = 118)
// ============================================================

class _SantaPainter extends CustomPainter {
  final Animation<double> progress;
  _SantaPainter(this.progress) : super(repaint: progress);

  static const _red = [Color(0xFFFF6B66), Color(0xFFD32F2F), Color(0xFF8E0000)];
  static const _fur = Color(0xFFFAFAFA);
  static const _furShade = Color(0xFFDDE3E8);

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    c.save();
    c.scale(size.height / 120);
    final v = progress.value;
    final bob = math.sin(2 * math.pi * v * 6) * .8; // nhún nhẹ 2 s / nhịp

    // bóng + chân + ủng (đứng yên trên mặt đất)
    c.drawOval(
      Rect.fromCenter(center: const Offset(40, 117.5), width: 46, height: 6),
      _blur(Colors.black.withValues(alpha: .30), 2.5),
    );
    final leg = Paint()..color = const Color(0xFFB71C1C);
    c.drawRect(const Rect.fromLTRB(29, 97, 37, 112), leg);
    c.drawRect(const Rect.fromLTRB(43, 97, 51, 112), leg);
    final boot = Paint()..color = const Color(0xFF1F1F1F);
    c.drawRRect(
      RRect.fromLTRBR(25, 109, 38, 118, const Radius.circular(3)),
      boot,
    );
    c.drawRRect(
      RRect.fromLTRBR(42, 109, 55, 118, const Radius.circular(3)),
      boot,
    );
    final shine = Paint()..color = Colors.white.withValues(alpha: .25);
    c.drawRect(const Rect.fromLTRB(27, 111, 31, 112), shine);
    c.drawRect(const Rect.fromLTRB(44, 111, 48, 112), shine);

    c.translate(0, bob);

    // tay trái buông (sau thân)
    _arm(c, const Offset(22, 72), const Offset(13, 92));

    // thân áo
    const body = Rect.fromLTRB(17, 63, 63, 103);
    c.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(20)),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.4),
          colors: _red,
          stops: [0, .55, 1],
        ).createShader(body),
    );
    // viền lông: giữa áo + gấu áo
    c.drawRRect(
      RRect.fromLTRBR(37, 66, 43, 97, const Radius.circular(2)),
      Paint()..color = _fur,
    );
    c.drawRRect(
      RRect.fromLTRBR(16, 95, 64, 104, const Radius.circular(4.5)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_fur, _furShade],
        ).createShader(const Rect.fromLTRB(16, 95, 64, 104)),
    );
    // thắt lưng + khoá vàng
    c.drawRect(
      const Rect.fromLTRB(18, 83, 62, 89.5),
      Paint()..color = const Color(0xFF1F1F1F),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(40, 86.2), width: 10, height: 8),
        const Radius.circular(1.2),
      ),
      Paint()
        ..color = const Color(0xFFFFC940)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // tay phải vẫy chào (~1 lần / giây)
    final a = .55 + .32 * math.sin(2 * math.pi * v * 12);
    const shoulder = Offset(58, 71);
    final hand = shoulder + Offset(math.sin(a), -math.cos(a)) * 19;
    _arm(c, shoulder, hand);

    // đầu
    const face = Offset(40, 50);
    c.drawCircle(
      face,
      11,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.3, -.3),
          colors: [Color(0xFFFFE3CC), Color(0xFFF7C29C)],
        ).createShader(Rect.fromCircle(center: face, radius: 11)),
    );
    final cheek = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: .45);
    c.drawCircle(const Offset(32.5, 53), 2.6, cheek);
    c.drawCircle(const Offset(47.5, 53), 2.6, cheek);
    // mắt (chớp mắt thỉnh thoảng)
    final blink = (v * 5) % 1.0 > .965;
    final eye = Paint()
      ..color = const Color(0xFF3E2723)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final x in [35.5, 44.5]) {
      if (blink) {
        c.drawLine(Offset(x - 1.5, 49.5), Offset(x + 1.5, 49.5), eye);
      } else {
        c.drawCircle(Offset(x, 49.3), 1.4, eye);
        c.drawCircle(Offset(x + .5, 48.8), .45, Paint()..color = Colors.white);
      }
    }

    // râu trắng bồng bềnh
    final beard = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.2, -.5),
        colors: [_fur, _furShade],
      ).createShader(const Rect.fromLTRB(24, 52, 56, 78));
    for (final (o, r) in const [
      (Offset(40, 62), 10.5),
      (Offset(31, 58), 6.5),
      (Offset(49, 58), 6.5),
      (Offset(34, 67), 7.0),
      (Offset(46, 67), 7.0),
      (Offset(40, 71), 6.5),
    ]) {
      c.drawCircle(o, r, beard);
    }
    // ria mép + mũi + miệng cười
    c.drawPath(
      Path()
        ..moveTo(40, 61.4)
        ..quadraticBezierTo(43, 63.6, 45.5, 61.6),
      Paint()
        ..color = const Color(0xFFB0413E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round,
    );
    for (final dir in [-1.0, 1.0]) {
      c.save();
      c.translate(40 + dir * 4.2, 57.6);
      c.rotate(dir * .18);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 9, height: 4.6),
        Paint()..color = _fur,
      );
      c.restore();
    }
    c.drawCircle(
      const Offset(40, 55),
      2.5,
      Paint()..color = const Color(0xFFF28B82),
    );
    // lông mày
    for (final x in [35.5, 44.5]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 45.6), width: 5, height: 2),
        Paint()..color = _fur,
      );
    }

    // mũ đỏ chóp rủ sang phải + quả bông
    final hat = Path()
      ..moveTo(28, 43)
      ..cubicTo(28, 29, 40, 21, 52, 25)
      ..quadraticBezierTo(61, 28, 64, 38)
      ..quadraticBezierTo(57, 32, 52.5, 36)
      ..lineTo(52.5, 43)
      ..close();
    c.drawPath(
      hat,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _red,
          stops: [0, .5, 1],
        ).createShader(hat.getBounds()),
    );
    c.drawRRect(
      RRect.fromLTRBR(26, 39.5, 54, 46.5, const Radius.circular(3.5)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_fur, _furShade],
        ).createShader(const Rect.fromLTRB(26, 39.5, 54, 46.5)),
    );
    final pom = Offset(64, 39 + math.sin(2 * math.pi * v * 6) * .6);
    c.drawCircle(
      pom,
      4.3,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.4, -.4),
          colors: [Colors.white, _furShade],
        ).createShader(Rect.fromCircle(center: pom, radius: 4.3)),
    );
    c.restore();
  }

  void _arm(Canvas c, Offset from, Offset to) {
    c.drawLine(
      from,
      to,
      Paint()
        ..color = const Color(0xFFC62828)
        ..strokeWidth = 8.5
        ..strokeCap = StrokeCap.round,
    );
    final dir = to - from;
    final cuff = from + dir * .82;
    c.drawCircle(cuff, 4.6, Paint()..color = _fur);
    c.drawCircle(
      to + dir / dir.distance * 2.5,
      3.9,
      Paint()..color = const Color(0xFF1F1F1F),
    );
  }

  @override
  bool shouldRepaint(covariant _SantaPainter old) => old.progress != progress;
}

// ============================================================
// ĐÈN ÔNG SAO (thiết kế 64 x 120, mặt đất y = 118)
// ============================================================

class _StarLanternPainter extends CustomPainter {
  final Animation<double> progress;
  _StarLanternPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    c.save();
    c.scale(size.height / 120);
    final v = progress.value;

    c.drawOval(
      Rect.fromCenter(center: const Offset(16, 117.5), width: 18, height: 4),
      _blur(Colors.black.withValues(alpha: .28), 2),
    );
    // cán tre
    c.drawLine(
      const Offset(14, 117),
      const Offset(30, 52),
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    const center = Offset(34, 40);
    final sway = math.sin(2 * math.pi * v * 2) * .06;
    final flicker = .8 + .2 * math.sin(2 * math.pi * (v * 17));
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(sway);

    // quầng sáng ấm
    c.drawCircle(
      Offset.zero,
      30,
      _blur(const Color(0xFFFFB74D).withValues(alpha: .28 * flicker), 14),
    );

    const outer = 23.0, inner = 10.0;
    final star = _starPath(Offset.zero, outer, inner);
    c.drawPath(
      star,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(
              const Color(0xFFFFF59D),
              const Color(0xFFFFCC80),
              1 - flicker,
            )!,
            const Color(0xFFFF5252),
            const Color(0xFFB71C1C),
          ],
          stops: const [0, .45, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: outer)),
    );
    // khung tre + nan
    final frame = Paint()
      ..color = const Color(0xFFFFC940)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(star, frame);
    final rib = Paint()
      ..color = const Color(0xFFFFC940).withValues(alpha: .55)
      ..strokeWidth = .7;
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      c.drawLine(Offset.zero, Offset(math.cos(a), math.sin(a)) * outer, rib);
    }
    c.drawCircle(
      Offset.zero,
      4.5,
      _blur(const Color(0xFFFFF8E1).withValues(alpha: .8 * flicker), 3),
    );

    // tua giấy ở 2 cánh dưới
    final tassel = Paint()
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    for (final i in [2, 3]) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final tip = Offset(math.cos(a), math.sin(a)) * outer;
      for (var k = -1; k <= 1; k++) {
        final w = math.sin(2 * math.pi * (v * 4 + i * .3 + k * .15)) * 1.6;
        tassel.color = k == 0
            ? const Color(0xFFFFC940)
            : const Color(0xFFFF7043);
        c.drawLine(tip, tip + Offset(k * 1.6 + w, 11 + k.abs() * -1.5), tassel);
      }
    }
    c.restore();
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _StarLanternPainter old) =>
      old.progress != progress;
}

// ============================================================
// BÌNH ĐÀO (thiết kế 76 x 120, mặt đất y = 118)
// ============================================================

class _PeachVasePainter extends CustomPainter {
  final Animation<double> progress;
  _PeachVasePainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final k = size.height / 120;
    c.save();
    c.scale(k);
    // cành đung đưa quanh miệng bình
    c.save();
    c.translate(38, 88);
    c.rotate(math.sin(2 * math.pi * progress.value * 2) * .018);
    c.translate(-38, -88);
    stampProp(c, 'dao.branch', 76, k, _branch);
    c.restore();
    c.translate(7, 0);
    stampProp(c, 'dao.vase', 64, k, _vase);
    c.restore();
  }

  static void _branch(Canvas c) {
    for (final (angle, len, seed) in const [
      (-1.88, 58.0, 5),
      (-1.24, 56.0, 12),
      (-1.55, 74.0, 3),
    ]) {
      paintBranch(
        c,
        from: const Offset(38, 90),
        angle: angle,
        length: len,
        width: 2.6,
        seed: seed,
        bloom: Bloom.dao,
        bloomSize: 4.2,
      );
    }
  }

  static void _vase(Canvas c) {
    c.drawOval(
      Rect.fromCenter(center: const Offset(31, 117.5), width: 38, height: 5),
      _blur(Colors.black.withValues(alpha: .35), 2.2),
    );
    final body = Path()
      ..moveTo(25.5, 84)
      ..lineTo(36.5, 84)
      ..cubicTo(35.5, 91, 46, 94, 45, 104)
      ..cubicTo(44.5, 111, 40, 114, 39, 117.5)
      ..lineTo(23, 117.5)
      ..cubicTo(22, 114, 17.5, 111, 17, 104)
      ..cubicTo(16, 94, 26.5, 91, 25.5, 84)
      ..close();
    final b = body.getBounds();
    c.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF7A6B), Color(0xFFD32F2F), Color(0xFF8E1414)],
          stops: [0, .45, 1],
        ).createShader(b),
    );
    c.save();
    c.clipPath(body);
    final gold = Paint()
      ..color = const Color(0xFFFFD777)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final y in const [92.5, 113.5]) {
      c.drawLine(Offset(12, y), Offset(50, y), gold);
    }
    c.restore();
    paintBloom(c, const Offset(31, 103), 6, 0, Bloom.mai);
    c.drawLine(
      const Offset(21.5, 99),
      const Offset(21.5, 107),
      Paint()
        ..color = Colors.white.withValues(alpha: .5)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(31, 84), width: 13, height: 3),
      Paint()..color = const Color(0xFFFFD777),
    );
  }

  @override
  bool shouldRepaint(covariant _PeachVasePainter old) =>
      old.progress != progress;
}

// ============================================================
// DARUMA (thiết kế 60 x 120, mặt đất y = 118)
// ============================================================

class _DarumaPainter extends CustomPainter {
  final Animation<double> progress;
  _DarumaPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final k = size.height / 120;
    c.save();
    c.scale(k);
    // Lật đật: lắc mạnh rồi tắt dần, 2 lần mỗi vòng 12 s.
    final f = progress.value * 2 % 1;
    final rock = math.sin(f * 2 * math.pi * 6) * math.exp(-f * 5) * .17;
    c.translate(28 + rock * 24, 117);
    c.rotate(rock);
    c.translate(-28, -117);
    stampProp(c, 'daruma', 60, k, _daruma);
    c.restore();
  }

  static void _daruma(Canvas c) {
    c.drawOval(
      Rect.fromCenter(center: const Offset(28, 117), width: 40, height: 5),
      _blur(Colors.black.withValues(alpha: .35), 2.2),
    );
    final body = Path()
      ..moveTo(28, 63)
      ..cubicTo(47, 63, 54, 79, 53, 95)
      ..cubicTo(52, 111, 42, 118, 28, 118)
      ..cubicTo(14, 118, 4, 111, 3, 95)
      ..cubicTo(2, 79, 9, 63, 28, 63)
      ..close();
    c.drawPath(
      body,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.5),
          radius: 1.1,
          colors: [Color(0xFFFF7468), Color(0xFFD62F35), Color(0xFF8B1220)],
          stops: [0, .5, 1],
        ).createShader(body.getBounds()),
    );
    // khuôn mặt
    final face = Path()
      ..moveTo(28, 72)
      ..cubicTo(38, 68, 47, 74, 46, 84)
      ..cubicTo(45, 94, 37, 97, 28, 97)
      ..cubicTo(19, 97, 11, 94, 10, 84)
      ..cubicTo(9, 74, 18, 68, 28, 72)
      ..close();
    c.drawPath(face, Paint()..color = const Color(0xFFFBE9D2));
    c.drawPath(
      face,
      Paint()
        ..color = const Color(0xFFE9B64C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final ink = Paint()
      ..color = const Color(0xFF1F1A17)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    for (final d in const [-1.0, 1.0]) {
      // lông mày (hạc)
      c.drawPath(
        Path()
          ..moveTo(28 + d * 4, 77.5)
          ..quadraticBezierTo(28 + d * 9, 72.5, 28 + d * 15, 77),
        ink..strokeWidth = 2.6,
      );
      final eye = Offset(28 + d * 8.6, 83.5);
      c.drawCircle(eye, 4.6, Paint()..color = Colors.white);
      c.drawCircle(eye, 4.6, ink..strokeWidth = .8);
      c.drawCircle(
        eye + Offset(-d * .8, .3),
        2.3,
        Paint()..color = const Color(0xFF1F1A17),
      );
      c.drawCircle(
        eye + Offset(-d * .8 - .7, -.5),
        .75,
        Paint()..color = Colors.white,
      );
      // ria (rùa)
      c.drawPath(
        Path()
          ..moveTo(28 + d * 4, 91)
          ..quadraticBezierTo(28 + d * 10, 90, 28 + d * 13, 93.5),
        ink..strokeWidth = 1.5,
      );
      c.drawCircle(
        Offset(28 + d * 13, 89.6),
        2,
        Paint()..color = const Color(0xFFFF8A80).withValues(alpha: .5),
      );
      // vân vàng 2 bên bụng
      for (final (r, w) in const [(9.0, 1.4), (6.0, 1.1), (3.0, 1.0)]) {
        c.drawArc(
          Rect.fromCircle(center: Offset(28 + d * 19, 107), radius: r),
          d > 0 ? 2.4 : -.8,
          1.6,
          false,
          Paint()
            ..color = const Color(0xFFFFD777)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w,
        );
      }
    }
    c.drawPath(
      Path()
        ..moveTo(25, 91.8)
        ..quadraticBezierTo(28, 94.6, 31, 91.8),
      ink..strokeWidth = 1.3,
    );
    paintBloom(c, const Offset(28, 107.5), 6.4, 0, Bloom.mai);
  }

  @override
  bool shouldRepaint(covariant _DarumaPainter old) => old.progress != progress;
}

// ============================================================
// helpers
// ============================================================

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

Paint _blur(Color color, double sigma) => Paint()
  ..color = color
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

void _groundShadow(Canvas c, double cx, double w) => c.drawOval(
  Rect.fromCenter(center: Offset(cx, 117.5), width: w, height: 6),
  _blur(Colors.black.withValues(alpha: .38), 2.5),
);

/// Qua cau bong (ornament, bong bay...) co diem sang.
void _glossBall(Canvas c, Offset p, double r, Color color) {
  c.drawCircle(
    p,
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.4, -.45),
        colors: [
          Color.lerp(color, Colors.white, .75)!,
          color,
          Color.lerp(color, Colors.black, .45)!,
        ],
        stops: const [0, .45, 1],
      ).createShader(Rect.fromCircle(center: p, radius: r)),
  );
  c.drawCircle(
    p + Offset(-r * .35, -r * .38),
    r * .22,
    Paint()..color = Colors.white.withValues(alpha: .85),
  );
}

/// Hop qua co no.
void _giftBox(Canvas c, Rect box, Color base, Color ribbon, {bool bow = true}) {
  final lid = Rect.fromLTRB(
    box.left - 1.2,
    box.top - 3.6,
    box.right + 1.2,
    box.top + .6,
  );
  c.drawRect(
    box,
    Paint()
      ..shader = LinearGradient(
        colors: [
          Color.lerp(base, Colors.white, .18)!,
          base,
          Color.lerp(base, Colors.black, .35)!,
        ],
        stops: const [0, .5, 1],
      ).createShader(box),
  );
  c.drawRect(
    lid,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(base, Colors.white, .30)!, base],
      ).createShader(lid),
  );
  c.drawRect(
    Rect.fromLTRB(lid.left, lid.bottom - .6, lid.right, lid.bottom + .6),
    Paint()..color = Colors.black.withValues(alpha: .25),
  );
  final rb = Paint()..color = ribbon;
  c.drawRect(
    Rect.fromCenter(
      center: Offset(box.center.dx, (lid.top + box.bottom) / 2),
      width: box.width * .16,
      height: box.bottom - lid.top,
    ),
    rb,
  );
  if (!bow) return;
  final k = Offset(box.center.dx, lid.top);
  final loop = Paint()
    ..color = ribbon
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  for (final dir in [-1.0, 1.0]) {
    c.save();
    c.translate(k.dx, k.dy);
    c.rotate(dir * .55);
    c.drawOval(
      Rect.fromCenter(center: Offset(dir * 3.4, -1.8), width: 6.4, height: 3.8),
      loop,
    );
    c.restore();
  }
  c.drawCircle(k, 1.4, rb);
}

// ============================================================
// GROUND PROP PAINTER
// ============================================================

/// Hình thu nhỏ của [theme] cho ô chọn; vẽ 1 lần thành ảnh, đứng yên.
class HolidayThumb extends StatelessWidget {
  final HolidayTheme theme;
  final double size;
  const HolidayThumb(this.theme, {super.key, this.size = 42});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ThumbPainter(theme));
}

class _ThumbPainter extends CustomPainter {
  final HolidayTheme theme;
  const _ThumbPainter(this.theme);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = bakeScale();
    final img = bake('thumb.${theme.name}.${size.width}', size, scale, (c) {
      const still = AlwaysStoppedAnimation(.2);
      HolidayPropPainter(theme: theme, progress: still).paint(c, size);
      // Bánh trung thu nằm thấp → thêm đèn ông sao cho đầy ô.
      if (theme == HolidayTheme.midAutumn) {
        final lantern = Size(size.width * 64 / 120, size.height);
        c.translate(size.width * .42, 0);
        _StarLanternPainter(still).paint(c, lantern);
      }
    });
    stamp(canvas, img, Offset.zero & size, scale: scale);
  }

  @override
  bool shouldRepaint(covariant _ThumbPainter old) => old.theme != theme;
}

class HolidayPropPainter extends CustomPainter {
  final HolidayTheme theme;
  final Animation<double> progress;

  /// Gio (so nam tren chum bong bay nam moi).
  final DateTime Function() clock;

  HolidayPropPainter({
    required this.theme,
    required this.progress,
    this.clock = DateTime.now,
  }) : super(repaint: progress);

  static const double design = 120;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final k = size.height / design;
    canvas.save();
    canvas.scale(k);
    final v = progress.value; // 0..1 / 12 s
    switch (theme) {
      case HolidayTheme.japan:
        final year = VnHolidayCalendar.newYearOf(clock());
        stampProp(
          canvas,
          'kadomatsu.$year',
          120,
          k,
          (c) => _kadomatsu(c, year),
        );
      case HolidayTheme.maiDao:
        stampProp(canvas, 'mai', 120, k, _maiPot);
        _envelopes(canvas, v);
      case HolidayTheme.fireworks:
        _balloons(canvas, v);
      case HolidayTheme.midAutumn:
        _mooncakes(canvas, v);
      case HolidayTheme.national:
        _flagAndLotus(canvas, v);
      case HolidayTheme.roses:
        _roseVase(canvas, v);
      case HolidayTheme.christmas:
        _xmasTree(canvas, v);
      case HolidayTheme.muaLan ||
          HolidayTheme.phoHoi ||
          HolidayTheme.langQue ||
          HolidayTheme.triAn ||
          HolidayTheme.diSan:
        theme.kit!.prop(canvas, v, k);
    }
    canvas.restore();
  }

  double _wave(double v, int hz, double phase) =>
      math.sin(2 * math.pi * (v * hz + phase));

  // ------------------------------------------------------------ Noel

  void _xmasTree(Canvas c, double v) {
    const cx = 46.0;
    _groundShadow(c, 62, 104);

    // than cay + chau
    c.drawRect(
      const Rect.fromLTRB(42.5, 92, 49.5, 103),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF8D6E63), Color(0xFF4E342E)],
        ).createShader(const Rect.fromLTRB(42.5, 92, 49.5, 103)),
    );
    final tub = Path()
      ..moveTo(34, 101)
      ..lineTo(58, 101)
      ..lineTo(55, 117.5)
      ..lineTo(37, 117.5)
      ..close();
    c.drawPath(
      tub,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE53935), Color(0xFFB71C1C), Color(0xFF7F0000)],
          stops: [0, .55, 1],
        ).createShader(const Rect.fromLTRB(34, 101, 58, 118)),
    );
    c.drawRect(
      const Rect.fromLTRB(34.6, 104, 57.4, 106),
      Paint()..color = const Color(0xFFFFC940),
    );
    c.drawRect(
      const Rect.fromLTRB(33, 99.5, 59, 102),
      Paint()..color = const Color(0xFF8E0000),
    );

    // 4 tang la, ve tu duoi len (tang tren de len tang duoi)
    const tiers = [
      (98.0, 36.0, 34.0),
      (80.0, 29.0, 30.0),
      (62.0, 22.0, 27.0),
      (45.0, 15.0, 24.0),
    ];
    for (var i = 0; i < tiers.length; i++) {
      final (yb, hw, h) = tiers[i];
      final top = yb - h;
      final tier = Path()
        ..moveTo(cx, top)
        ..quadraticBezierTo(cx - hw * .35, top + h * .58, cx - hw, yb);
      final bumps = math.max(3, (hw / 6.5).round());
      for (var b = 0; b < bumps; b++) {
        final x0 = cx - hw + 2 * hw * b / bumps;
        final x1 = cx - hw + 2 * hw * (b + 1) / bumps;
        tier.quadraticBezierTo((x0 + x1) / 2, yb + 4.2, x1, yb);
      }
      tier
        ..quadraticBezierTo(cx + hw * .35, top + h * .58, cx, top)
        ..close();
      final r = tier.getBounds();

      c.drawPath(
        tier.shift(const Offset(1.2, 2.6)),
        _blur(Colors.black.withValues(alpha: .40), 1.8),
      );
      c.drawPath(
        tier,
        Paint()
          ..shader = const LinearGradient(
            colors: [
              Color(0xFF4CAF50),
              Color(0xFF2E7D32),
              Color(0xFF1B5E20),
              Color(0xFF0B3D16),
            ],
            stops: [0, .35, .65, 1],
          ).createShader(r),
      );
      c.save();
      c.clipPath(tier);
      c.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withValues(alpha: .28)],
          ).createShader(r),
      );
      // vet la kim
      final needle = Paint()
        ..color = const Color(0xFF0B3D16).withValues(alpha: .55)
        ..strokeWidth = .7
        ..strokeCap = StrokeCap.round;
      for (var n = 0; n < 7; n++) {
        final nx = cx - hw * .7 + hw * 1.4 * ((n * 37) % 7) / 7;
        final ny = top + h * (.45 + .45 * ((n * 53) % 5) / 5);
        c.drawLine(Offset(nx - 1.8, ny - 1.6), Offset(nx, ny), needle);
        c.drawLine(Offset(nx + 1.8, ny - 1.6), Offset(nx, ny), needle);
      }
      // day kim tuyen vang vat cheo + den nho tren day
      final a = Offset(cx - hw * .95, yb - h * .18);
      final ctrl = Offset(cx - hw * .1, yb + 1.5);
      final b = Offset(cx + hw * .85, yb - h * .50);
      c.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy),
        Paint()
          ..color = const Color(0xFFFFD54F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      for (var L = 0; L < 5; L++) {
        final t = (L + .5) / 5;
        final p = Offset(
          (1 - t) * (1 - t) * a.dx + 2 * (1 - t) * t * ctrl.dx + t * t * b.dx,
          (1 - t) * (1 - t) * a.dy + 2 * (1 - t) * t * ctrl.dy + t * t * b.dy,
        );
        final on = .5 + .5 * _wave(v, 7, i * .23 + L * .37);
        c.drawCircle(
          p,
          2.6,
          _blur(const Color(0xFFFFE082).withValues(alpha: .65 * on), 1.8),
        );
        c.drawCircle(
          p,
          .95,
          Paint()
            ..color = Color.lerp(const Color(0xFFFFB300), Colors.white, on)!,
        );
      }
      c.restore();
      // tuyet dong tren mep duoi tang
      c.drawPath(
        Path()
          ..moveTo(cx - hw + 1, yb + .4)
          ..quadraticBezierTo(cx - hw * .3, yb + 3.4, cx + hw * .2, yb + 1.2),
        Paint()
          ..color = Colors.white.withValues(alpha: .85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // qua chau trang tri
    const balls = [
      (30.0, 91.0, Color(0xFFE53935), 3.4),
      (60.0, 92.0, Color(0xFFFFC940), 3.2),
      (45.0, 85.0, Color(0xFF42A5F5), 2.8),
      (34.0, 73.0, Color(0xFFFFC940), 2.8),
      (57.0, 75.0, Color(0xFFE53935), 3.0),
      (40.0, 57.0, Color(0xFFCFD8DC), 2.5),
      (52.0, 58.0, Color(0xFF42A5F5), 2.4),
      (46.0, 41.0, Color(0xFFE53935), 2.3),
    ];
    for (final (x, y, col, r) in balls) {
      c.drawRect(
        Rect.fromCenter(
          center: Offset(x, y - r - .5),
          width: r * .7,
          height: 1.2,
        ),
        Paint()..color = const Color(0xFFFFE082),
      );
      _glossBall(c, Offset(x, y), r, col);
    }

    // ngoi sao dinh cay
    const star = Offset(cx, 19.5);
    final pulse = .5 + .5 * _wave(v, 3, 0);
    c.drawCircle(
      star,
      10 + 2 * pulse,
      _blur(const Color(0xFFFFE082).withValues(alpha: .35 + .25 * pulse), 6),
    );
    final rays = Paint()
      ..color = const Color(0xFFFFF8E1).withValues(alpha: .25 + .25 * pulse)
      ..strokeWidth = .7
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + v * math.pi * 2;
      c.drawLine(
        star + Offset(math.cos(a), math.sin(a)) * 8.5,
        star + Offset(math.cos(a), math.sin(a)) * 12.5,
        rays,
      );
    }
    final sp = _starPath(star, 7, 3);
    c.drawPath(
      sp,
      Paint()
        ..shader = const RadialGradient(
          colors: [Colors.white, Color(0xFFFFE082), Color(0xFFFFB300)],
          stops: [0, .4, 1],
        ).createShader(Rect.fromCircle(center: star, radius: 7)),
    );
    c.drawPath(
      sp,
      Paint()
        ..color = const Color(0xFFC88A00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .6,
    );

    // hop qua duoi goc cay
    _giftBox(
      c,
      const Rect.fromLTRB(64, 101, 86, 117.5),
      const Color(0xFFD32F2F),
      const Color(0xFFFFC940),
    );
    _giftBox(
      c,
      const Rect.fromLTRB(87, 107, 107, 117.5),
      const Color(0xFFECEFF1),
      const Color(0xFFE53935),
    );
    _giftBox(
      c,
      const Rect.fromLTRB(90, 96, 103, 103.4),
      const Color(0xFF2E7D32),
      const Color(0xFFFFC940),
    );
  }

  // ------------------------------------------------------------ Tet

  void _maiPot(Canvas c) {
    _groundShadow(c, 62, 104);

    // canh mai: (diem, do day goc -> ngon)
    const branches = <(List<Offset>, double, double)>[
      (
        [
          Offset(60, 93),
          Offset(57, 80),
          Offset(62, 68),
          Offset(57, 56),
          Offset(60, 44),
        ],
        6.5,
        2.6,
      ),
      (
        [Offset(58, 79), Offset(46, 71), Offset(34, 64), Offset(23, 55)],
        3.8,
        1.1,
      ),
      (
        [Offset(61, 68), Offset(72, 60), Offset(84, 54), Offset(96, 44)],
        3.6,
        1.1,
      ),
      (
        [Offset(57, 56), Offset(47, 46), Offset(41, 34), Offset(36, 23)],
        3.2,
        1.0,
      ),
      (
        [Offset(60, 46), Offset(68, 34), Offset(76, 24), Offset(81, 14)],
        2.8,
        1.0,
      ),
      ([Offset(60, 45), Offset(58, 31), Offset(61, 18)], 2.4, .9),
      ([Offset(46, 71), Offset(43, 59), Offset(38, 51)], 1.8, .8),
      ([Offset(84, 54), Offset(92, 60), Offset(100, 58)], 1.6, .8),
      ([Offset(41, 34), Offset(30, 31)], 1.4, .7),
      ([Offset(68, 34), Offset(80, 37)], 1.4, .7),
    ];
    for (final (pts, w0, w1) in branches) {
      for (var i = 0; i < pts.length - 1; i++) {
        final w = w0 + (w1 - w0) * i / (pts.length - 1);
        c.drawLine(
          pts[i],
          pts[i + 1],
          Paint()
            ..color = const Color(0xFF3E2723)
            ..strokeWidth = w
            ..strokeCap = StrokeCap.round,
        );
        c.drawLine(
          pts[i] + const Offset(-.5, -.3),
          pts[i + 1] + const Offset(-.5, -.3),
          Paint()
            ..color = const Color(0xFF8D6E63).withValues(alpha: .7)
            ..strokeWidth = w * .3
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // hoa mai + nu + la non doc canh (vi tri on dinh theo chi so)
    var n = 0;
    for (final (pts, _, _) in branches.skip(1)) {
      for (var i = 0; i < pts.length - 1; i++) {
        for (var j = 0; j < 3; j++) {
          final t = (j + .5) / 3;
          final base = Offset.lerp(pts[i], pts[i + 1], t)!;
          final h1 = ((n * 73) % 11) / 11 - .5, h2 = ((n * 41) % 13) / 13 - .5;
          final p = base + Offset(h1 * 6, h2 * 6);
          final kind = n % 7;
          if (kind == 3) {
            c.drawOval(
              Rect.fromCenter(center: p, width: 3.4, height: 1.8),
              Paint()..color = const Color(0xFF9CCC65),
            );
          } else if (kind == 5) {
            c.drawCircle(p, 1.3, Paint()..color = const Color(0xFFC0CA33));
          } else {
            paintBloom(c, p, 3.4 + (n % 3) * .7, n * .7, Bloom.mai);
          }
          n++;
        }
      }
    }
    // nhanh ngon tren cung them hoa
    for (final p in const [
      Offset(36, 22),
      Offset(81, 13),
      Offset(61, 17),
      Offset(23, 54),
      Offset(96, 43),
      Offset(100, 57),
    ]) {
      paintBloom(c, p, 4.2, p.dx, Bloom.mai);
    }

    // chau su xanh trang
    final pot = Path()
      ..moveTo(29, 92)
      ..cubicTo(26, 102, 33, 114, 40, 117.5)
      ..lineTo(80, 117.5)
      ..cubicTo(87, 114, 94, 102, 91, 92)
      ..close();
    final potR = pot.getBounds();
    c.drawPath(
      pot,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFEAF0F6), Color(0xFFB8C6D4)],
          stops: [0, .45, 1],
        ).createShader(potR),
    );
    c.save();
    c.clipPath(pot);
    final cobalt = Paint()
      ..color = const Color(0xFF1E4FA3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    c.drawLine(
      const Offset(26, 96.5),
      const Offset(94, 96.5),
      cobalt..strokeWidth = 1.4,
    );
    c.drawLine(
      const Offset(26, 113.5),
      const Offset(94, 113.5),
      cobalt..strokeWidth = 1.2,
    );
    // hoa van may cuon
    cobalt.strokeWidth = .9;
    for (var x = 31.0; x < 92; x += 11) {
      c.drawArc(
        Rect.fromCircle(center: Offset(x, 105), radius: 3.2),
        math.pi * .1,
        math.pi * 1.6,
        false,
        cobalt,
      );
      c.drawArc(
        Rect.fromCircle(center: Offset(x + 2.2, 104.4), radius: 1.4),
        math.pi * .8,
        math.pi * 1.4,
        false,
        cobalt,
      );
      c.drawLine(Offset(x + 3.2, 105.6), Offset(x + 7.8, 105.6), cobalt);
    }
    c.drawRect(
      potR,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: .35),
            Colors.transparent,
            Colors.black.withValues(alpha: .18),
          ],
          stops: const [0, .35, 1],
        ).createShader(potR),
    );
    c.restore();
    // mieng chau + dat
    c.drawOval(
      Rect.fromCenter(center: const Offset(60, 92), width: 66, height: 7),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF5F8FB), Color(0xFF9FB2C4)],
        ).createShader(const Rect.fromLTRB(27, 88, 93, 96)),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(60, 92), width: 58, height: 4.4),
      Paint()..color = const Color(0xFF3E2723),
    );

    // banh chung
    const front = Rect.fromLTRB(96, 106.5, 114, 117.5);
    final top = Path()
      ..moveTo(96, 106.5)
      ..lineTo(114, 106.5)
      ..lineTo(117.5, 103)
      ..lineTo(99.5, 103)
      ..close();
    final side = Path()
      ..moveTo(114, 106.5)
      ..lineTo(117.5, 103)
      ..lineTo(117.5, 114)
      ..lineTo(114, 117.5)
      ..close();
    c.drawRect(front, Paint()..color = const Color(0xFF2E7D32));
    c.drawPath(top, Paint()..color = const Color(0xFF66BB6A));
    c.drawPath(side, Paint()..color = const Color(0xFF1B5E20));
    final lat = Paint()
      ..color = const Color(0xFFE8DCC0)
      ..strokeWidth = .8;
    for (final x in [101.5, 108.5]) {
      c.drawLine(Offset(x, 106.5), Offset(x, 117.5), lat);
      c.drawLine(Offset(x, 106.5), Offset(x + 3.5, 103), lat);
    }
    c.drawLine(const Offset(96, 112), const Offset(114, 112), lat);
    c.drawLine(const Offset(114, 112), const Offset(117.5, 108.5), lat);
    c.drawLine(const Offset(97.8, 104.7), const Offset(115.8, 104.7), lat);
  }

  /// Bao lì xì treo cành, đu đưa.
  void _envelopes(Canvas c, double v) {
    const hangs = [
      (Offset(31, 62), 7.0),
      (Offset(88, 52), 8.0),
      (Offset(45, 39), 6.0),
      (Offset(72, 30), 7.0),
    ];
    for (var i = 0; i < hangs.length; i++) {
      final (at, len) = hangs[i];
      final sw = _wave(v, 2, i * .27) * .12;
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(sw);
      c.drawLine(
        Offset.zero,
        Offset(0, len),
        Paint()
          ..color = const Color(0xFFFFC940)
          ..strokeWidth = .5,
      );
      final env = Rect.fromLTWH(-2.7, len, 5.4, 7.6);
      c.drawRRect(
        RRect.fromRectAndRadius(env, const Radius.circular(.8)),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFF5A4E), Color(0xFFC62828)],
          ).createShader(env),
      );
      c.drawCircle(
        env.center + const Offset(0, .8),
        1.3,
        Paint()..color = const Color(0xFFFFC940),
      );
      c.restore();
    }
  }

  // ------------------------------------------------------------ Bình minh

  /// Kadomatsu (3 ống tre vát, lá thông, hoa mơ) trước mặt trời đỏ + thẻ gỗ
  /// ema ghi năm.
  void _kadomatsu(Canvas c, int year) {
    // mặt trời + dải mây
    const sun = Offset(56, 54);
    final disk = Rect.fromCircle(center: sun, radius: 43);
    c.drawCircle(
      sun,
      43,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEF4A4A), Color(0xFFC22E3A)],
        ).createShader(disk),
    );
    void cloud(double x, double y) {
      final fill = Paint()..color = const Color(0xFFFFF7E6);
      final line = Paint()
        ..color = const Color(0xFFD9A441)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7;
      var p = Path();
      for (final (dx, dy, w) in const [(5.0, 0.0, 22.0), (0.0, 4.6, 34.0)]) {
        p = Path.combine(
          PathOperation.union,
          p,
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + dx, y + dy, w, 5.4),
              const Radius.circular(2.7),
            ),
          ),
        );
      }
      c.drawPath(p, fill);
      c.drawPath(p, line);
    }

    cloud(80, 38);
    cloud(2, 62);
    _groundShadow(c, 60, 100);

    // lá thông phía sau
    void pine(Offset at, double angle, double len) {
      for (var i = 0; i < 15; i++) {
        final a = angle + (i - 7) * .13;
        c.drawLine(
          at,
          at +
              Offset(math.cos(a), math.sin(a)) *
                  len *
                  (1 - (i - 7).abs() * .03),
          Paint()
            ..color = i.isEven
                ? const Color(0xFF2E7D4F)
                : const Color(0xFF14532D)
            ..strokeWidth = .95
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    for (final (x, y, a, l) in const [
      (32.0, 88.0, -2.55, 24.0),
      (56.0, 88.0, -.60, 24.0),
      (28.0, 91.0, 3.05, 19.0),
      (60.0, 91.0, .08, 19.0),
      (36.0, 85.0, -1.95, 22.0),
      (52.0, 85.0, -1.18, 22.0),
    ]) {
      pine(Offset(x, y), a, l);
    }

    // 3 ống tre, miệng vát chéo
    for (final (x, top, w) in const [
      (33.0, 40.0, 10.0),
      (55.0, 34.0, 10.0),
      (44.0, 17.0, 11.5),
    ]) {
      final l = x - w / 2, right = x + w / 2, cut = w * 1.15;
      final tube = Path()
        ..moveTo(l, top + cut)
        ..lineTo(right, top)
        ..lineTo(right, 98)
        ..lineTo(l, 98)
        ..close();
      final box = Rect.fromLTRB(l, top, right, 98);
      c.drawPath(
        tube,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFB7E08A), Color(0xFF5FA544), Color(0xFF2F6B2D)],
            stops: [0, .45, 1],
          ).createShader(box),
      );
      for (var y = top + cut + 15; y < 92; y += 19) {
        c.drawLine(
          Offset(l, y),
          Offset(right, y),
          Paint()
            ..color = const Color(0xFF245A25)
            ..strokeWidth = 1.1,
        );
        c.drawLine(
          Offset(l + .6, y + 1.1),
          Offset(right - .6, y + 1.1),
          Paint()
            ..color = const Color(0xFFD9F2B8).withValues(alpha: .7)
            ..strokeWidth = .6,
        );
      }
      // mặt cắt màu kem
      c.save();
      c.translate(x, top + cut / 2);
      c.rotate(-math.atan2(cut, w));
      final face = Rect.fromCenter(
        center: Offset.zero,
        width: math.sqrt(w * w + cut * cut) + .4,
        height: 5,
      );
      c.drawOval(face, Paint()..color = const Color(0xFFF7F3D0));
      c.drawOval(
        face.deflate(1.2),
        Paint()
          ..color = const Color(0xFFB9C98A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7,
      );
      c.restore();
    }

    // đế quấn rơm
    const base = Rect.fromLTRB(25, 92, 63, 117.5);
    c.drawRRect(
      RRect.fromRectAndRadius(base, const Radius.circular(3)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFEBCF8F), Color(0xFFCFA452), Color(0xFF8F6A2B)],
          stops: [0, .5, 1],
        ).createShader(base),
    );
    for (var x = 28.0; x < 62; x += 3) {
      c.drawLine(
        Offset(x, 93),
        Offset(x, 117),
        Paint()
          ..color = const Color(0xFF7A5A22).withValues(alpha: .35)
          ..strokeWidth = .6,
      );
    }
    for (final y in const [98.5, 111.0]) {
      c.drawRect(
        Rect.fromLTRB(24.4, y, 63.6, y + 3),
        Paint()..color = const Color(0xFF9C2F2F),
      );
      c.drawRect(
        Rect.fromLTRB(24.4, y + 1.2, 63.6, y + 1.8),
        Paint()..color = const Color(0xFFF6D27A),
      );
    }

    // hoa mơ
    paintBloom(c, const Offset(34, 90), 6.4, .2, Bloom.ume);
    paintBloom(c, const Offset(46, 92.5), 5.4, .9, Bloom.sakura);
    paintBloom(c, const Offset(56, 89.5), 6, 1.6, Bloom.ume);

    // thẻ ema
    final ema = Path()
      ..moveTo(70, 88)
      ..lineTo(94, 77)
      ..lineTo(118, 88)
      ..lineTo(118, 117.5)
      ..lineTo(70, 117.5)
      ..close();
    c.drawPath(
      ema,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3D9A6), Color(0xFFDDB273)],
        ).createShader(ema.getBounds()),
    );
    c.save();
    c.clipPath(ema);
    for (final y in const [92.0, 99.0, 106.0, 113.0]) {
      c.drawPath(
        Path()
          ..moveTo(70, y)
          ..quadraticBezierTo(88, y - 3, 118, y + 1),
        Paint()
          ..color = const Color(0xFFB98544).withValues(alpha: .3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .6,
      );
    }
    c.restore();
    c.drawPath(
      Path()
        ..moveTo(68, 89.4)
        ..lineTo(94, 77.4)
        ..lineTo(120, 89.4),
      Paint()
        ..color = const Color(0xFF8A3B2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round,
    );
    c.drawCircle(
      const Offset(94, 87.5),
      1.7,
      Paint()..color = const Color(0xFFB91C1C),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '$year',
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 19,
          fontWeight: FontWeight.w900,
          height: 1,
          letterSpacing: -.2,
          color: Color(0xFF7C1D1D),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(94 - tp.width / 2, 94));
    tp.dispose();
  }

  // ------------------------------------------------------------ Trung thu

  void _mooncakes(Canvas c, double v) {
    _groundShadow(c, 62, 100);

    // dia su
    c.drawOval(
      Rect.fromCenter(center: const Offset(70, 113), width: 76, height: 11),
      Paint()..color = const Color(0xFF90A4AE),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(70, 112), width: 76, height: 11),
      Paint()..color = const Color(0xFFF5F8FB),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(70, 112), width: 72, height: 9),
      Paint()
        ..color = const Color(0xFF1E4FA3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );

    _mooncake(c, const Offset(60, 101), 15);
    _mooncake(c, const Offset(83, 106), 12);

    // am tra dat nung + khoi am
    const body = Rect.fromLTRB(9, 92, 37, 117);
    c.drawOval(
      body,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.35),
          colors: [Color(0xFFB0643A), Color(0xFF7B3B1C), Color(0xFF4A2210)],
          stops: [0, .55, 1],
        ).createShader(body),
    );
    c.drawPath(
      Path()
        ..moveTo(11, 104)
        ..quadraticBezierTo(2, 101, 1, 92),
      Paint()
        ..color = const Color(0xFF6D3317)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    c.drawArc(
      Rect.fromCenter(center: const Offset(37, 104), width: 10, height: 13),
      -math.pi / 2,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF6D3317)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(23, 92.5), width: 16, height: 4),
      Paint()..color = const Color(0xFF5D2A12),
    );
    c.drawCircle(
      const Offset(23, 89.6),
      2.2,
      Paint()..color = const Color(0xFF7B3B1C),
    );
    for (var i = 0; i < 2; i++) {
      final rise = (v * 3 + i * .5) % 1.0;
      final p = Offset(1 + math.sin(rise * 6 + i) * 2, 90 - rise * 16);
      c.drawCircle(
        p,
        2 + rise * 2.5,
        _blur(Colors.white.withValues(alpha: .28 * (1 - rise)), 2.2),
      );
    }
  }

  void _mooncake(Canvas c, Offset top, double r) {
    final h = r * .42;
    final topOval = Rect.fromCenter(center: top, width: r * 2, height: r * .62);
    final side = Path()
      ..moveTo(top.dx - r, top.dy)
      ..lineTo(top.dx - r, top.dy + h)
      ..arcTo(
        Rect.fromCenter(
          center: top + Offset(0, h),
          width: r * 2,
          height: r * .62,
        ),
        math.pi,
        -math.pi,
        false,
      )
      ..lineTo(top.dx + r, top.dy)
      ..close();
    c.drawPath(
      side,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB66A2C), Color(0xFF8A4A1A), Color(0xFF5E3010)],
          stops: [0, .5, 1],
        ).createShader(side.getBounds()),
    );
    c.drawOval(
      topOval,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.3, -.3),
          colors: [Color(0xFFF2C27A), Color(0xFFD9954A), Color(0xFFB0662A)],
          stops: [0, .6, 1],
        ).createShader(topOval),
    );
    // hoa van in khuon: vien canh hoa + vong + chu thap
    final emboss = Paint()
      ..color = const Color(0xFF8A4A1A).withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    c.drawOval(topOval.deflate(r * .18), emboss);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final p = top + Offset(math.cos(a) * r * .9, math.sin(a) * r * .28);
      c.drawCircle(p, r * .1, emboss);
    }
    c.drawLine(top + Offset(-r * .3, 0), top + Offset(r * .3, 0), emboss);
    c.drawLine(top + Offset(0, -r * .1), top + Offset(0, r * .1), emboss);
  }

  // ------------------------------------------------------------ Le quoc gia

  void _flagAndLotus(Canvas c, double v) {
    _groundShadow(c, 60, 100);

    // de da + cot co
    final base = Path()
      ..moveTo(17, 117.5)
      ..lineTo(35, 117.5)
      ..lineTo(32, 110)
      ..lineTo(20, 110)
      ..close();
    c.drawPath(
      base,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB0BEC5), Color(0xFF607D8B)],
        ).createShader(base.getBounds()),
    );
    c.drawLine(
      const Offset(26, 111),
      const Offset(26, 9),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFECEFF1), Color(0xFF90A4AE)],
        ).createShader(const Rect.fromLTRB(24, 9, 28, 111))
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    _glossBall(c, const Offset(26, 8), 2.4, const Color(0xFFFFC940));

    // la co tung bay (luoi song + do bong theo nep)
    const w = 54.0, h = 36.0;
    const o = Offset(27, 11);
    double wave(double f) =>
        math.sin(2 * math.pi * (v * 4) - f * 5.5) * 3.2 * f;
    final flag = Path()..moveTo(o.dx, o.dy);
    const n = 18;
    for (var i = 1; i <= n; i++) {
      final f = i / n;
      flag.lineTo(o.dx + w * f, o.dy + wave(f));
    }
    for (var i = n; i >= 0; i--) {
      final f = i / n;
      flag.lineTo(o.dx + w * f, o.dy + h + wave(f) * 1.1);
    }
    flag.close();
    c.drawPath(
      flag.shift(const Offset(1, 2)),
      _blur(Colors.black.withValues(alpha: .30), 1.5),
    );
    c.drawPath(flag, Paint()..color = const Color(0xFFDA251D));
    final fs = Offset(o.dx + w * .5, o.dy + h * .5 + wave(.5));
    c.drawPath(
      _starPath(fs, h * .30, h * .12),
      Paint()..color = const Color(0xFFFFFF00),
    );
    c.save();
    c.clipPath(flag);
    for (var i = 0; i < n; i++) {
      final f = (i + .5) / n;
      final slope = math.cos(2 * math.pi * (v * 4) - f * 5.5);
      c.drawRect(
        Rect.fromLTWH(o.dx + w * i / n, o.dy - 6, w / n + .5, h + 14),
        Paint()
          ..color = (slope > 0 ? Colors.white : Colors.black).withValues(
            alpha: slope.abs() * .14 * f + .02,
          ),
      );
    }
    c.restore();

    // chau sen
    final bowl = Path()
      ..moveTo(68, 106)
      ..quadraticBezierTo(70, 117.5, 80, 117.5)
      ..lineTo(100, 117.5)
      ..quadraticBezierTo(110, 117.5, 112, 106)
      ..close();
    c.drawPath(
      bowl,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF4F7C8A), Color(0xFF2C4D57), Color(0xFF1B3138)],
          stops: [0, .5, 1],
        ).createShader(bowl.getBounds()),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(90, 106), width: 44, height: 6),
      Paint()..color = const Color(0xFF6E9AA6),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(90, 106), width: 40, height: 4.4),
      Paint()..color = const Color(0xFF2A6F6B),
    );
    // la sen tron
    for (final (p, r) in const [
      (Offset(78, 104.5), 7.5),
      (Offset(101, 105), 6.5),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: p, width: r * 2, height: r * .8),
        Paint()..color = const Color(0xFF388E3C),
      );
      c.drawLine(
        p,
        p + Offset(r * .8, -r * .25),
        Paint()
          ..color = const Color(0xFF81C784)
          ..strokeWidth = .6,
      );
    }
    // than + bong sen
    final stem = Paint()
      ..color = const Color(0xFF558B2F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    c.drawPath(
      Path()
        ..moveTo(88, 105)
        ..quadraticBezierTo(86, 96, 87, 86),
      stem,
    );
    c.drawPath(
      Path()
        ..moveTo(95, 105)
        ..quadraticBezierTo(98, 99, 100, 93),
      stem,
    );
    _lotus(c, const Offset(87, 85), 9.5, _wave(v, 1, 0) * .04);
    // nu sen
    final bud = Path()
      ..moveTo(100, 93)
      ..quadraticBezierTo(95, 88, 100, 81)
      ..quadraticBezierTo(105, 88, 100, 93)
      ..close();
    c.drawPath(
      bud,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFFF8BBD0), Color(0xFFEC407A)],
        ).createShader(bud.getBounds()),
    );
  }

  void _lotus(Canvas c, Offset p, double r, double sway) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(sway);
    void petal(double angle, double len, double wid, double alpha) {
      c.save();
      c.rotate(angle);
      final pp = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-wid, -len * .5, 0, -len)
        ..quadraticBezierTo(wid, -len * .5, 0, 0)
        ..close();
      c.drawPath(
        pp,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Color(0xFFFCE4EC).withValues(alpha: alpha),
              Color(0xFFF06292).withValues(alpha: alpha),
              Color(0xFFD81B60).withValues(alpha: alpha),
            ],
            stops: const [0, .6, 1],
          ).createShader(Rect.fromLTWH(-wid, -len, wid * 2, len)),
      );
      c.restore();
    }

    for (final a in [-1.25, 1.25, -.75, .75]) {
      petal(a, r * .95, r * .42, .95);
    }
    for (final a in [-.35, .35, 0.0]) {
      petal(a, r * 1.1, r * .45, 1);
    }
    c.drawCircle(
      const Offset(0, -1.5),
      r * .16,
      Paint()..color = const Color(0xFFFFD54F),
    );
    c.restore();
  }

  // ------------------------------------------------------------ 8/3, 20/10

  void _roseVase(Canvas c, double v) {
    _groundShadow(c, 60, 96);

    // canh + la
    final stem = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const roses = [
      (Offset(34, 60), 6.5, Color(0xFFE91E63)),
      (Offset(50, 48), 7.0, Color(0xFFD81B60)),
      (Offset(66, 58), 6.5, Color(0xFFF06292)),
      (Offset(42, 74), 5.8, Color(0xFFF48FB1)),
      (Offset(60, 74), 6.0, Color(0xFFC2185B)),
      (Offset(52, 64), 5.6, Color(0xFFEC407A)),
    ];
    for (final (p, _, _) in roses) {
      c.drawPath(
        Path()
          ..moveTo(50, 92)
          ..quadraticBezierTo(
            (p.dx + 50) / 2,
            (p.dy + 92) / 2 + 4,
            p.dx,
            p.dy + 3,
          ),
        stem,
      );
    }
    for (final (p, a) in const [
      (Offset(38, 70), -.7),
      (Offset(64, 68), .7),
      (Offset(46, 82), -.4),
      (Offset(58, 84), .5),
      (Offset(30, 64), -1.0),
    ]) {
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(a);
      c.drawOval(
        const Rect.fromLTWH(-2, -6, 4, 8),
        Paint()..color = const Color(0xFF43A047),
      );
      c.drawLine(
        const Offset(0, -5),
        const Offset(0, 1.5),
        Paint()
          ..color = const Color(0xFF81C784)
          ..strokeWidth = .4,
      );
      c.restore();
    }
    // hoa baby trang
    for (var i = 0; i < 26; i++) {
      final a = i * 2.4;
      final rr = 14 + (i * 7 % 11);
      final p = Offset(
        50 + math.cos(a) * rr * 1.1,
        63 + math.sin(a) * rr * .75,
      );
      final tw = .6 + .4 * _wave(v, 2, i * .13);
      c.drawCircle(
        p,
        .9,
        Paint()..color = Colors.white.withValues(alpha: .9 * tw),
      );
    }
    for (var i = 0; i < roses.length; i++) {
      final (p, r, col) = roses[i];
      _rose(c, p + Offset(_wave(v, 1, i * .2) * .4, 0), r, col);
    }

    // binh thuy tinh
    final vase = Path()
      ..moveTo(44, 90)
      ..lineTo(56, 90)
      ..cubicTo(56, 96, 66, 100, 64, 110)
      ..quadraticBezierTo(63, 117.5, 56, 117.5)
      ..lineTo(44, 117.5)
      ..quadraticBezierTo(37, 117.5, 36, 110)
      ..cubicTo(34, 100, 44, 96, 44, 90)
      ..close();
    final vr = vase.getBounds();
    c.drawPath(
      vase,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFB2EBF2).withValues(alpha: .55),
            const Color(0xFF4DD0E1).withValues(alpha: .35),
            const Color(0xFF00838F).withValues(alpha: .55),
          ],
        ).createShader(vr),
    );
    c.save();
    c.clipPath(vase);
    c.drawRect(
      Rect.fromLTRB(vr.left, 103, vr.right, vr.bottom),
      Paint()..color = const Color(0xFF80DEEA).withValues(alpha: .35),
    );
    c.restore();
    c.drawPath(
      vase,
      Paint()
        ..color = Colors.white.withValues(alpha: .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );
    c.drawLine(
      const Offset(40, 103),
      const Offset(40.5, 112),
      Paint()
        ..color = Colors.white.withValues(alpha: .7)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    c.drawRect(
      const Rect.fromLTRB(43, 89, 57, 91.5),
      Paint()..color = const Color(0xFFF8BBD0),
    );

    // hop qua + trai tim
    _giftBox(
      c,
      const Rect.fromLTRB(78, 101, 102, 117.5),
      const Color(0xFFF48FB1),
      Colors.white,
    );
    final heart = Path()
      ..moveTo(90, 115)
      ..cubicTo(84, 110.5, 85.5, 105.5, 90, 108)
      ..cubicTo(94.5, 105.5, 96, 110.5, 90, 115)
      ..close();
    c.drawPath(heart, Paint()..color = const Color(0xFFE53935));
  }

  void _rose(Canvas c, Offset p, double r, Color col) {
    c.drawCircle(
      p,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.2, -.3),
          colors: [
            Color.lerp(col, Colors.white, .35)!,
            col,
            Color.lerp(col, Colors.black, .35)!,
          ],
          stops: const [0, .55, 1],
        ).createShader(Rect.fromCircle(center: p, radius: r)),
    );
    final curl = Paint()
      ..color = Color.lerp(col, Colors.black, .45)!.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..strokeCap = StrokeCap.round;
    c.drawArc(
      Rect.fromCircle(center: p, radius: r * .75),
      .4,
      2.4,
      false,
      curl,
    );
    c.drawArc(
      Rect.fromCircle(center: p + Offset(r * .05, -r * .05), radius: r * .5),
      2.6,
      2.6,
      false,
      curl,
    );
    c.drawArc(
      Rect.fromCircle(center: p + Offset(-r * .05, 0), radius: r * .26),
      .2,
      3.6,
      false,
      curl,
    );
  }

  // ------------------------------------------------------------ Tet duong lich

  void _balloons(Canvas c, double v) {
    _groundShadow(c, 60, 100);
    const anchor = Offset(34, 109);
    const balloons = [
      (Offset(18, 40), Color(0xFFFFC940)),
      (Offset(36, 28), Color(0xFF1E88E5)),
      (Offset(52, 44), Color(0xFFF5E1B8)),
      (Offset(30, 54), Color(0xFFCFD8DC)),
      (Offset(46, 62), Color(0xFFFFB300)),
    ];
    for (var i = 0; i < balloons.length; i++) {
      final (p0, col) = balloons[i];
      final p =
          p0 + Offset(_wave(v, 1, i * .21) * 1.2, _wave(v, 2, i * .17) * 1.4);
      final knot = p + const Offset(0, 9);
      c.drawPath(
        Path()
          ..moveTo(knot.dx, knot.dy + 1)
          ..quadraticBezierTo(
            (knot.dx + anchor.dx) / 2 + _wave(v, 1, i * .3) * 2,
            (knot.dy + anchor.dy) / 2,
            anchor.dx,
            anchor.dy,
          ),
        Paint()
          ..color = Colors.white.withValues(alpha: .7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .5,
      );
      final oval = Rect.fromCenter(center: p, width: 14, height: 17);
      c.drawOval(
        oval.shift(const Offset(1, 1.5)),
        _blur(Colors.black.withValues(alpha: .25), 1.5),
      );
      c.drawOval(
        oval,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.35, -.45),
            colors: [
              Color.lerp(col, Colors.white, .7)!,
              col,
              Color.lerp(col, Colors.black, .4)!,
            ],
            stops: const [0, .45, 1],
          ).createShader(oval),
      );
      c.drawOval(
        Rect.fromCenter(center: p + const Offset(-3, -4), width: 3, height: 5),
        Paint()..color = Colors.white.withValues(alpha: .55),
      );
      c.drawPath(
        Path()
          ..moveTo(knot.dx - 1.4, knot.dy + 1.2)
          ..lineTo(knot.dx + 1.4, knot.dy + 1.2)
          ..lineTo(knot.dx, knot.dy - .6)
          ..close(),
        Paint()..color = Color.lerp(col, Colors.black, .3)!,
      );
    }
    // qua nang giu bong
    _giftBox(
      c,
      const Rect.fromLTRB(29, 109, 39, 117.5),
      const Color(0xFFFFC940),
      const Color(0xFF1E88E5),
      bow: false,
    );

    // so nam ma vang + vet sang quet qua
    final year = VnHolidayCalendar.newYearOf(clock());
    final rect = const Rect.fromLTRB(50, 84, 120, 118);
    final tp = TextPainter(
      text: TextSpan(
        text: '$year',
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: -.5,
          height: 1,
          foreground: Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFFFFF3C4),
                Color(0xFFFFC940),
                Color(0xFFB8860B),
                Color(0xFFFFE082),
                Color(0xFFC88A00),
              ],
              stops: const [0, .3, .55, .75, 1],
            ).createShader(rect),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final at = Offset(
      rect.left + (rect.width - tp.width) / 2,
      117.5 - tp.height,
    );
    final shadow = TextPainter(
      text: TextSpan(
        text: '$year',
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: -.5,
          height: 1,
          color: Colors.black.withValues(alpha: .35),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    shadow.paint(c, at + const Offset(1, 1.5));
    // lop rieng cho chu -> vet sang (srcATop) chi phu len net chu
    final textRect = Rect.fromLTWH(at.dx, at.dy, tp.width, tp.height);
    c.saveLayer(textRect, Paint());
    tp.paint(c, at);
    final sweep = at.dx - 20 + (tp.width + 40) * ((v * 2) % 1.0);
    c.drawRect(
      Rect.fromLTWH(sweep - 6, at.dy, 12, tp.height),
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: .55),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(sweep - 6, at.dy, 12, tp.height)),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(covariant HolidayPropPainter old) =>
      old.theme != theme || old.progress != progress;
}
