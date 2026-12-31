import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/dash_theme.dart';
import '../theme/responsive.dart';
import 'backdrop_art.dart';
import 'holiday_art.dart';
import 'holiday_clock.dart';
import 'holiday_fireworks.dart';
import 'holiday_kit.dart';
import 'holiday_props.dart';
import 'holiday_quality.dart';
import 'kit_tools.dart' show halo;
import 'story/story.dart';
import 'vn_holiday.dart';

export 'holiday_props.dart' show HolidayPropView, HolidaySidebarScene;

// ============================================================
// HEADER CHIP
// ============================================================

/// Chip lời chúc ngày lễ cạnh tiêu đề. Ngày thường → không chiếm chỗ.
///
/// Bấm chip để bật / tắt hiệu ứng (hạt rơi, dây trang trí); lựa chọn được
/// nhớ trên trình duyệt. Có vệt sáng lướt qua rất nhẹ mỗi 8 s, theo nhịp
/// [HolidayClock] (cùng khung với hạt rơi, nhường UI khi app bận).
class HolidayBadge extends StatefulWidget {
  /// Màn rất hẹp: chỉ hiện icon.
  final bool compact;

  const HolidayBadge({super.key, this.compact = false});

  @override
  State<HolidayBadge> createState() => _HolidayBadgeState();
}

class _HolidayBadgeState extends State<HolidayBadge> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: HolidayController.changes,
      builder: (context, _) {
        final h = HolidayController.scene;
        if (h == null) return const SizedBox.shrink();
        final theme = h.theme;
        final on = HolidayController.effects.value;
        final shine =
            on &&
            HolidayQuality.motion.value == HolidayMotion.full &&
            !Motion.reduced(context) &&
            (ModalRoute.isCurrentOf(context) ?? true);
        final c = context.dash;
        final dark = context.isDark;
        final accent = theme.accent(dark);
        final a = (on ? 1.0 : .55) * (_hover ? 1.35 : 1);

        final pill = AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 26,
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 7 : 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              colors: [
                theme.primary.withValues(alpha: (dark ? .20 : .11) * a),
                theme.secondary.withValues(alpha: (dark ? .14 : .13) * a),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: (dark ? .40 : .32) * a),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(theme.icon, size: 13.5, color: on ? accent : c.muted),
              if (!widget.compact) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    h.label,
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
              child: RepaintBoundary(
                child: CustomPaint(
                  foregroundPainter: shine ? _ShinePainter() : null,
                  child: pill,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Vệt sáng xiên lướt qua chip: 1.1 s đầu của mỗi 8 s.
class _ShinePainter extends CustomPainter {
  _ShinePainter() : super(repaint: _ShineBeat.instance);

  static double phase() => HolidayClock.seconds % 8 / 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    final f = phase();
    if (f <= 0 || f >= 1) return;
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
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
  bool shouldRepaint(covariant _ShinePainter old) => false;
}

/// Nhịp [HolidayClock.fast] nhưng chỉ báo trong lúc vệt sáng đang chạy (+1
/// nhịp để xoá vệt) → 7 s còn lại chip không bị vẽ lại.
class _ShineBeat extends ChangeNotifier {
  static final instance = _ShineBeat();

  void _tick() {
    if (_ShinePainter.phase() < 1.15) notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) HolidayClock.fast.addListener(_tick);
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) HolidayClock.fast.removeListener(_tick);
  }
}

// ============================================================
// LAYERS
// ============================================================

/// Bọc nội dung trang bằng 2 lớp trang trí ngày lễ:
/// - **Phía sau**: quầng màu rất nhạt ở mép trên + phong cảnh (cành mai đào /
///   núi Phú Sĩ / trăng rằm / pháo hoa) → chỉ lộ ra ở khoảng trống, không đè
///   lên card.
/// - **Phía trước**: dây trang trí mảnh ở mép trên + hạt rơi thưa, mờ dần
///   khi xuống dưới → không cản việc đọc lưới card.
///
/// Hiệu năng: phong cảnh và hạt là ảnh vẽ sẵn (`holiday_art.dart`), cả lớp
/// trước chỉ 1–2 lệnh vẽ / khung, 30 khung/giây, dừng khi có dialog che.
///
/// Máy không theo kịp → `HolidayQuality` tự giảm nhịp rồi cho đứng yên.
///
/// Không nhận thao tác chuột. Ngày thường / người dùng tắt hiệu ứng → chỉ
/// trả về [child]. Hệ điều hành bật "giảm chuyển động" → khung tĩnh.
class HolidayLayers extends StatelessWidget {
  final Widget child;

  /// Đặt vật đặc trưng (cây thông + ông già Noel, chậu mai…) ở góc phải
  /// dưới. Chỉ dùng ở màn hẹp (không có sidebar dọc) — sidebar rộng có
  /// [HolidaySidebarScene], sidebar thu gọn có `HolidayRailProp`.
  final bool cornerProp;

  const HolidayLayers({
    super.key,
    required this.child,
    this.cornerProp = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: HolidayController.changes,
      child: child,
      builder: (context, child) {
        final scene = HolidayController.activeScene;
        final theme = scene?.theme;
        final dark = context.isDark;
        // Đổi theme / sáng tối / tắt hiệu ứng → vài giây sau trả lại RAM của
        // ảnh vẽ sẵn cũ.
        BakeJanitor.look(
          scene == null ? null : (scene.occasion, theme, dark, bakeScale()),
        );
        if (scene == null || theme == null) return child!;
        final backdrop = HolidayController.backdrop.value;
        final still = Motion.reduced(context) || HolidayQuality.still;
        final run = !still && (ModalRoute.isCurrentOf(context) ?? true);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (backdrop)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BackdropPainter(
                      occasion: scene.occasion,
                      theme: theme,
                      dark: dark,
                      still: still,
                      // Máy đã phải giảm nhịp → nền đứng yên, dành sức cho
                      // hạt rơi phía trước; chỉ vẽ lại lúc đổi chương truyện.
                      run:
                          run &&
                          HolidayQuality.motion.value == HolidayMotion.full,
                      pageTurns: run && storyOf(scene.occasion, theme) != null,
                    ),
                  ),
                ),
              ),
            if (backdrop && !still && theme == HolidayTheme.fireworks)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: FireworksPainter(dark: dark, run: run),
                  ),
                ),
              ),
            child!,
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: switch (theme.kit) {
                    null => _FrontPainter(
                      theme: theme,
                      dark: dark,
                      still: still,
                      run: run,
                    ),
                    final kit => _KitFrontPainter(
                      kit: kit,
                      dark: dark,
                      still: still,
                      run: run,
                    ),
                  },
                ),
              ),
            ),
            if (cornerProp)
              Positioned(
                right: 14,
                bottom: 8,
                child: HolidayPropView(
                  theme: theme,
                  height: Bp.isTiny(context) ? 72 : 92,
                ),
              ),
          ],
        );
      },
    );
  }
}

// ============================================================
// helpers
// ============================================================

/// Số ngẫu nhiên 0..1 cố định theo (a, b).
double _hash(int a, [int b = 0]) {
  final s = math.sin(a * 127.1 + (b % 10007) * 311.7 + 17.3) * 43758.5453;
  return s - s.floorToDouble();
}

