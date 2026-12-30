import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../theme/dash_theme.dart';
import '../dashboard_data.dart';

/// Ô tìm kiếm: gợi ý phím `/` khi trống, nút xoá khi có chữ, Esc = xoá + thoát.
class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  OutlineInputBorder _border(Color color, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: w),
  );

  void _clear() {
    controller.clear();
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          _clear();
          focusNode.unfocus();
        },
      },
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          style: TextStyle(color: c.text, fontSize: 13.5),
          cursorColor: c.text,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.surface,
            hintText: 'Search name, URL, department',
            hintStyle: TextStyle(color: c.muted, fontSize: 13.5),
            prefixIcon: Icon(LucideIcons.search, size: 18, color: c.muted),
            prefixIconConstraints: const BoxConstraints(minWidth: 38),
            suffixIcon: value.text.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '/',
                        style: TextStyle(color: c.muted, fontSize: 11.5),
                      ),
                    ),
                  )
                : IconButton(
                    tooltip: 'Clear',
                    icon: Icon(LucideIcons.x, size: 16, color: c.muted),
                    onPressed: _clear,
                  ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 9),
            enabledBorder: _border(c.border),
            focusedBorder: _border(c.faint, 1.2),
          ),
        ),
      ),
    );
  }
}

/// Bộ lọc All / Online / Offline kèm số site của từng mục.
class StatusSegmented extends StatelessWidget {
  final StatusFilter value;
  final ValueChanged<StatusFilter> onChanged;
  final ({int all, int online, int offline}) counts;

  /// true = trải hết chiều ngang, các nút chia đều (điện thoại).
  final bool expand;

  const StatusSegmented({
    super.key,
    required this.value,
    required this.onChanged,
    required this.counts,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final items = [
      (StatusFilter.all, 'All', counts.all),
      (StatusFilter.online, 'Online', counts.online),
      (StatusFilter.offline, 'Offline', counts.offline),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (key, label, count) in items)
            _wrap(
              _Segment(
                label: label,
                count: count,
                selected: key == value,
                alert: key == StatusFilter.offline && count > 0,
                tall: expand,
                onTap: () => onChanged(key),
              ),
            ),
        ],
      ),
    );
  }

  Widget _wrap(Widget child) => expand ? Expanded(child: child) : child;
}

class _Segment extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;

  /// Số tô đỏ (Offline > 0) khi chưa chọn.
  final bool alert;
  final bool tall;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.count,
    required this.selected,
    required this.alert,
    required this.tall,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: AnimatedContainer(
            duration: Motion.of(context, Motion.fast),
            curve: Motion.curve,
            padding: EdgeInsets.symmetric(
              horizontal: 11,
              vertical: tall ? 8 : 6,
            ),
            decoration: BoxDecoration(
              color: selected ? c.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? c.onInk : c.text,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: TextStyle(
                    color: selected
                        ? c.onInk.withValues(alpha: .7)
                        : (alert ? context.tone.offFg : c.muted),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
