import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../calendar/work_calendar.dart';
import '../holiday/vn_lunar_calendar.dart';
import '../theme/dash_theme.dart';
import 'form_ui.dart' show PanelHeader, showDashDialog;

// ============================================================
// HELPERS
// ============================================================

/// Màu theo đúng chú thích trên lịch giấy: đỏ / vàng / tím / xanh lá.
({Color bg, Color fg}) _kindColor(BuildContext context, DayKind k) =>
    switch (k) {
      DayKind.publicHoliday => (bg: const Color(0xFFDC2626), fg: Colors.white),
      DayKind.compensation => (
        bg: const Color(0xFFFBBF24),
        fg: const Color(0xFF111827),
      ),
      DayKind.company => (bg: const Color(0xFF8B5CF6), fg: Colors.white),
      DayKind.annualLeave => (bg: const Color(0xFF15803D), fg: Colors.white),
      DayKind.weekly => (bg: context.dash.border, fg: context.dash.text),
    };

/// Nền ngày nghỉ đã qua: còn ám nhẹ màu gốc để vẫn nhận ra loại nghỉ.
Color _pastBg(BuildContext context, Color bg) => Color.alphaBlend(
  bg.withValues(alpha: context.isDark ? .26 : .17),
  context.dash.surface,
);

/// Chữ ngày đã qua: xám, nhưng vẫn đọc được.
Color _pastFg(BuildContext context) =>
    Color.lerp(context.dash.faint, context.dash.muted, .35)!;

const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