double _smooth(double e0, double e1, double x) {
  final k = ((x - e0) / (e1 - e0)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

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

// ============================================================
// BACKDROP (sau nội dung, chuyển động chậm)
// ============================================================

/// Sóng sin chu kỳ [period] giây, lệch pha [phase] (0..1).
double _wave(double t, double period, [double phase = 0]) =>
    math.sin(2 * math.pi * (t / period + phase));

/// Phong cảnh sau nội dung.
///
/// Chuyển động chỉ là **dịch / xoay ảnh đã vẽ sẵn**, không vẽ lại tranh: cành
/// hoa rung trong gió, sông / mây / sóng trôi, trăng lơ lửng, vài đốm sáng bay
/// lên (1 lệnh vẽ). Tranh phong cảnh đứng yên, dán đúng pixel cho nét (dịch
/// chậm vài px thì phải làm tròn pixel → nhảy từng nấc, nhìn giật). Mọi thứ
/// động đều dịch lẻ pixel (lọc mịn) → trôi liền. Theo nhịp [HolidayClock.fast]
/// cùng khung với lớp trước → không sinh thêm khung hình. Máy chậm / giảm
/// chuyển động → đứng yên.
///
/// Ảnh nền lớn chỉ vẽ ở độ nét tối đa 2x (màn 3x vẫn mịn vì cảnh mờ, nhưng đỡ
/// một nửa RAM).
class _BackdropPainter extends CustomPainter {
  final VnHoliday occasion;
  final HolidayTheme theme;
  final bool dark;

  /// Khung tĩnh (giảm chuyển động): mọi thứ ở vị trí gốc, không đốm sáng.
  final bool still;

  /// Chuyển động đầy đủ. false (máy chậm, mức lite) → cành, sóng, trăng đứng
  /// ở vị trí gốc, không đốm sáng; chỉ vẽ lại lúc đổi chương ([_StoryBeat]).
  final bool animate;

  _BackdropPainter({
    required this.occasion,
    required this.theme,
    required this.dark,
    required this.still,
    required bool run,
    required bool pageTurns,
  }) : animate = run,
       super(
         repaint: Listenable.merge([
           _fonts,
           if (run) HolidayClock.fast else if (pageTurns) _StoryBeat.instance,
         ]),
       );

  static double get _scale => math.min(bakeScale(), 2.0);

  /// Bút tô dải hoạ tiết, giữ theo ảnh → không tạo shader mới mỗi khung.
  (ui.Image, Paint)? _stripPaint;

  /// Độ đậm chung của tranh theme (trang bìa đang mờ đi / hiện ra).
  double _veil = 1;

  /// Chỉ vẽ sẵn ảnh, chưa dán (chuẩn bị quay lại trang bìa).
  bool _warming = false;

  /// Ảnh lớn của trang bìa đang giữ trong RAM.
  static final _coverKeys = <String>{};

  ui.Image _coverArt(String key, Size size, void Function(Canvas) paint) {
    _coverKeys.add(key);
    return bake(key, size, _scale, paint);
  }

  static final _batch = SpriteBatch();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Đồng hồ truyện chạy cả ở mức lite; chuyển động khác chỉ khi [animate]
    // (lite chỉ vẽ lại lúc đổi chương → cành, sóng đứng yên, không nhảy).
    final clock = still ? 0.0 : HolidayClock.seconds;
    final t = animate ? clock : 0.0;
    _glow(canvas, size, t);
    _story(canvas, size, t, clock);
    if (animate && theme != HolidayTheme.fireworks) _motes(canvas, size, t);
  }

  /// Tranh riêng của theme.
  void _cover(Canvas canvas, Size size, double t) {
    if (theme.kit case final kit?) {
      _kit(canvas, size, kit, t);
    } else if (theme == HolidayTheme.japan) {
      _japan(canvas, size, t);
    } else if (theme == HolidayTheme.maiDao) {
      _maiDao(canvas, size, t);
    } else if (theme == HolidayTheme.midAutumn) {
      stamp(
        canvas,
        bake('moon', const Size(240, 240), _scale, _moon),
        Rect.fromCenter(
          center: Offset(
            size.width - math.min(120.0, size.width * .18),
            104 + 3 * _wave(t, 16),
          ),
          width: 240,
          height: 240,
        ),
        opacity: (dark ? 1.0 : .8) * (.92 + .08 * _wave(t, 7)) * _veil,
        scale: _scale,
        // Lơ lửng lẻ pixel (không làm tròn) → trôi liền, không nhảy nấc.
        quality: still ? null : FilterQuality.low,
      );
    }
    if (backdropOf(theme) case final b?) _backdrop(canvas, size, b, t);
  }

  /// Quầng màu ngày lễ ở mép trên (2 vệt, rất nhạt), trôi và phồng rất chậm.
  /// Chỉ tô đúng vùng nhìn thấy, không tô cả dải ngang.
  void _glow(Canvas canvas, Size size, double t) {
    final k = dark ? 1.0 : .75;
    for (final (x, y, r, color) in [
      (
        .775 + .025 * _wave(t, 34),
        -42.0,
        374.0 * (1 + .05 * _wave(t, 23)),
        theme.primary.withValues(alpha: .10 * k),
      ),
      (
        .15 + .025 * _wave(t, 29, .4),
        -51.0,
        306.0 * (1 + .05 * _wave(t, 19, .6)),
        theme.secondary.withValues(alpha: .09 * k),
      ),
    ]) {
      final disk = Rect.fromCircle(
        center: Offset(size.width * x, y),
        radius: r,
      );
      canvas.drawRect(
        disk.intersect(Offset.zero & size),
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(disk),
      );
    }
  }

  /// Phú Sĩ + sóng seigaiha ở chân trang, cành mơ vươn lên từ góc phải dưới.
  void _japan(Canvas c, Size size, double t) {
    final tone = dark ? 'd' : 'l';
    final fw = math.min(fujiSize.width, size.width * .92);
    final fh = fw * fujiSize.height / fujiSize.width;
    final fuji = _coverArt(
      'fuji.$tone',
      fujiSize,
      (c) => paintFuji(c, dark: dark),
    );
    if (!_warming) {
      stamp(
        c,
        fuji,
        Rect.fromLTWH(size.width * .04, size.height - fh - 26, fw, fh),
        opacity: (dark ? .72 : .80) * _veil,
        scale: _scale,
      );
    }

    // Sóng seigaiha trôi đều.
    _strip(
      c,
      size,
      'seigaiha.$tone',
      seigaihaSize,
      (c) => paintSeigaiha(c, dark: dark),
      dx: -9 * t,
    );

    _branch(c, size, 'ume', right: true, sway: _sway(t), (c) {
      paintBranch(
        c,
        from: const Offset(456, 300),
        angle: -math.pi * .87,
        length: 400,
        width: 9,
        seed: 26,
        bloom: Bloom.ume,
        accent: Bloom.sakura,
        bloomSize: 13,
        droop: .3,
        bark: const Color(0xFF3F2E2B),
      );
    });
  }

  /// Góc rung của cành trong gió (rad): nhịp lắc + từng cơn gió mạnh dần, yếu
  /// dần. [lag] = gió tới cành này trễ hơn.
  static double _sway(double t, [double lag = 0]) =>
      (.010 * _wave(t, 6.5, lag) + .004 * _wave(t, 2.7, lag * 1.7)) *
      (.65 + .35 * _wave(t, 17, lag));

  /// Dán 1 bức tranh đã vẽ sẵn [img] ở chân trang.
  void _scene(
    Canvas c,
    Size size,
    KitScene s,
    ui.Image img, {
    double alpha = 1,
  }) {
    if (_warming || alpha <= .01) return;
    final w = math.min(s.size.width, size.width * s.maxWidth);
    final h = w * s.size.height / s.size.width;
    stamp(
      c,
      img,
      Rect.fromLTWH((size.width - w) * s.x, size.height - h - s.lift, w, h),
      opacity: (dark ? s.darkAlpha : s.lightAlpha) * alpha,
      scale: _scale,
    );
  }

  /// Tranh nền của theme không có bộ hình riêng: tranh giữa → dải chân trang →
  /// 2 góc.
  void _backdrop(Canvas c, Size size, Backdrop b, double t) {
    final tone = dark ? 'd' : 'l';
    final id = 'bd.${theme.name}';
    for (final s in b.scenes) {
      _scene(
        c,
        size,
        s,
        _coverArt('$id.${s.name}.$tone', s.size, (c) => s.paint(c, dark)),
        alpha: _veil,
      );
    }
    if (b.strip case final s?) {
      _strip(
        c,
        size,
        '$id.strip.$tone',
        s.size,
        (c) => s.paint(c, dark),
        dx: -s.flow * t,
      );
    }
    for (final (i, k) in b.corners.indexed) {
      _branch(
        c,
        size,
        '$id.${k.name}.$tone',
        (c) => k.paint(c, dark),
        right: k.right,
        root: k.root,
        sway: _sway(t, i * .15) * k.sway,
        alpha: k.opacity,
      );
    }
  }

  /// Tranh + dải hoạ tiết của 1 bộ hình riêng.
  void _kit(Canvas c, Size size, HolidayKit kit, double t) {
    void scenes({required bool front}) {
      for (final s in kit.scenes.where((s) => s.front == front)) {
        _scene(
          c,
          size,
          s,
          _coverArt(
            '${kit.id}.${s.name}.${dark ? 'd' : 'l'}',
            s.size,
            (c) => s.paint(c, dark),
          ),
          alpha: _veil,
        );
      }
    }

    scenes(front: false);
    if (kit.strip case final s?) {
      _strip(
        c,
        size,
        '${kit.id}.strip.${dark ? 'd' : 'l'}',
        s.size,
        (c) => s.paint(c, dark),
        dx: -s.flow * t,
      );
    }
    scenes(front: true);
  }

  /// Câu chuyện của ngày lễ: trang 0 = tranh của theme (bìa), rồi tới các
  /// chương. Trong RAM chỉ giữ trang đang xem và trang kế tiếp. Theme không kể
  /// chuyện → chỉ có tranh của theme, không lời kể.
  void _story(Canvas c, Size size, double t, double storyT) {
    final chapters = storyOf(occasion, theme)?.chapters;
    if (chapters == null) return _cover(c, size, t);
    // Khung tĩnh: chọn trang theo giờ thật (mỗi lần vẽ lại sang trang mới).
    final clock = _storyTime(
      still ? DateTime.now().millisecondsSinceEpoch / 1000 % 86400 : storyT,
    );
    final n = chapters.length + 1;
    final round = (clock / KitChapter.seconds).floor();
    final i = round % n, next = (i + 1) % n;
    final into = clock - round * KitChapter.seconds;
    final f = still
        ? 0.0
        : _smooth(
            KitChapter.seconds - KitChapter.fade,
            KitChapter.seconds,
            into,
          );
    // Vẽ sẵn trang sau lúc còn ~8 s (lúc app rảnh, không giành khung của UI)
    // → lúc chuyển không phải vẽ tranh lớn.
    final soon = !still && into > KitChapter.seconds - 8;

    String key(int j) =>
        'story.${occasion.name}.${chapters[j - 1].scene.name}.'
        '${dark ? 'd' : 'l'}';

    void page(int j, double alpha, {bool warm = false}) {
      if (alpha <= .01 && !warm) return;
      _warming = warm && alpha <= .01;
      if (j == 0) {
        _veil = alpha;
        _cover(c, size, t);
        _veil = 1;
      } else {
        final s = chapters[j - 1].scene;
        final img = bake(key(j), s.size, _scale, (c) => s.paint(c, dark));
        _scene(c, size, s, img, alpha: alpha);
      }
      _warming = false;
    }

    page(i, 1 - f);
    page(next, f, warm: soon);
    for (var j = 0; j < n; j++) {
      if (j == i || j == next) continue;
      if (j > 0) {
        forgetBaked(key(j), _scale);
      } else {
        for (final k in _coverKeys) {
          forgetBaked(k, _scale);
        }
        _coverKeys.clear();
      }
    }

    _caption(
      c,
      size,
      [
        (occasion.chipLabel(), occasion.greeting),
        for (final ch in chapters) (ch.when, ch.what),
      ],
      i,
      f,
    );
  }

  /// Phông chữ tải xong sau lần vẽ đầu → bỏ lời kể đã dàn bằng phông tạm.
  static int _fontSet = 0;
  static final Listenable _fonts = PaintingBinding.instance.systemFonts
    ..addListener(() => _fontSet++);

  /// Lời kể đang vẽ, giữ theo nội dung → không dàn chữ lại mỗi khung.
  final _captions = <String, TextPainter>{};

  TextPainter _text(String key, List<InlineSpan> spans) =>
      _captions.putIfAbsent(
        key,
        () => TextPainter(
          text: TextSpan(children: spans),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        ),
      );

  /// 1 dòng lời kể ở góc trái dưới + chấm số chương.
  /// Đổi chương: lời cũ mờ đi nửa đầu, lời mới hiện ra nửa sau.
  void _caption(
    Canvas c,
    Size size,
    List<(String, String)> story,
    int i,
    double f,
  ) {
    final shown = f < .5 ? i : (i + 1) % story.length;
    final alpha = f < .5 ? 1 - 2 * f : 2 * f - 1;
    if (alpha <= .01 || size.width < 360) return;
    final (time, what) = story[shown];
    final accent = theme.accent(dark);
    final ink = dark ? const Color(0xE6F1F3F8) : const Color(0xE6273042);
    final text = _text('$time|$what|$dark|$_fontSet', [
      TextSpan(
        text: time,
        style: displayText(size: 12, weight: FontWeight.w700, color: accent),
      ),
      TextSpan(
        text: '  ·  $what',
        style: displayText(size: 12, weight: FontWeight.w500, color: ink),
      ),
    ])..layout(maxWidth: math.max(120, size.width * .6 - 80));

    const pad = EdgeInsets.fromLTRB(11, 6, 11, 6), dotGap = 9.0;
    final dots = story.length * dotGap + 4;
    final w = pad.horizontal + text.width + dots;
    final h = pad.vertical + text.height;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(16, size.height - h - 10, w, h),
      Radius.circular(h / 2),
    );
    final layer = alpha < .99;
    if (layer) {
      c.saveLayer(
        box.outerRect.inflate(2),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
    c.drawRRect(
      box,
      Paint()..color = dark ? const Color(0xB3141826) : const Color(0xD9FFFFFF),
    );
    c.drawRRect(
      box,
      Paint()
        ..color = accent.withValues(alpha: dark ? .35 : .3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    text.paint(c, Offset(box.left + pad.left, box.top + pad.top));
    final cy = box.center.dy;
    for (var j = 0; j < story.length; j++) {
      final on = j == shown;
      c.drawCircle(
        Offset(box.left + pad.left + text.width + 10 + j * dotGap, cy),
        on ? 3 : 2.2,
        Paint()..color = on ? accent : ink.withValues(alpha: .28),
      );
    }
    if (layer) c.restore();
  }

  /// Lát [tile] lặp ngang sát mép dưới trang, lệch ngang [dx] px.
  void _strip(
    Canvas c,
    Size size,
    String key,
    Size tile,
    void Function(Canvas) paint, {
    double dx = 0,
  }) {
    final img = bake(key, tile, _scale, paint);
    if (_warming) return;
    var brush = _stripPaint;
    if (brush == null || !identical(brush.$1, img)) {
      final k = tile.width / img.width;
      brush = _stripPaint = (
        img,
        Paint()
          ..shader = ui.ImageShader(
            img,
            TileMode.repeated,
            TileMode.clamp,
            Matrix4.diagonal3Values(k, k, 1).storage,
            filterQuality: FilterQuality.low,
          ),
      );
    }
    // Dời canvas thay vì dựng shader mới: hoạ tiết lặp nên chỉ cần lệch trong
    // 1 ô.
    brush.$2.color = Colors.white.withValues(alpha: _veil);
    c.save();
    c.translate(dx % tile.width - tile.width, size.height - tile.height);
    c.drawRect(
      Rect.fromLTWH(0, 0, size.width + tile.width, tile.height),
      brush.$2,
    );
    c.restore();
  }

  /// Đốm sáng nhỏ bay lên chậm ở nửa dưới trang (đom đóm / bụi nắng), nhấp
  /// nháy. Cả đàn 1 lệnh vẽ.
  void _motes(Canvas c, Size size, double t) {
    final sheet = SpriteSheet.of('mote.${theme.name}.$dark', _scale, () {
      Sprite dot(Color color) => Sprite(const Size(18, 18), (c) {
        const r = 8.0;
        c.drawCircle(
          Offset.zero,
          r,
          Paint()
            ..shader = RadialGradient(
              colors: [
                color,
                color.withValues(alpha: .35),
                color.withValues(alpha: 0),
              ],
              stops: const [0, .3, 1],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
        );
      });
      return [
        dot(theme.primary),
        dot(theme.secondary),
        dot(const Color(0xFFFFF3C4)),
      ];
    });
    final n = ((size.width / 95).clamp(6, 18) / (HolidayClock.lite ? 2 : 1))
        .round();
    for (var i = 0; i < n; i++) {
      final cyc = t / (16 + _hash(i, 71) * 14) + _hash(i, 72);
      final round = cyc.floor();
      final travel = cyc - round;
      final edge = math.min(1.0, math.min(travel, 1 - travel) * 5);
      final blink =
          .55 + .45 * _wave(t, 2.2 + _hash(i, 75) * 2.5, _hash(i, 76));
      _batch.add(
        sheet,
        dark ? i % 3 : i % 2, // nền sáng: đốm trắng sẽ biến mất
        _hash(i * 7 + 3, round) * size.width +
            16 * _wave(t, 9 + _hash(i, 73) * 6, _hash(i, 74)),
        size.height * (1.02 - travel * .6),
        size: .45 + _hash(i, 77) * .7,
        alpha: edge * blink * (dark ? .75 : .45),
      );
    }
    _batch.flush(c, sheet);
  }

  /// Cành mai (trái) và cành đào (phải) vươn lên từ 2 góc dưới — chỗ trống nhất
  /// của trang khi lưới card chưa đầy.
  void _maiDao(Canvas c, Size size, double t) {
    _branch(c, size, 'dao2', right: true, sway: _sway(t), (c) {
      // nắng xuân hồng hắt sau tán đào
      halo(c, const Offset(250, 170), 190, const Color(0xFFF48FB1), .2);
      final perches = <Offset>[];
      paintBranch(
        c,
        from: const Offset(456, 300),
        angle: -math.pi * .87,
        length: 410,
        width: 9,
        seed: 31,
        bloom: Bloom.dao,
        bloomSize: 13,
        droop: .3,
        perches: perches,
      );
      _hangTet(c, perches, lantern: 1);
    });
    _branch(c, size, 'mai2', right: false, sway: _sway(t, .15), (c) {
      halo(c, const Offset(200, 160), 190, const Color(0xFFFFD54F), .22);
      final perches = <Offset>[];
      paintBranch(
        c,
        from: const Offset(-4, 318),
        angle: -math.pi * .13,
        length: 410,
        width: 10,
        seed: 48,
        bloom: Bloom.mai,
        bloomSize: 13.5,
        droop: -.25,
        bark: const Color(0xFF5D4037),
        perches: perches,
      );
      _hangTet(c, perches, lantern: 2);
    });
  }

  /// Treo lì xì + 1 đèn lồng lên các chạc cành (chỉ chỗ còn khoảng trống bên
  /// dưới, không lọt ra ngoài khung ảnh).
  static void _hangTet(Canvas c, List<Offset> perches, {required int lantern}) {
    var hung = 0;
    for (final (i, p) in perches.indexed) {
      if (hung >= 4) break;
      if (p.dy > _branchSize.height - 70 || p.dx < 30 || p.dx > 420) continue;
      if (i == lantern) {
        paintLantern(c, p, .9, thread: 10);
      } else {
        paintLiXi(
          c,
          p,
          .95,
          thread: 8.0 + (i * 7) % 10,
          rot: ((i * 37) % 11 - 5) * .02,
        );
      }
      hung++;
    }
  }

  static const _branchSize = cornerSize;

  void _branch(
    Canvas c,
    Size size,
    String key,
    void Function(Canvas) paint, {
    required bool right,
    Offset? root,
    double sway = 0,
    double? alpha,
  }) {
    final w = math.min(_branchSize.width, size.width * .55);
    final h = w * _branchSize.height / _branchSize.width;
    final dst = Rect.fromLTWH(
      right ? size.width - w : 0,
      size.height - h,
      w,
      h,
    );
    final img = _coverArt('branch.$key', _branchSize, paint);
    if (_warming) return;
    final opacity = (alpha ?? (dark ? .82 : .9)) * _veil;
    if (sway == 0) {
      stamp(c, img, dst, opacity: opacity, scale: _scale);
      return;
    }
    // Xoay quanh gốc cành (điểm `from` lúc vẽ cành) → ngọn rung, gốc đứng yên.
    root ??= right ? const Offset(456, 300) : const Offset(-4, 318);
    final pivot = dst.topLeft + root * (w / _branchSize.width);
    c.save();
    c.translate(pivot.dx, pivot.dy);
    c.rotate(sway);
    c.translate(-pivot.dx, -pivot.dy);
    stamp(c, img, dst, opacity: opacity, quality: FilterQuality.low);
    c.restore();
  }

  /// Trăng rằm có cây đa, chú Cuội (ảnh 240 x 240).
  static void _moon(Canvas c) {
    const p = Offset(120, 120);
    const r = 24.0;
    c.drawCircle(p, r * 2.6, blurPaint(const Color(0x29FFE9A8), 28));
    c.drawCircle(p, r * 1.35, blurPaint(const Color(0x52FFF3C4), 10));
    final disk = Rect.fromCircle(center: p, radius: r);
    c.drawCircle(
      p,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.25, -.3),
          colors: [Color(0xFFFFFDF2), Color(0xFFFFF4C2), Color(0xFFF5D98A)],
          stops: [0, .6, 1],
        ).createShader(disk),
    );
    c.save();
    c.clipPath(Path()..addOval(disk));
    final crater = Paint()..color = const Color(0x24C9A55A);
    for (final (o, cr) in const [
      (Offset(8, -8), 4.5),
      (Offset(12, 6), 3.2),
      (Offset(-4, -12), 2.4),
      (Offset(2, 2), 2.0),
    ]) {
      c.drawCircle(p + o, cr, crater);
    }
    final shade = Paint()
      ..color = const Color(0x2E8C6B2E)
      ..strokeWidth = 2;
    c.drawLine(p + const Offset(-8, 16), p + const Offset(-8, 5), shade);
    for (final (o, rr) in const [
      (Offset(-8, 2), 6.0),
      (Offset(-13, 5), 4.4),
      (Offset(-3, 5), 4.4),
      (Offset(-9, -2), 4.0),
    ]) {
      c.drawCircle(p + o, rr, shade);
    }
    c.restore();
    for (final (dx, dy, w) in const [(-16.0, 9.0, 34.0), (22.0, 15.0, 26.0)]) {
      c.drawOval(
        Rect.fromCenter(center: p + Offset(dx, dy), width: w, height: 5),
        blurPaint(const Color(0x3DE2E8F0), 2.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) =>
      old.occasion != occasion ||
      old.theme != theme ||
      old.dark != dark ||
      old.still != still ||
      old.animate != animate;
}

/// Giờ của câu chuyện (giây) ứng với đồng hồ [clock]. URL có `?chapter=N` →
/// lệch đi 1 khoảng cố định để lần vẽ đầu tiên rơi đúng đầu trang N.
double _storyTime(double clock) {
  final page = HolidayController.storyStart;
  if (page == null) return clock;
  return clock + (_storyShift ??= page * KitChapter.seconds - clock);
}

double? _storyShift;

/// Nhịp [HolidayClock.slow] nhưng chỉ báo lúc chương truyện đang mờ sang
/// chương sau (+1 nhịp để vẽ chương mới rõ hẳn) → ở mức lite nền chỉ vẽ lại
/// ~[KitChapter.fade] giây mỗi [KitChapter.seconds] giây, còn lại đứng yên.
class _StoryBeat extends ChangeNotifier {
  static final instance = _StoryBeat();

  bool _fading = false;

  void _tick() {
    final into = _storyTime(HolidayClock.seconds) % KitChapter.seconds;
    final fading = into >= KitChapter.seconds - KitChapter.fade;
    if (fading || _fading) notifyListeners();
    _fading = fading;
  }

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) HolidayClock.slow.addListener(_tick);
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      HolidayClock.slow.removeListener(_tick);
      _fading = false;
    }
  }
}

// ============================================================
// FRONT (hạt rơi + dây trang trí)
// ============================================================

/// Tính cách cố định của 1 hạt.
class _Particle {
  final double phase, size, sway, rot, speed, swayHz, spin;
  final int tone;

  const _Particle({
    required this.phase,
    required this.size,
    required this.sway,
    required this.rot,
    required this.speed,
    required this.swayHz,
    required this.spin,
    required this.tone,
  });

  static final List<_Particle> pool = () {
    final r = math.Random(20261225);
    return List.generate(
      90,
      (_) => _Particle(
        phase: r.nextDouble(),
        size: r.nextDouble(),
        sway: 8 + r.nextDouble() * 22,
        rot: r.nextDouble() * math.pi * 2,
        speed: 15 + r.nextDouble() * 19, // giây / 1 lần rơi hết màn
        swayHz: .07 + r.nextDouble() * .1,
        spin: (r.nextBool() ? 1 : -1) * (.25 + r.nextDouble() * .5),
        tone: r.nextInt(1000),
      ),
    );
  }();
}

/// Mỗi khung 40 s bốc ngẫu nhiên 1 mức: lác đác / vừa / dày → có nhịp,
/// không đều đều như máy.
double _intensityAt(double t) {
  double level(int slot) => switch (_hash(slot, 5)) {
    < .35 => .4,
    < .80 => .7,
    _ => 1,
  };
  final x = t / 40;
  final slot = x.floor();
  final a = level(slot), b = level(slot + 1);
  return a + (b - a) * _smooth(.75, 1, x - slot);
}

/// Vị trí mọi hạt của khung hình tại [t] giây: rơi xuống (hoặc bay lên nếu
/// [rising]), chao ngang, mờ dần trước khi tới lưới card.
void _drift(
  Size size,
  double t, {
  required double density,
  required bool still,
  bool rising = false,
  required void Function(
    _Particle p,
    double x,
    double y,
    double wave,
    double angle,
    int flip,
    double fade,
  )
  put,
}) {
  final count = (size.width * size.height / density)
      .clamp(10, _Particle.pool.length)
      .round();
  for (var i = 0; i < count; i++) {
    final p = _Particle.pool[i];
    final cyc = t / p.speed + p.phase;
    final round = cyc.floor();
    final travel = cyc - round;
    final intensity = still ? .7 : _intensityAt((round - p.phase) * p.speed);
    if (_hash(i, round) >= intensity) continue;

    // Mờ dần khi xuống dưới: rõ nhất ở dải tiêu đề, tan hẳn quá ~80%
    // chiều cao → lưới card gần như không bị che.
    final yN = rising ? 1.05 - travel * 1.1 : -.05 + travel * 1.1;
    final edge = math.min(1.0, math.min(travel, 1 - travel) * 8);
    final fade = (1 - _smooth(.18, .82, yN)) * edge;
    if (fade <= .02) continue;

    final wave = math.sin(2 * math.pi * (t * p.swayHz + p.phase));
    put(
      p,
      _hash(i * 3 + 1, round) * size.width +
          wave * p.sway +
          travel * size.width * .04,
      yN * size.height,
      wave,
      // Nghiêng theo nhịp lắc + xoay chậm → giống cánh hoa chao trong gió.
      p.rot + t * p.spin + wave * .5,
      (math.sin(t * p.spin * 2.2 + p.rot).abs() * (_flips - .01)).floor(),
      fade,
    );
  }
}

/// Mỗi hình có [_flips] bản nghiêng dần → hạt lật 3D khi rơi.
const _flips = 5;

List<Sprite> _flipping(Size size, void Function(Canvas) paint) => [
  for (var i = 0; i < _flips; i++)
    Sprite(size, (c) {
      c.scale(1, 1 - i * .18);
      paint(c);
    }),
];

/// Độ võng của dây trang trí (px).
const _sag = 5.0;

Offset _sagAt(double x0, double w, double t) =>
    Offset(x0 + w * t, -1 + _sag * 4 * t * (1 - t));

/// Dây võng nhiều nhịp chạy hết bề ngang. Dây chỉ đổi khi đổi cỡ trang → giữ
/// lại đường đã dựng, không tạo mới 30 lần/giây.
Path _sagPath(double width, double w) {
  if (_sagFor == (width, w)) return _sagCache!;
  final path = Path()..moveTo(0, -1);
  for (var x = 0.0; x < width - 1; x += w) {
    path.quadraticBezierTo(x + w / 2, -1 + _sag * 2, x + w, -1);
  }
  _sagFor = (width, w);
  return _sagCache = path;
}

(double, double)? _sagFor;
Path? _sagCache;

class _FrontPainter extends CustomPainter {
  final HolidayTheme theme;
  final bool dark;

  /// Khung tĩnh (hệ điều hành bật giảm chuyển động).
  final bool still;

  _FrontPainter({
    required this.theme,
    required this.dark,
    required this.still,
    required bool run,
  }) : super(repaint: run ? HolidayClock.fast : null);

  static final _batch = SpriteBatch();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = still ? 11.0 : HolidayClock.seconds;
    final sheet = SpriteSheet.of(
      '${theme.particles!.name}.${theme.garland.name}.$dark',
      bakeScale(),
      _sprites,
    );
    _particles(sheet, size, t);
    _batch.flush(canvas, sheet);
    if (theme.garland == HolidayGarland.none) return;
    _wire(canvas, size);
    _garland(sheet, size, t);
    _batch.flush(canvas, sheet);
  }

  // ------------------------------------------------------------ hình vẽ sẵn

  List<Sprite> _sprites() => [..._particleSprites(), ..._garlandSprites()];

  /// Số hình của phần hạt rơi (dây trang trí nối tiếp phía sau).
  int get _particleKinds => switch (theme.particles!) {
    HolidayParticles.snow => 3,
    HolidayParticles.lanterns => 1,
    HolidayParticles.confetti => _confetti.length * _flips,
    HolidayParticles.blossoms => 2 + 2 * _flips,
    HolidayParticles.sakura => 1 + 3 * _flips,
    HolidayParticles.stars => 1 + _flips,
    HolidayParticles.petals => 2 * _flips,
  };

  static const _confetti = [
    Color(0xFFFFC940),
    Color(0xFF38BDF8),
    Color(0xFFF26D6D),
    Color(0xFF3FB68B),
    Color(0xFFA78BFA),
  ];

  static void Function(Canvas) _petal(Bloom b, double r) => (c) {
    c.translate(0, r / 2);
    final path = petalPath(r, notch: b == Bloom.sakura);
    c.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: b.petal,
          stops: const [0, .45, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    c.drawPath(
      path,
      Paint()
        ..color = b.petal.first.withValues(alpha: .3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .5,
    );
  };

  static void Function(Canvas) _paper(Color color) =>
      (c) => c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 4.6, height: 9),
          const Radius.circular(.8),
        ),
        Paint()..color = color,
      );

  List<Sprite> _particleSprites() {
    const petal = Size(16, 16), paper = Size(8, 12), flower = Size(24, 24);
    return switch (theme.particles!) {
      HolidayParticles.blossoms => [
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 11, 0, Bloom.mai)),
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 11, 0, Bloom.dao)),
        ..._flipping(petal, _petal(Bloom.mai, 10)),
        ..._flipping(petal, _petal(Bloom.dao, 10)),
      ],
      HolidayParticles.sakura => [
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 10, 0, Bloom.sakura)),
        ..._flipping(petal, _petal(Bloom.sakura, 11)),
        ..._flipping(petal, _petal(Bloom.ume, 9)),
        ..._flipping(paper, (c) {
          c.drawPath(
            Path()
              ..moveTo(-2.4, -2)
              ..lineTo(.6, -3.2)
              ..lineTo(2.6, .4)
              ..lineTo(-.6, 3)
              ..close(),
            Paint()..color = const Color(0xFFE9BE55),
          );
        }),
      ],
      HolidayParticles.confetti => [
        for (final color in _confetti) ..._flipping(paper, _paper(color)),
      ],
      HolidayParticles.stars => [
        Sprite(
          const Size(16, 16),
          (c) => c.drawPath(
            _starPath(Offset.zero, 6.5, 2.9),
            Paint()..color = const Color(0xFFFFC400),
          ),
        ),
        ..._flipping(paper, _paper(const Color(0xFFE53935))),
      ],
      HolidayParticles.petals => [
        for (final b in const [Bloom.dao, Bloom.sakura])
          ..._flipping(petal, _petal(b, 11)),
      ],
      HolidayParticles.snow => () {
        // Light: tuyết xanh xám nhạt (trắng thuần sẽ biến mất trên nền sáng).
        final base = dark ? Colors.white : const Color(0xFF9FB6CF);
        return [
          Sprite(
            const Size(8, 8),
            (c) => c.drawCircle(Offset.zero, 3, Paint()..color = base),
          ),
          Sprite(
            const Size(12, 12),
            (c) => c.drawCircle(Offset.zero, 3, blurPaint(base, 1.1)),
          ),
          Sprite(const Size(16, 16), (c) {
            final line = Paint()
              ..color = base
              ..strokeWidth = 1
              ..strokeCap = StrokeCap.round;
            for (var k = 0; k < 6; k++) {
              c.drawLine(Offset.zero, const Offset(0, -6.5), line);
              c.drawLine(const Offset(0, -4), const Offset(-1.8, -5.6), line);
              c.drawLine(const Offset(0, -4), const Offset(1.8, -5.6), line);
              c.rotate(math.pi / 3);
            }
          }),
        ];
      }(),
      HolidayParticles.lanterns => [
        Sprite(const Size(44, 44), (c) {
          const w = 11.0;
          c.drawCircle(Offset.zero, 14, blurPaint(const Color(0x4DFFB300), 5));
          final body = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w, height: w * 1.25),
            const Radius.circular(w * .35),
          );
          c.drawRRect(
            body,
            Paint()
              ..shader = const RadialGradient(
                colors: [
                  Color(0xFFFFF59D),
                  Color(0xFFFF8F00),
                  Color(0xFFD84315),
                ],
                stops: [0, .5, 1],
              ).createShader(body.outerRect),
          );
        }),
      ],
    };
  }

  // ------------------------------------------------------------ hạt rơi

  void _particles(SpriteSheet sheet, Size size, double t) {
    final kind = theme.particles!;
    final density = switch (kind) {
      HolidayParticles.snow => 11000.0,
      HolidayParticles.lanterns => 34000.0,
      _ => 17000.0,
    };
    void drop(
      _Particle p,
      double x,
      double y,
      double wave,
      double angle,
      int flip,
      double fade,
    ) {
      void put(int sprite, double scale, [double alpha = 1, double? rot]) =>
          _batch.add(
            sheet,
            sprite,
            x,
            y,
            rot: rot ?? angle,
            size: scale,
            alpha: alpha * fade,
          );

      switch (kind) {
        case HolidayParticles.blossoms:
          final dao = p.tone % 5 < 2 ? 1 : 0; // 60% mai, 40% đào
          if (p.tone % 7 < 2) {
            put(dao, .5 + p.size * .4, .95);
          } else {
            put(2 + dao * _flips + flip, .6 + p.size * .45, .95);
          }
        case HolidayParticles.sakura:
          switch (p.tone % 12) {
            case 0:
              put(0, .5 + p.size * .4, .95);
            case 1 || 2:
              put(1 + _flips + flip, .55 + p.size * .4, .9);
            case 3 || 4:
              put(1 + 2 * _flips + flip, .6 + p.size * .5, .9);
            default:
              put(1 + flip, .55 + p.size * .5, .95);
          }
        case HolidayParticles.confetti:
          put(p.tone % _confetti.length * _flips + flip, .6 + p.size * .45, .8);
        case HolidayParticles.stars:
          p.tone % 3 == 0
              ? put(0, .5 + p.size * .5, .9)
              : put(1 + flip, .6 + p.size * .4, .65);
        case HolidayParticles.petals:
          put(p.tone % 2 * _flips + flip, .5 + p.size * .4, .88);
        case HolidayParticles.snow:
          final a = .42 + p.size * .43;
          p.tone % 6 == 0
              ? put(2, .4 + p.size * .75, a, p.rot)
              : put(p.size > .6 ? 1 : 0, .37 + p.size * .73, a, 0);
        case HolidayParticles.lanterns:
          final flicker = .8 + .2 * math.sin(t * 1.9 + p.rot);
          put(0, .55 + p.size * .45, flicker, wave * .08);
      }
    }

    _drift(
      size,
      t,
      density: density,
      still: still,
      rising: kind == HolidayParticles.lanterns,
      put: drop,
    );
  }

  // ------------------------------------------------------------ dây trang trí
  //
  // Tất cả nằm gọn trong ~16 px mép trên (khoảng đệm trên của header) →
  // không đè lên tiêu đề / nút.

  static const _bulbColors = [
    Color(0xFFFF5252),
    Color(0xFF69F0AE),
    Color(0xFFFFD740),
    Color(0xFF40C4FF),
  ];

  static void _lantern(Canvas c, List<Color> body, Color tassel, double glow) {
    const r = Rect.fromLTWH(-4.4, 3.4, 8.8, 9);
    c.drawOval(
      r.inflate(2.5),
      blurPaint(const Color(0xFFFF7043).withValues(alpha: glow), 3),
    );
    c.drawLine(
      Offset.zero,
      const Offset(0, 3.6),
      Paint()
        ..color = const Color(0xFFFFC940)
        ..strokeWidth = .8,
    );
    c.drawOval(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.2, -.2),
          colors: body,
          stops: const [0, .55, 1],
        ).createShader(r),
    );
    final rib = Paint()
      ..color = Colors.black.withValues(alpha: .14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .5;
    c.drawOval(Rect.fromCenter(center: r.center, width: 4, height: 9), rib);
    final cap = Paint()..color = const Color(0xFFFFC940);
    c.drawRect(
      Rect.fromCenter(center: r.topCenter, width: 4.4, height: 1.4),
      cap,
    );
    c.drawRect(
      Rect.fromCenter(center: r.bottomCenter, width: 4.4, height: 1.4),
      cap,
    );
    c.drawLine(
      r.bottomCenter,
      r.bottomCenter + const Offset(0, 4),
      Paint()
        ..color = tassel
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
  }

  static const _redLantern = [
    Color(0xFFFF8A80),
    Color(0xFFE53935),
    Color(0xFF8E0000),
  ];
  static const _orangeLantern = [
    Color(0xFFFFF59D),
    Color(0xFFFF8F00),
    Color(0xFFBF360C),
  ];

  List<Sprite> _garlandSprites() {
    final glow = dark ? .34 : .18;
    const hang = Size(20, 22), flower = Size(22, 22);
    return switch (theme.garland) {
      HolidayGarland.none => const [],
      HolidayGarland.bulbs => [
        for (final color in _bulbColors) ...[
          // tắt
          Sprite.hang(const Size(10, 10), (c) {
            c.drawRect(
              Rect.fromCenter(
                center: const Offset(0, 1.2),
                width: 2.6,
                height: 2.2,
              ),
              Paint()
                ..color = dark
                    ? const Color(0xFF78909C)
                    : const Color(0xFF546E7A),
            );
            c.drawOval(
              Rect.fromCenter(
                center: const Offset(0, 4.8),
                width: 4.4,
                height: 6,
              ),
              Paint()
                ..color = Color.lerp(
                  color,
                  dark ? Colors.black : Colors.white,
                  dark ? .5 : .35,
                )!,
            );
          }),
          // sáng (chồng lên bóng tắt)
          Sprite(const Size(34, 34), (c) {
            c.drawCircle(
              Offset.zero,
              6,
              blurPaint(color.withValues(alpha: dark ? .55 : .40), 4.5),
            );
            c.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 4.4, height: 6),
              Paint()..color = Color.lerp(color, Colors.white, .25)!,
            );
          }),
        ],
      ],
      HolidayGarland.lanterns => [
        Sprite.hang(
          hang,
          (c) => _lantern(c, _orangeLantern, const Color(0xFFFFC940), glow),
        ),
      ],
      HolidayGarland.flags => [
        for (final red in const [true, false])
          Sprite.hang(const Size(12, 13), (c) {
            c.drawPath(
              Path()
                ..moveTo(-4.5, 0)
                ..lineTo(4.5, 0)
                ..lineTo(0, 11)
                ..close(),
              Paint()
                ..color = red
                    ? const Color(0xFFDA251D)
                    : const Color(0xFFFFC400),
            );
            if (red) {
              c.drawPath(
                _starPath(const Offset(0, 3.7), 2, .9),
                Paint()..color = const Color(0xFFFFEB3B),
              );
            }
          }),
      ],
      HolidayGarland.blossoms => [
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 10, 0, Bloom.mai)),
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 10, 0, Bloom.dao)),
        Sprite.hang(
          hang,
          (c) => _lantern(c, _redLantern, const Color(0xFFFFC940), glow),
        ),
        // lá non
        Sprite(const Size(8, 14), (c) {
          c.drawPath(
            Path()
              ..moveTo(0, 6)
              ..quadraticBezierTo(-4, 0, 0, -6)
              ..quadraticBezierTo(4, 0, 0, 6),
            Paint()..color = const Color(0xFF8BC34A),
          );
        }),
      ],
      HolidayGarland.shimenawa => [
        // 1 mắt dây thừng xoắn
        Sprite(const Size(12, 8), (c) {
          c.drawPath(
            Path()
              ..moveTo(-5.4, 2.4)
              ..quadraticBezierTo(-2.4, -2.8, 3.6, -2.6)
              ..quadraticBezierTo(6, -2, 5.2, -.4)
              ..quadraticBezierTo(1.5, 2.9, -4, 2.9)
              ..close(),
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF4DFA2),
                  Color(0xFFD2A94E),
                  Color(0xFF94702A),
                ],
              ).createShader(const Rect.fromLTRB(-6, -3, 6, 3)),
          );
        }),
        // giấy shide gấp khúc
        Sprite.hang(const Size(16, 18), (c) {
          final paper = Path()
            ..moveTo(-1.5, 0)
            ..lineTo(2, 0)
            ..lineTo(1, 4.6)
            ..lineTo(5, 4.6)
            ..lineTo(3.2, 9.6)
            ..lineTo(6.4, 9.6)
            ..lineTo(2, 16.4)
            ..lineTo(-1.4, 16.4)
            ..lineTo(.2, 11.2)
            ..lineTo(-3, 11.2)
            ..lineTo(-1.2, 6.2)
            ..lineTo(-4.6, 6.2)
            ..close();
          c.drawPath(paper, Paint()..color = const Color(0xFFFDFDFB));
          c.drawPath(
            paper,
            Paint()
              ..color = const Color(0xFF94A3B8).withValues(alpha: dark ? .5 : 1)
              ..style = PaintingStyle.stroke
              ..strokeWidth = dark ? .5 : .7,
          );
        }),
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 9, 0, Bloom.ume)),
        Sprite(flower, (c) => paintBloom(c, Offset.zero, 9, 0, Bloom.sakura)),
        Sprite.hang(
          hang,
          (c) => _lantern(c, _redLantern, const Color(0xFFFFE08A), glow),
        ),
      ],
    };
  }

  /// Độ dài 1 nhịp võng, chia đều cho vừa bề ngang.
  double _spanOf(Size size) {
    final want = switch (theme.garland) {
      HolidayGarland.bulbs => 150.0,
      HolidayGarland.lanterns => 190.0,
      HolidayGarland.flags => 200.0,
      _ => 230.0,
    };
    return size.width / (size.width / want).ceil();
  }

  void _wire(Canvas canvas, Size size) {
    if (theme.garland == HolidayGarland.shimenawa) {
      return; // dây là các mắt thừng
    }
    final twig = theme.garland == HolidayGarland.blossoms;
    final w = _spanOf(size);
    final Path path;
    if (twig) {
      path = Path()..moveTo(0, 2);
      for (var x = 0.0; x < size.width - 1; x += w) {
        path.cubicTo(x + w * .3, 6, x + w * .6, -2, x + w, 2);
      }
    } else {
      path = _sagPath(size.width, w);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = twig
            ? (dark ? const Color(0xFF8D6E63) : const Color(0xFF6D4C41))
            : dark
            ? Colors.white.withValues(alpha: .22)
            : const Color(0xFF64748B).withValues(alpha: .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = twig ? 2.2 : .9,
    );
  }

  void _garland(SpriteSheet sheet, Size size, double t) {
    final base = _particleKinds;
    final w = _spanOf(size);
    double swing(int i, double hz, double amp) =>
        math.sin(2 * math.pi * (t * hz + i * .19)) * amp;
    void put(
      int s,
      Offset p, {
      double rot = 0,
      double size = 1,
      double a = 1,
    }) =>
        _batch.add(sheet, base + s, p.dx, p.dy, rot: rot, size: size, alpha: a);

    var idx = 0;
    for (var x0 = 0.0; x0 < size.width - 1; x0 += w) {
      switch (theme.garland) {
        case HolidayGarland.none:
          return;
        case HolidayGarland.bulbs:
          final wave = math.sin(math.pi * t); // 2 s / nhịp
          for (var k = 1; k <= 5; k++, idx++) {
            final at = _sagAt(x0, w, k / 6);
            final color = idx % _bulbColors.length * 2;
            put(color, at);
            put(
              color + 1,
              at + const Offset(0, 4.8),
              a: (.5 + (idx.isEven ? wave : -wave) * 1.6).clamp(0, 1),
            );
          }
        case HolidayGarland.lanterns:
          for (var k = 1; k <= 4; k++, idx++) {
            put(0, _sagAt(x0, w, k / 5), rot: swing(idx, .1, .1));
          }
        case HolidayGarland.flags:
          for (var k = 1; k <= 10; k++, idx++) {
            put(idx % 2, _sagAt(x0, w, k / 11), rot: swing(idx, .2, .12));
          }
        case HolidayGarland.blossoms:
          // cụm hoa lớn nhỏ xen lồng đèn, lặp theo nhịp cành
          for (final (f, y, s, sprite) in const [
            (.02, 3.0, .8, 3),
            (.07, 4.5, .85, 1),
            (.12, 2.0, .6, 1),
            (.19, 6.0, .55, 0),
            (.25, 2.0, .7, 3),
            (.30, 3.0, 1.0, 2),
            (.40, 1.5, .55, 1),
            (.46, 4.5, .9, 0),
            (.52, 1.0, .62, 0),
            (.57, 5.0, .5, 1),
            (.64, 1.0, .7, 3),
            (.72, 3.0, .78, 1),
            (.78, .5, .5, 0),
            (.84, .5, 1.0, 2),
            (.94, 3.5, .7, 0),
          ]) {
            idx++;
            put(
              sprite,
              Offset(x0 + w * f, y),
              rot: switch (sprite) {
                2 => swing(idx, .12, .12),
                3 => 1.2 + idx * 1.7 % 2,
                _ => idx * 1.3 + swing(idx, .08, .08),
              },
              size: s,
            );
          }
        case HolidayGarland.shimenawa:
          final n = (w / 8).round();
          for (var k = 0; k < n; k++) {
            final f = (k + .5) / n;
            put(
              0,
              _sagAt(x0, w, f) + const Offset(0, 2),
              rot: math.atan2(_sag * 4 * (1 - 2 * f), w),
            );
          }
          for (final (f, s, sprite) in const [
            (.0, .9, 2),
            (.05, .6, 3),
            (.18, .82, 1),
            (.34, 1.0, 4),
            (.47, .62, 3),
            (.52, .85, 2),
            (.67, .82, 1),
            (.83, 1.0, 4),
          ]) {
            idx++;
            final flower = sprite == 2 || sprite == 3;
            put(
              sprite,
              _sagAt(x0, w, f) + Offset(0, flower ? 4 : 2.5),
              rot: flower ? idx * 1.1 : swing(idx, .14, .13),
              size: s,
            );
          }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FrontPainter old) =>
      old.theme != theme || old.dark != dark || old.still != still;
}

/// Hạt rơi + dây trang trí của 1 bộ hình riêng ([HolidayKit]).
class _KitFrontPainter extends CustomPainter {
  final HolidayKit kit;
  final bool dark;
  final bool still;

  _KitFrontPainter({
    required this.kit,
    required this.dark,
    required this.still,
    required bool run,
  }) : super(repaint: run ? HolidayClock.fast : null);

  static final _batch = SpriteBatch();

  List<Sprite> _sprites() => [
    for (final d in kit.drops)
      if (d.flip)
        ..._flipping(d.size, (c) => d.paint(c, dark))
      else
        Sprite(d.size, (c) => d.paint(c, dark)),
    for (final h in kit.hangs)
      h.centered
          ? Sprite(h.size, (c) => h.paint(c, dark))
          : Sprite.hang(h.size, (c) => h.paint(c, dark)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = still ? 11.0 : HolidayClock.seconds;
    final sheet = SpriteSheet.of('${kit.id}.$dark', bakeScale(), _sprites);

    final drops = kit.drops;
    final total = drops.fold(0, (sum, d) => sum + d.weight);
    _drift(
      size,
      t,
      density: kit.density,
      still: still,
      put: (p, x, y, wave, angle, flip, fade) {
        var n = p.tone % total, sprite = 0, i = 0;
        while (n >= drops[i].weight) {
          n -= drops[i].weight;
          sprite += drops[i].flip ? _flips : 1;
          i++;
        }
        final d = drops[i];
        _batch.add(
          sheet,
          d.flip ? sprite + flip : sprite,
          x,
          y,
          rot: angle,
          size: d.min + (d.max - d.min) * p.size,
          alpha: d.alpha * fade,
        );
      },
    );
    _batch.flush(canvas, sheet);

    final w = size.width / (size.width / kit.span).ceil();
    canvas.drawPath(
      _sagPath(size.width, w),
      Paint()
        ..color = kit.wireColor(dark)
        ..style = PaintingStyle.stroke
        ..strokeWidth = kit.wireWidth,
    );
    final first = drops.fold(0, (sum, d) => sum + (d.flip ? _flips : 1));
    var idx = 0;
    for (var x0 = 0.0; x0 < size.width - 1; x0 += w) {
      for (final (i, h) in kit.hangs.indexed) {
        for (final (f, y, scale) in h.at) {
          idx++;
          final at = _sagAt(x0, w, f);
          _batch.add(
            sheet,
            first + i,
            at.dx,
            at.dy + y,
            rot: math.sin(2 * math.pi * (t * .12 + idx * .19)) * h.swing,
            size: scale,
            alpha: h.blink ? .7 + .3 * math.sin(math.pi * t + idx * 2.4) : 1,
          );
        }
      }
    }
    _batch.flush(canvas, sheet);
  }

  @override
  bool shouldRepaint(covariant _KitFrontPainter old) =>
      old.kit != kit || old.dark != dark || old.still != still;
}

// ============================================================
// MÀU ÁM THEO THEME (viền khung, tiêu đề trang)
// ============================================================

/// Màu viền khung + chữ tiêu đề, ám nhẹ theo theme đang hiện: trang trí ngày
/// lễ trước, rồi tới chủ đề màu. Không có cả hai (Graphite, ngày thường) →
/// giữ màu chữ như cũ.
class ThemeTint extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    ({Color frame, Color title}) tint,
    Widget? child,
  )
  builder;

  /// Phần không đổi theo màu → không build lại.
  final Widget? child;
  const ThemeTint({super.key, required this.builder, this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: HolidayController.changes,
    child: child,
    builder: (context, child) {
      final c = context.dash;
      final dark = context.isDark;
      final hue =
          HolidayController.activeScene?.theme.accent(dark) ??
          (ThemeController.palette.value.id == DashPalette.graphite.id
              ? null
              : c.brand);
      return builder(context, (
        frame: hue == null ? c.text : Color.lerp(c.border, hue, .45)!,
        title: hue == null
            ? c.text
            : Color.lerp(c.text, hue, dark ? .28 : .42)!,
      ), child);
    },
  );
}

/// Đổi màu mục đang chọn (sidebar, tab All / Online / Offline) theo theme trang
/// trí. Không có trang trí → giữ màu của chủ đề màu.
class HolidayColors extends StatelessWidget {
  final Widget child;
  const HolidayColors({super.key, required this.child});

  /// Dùng lại ThemeData khi theme không đổi → phần bên trong không build lại.
  static ThemeData? _base, _tinted;
  static HolidayTheme? _for;

  static ThemeData _tint(ThemeData base, HolidayTheme theme) {
    final cached = _tinted;
    if (cached != null && identical(_base, base) && _for == theme) {
      return cached;
    }
    // Cùng công thức với các chủ đề màu → độ đậm nhạt đồng bộ.
    final t = DashColors.tinted(
      brightness: base.brightness,
      hue: 0,
      brand: theme.primary,
    );
    final c = base.extension<DashColors>()!.copyWith(
      ink: t.ink,
      navActive: t.navActive,
      brand: t.brand,
      // Chữ tối / trắng: bên nào tương phản hơn.
      onBrand: t.brand.computeLuminance() > .18
          ? const Color(0xFF111827)
          : Colors.white,
    );
    _base = base;
    _for = theme;
    return _tinted = base.copyWith(
      extensions: [...base.extensions.values.where((e) => e is! DashColors), c],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: HolidayController.changes,
    child: child,
    builder: (context, child) {
      final base = Theme.of(context);
      final theme = HolidayController.activeScene?.theme;
      // Luôn có Theme: bật / tắt trang trí không làm mất trạng thái bên trong.
      return Theme(
        data: theme == null ? base : _tint(base, theme),
        child: child!,
      );
    },
  );
}
