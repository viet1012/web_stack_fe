import 'package:flutter/material.dart';

import '../../../theme/dash_theme.dart';
import '../../../widgets/site_thumbnail.dart' show Shimmer;
import '../../../widgets/website_card.dart' show ScreenFrame;

/// Lưới card khung xương lúc đang tải (sliver).
/// grid-template-columns: repeat(auto-fill, minmax(270px, 1fr)); gap 14.
class LoadingGrid extends StatelessWidget {
  final int count;
  const LoadingGrid({super.key, this.count = 8});

  static const _gap = 14.0;
  static const _minW = 270.0;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, cons) {
        final cols = ((cons.crossAxisExtent + _gap) / (_minW + _gap))
            .floor()
            .clamp(1, 99);
        final rows = (count / cols).ceil();
        return SliverList.builder(
          itemCount: rows,
          itemBuilder: (context, r) => Padding(
            padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : _gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) const SizedBox(width: _gap),
                  Expanded(
                    child: r * cols + j < count
                        ? const SkeletonCard()
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Card khung xương: cùng hình dạng card thật (hàng icon · tên · địa chỉ +
/// ảnh 16:9). Không đặt chiều cao cố định → tự cao theo nội dung, không thể
/// overflow dù đổi cỡ icon / font.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    Widget bar(double w, double h, [double r = 4]) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(r),
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                bar(44, 44, 11),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(120, 11),
                    const SizedBox(height: 7),
                    bar(150, 9),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: ScreenFrame(child: Shimmer()),
          ),
        ],
      ),
    );
  }
}

/// Thông báo giữa trang (không có site / lỗi tải) + nút hành động tuỳ chọn.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: c.muted),
          const SizedBox(height: 12),
          Text(title, style: displayText(size: 16, color: c.text)),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.muted, fontSize: 13),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