String _dm(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

String _range(DateTime a, DateTime b) => a == b
    ? '${_weekdays[a.weekday - 1]}, ${_dm(a)}'
    : '${_weekdays[a.weekday - 1]} ${_dm(a)} – ${_weekdays[b.weekday - 1]} ${_dm(b)}';

/// Tooltip nút lịch ở header.
String workCalendarTooltip(DateTime now) {
  final n = WorkCalendar.next(now);
  if (n == null) return 'Lịch làm việc';
  return n.ongoing
      ? 'Lịch làm việc · Đang nghỉ ${n.brk.title}'
      : 'Lịch làm việc · Còn ${n.days} ngày đến ${n.brk.title}';
}

/// Mở lịch cả năm.
Future<void> showWorkYearDialog(BuildContext context) =>
    showDashDialog(context, builder: (_) => const WorkYearDialog());

// ============================================================
// ICON TỜ LỊCH (ngày hôm nay)
// ============================================================

/// Tờ lịch nhỏ: gáy đỏ + số ngày hôm nay.
class WorkCalendarIcon extends StatelessWidget {
  final DateTime today;
  const WorkCalendarIcon({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Container(
      width: 19,
      height: 20,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(5),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: c.text, width: 1.4),
      ),
      child: Column(
        children: [
          Container(height: 6, color: const Color(0xFFDC2626)),
          Expanded(
            child: Center(
              child: Text(
                '${today.day}',
                textScaler: TextScaler.noScaling,
                style: displayText(
                  size: 10,
                  weight: FontWeight.w700,
                  color: c.text,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// POPOVER (1 tháng)
// ============================================================

/// Nội dung popover: đếm ngược · lịch tháng (kèm âm lịch) · ngày nghỉ trong
/// tháng · chọn ca. Đặt trong `MenuAnchor.menuChildren`.
class WorkCalendarPopover extends StatefulWidget {
  final VoidCallback onOpenYear;

  /// Test: cố định "hôm nay".
  final DateTime? now;
  const WorkCalendarPopover({super.key, required this.onOpenYear, this.now});

  @override
  State<WorkCalendarPopover> createState() => _WorkCalendarPopoverState();
}

class _WorkCalendarPopoverState extends State<WorkCalendarPopover> {
  late final DateTime _today = dateOnly(widget.now ?? DateTime.now());
  late final WorkYear _year = WorkCalendar.yearFor(_today);

  /// Mở ở tháng hiện tại, kể cả khi năm nay chưa có lịch nghỉ.
  late final DateTime _home = DateTime(_today.year, _today.month);
  late DateTime _month = _home;

  /// Chuyển tháng trong khoảng: các năm có lịch + tháng hiện tại.
  late final DateTime _first = _min(
    _home,
    DateTime(WorkCalendar.years.first.year),
  );
  late final DateTime _last = _max(
    _home,
    DateTime(WorkCalendar.years.last.year, 12),
  );

  static DateTime _min(DateTime a, DateTime b) => a.isBefore(b) ? a : b;
  static DateTime _max(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final width = (MediaQuery.sizeOf(context).width - 24).clamp(264.0, 348.0);
    final year = WorkCalendar.of(_month.year);
    final items = year?.inMonth(_month.month).toList() ?? const <DayOff>[];

    // Tháng trước năm đầu tiên có lịch (cuối 2026): không ghi chú gì.
    final note = items.isNotEmpty
        ? null
        : year != null
        ? 'Tháng này không có ngày nghỉ lễ / nghỉ công ty.'
        : _month.year > WorkCalendar.years.last.year
        ? 'Chưa có lịch nghỉ năm ${_month.year} trên dashboard.'
        : null;

    Widget nav(IconData icon, String tip, int delta) {
      final target = DateTime(_month.year, _month.month + delta);
      return IconButton(
        tooltip: tip,
        onPressed: target.isBefore(_first) || target.isAfter(_last)
            ? null
            : () => setState(() => _month = target),
        icon: Icon(icon, size: 17),
        color: c.text,
        disabledColor: c.faint.withValues(alpha: .5),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.all(5),
        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }

    // SizedBox width cố định: menu đo IntrinsicWidth → không dùng
    // LayoutBuilder / GridView ở trong.
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: ValueListenableBuilder(
          valueListenable: WorkShiftController.shift,
          builder: (context, shift, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CountdownCard(today: _today),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Tháng ${_month.month}, ${_month.year}',
                      style: displayText(
                        size: 15,
                        weight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                  if (_month != _home)
                    TextButton(
                      onPressed: () => setState(() => _month = _home),
                      style: TextButton.styleFrom(
                        foregroundColor: c.muted,
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        textStyle: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(fontSize: 12),
                      ),
                      child: const Text('Hôm nay'),
                    ),
                  nav(LucideIcons.chevronLeft, 'Tháng trước', -1),
                  nav(LucideIcons.chevronRight, 'Tháng sau', 1),
                ],
              ),
              const SizedBox(height: 6),
              _MonthGrid(
                year: year,
                month: _month,
                shift: shift,
                today: _today,
                large: true,
              ),
              const SizedBox(height: 10),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
                  child: Text(
                    note,
                    style: TextStyle(color: c.muted, fontSize: 12.5),
                  ),
                ),
              if (items.isNotEmpty) ...[
                for (final e in items)
                  _OffRow(item: e, shift: shift, today: _today),
                const SizedBox(height: 10),
              ],
              const _ShiftSwitch(),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: widget.onOpenYear,
                icon: const Icon(LucideIcons.calendarDays, size: 16),
                label: Text('Xem cả năm ${_year.year}'),
                style: FilledButton.styleFrom(
                  backgroundColor: c.ink,
                  foregroundColor: c.onInk,
                  minimumSize: const Size(0, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DIALOG (12 tháng)
// ============================================================

class WorkYearDialog extends StatefulWidget {
  /// Test: cố định "hôm nay".
  final DateTime? now;
  const WorkYearDialog({super.key, this.now});

  @override
  State<WorkYearDialog> createState() => _WorkYearDialogState();
}

class _WorkYearDialogState extends State<WorkYearDialog> {
  late final DateTime _today = dateOnly(widget.now ?? DateTime.now());
  late final WorkYear _year = WorkCalendar.yearFor(_today);

  /// Dòng đang trỏ trong danh sách → làm nổi ngày tương ứng trên lịch.
  final _focus = ValueNotifier<DayOff?>(null);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final size = MediaQuery.sizeOf(context);
    final small = size.width < 600;
    final wide = size.width >= 1040;
    final pad = small ? 16.0 : 24.0;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(small ? 10 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 1240,
            maxHeight: (size.height - (small ? 20 : 48)).clamp(0, 860),
          ),
          child: Material(
            color: c.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.border),
            ),
            child: ValueListenableBuilder(
              valueListenable: WorkShiftController.shift,
              builder: (context, shift, _) {
                final months = _months(shift);
                final side = [
                  _CountdownCard(today: _today),
                  const SizedBox(height: 14),
                  _YearProgress(year: _year, shift: shift, today: _today),
                  const SizedBox(height: 14),
                  _Summary(year: _year, shift: shift),
                ];
                Widget row(DayOff e) => MouseRegion(
                  onEnter: (_) => _focus.value = e,
                  onExit: (_) {
                    if (_focus.value == e) _focus.value = null;
                  },
                  child: _OffRow(item: e, shift: shift, today: _today),
                );
                // Sắp tới lên đầu; đã qua dồn xuống cuối.
                bool isPast(DayOff e) => daysBetween(e.to, _today) > 0;
                final past = _year.items.where(isPast);
                final list = [
                  for (final e in _year.items)
                    if (!isPast(e)) row(e),
                  if (past.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                      child: Text(
                        'Đã qua',
                        style: TextStyle(
                          color: c.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final e in past) row(e),
                  ],
                ];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PanelHeader(
                      icon: LucideIcons.calendarDays,
                      title: 'Lịch làm việc ${_year.year}',
                      subtitle: _year.source,
                      onClose: () => Navigator.of(context).maybePop(),
                      trailing: wide
                          ? const SizedBox(width: 280, child: _ShiftSwitch())
                          : null,
                    ),
                    Expanded(
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    padding: EdgeInsets.fromLTRB(
                                      pad,
                                      2,
                                      18,
                                      pad,
                                    ),
                                    child: months,
                                  ),
                                ),
                                Container(
                                  width: 330,
                                  decoration: BoxDecoration(
                                    color: c.bg,
                                    border: Border(
                                      left: BorderSide(color: c.border),
                                      top: BorderSide(color: c.border),
                                    ),
                                  ),
                                  child: ListView(
                                    padding: const EdgeInsets.all(16),
                                    children: [
                                      ...side,
                                      const SizedBox(height: 14),
                                      ...list,
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ListView(
                              padding: EdgeInsets.fromLTRB(pad, 2, pad, pad),
                              children: [
                                const _ShiftSwitch(),
                                const SizedBox(height: 12),
                                ...side,
                                const SizedBox(height: 16),
                                months,
                                const SizedBox(height: 16),
                                ...list,
                              ],
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _months(WorkShift shift) => LayoutBuilder(
    builder: (context, cons) {
      const gap = 12.0;
      // Màn rộng: 4 cột × 3 hàng → thấy trọn 12 tháng, không phải cuộn.
      final cols = ((cons.maxWidth + gap) / (190 + gap)).floor().clamp(1, 4);
      final w = (cons.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var m = 1; m <= 12; m++)
            SizedBox(width: w.floorToDouble(), child: _monthCard(m, shift)),
        ],
      );
    },
  );

  Widget _monthCard(int m, WorkShift shift) {
    final c = context.dash;
    final current = _today.year == _year.year && _today.month == m;
    final past = daysBetween(DateTime(_year.year, m + 1), _today) >= 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 7),
      decoration: BoxDecoration(
        color: past ? c.bg : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: current ? c.brand : c.border,
          width: current ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tháng $m',
                    style: displayText(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: past ? c.muted : c.text,
                    ),
                  ),
                ),
                if (past)
                  Icon(
                    LucideIcons.check,
                    size: 14,
                    color: c.muted,
                    semanticLabel: 'Đã qua',
                  ),
              ],
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _focus,
            builder: (context, focus, _) => _MonthGrid(
              year: _year,
              month: DateTime(_year.year, m),
              shift: shift,
              today: _today,
              focus: focus,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// LƯỚI 1 THÁNG
// ============================================================

/// Lưới T2 → CN. Các ngày nghỉ cùng loại liền nhau nối thành 1 dải màu.
/// Dưới mỗi ngày là ngày âm lịch, mùng 1 ghi kèm tháng (1/2).
/// [large] = popover (ô to); mặc định = ô nhỏ, đủ 6 hàng để 12 tháng cao bằng
/// nhau.
/// Ngày đã qua xám đi; hôm nay có [_TodayMark].
class _MonthGrid extends StatelessWidget {
  /// null = năm chưa có lịch nghỉ → chỉ hiện ngày.
  final WorkYear? year;

  /// Ngày 1 của tháng.
  final DateTime month;
  final WorkShift shift;
  final DateTime today;
  final bool large;

  /// Ngày nghỉ cần làm nổi (các ngày nghỉ khác mờ đi).
  final DayOff? focus;

  const _MonthGrid({
    required this.year,
    required this.month,
    required this.shift,
    required this.today,
    this.large = false,
    this.focus,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final lead = month.weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final rows = large ? ((lead + count) / 7).ceil() : 6;
    final monthPast = !DateTime(month.year, month.month + 1).isAfter(today);

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    _weekdays[i],
                    style: TextStyle(
                      color: monthPast
                          ? _pastFg(context)
                          : _weekendColor(context, i + 1) ?? c.muted,
                      fontSize: large ? 11.5 : 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: large ? 4 : 3),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _cell(context, r * 7 + i - lead + 1, count)),
            ],
          ),
      ],
    );
  }

  /// Đổi âm lịch tốn nhiều phép tính, mà trỏ chuột trong lịch năm là dựng lại cả
  /// 365 ô → nhớ kết quả.
  static final _lunarCache = <DateTime, LunarDate>{};
  static LunarDate _lunarOf(DateTime date) =>
      _lunarCache.putIfAbsent(date, () => VnLunarCalendar.fromSolar(date));

  /// Thứ 7 xanh dương, CN đỏ (như lịch giấy); ngày thường null.
  static Color? _weekendColor(BuildContext context, int weekday) =>
      switch (weekday) {
        DateTime.saturday =>
          context.isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
        DateTime.sunday => context.dash.bad,
        _ => null,
      };

  Widget _cell(BuildContext context, int day, int count) {
    final h = large ? 38.0 : 28.0;
    if (day < 1 || day > count) return SizedBox(height: h);

    final c = context.dash;
    final date = DateTime(month.year, month.month, day);
    final off = year?.on(date);
    final kind = off?.kind(shift);
    final color = kind == null ? null : _kindColor(context, kind);
    final isToday = date == today;
    // Đang trỏ dòng của ngày này trong danh sách → hiện lại màu gốc.
    final past = date.isBefore(today) && (off == null || off != focus);

    // Ngày kề bên cùng hàng, cùng loại → không bo góc phía đó (nối dải).
    bool joins(int delta) {
      final d = date.add(Duration(hours: 24 * delta + 12)); // tránh lệch DST
      return kind != null &&
          d.month == month.month &&
          year?.on(d)?.kind(shift) == kind;
    }

    final radius = Radius.circular(large ? 9 : 7);
    final left = date.weekday != DateTime.monday && joins(-1);
    final right = date.weekday != DateTime.sunday && joins(1);
    final fg = past
        ? _pastFg(context)
        : color?.fg ??
              (isToday ? c.onInk : null) ??
              _weekendColor(context, date.weekday) ??
              c.text;

    final lunar = _lunarOf(date);
    final newMoon = lunar.day == 1;

    Widget cell = AnimatedOpacity(
      duration: Motion.of(context, Motion.fast),
      opacity: focus != null && off != null && off != focus ? .28 : 1,
      child: Container(
        height: h,
        margin: const EdgeInsets.symmetric(vertical: 1),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Lấn .7px sang ô kế → dải màu không hở đường ghép khi độ rộng ô
            // lẻ pixel.
            if (color != null)
              Positioned.fill(
                right: right ? -.7 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: past ? _pastBg(context, color.bg) : color.bg,
                    borderRadius: BorderRadius.horizontal(
                      left: left ? Radius.zero : radius,
                      right: right ? Radius.zero : radius,
                    ),
                  ),
                ),
              ),
            if (isToday)
              Positioned.fill(
                child: _TodayMark(radius: radius, onColor: color != null),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$day',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: fg,
                    fontSize: large ? 13.5 : 11.5,
                    height: 1.15,
                    fontWeight: (off != null && !past) || isToday
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  newMoon ? '1/${lunar.month}' : '${lunar.day}',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: past
                        ? fg
                        : color != null || isToday
                        ? fg.withValues(alpha: .85)
                        : newMoon
                        ? c.text
                        : c.muted,
                    fontSize: large ? 9.5 : 8.5,
                    fontWeight: newMoon ? FontWeight.w700 : null,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (off != null || isToday) {
      cell = Tooltip(
        message: [
          [
            if (isToday) 'Hôm nay',
            _range(date, date),
            if (off != null) off.name,
          ].join(' · '),
          [
            if (kind != null) kind.description,
            'Âm lịch ${lunar.day}/${lunar.month}',
          ].join(' · '),
        ].join('\n'),
        child: cell,
      );
    }
    return cell;
  }
}

/// Dấu "hôm nay": ô nền đậm bật ra, rồi một vòng sáng lan 3 nhịp và dừng hẳn
/// (không chạy mãi → không tốn CPU). [onColor] = ô đã tô màu ngày nghỉ → chỉ
/// viền kép, giữ nguyên màu loại nghỉ.
class _TodayMark extends StatefulWidget {
  final Radius radius;
  final bool onColor;
  const _TodayMark({required this.radius, required this.onColor});

  @override
  State<_TodayMark> createState() => _TodayMarkState();
}

class _TodayMarkState extends State<_TodayMark>
    with SingleTickerProviderStateMixin {
  static const _pulses = 3;
  late final _ac = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final _pop = CurvedAnimation(
    parent: _ac,
    curve: const Interval(0, .1, curve: Curves.easeOutBack),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _ac.value = 1;
    } else {
      _ac.forward();
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ac,
        builder: (context, _) => CustomPaint(
          painter: _TodayPainter(
            pop: _pop.value,
            pulse: _ac.value <= .1 || _ac.isCompleted
                ? null
                : ((_ac.value - .1) / .9 * _pulses) % 1,
            radius: widget.radius,
            onColor: widget.onColor,
            ink: c.ink,
            gap: c.surface,
            glow: c.brand,
          ),
        ),
      ),
    );
  }
}

class _TodayPainter extends CustomPainter {
  final double pop;

  /// 0 → 1 trong 1 nhịp; null = không vẽ vòng sáng.
  final double? pulse;
  final Radius radius;
  final bool onColor;
  final Color ink, gap, glow;

  const _TodayPainter({
    required this.pop,
    required this.pulse,
    required this.radius,
    required this.onColor,
    required this.ink,
    required this.gap,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(Offset.zero & size, radius);
    final p = pulse;
    if (p != null) {
      final t = Curves.easeOutCubic.transform(p);
      canvas.drawRRect(
        box.inflate(1 + 7 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - t) + .5
          ..color = glow.withValues(alpha: .75 * (1 - t)),
      );
    }

    if (onColor) {
      final line = Paint()..style = PaintingStyle.stroke;
      canvas.drawRRect(
        box.deflate(2.6),
        line
          ..strokeWidth = 1.4
          ..color = gap,
      );
      canvas.drawRRect(
        box.deflate(1),
        line
          ..strokeWidth = 2
          ..color = ink,
      );
    } else {
      final s = .7 + .3 * pop;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: size.center(Offset.zero),
            width: size.width * s,
            height: size.height * s,
          ),
          radius,
        ),
        Paint()..color = ink,
      );
    }
  }

  @override
  bool shouldRepaint(_TodayPainter old) =>
      old.pop != pop ||
      old.pulse != pulse ||
      old.onColor != onColor ||
      old.ink != ink ||
      old.gap != gap ||
      old.glow != glow;
}

// ============================================================
// ĐẾM NGƯỢC
// ============================================================

class _CountdownCard extends StatelessWidget {
  final DateTime today;
  const _CountdownCard({required this.today});

  @override
  Widget build(BuildContext context) {
    final n = WorkCalendar.next(today);
    const sub = TextStyle(color: Color(0xE6FFFFFF), fontSize: 12, height: 1.35);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
        ),
      ),
      child: n == null
          ? Text(
              'Đã hết các kỳ nghỉ trong lịch ${WorkCalendar.years.last.year}. '
              'Lịch năm sau chưa được cập nhật.',
              style: sub,
            )
          : Row(
              children: [
                Column(
                  children: [
                    Text(
                      '${n.days}',
                      style: displayText(
                        size: 34,
                        weight: FontWeight.w700,
                        color: const Color(0xFFFFE08A),
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text('ngày', style: sub),
                  ],
                ),
                Container(
                  width: 1,
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: Colors.white24,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.ongoing
                            ? 'Đang nghỉ, còn lại'
                            : 'Còn lại đến kỳ nghỉ',
                        style: sub,
                      ),
                      Text(
                        n.brk.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: displayText(
                          size: 15.5,
                          weight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                      Text(
                        '${_range(n.brk.start, n.brk.end)} · '
                        'nghỉ\u00A0${n.brk.days}\u00A0ngày',
                        style: sub,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ============================================================
// TIẾN ĐỘ NĂM
// ============================================================

/// Hôm nay + thanh thời gian cả năm: phần đã qua được tô, vạch màu = kỳ nghỉ.
class _YearProgress extends StatelessWidget {
  final WorkYear year;
  final WorkShift shift;
  final DateTime today;
  const _YearProgress({
    required this.year,
    required this.shift,
    required this.today,
  });

  static const _names = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final wait = daysBetween(today, DateTime(year.year));
    final done = year.elapsed(today);
    final left = year.remaining(shift, today);
    final p = done / year.length;
    final small = TextStyle(color: c.muted, fontSize: 12, height: 1.35);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Hôm nay', style: small),
          Text(
            '${_names[today.weekday - 1]}, ${_dm(today)}/${today.year}',
            style: displayText(
              size: 15,
              weight: FontWeight.w700,
              color: c.text,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: p),
            duration: Motion.of(context, const Duration(milliseconds: 900)),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => CustomPaint(
              size: const Size(double.infinity, 16),
              painter: _YearBarPainter(
                value: v,
                track: c.border,
                fill: c.muted,
                knob: c.ink,
                gap: c.surface,
                marks: [
                  for (final e in year.items)
                    if (e.kind(shift) != DayKind.weekly)
                      (
                        from:
                            daysBetween(DateTime(year.year), e.from) /
                            year.length,
                        to:
                            (daysBetween(DateTime(year.year), e.to) + 1) /
                            year.length,
                        color: _kindColor(context, e.kind(shift)).bg,
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  wait > 0
                      ? 'Còn $wait ngày đến năm ${year.year}'
                      : done == year.length
                      ? 'Đã hết năm ${year.year}'
                      : 'Đã qua ${(p * 100).floor()}% năm',
                  style: small,
                ),
              ),
              Text(
                wait > 0 ? '$left ngày nghỉ' : 'Còn $left ngày nghỉ',
                style: small.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _YearBarPainter extends CustomPainter {
  final double value;
  final Color track, fill, knob, gap;
  final List<({double from, double to, Color color})> marks;

  const _YearBarPainter({
    required this.value,
    required this.track,
    required this.fill,
    required this.knob,
    required this.gap,
    required this.marks,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final paint = Paint();
    RRect bar(double l, double r, double h) =>
        RRect.fromLTRBR(l, cy - h / 2, r, cy + h / 2, Radius.circular(h / 2));

    canvas.drawRRect(bar(0, size.width, 6), paint..color = track);
    final x = size.width * value;
    if (x > 0) canvas.drawRRect(bar(0, x, 6), paint..color = fill);

    for (final m in marks) {
      // Kỳ nghỉ 1 ngày chỉ rộng <1px → nới tối thiểu 3px cho dễ thấy.
      final l = (size.width * m.from).clamp(0.0, size.width - 3);
      final w = (size.width * (m.to - m.from)).clamp(3.0, size.width);
      canvas.drawRRect(
        RRect.fromLTRBR(l, cy - 6, l + w, cy + 6, const Radius.circular(1.5)),
        paint..color = m.color,
      );
    }

    if (value > 0 && value < 1) {
      final at = Offset(x.clamp(7.0, size.width - 7), cy);
      canvas.drawCircle(at, 7.5, paint..color = gap);
      canvas.drawCircle(at, 5.5, paint..color = knob);
    }
  }

  @override
  bool shouldRepaint(_YearBarPainter old) => true;
}

// ============================================================
// TỔNG HỢP (kiêm chú thích màu)
// ============================================================

class _Summary extends StatelessWidget {
  final WorkYear year;
  final WorkShift shift;
  const _Summary({required this.year, required this.shift});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final sum = year.summary(shift);
    final total = sum.values.fold(0, (a, b) => a + b);

    Widget row(String label, int n, {Color? dot, bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        children: [
          if (dot != null) ...[
            Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: dot,
                borderRadius: BorderRadius.circular(3.5),
              ),
            ),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: bold ? c.text : c.textSoft,
                fontSize: 12.5,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            n == 0 ? '–' : '$n',
            style: displayText(
              size: 13.5,
              weight: FontWeight.w700,
              color: n == 0 ? c.muted : c.text,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in sum.entries)
            row(e.key.description, e.value, dot: _kindColor(context, e.key).bg),
          Divider(height: 11, color: c.border),
          row('Tổng số ngày nghỉ (${shift.label})', total, bold: true),
        ],
      ),
    );
  }
}

// ============================================================
// 1 DÒNG NGÀY NGHỈ
// ============================================================

class _OffRow extends StatelessWidget {
  final DayOff item;
  final WorkShift shift;
  final DateTime today;
  const _OffRow({required this.item, required this.shift, required this.today});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final kind = item.kind(shift);
    final past = daysBetween(item.to, today) > 0;
    final bar = _kindColor(context, kind).bg;

    return Semantics(
      label: past ? 'Đã qua' : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 32,
              decoration: BoxDecoration(
                color: past ? _pastBg(context, bar) : bar,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      color: past ? c.muted : c.text,
                      fontSize: 13,
                      fontWeight: past ? FontWeight.w500 : FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    [
                      _range(item.from, item.to),
                      if (kind.label != item.name) kind.label,
                    ].join(' · '),
                    style: TextStyle(
                      color: past ? _pastFg(context) : c.muted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (item.days > 1) ...[
              const SizedBox(width: 8),
              Text(
                '${item.days} ngày',
                style: TextStyle(
                  color: past ? c.muted : c.textSoft,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (past) ...[
              const SizedBox(width: 8),
              Icon(LucideIcons.check, size: 14, color: c.muted),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CHỌN CA
// ============================================================

class _ShiftSwitch extends StatelessWidget {
  const _ShiftSwitch();

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return ValueListenableBuilder(
      valueListenable: WorkShiftController.shift,
      builder: (context, current, _) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: c.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            for (final s in WorkShift.values)
              Expanded(
                flex: s == WorkShift.dayA ? 3 : 2,
                child: Semantics(
                  button: true,
                  selected: s == current,
                  child: Material(
                    color: s == current ? c.surface : Colors.transparent,
                    elevation: s == current ? 1 : 0,
                    shadowColor: c.shadow,
                    borderRadius: BorderRadius.circular(7),
                    child: InkWell(
                      onTap: () => WorkShiftController.set(s),
                      borderRadius: BorderRadius.circular(7),
                      child: SizedBox(
                        height: 30,
                        child: Center(
                          child: Text(
                            s.label,
                            maxLines: 1,
                            style: TextStyle(
                              color: s == current ? c.text : c.muted,
                              fontSize: 12.5,
                              fontWeight: s == current
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
