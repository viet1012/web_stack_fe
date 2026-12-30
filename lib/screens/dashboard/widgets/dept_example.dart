import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../theme/dash_theme.dart';

enum DeptExampleMode { row, rail, chip }

/// Hình minh hoạ trong hướng dẫn: phòng "KVH" mẫu (5 site, 2 site offline),
/// vẽ giống hệt sidebar thật theo kiểu đang hiển thị (hàng mở rộng / ô thu
/// gọn / chip màn hẹp).
class DeptExample extends StatelessWidget {
  final DeptExampleMode mode;
  const DeptExample({super.key, required this.mode});

  @override
  Widget build(BuildContext context) => switch (mode) {
    DeptExampleMode.row => _row(context),
    DeptExampleMode.rail => _rail(context),
    DeptExampleMode.chip => _chip(context),
  };

  Widget _row(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surface2,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  'KVH',
                  style: displayText(
                    size: 10,
                    weight: FontWeight.w700,
                    color: c.textSoft,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'KVH',
                  style: TextStyle(
                    color: c.textSoft,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _Pill('2', t.offFg, t.offBg, icon: LucideIcons.wifiOff),
              const SizedBox(width: 4),
              _Pill('5', c.muted, c.surface2),
              const SizedBox(width: 6),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Spacer(),
            _Arrow('2 site lỗi', t.offFg),
            const SizedBox(width: 10),
            _Arrow('tổng 5 site', c.muted),
            const SizedBox(width: 2),
          ],
        ),
      ],
    );
  }

  Widget _rail(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'KVH',
                style: displayText(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: c.textSoft,
                ),
              ),
            ),
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 15),
                height: 15,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.offFg,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: c.bg, width: 1.5),
                ),
                child: const Text(
                  '2',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Icon(LucideIcons.arrowLeft, size: 12, color: t.offFg),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Phòng KVH có 2 site lỗi',
            style: TextStyle(
              color: t.offFg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'KVH',
                style: TextStyle(
                  color: c.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Text('5', style: TextStyle(color: c.muted, fontSize: 12)),
              const SizedBox(width: 6),
              Icon(LucideIcons.wifiOff, size: 11, color: t.offFg),
              const SizedBox(width: 2),
              Text(
                '2',
                style: TextStyle(
                  color: t.offFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Số xám 5 = tổng site · số đỏ 2 = site đang lỗi',
          style: TextStyle(color: c.muted, fontSize: 11.5),
        ),
      ],
    );
  }
}

/// Nhãn số bo tròn (giống nhãn trên sidebar).
class _Pill extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  final IconData? icon;

  const _Pill(this.text, this.fg, this.bg, {this.icon});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 24),
    height: 20,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 10, color: fg),
          const SizedBox(width: 2),
        ],
        Text(
          text,
          style: TextStyle(
            color: fg,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            height: 1,
          ),
        ),
      ],
    ),
  );
}

/// Mũi tên ↑ + chú thích chỉ vào nhãn phía trên.
class _Arrow extends StatelessWidget {
  final String label;
  final Color color;

  const _Arrow(this.label, this.color);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(LucideIcons.arrowUp, size: 12, color: color),
      const SizedBox(width: 2),
      Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
