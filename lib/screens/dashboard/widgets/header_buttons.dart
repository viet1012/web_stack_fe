import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../calendar/work_calendar.dart' show dateOnly;
import '../../../theme/dash_theme.dart';
import '../../../widgets/theme_picker.dart';
import '../../../widgets/work_calendar_panel.dart';

/// Nút chính duy nhất ở header: nền ink (đen ở Light / trắng ở Dark).
class UploadButton extends StatelessWidget {
  final bool compact;
  final VoidCallback onTap;
  const UploadButton({super.key, required this.compact, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Tooltip(
      message: 'Thêm website lên dashboard',
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.onInk,
          overlayColor: c.onInk,
          minimumSize: const Size(38, 38),
          fixedSize: compact ? const Size(38, 38) : null,
          padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.plus, size: 17),
            if (!compact) ...[
              const SizedBox(width: 6),
              const Text('Thêm website'),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cụm nút icon chung 1 viền (cao 38px, bằng ô search / bộ lọc).
class ToolGroup extends StatelessWidget {
  final List<Widget> children;
  const ToolGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// 1 nút icon trong [ToolGroup] (32×32, không viền riêng).
/// [active] = đang bật → nền xám nhạt + icon đậm. [onTap] null = disabled.
class GroupIcon extends StatelessWidget {
  final Widget child;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;
  final Color? color;

  const GroupIcon({
    super.key,
    required this.child,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final fg = onTap == null ? c.faint : (color ?? (active ? c.text : c.muted));
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? c.surface2 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          hoverColor: c.surface2,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(size: 17, color: fg),
                child: AnimatedSwitcher(
                  duration: Motion.of(context, Motion.fast),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khung popover chung của các nút ở header (chủ đề màu, lịch làm việc).
MenuStyle _popoverStyle(BuildContext context) {
  final c = context.dash;
  return MenuStyle(
    backgroundColor: WidgetStatePropertyAll(c.surface),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: const WidgetStatePropertyAll(14),
    shadowColor: WidgetStatePropertyAll(
      Colors.black.withValues(alpha: context.isDark ? .6 : .18),
    ),
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.border),
      ),
    ),
  );
}

/// Nút lịch làm việc: icon là tờ lịch ghi ngày hôm nay; bấm → popover tháng.
class CalendarButton extends StatefulWidget {
  const CalendarButton({super.key});

  @override
  State<CalendarButton> createState() => _CalendarButtonState();
}

class _CalendarButtonState extends State<CalendarButton> {
  final _menu = MenuController();
  DateTime _today = dateOnly(DateTime.now());

  /// Dashboard hay mở qua đêm → sang ngày mới thì đổi số trên icon + ô hôm nay.
  late final Timer _dayCheck;

  @override
  void initState() {
    super.initState();
    _dayCheck = Timer.periodic(const Duration(minutes: 1), (_) {
      final now = dateOnly(DateTime.now());
      if (now != _today) setState(() => _today = now);
    });
  }

  @override
  void dispose() {
    _dayCheck.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, 8),
      style: _popoverStyle(context),
      menuChildren: [
        WorkCalendarPopover(
          key: ValueKey(today),
          onOpenYear: () {
            _menu.close();
            showWorkYearDialog(this.context);
          },
        ),
      ],
      builder: (context, menu, _) => GroupIcon(
        tooltip: workCalendarTooltip(today),
        active: menu.isOpen,
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        child: WorkCalendarIcon(today: today),
      ),
    );
  }
}

/// Nút "Giao diện": mở popover chọn Sáng/Tối + chủ đề màu (gộp 1 nút cho gọn).
/// Chấm nhỏ góc icon = màu nhấn của chủ đề đang dùng.
class ThemeButton extends StatelessWidget {
  const ThemeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 8),
      style: _popoverStyle(context),
      menuChildren: const [ThemePanel()],
      builder: (context, menu, _) => GroupIcon(
        tooltip: 'Giao diện: Sáng/Tối & chủ đề màu',
        color: c.text,
        active: menu.isOpen,
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(LucideIcons.palette),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.brand,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: menu.isOpen ? c.surface2 : c.surface,
                    width: 1.5,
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

/// Refresh: chụp lại ảnh + kiểm tra lại mọi site. Chỉ icon; đang chạy thì xoay.
class RefreshButton extends StatelessWidget {
  final Animation<double> spin;
  final bool running;
  final bool coolingDown;
  final VoidCallback onTap;

  const RefreshButton({
    super.key,
    required this.spin,
    required this.running,
    required this.coolingDown,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = running || coolingDown;
    final tip = running
        ? 'Đang kiểm tra…'
        : coolingDown
        ? 'Vừa làm mới — đợi vài giây'
        : 'Refresh: chụp lại ảnh & kiểm tra lại tất cả site';
    return GroupIcon(
      tooltip: tip,
      color: context.dash.text,
      onTap: disabled ? null : onTap,
      child: RotationTransition(
        turns: spin,
        child: const Icon(LucideIcons.refreshCw),
      ),
    );
  }
}
