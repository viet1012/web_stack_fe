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

  late final int _home = _today.year == _year.year
      ? _today.month
      : (_today.year < _year.year ? 1 : 12);
  late int _month = _home;

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final width = (MediaQuery.sizeOf(context).width - 24).clamp(264.0, 348.0);
    final items = _year.inMonth(_month).toList();

    Widget nav(IconData icon, String tip, int delta) {
      final target = _month + delta;
      return IconButton(
        tooltip: tip,
        onPressed: target < 1 || target > 12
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
                      'Tháng $_month, ${_year.year}',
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
                      child: Text(
                        _today.year == _year.year ? 'Hôm nay' : 'Tháng $_home',
                      ),
                    ),
                  nav(LucideIcons.chevronLeft, 'Tháng trước', -1),
                  nav(LucideIcons.chevronRight, 'Tháng sau', 1),
                ],
              ),
              const SizedBox(height: 6),
              _MonthGrid(
                year: _year,
                month: _month,
                shift: shift,
                today: _today,
                large: true,
              ),
              const SizedBox(height: 10),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
                  child: Text(
                    'Tháng này không có ngày nghỉ lễ / nghỉ công ty.',
                    style: TextStyle(color: c.muted, fontSize: 12.5),
                  ),
                )
              else
                for (final e in items)
                  _OffRow(item: e, shift: shift, today: _today),
              const SizedBox(height: 10),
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
            maxHeight: (size.height - (small ? 20 : 48)).clamp(0, 760),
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
                  _Summary(year: _year, shift: shift),
                ];
                final list = [
                  for (final e in _year.items)
                    MouseRegion(
                      onEnter: (_) => _focus.value = e,
                      onExit: (_) {
                        if (_focus.value == e) _focus.value = null;
                      },
                      child: _OffRow(item: e, shift: shift, today: _today),
                    ),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 7),
      decoration: BoxDecoration(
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
            padding: const EdgeInsets.only(left: 5, bottom: 5),
            child: Text(
              'Tháng $m',
              style: displayText(
                size: 13.5,
                weight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _focus,
            builder: (context, focus, _) => _MonthGrid(
              year: _year,
              month: m,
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
/// [large] = popover (ô cao, có ngày âm lịch); mặc định = ô nhỏ, đủ 6 hàng để
/// 12 tháng cao bằng nhau.
class _MonthGrid extends StatelessWidget {
  final WorkYear year;
  final int month;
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
    final lead = DateTime(year.year, month).weekday - 1;
    final count = DateTime(year.year, month + 1, 0).day;
    final rows = large ? ((lead + count) / 7).ceil() : 6;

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
                      color: _weekendColor(context, i + 1) ?? c.muted,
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

  /// Thứ 7 xanh dương, CN đỏ (như lịch giấy); ngày thường null.
  static Color? _weekendColor(BuildContext context, int weekday) =>
      switch (weekday) {
        DateTime.saturday =>
          context.isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
        DateTime.sunday => context.dash.bad,
        _ => null,
      };

  Widget _cell(BuildContext context, int day, int count) {
    final h = large ? 38.0 : 23.0;
    if (day < 1 || day > count) return SizedBox(height: h);

    final c = context.dash;
    final date = DateTime(year.year, month, day);
    final off = year.on(date);
    final kind = off?.kind(shift);
    final color = kind == null ? null : _kindColor(context, kind);
    final isToday = date == today;

    // Ngày kề bên cùng hàng, cùng loại → không bo góc phía đó (nối dải).
    bool joins(int delta) {
      final d = date.add(Duration(hours: 24 * delta + 12)); // tránh lệch DST
      return kind != null &&
          d.month == month &&
          year.on(d)?.kind(shift) == kind;
    }

    final radius = Radius.circular(large ? 9 : 7);
    final left = date.weekday != DateTime.monday && joins(-1);
    final right = date.weekday != DateTime.sunday && joins(1);
    final fg = color?.fg ?? _weekendColor(context, date.weekday) ?? c.text;

    final lunar = off != null || large ? VnLunarCalendar.fromSolar(date) : null;
    final lunarText = lunar == null
        ? ''
        : (lunar.day == 1 ? '1/${lunar.month}' : '${lunar.day}');

    Widget cell = AnimatedOpacity(
      duration: Motion.of(context, Motion.fast),
      opacity: focus != null && off != null && off != focus ? .28 : 1,
      child: Container(
        height: h,
        margin: const EdgeInsets.symmetric(vertical: 1),
        // Hôm nay: viền đậm, vẫn thấy khi ô đã tô màu.
        foregroundDecoration: isToday
            ? BoxDecoration(
                borderRadius: BorderRadius.all(radius),
                border: Border.all(color: c.text, width: 1.8),
              )
            : null,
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
                    color: color.bg,
                    borderRadius: BorderRadius.horizontal(
                      left: left ? Radius.zero : radius,
                      right: right ? Radius.zero : radius,
                    ),
                  ),
                ),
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
                    fontWeight: off != null || isToday
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (large)
                  Text(
                    lunarText,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: color?.fg.withValues(alpha: .85) ?? c.muted,
                      fontSize: 9.5,
                      height: 1.15,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    if (off != null) {
      cell = Tooltip(
        message:
            '${_range(date, date)} · ${off.name}\n'
            '${kind!.description} · Âm lịch ${lunar!.day}/${lunar.month}',
        child: cell,
      );
    }
    return cell;
  }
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

    return Opacity(
      opacity: past ? .55 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 32,
              decoration: BoxDecoration(
                color: _kindColor(context, kind).bg,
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
                      color: c.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    [
                      _range(item.from, item.to),
                      if (kind.label != item.name) kind.label,
                    ].join(' · '),
                    style: TextStyle(
                      color: c.muted,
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
                  color: c.textSoft,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
