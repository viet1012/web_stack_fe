import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../holiday/holiday_props.dart' show HolidayThumb;
import '../holiday/holiday_quality.dart';
import '../holiday/vn_holiday.dart';
import '../theme/dash_theme.dart';
import 'theme_curtain.dart';

/// Nội dung popover "Giao diện": Sáng/Tối + theme trang trí + lưới chủ
/// đề màu theo lĩnh vực.
/// Đặt trong `MenuAnchor.menuChildren` (nút ở header).
class ThemePanel extends StatelessWidget {
  const ThemePanel({super.key});

  static const _width = 324.0;
  static const _pad = 14.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final screen = MediaQuery.sizeOf(context).width;
    final width = (screen - 24).clamp(240.0, _width);
    final tileW = (width - _pad * 2 - _gap) / 2;

    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.all(_pad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Giao diện',
              style: displayText(
                size: 14,
                weight: FontWeight.w600,
                color: c.text,
              ),
            ),
            const SizedBox(height: 10),
            const _ModeSwitch(),
            const SizedBox(height: 14),
            _HolidayPicker(tileWidth: tileW),
            const SizedBox(height: 16),
            const _SectionLabel('CHỦ ĐỀ MÀU'),
            const SizedBox(height: 8),
            ValueListenableBuilder<DashPalette>(
              valueListenable: ThemeController.palette,
              builder: (context, current, _) => Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  for (final p in DashPalette.all)
                    SizedBox(
                      width: tileW,
                      child: _Tile(
                        label: p.name,
                        selected: p.id == current.id,
                        onTap: () => ThemeController.setPalette(p),
                        leading: _Swatch(
                          colors: p.of(Theme.of(context).brightness),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// SÁNG / TỐI
// ------------------------------------------------------------

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch();

  void _set(BuildContext context, Brightness target) {
    final current = Theme.of(context).brightness;
    if (current == target) return;
    final curtain = ThemeCurtain.of(context);
    if (curtain != null) {
      curtain.toggle();
    } else {
      ThemeController.toggle(current);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final dark = context.isDark;
    return _Segments([
      _Segment(
        'Sáng',
        icon: LucideIcons.sun,
        selected: !dark,
        onTap: () => _set(context, Brightness.light),
      ),
      _Segment(
        'Tối',
        icon: LucideIcons.moon,
        selected: dark,
        iconColor: dark ? c.brand : null,
        onTap: () => _set(context, Brightness.dark),
      ),
    ]);
  }
}

// ------------------------------------------------------------
// TRANG TRÍ NGÀY LỄ
// ------------------------------------------------------------

/// Các theme của ngày lễ đang diễn ra + công tắc bật / tắt. Sang ngày lễ khác
/// → danh sách tự đổi theo; ngày thường chỉ có dòng báo dịp lễ kế tiếp.
class _HolidayPicker extends StatelessWidget {
  final double tileWidth;
  const _HolidayPicker({required this.tileWidth});

  static String _day(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  static String _note(VnHoliday? h) {
    final now = DateTime.now();
    final period = h == null ? null : VnHolidayCalendar.periodOf(h, now);
    final next = VnHolidayCalendar.after(period?.to ?? now);
    return [
      if (period == null)
        'Ngày thường không trang trí.'
      else
        'Hiện từ ${_day(period.from)} đến ${_day(period.to)}.',
      if (next != null)
        'Tiếp theo: ${next.holiday.chipLabel(next.from)} '
            '(${_day(next.from)} – ${_day(next.to)}).',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return ListenableBuilder(
      listenable: HolidayController.changes,
      builder: (context, _) {
        final h = HolidayController.holiday.value;
        final on = HolidayController.effects.value;
        final active = HolidayController.activeScene?.theme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _SectionLabel(
                    h == null
                        ? 'TRANG TRÍ'
                        : 'TRANG TRÍ · ${h.chipLabel().toUpperCase()}',
                  ),
                ),
                const SizedBox(width: 8),
                _MiniSwitch(
                  label: 'Bật trang trí',
                  value: on,
                  onChanged: HolidayController.setEffects,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (h != null) ...[
              AnimatedOpacity(
                duration: Motion.of(context, Motion.fast),
                opacity: on ? 1 : .5,
                child: Wrap(
                  spacing: ThemePanel._gap,
                  runSpacing: ThemePanel._gap,
                  children: [
                    for (final t in h.themes)
                      SizedBox(
                        width: tileWidth,
                        child: _Tile(
                          label: t.label,
                          selected: t == active,
                          onTap: () => HolidayController.setTheme(t),
                          leading: HolidayThumb(t, size: 36),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (on) ...[
                _BackdropRow(value: HolidayController.backdrop.value),
                const SizedBox(height: 8),
              ],
            ],
            Text(
              on ? _note(h) : 'Đang tắt trang trí cho mọi ngày lễ.',
              style: TextStyle(color: c.muted, fontSize: 11.5, height: 1.4),
            ),
            if (active != null)
              _MotionNote(
                auto: HolidayQuality.auto.value,
                motion: HolidayQuality.motion.value,
              ),
          ],
        );
      },
    );
  }
}

/// Bật / tắt riêng hình nền sau các card. Bấm cả hàng cũng được.
class _BackdropRow extends StatelessWidget {
  final bool value;
  const _BackdropRow({required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Tooltip(
      message:
          'Hình nền phía sau các card. Tắt đi vẫn còn dây trang trí và '
          'hạt rơi.',
      child: Material(
        color: c.surface2,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => HolidayController.setBackdrop(!value),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Icon(
                  value ? LucideIcons.image : LucideIcons.imageOff,
                  size: 15,
                  color: c.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hình nền',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                _MiniSwitch(
                  label: 'Bật hình nền',
                  value: value,
                  onChanged: HolidayController.setBackdrop,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Báo vì sao trang trí bị giảm chuyển động + nút đổi ý. Máy chạy tốt → không
/// hiện gì.
class _MotionNote extends StatelessWidget {
  final bool auto;
  final HolidayMotion motion;
  const _MotionNote({required this.auto, required this.motion});

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    if (!reduced && auto && motion == HolidayMotion.full) {
      return const SizedBox.shrink();
    }
    final c = context.dash;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 4),
        decoration: BoxDecoration(
          color: c.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(LucideIcons.gauge, size: 14, color: c.muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reduced
                        ? 'Máy tính đang tắt hiệu ứng chuyển động nên hình '
                              'trang trí đứng yên.'
                        : !auto
                        ? 'Luôn chạy đủ hiệu ứng, kể cả khi máy chậm.'
                        : motion == HolidayMotion.lite
                        ? 'Máy đang chậm nên hiệu ứng được giảm bớt.'
                        : 'Máy đang chậm nên hình trang trí đứng yên.',
                    style: TextStyle(
                      color: c.textSoft,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                  if (reduced)
                    const SizedBox(height: 4)
                  else
                    TextButton(
                      onPressed: () => HolidayQuality.setAuto(!auto),
                      style: TextButton.styleFrom(
                        foregroundColor: c.text,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        auto ? 'Vẫn chạy đầy đủ' : 'Tự giảm khi máy chậm',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// DÙNG CHUNG
// ------------------------------------------------------------

class _MiniSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _MiniSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Semantics(
      label: label,
      child: SizedBox(
        height: 22,
        child: FittedBox(
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: c.onBrand,
            activeTrackColor: c.brand,
            inactiveThumbColor: c.muted,
            inactiveTrackColor: c.surface2,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      color: context.dash.faint,
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      letterSpacing: .8,
    ),
  );
}

/// Thanh chọn 1 trong nhiều [_Segment].
class _Segments extends StatelessWidget {
  final List<_Segment> items;
  const _Segments(this.items);

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          for (final (i, e) in items.indexed) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(child: e),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool selected;
  final VoidCallback onTap;

  const _Segment(
    this.label, {
    this.icon,
    this.iconColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final fg = selected ? c.text : c.muted;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.surface : Colors.transparent,
        elevation: selected ? 1 : 0,
        shadowColor: c.shadow,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          hoverColor: selected
              ? Colors.transparent
              : c.border.withValues(alpha: .5),
          child: SizedBox(
            height: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: iconColor ?? fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Ô CHỌN
// ------------------------------------------------------------

/// Ô chọn: hình nhỏ + tên + dấu ✓ khi đang dùng.
class _Tile extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tile({
    required this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.surface2 : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? c.brand : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: c.surface2,
          child: Padding(
            padding: EdgeInsets.all(selected ? 6.5 : 7),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 10),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                if (selected) Icon(LucideIcons.check, size: 15, color: c.brand),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Cửa sổ thu nhỏ" vẽ bằng màu của chủ đề: nền · thanh nhấn · thẻ · nút.
class _Swatch extends StatelessWidget {
  final DashColors colors;
  const _Swatch({required this.colors});

  @override
  Widget build(BuildContext context) {
    final p = colors;
    return Container(
      width: 36,
      height: 36,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 5,
                decoration: BoxDecoration(
                  color: p.brand,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const Spacer(),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: p.ink, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: p.border, width: .8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
