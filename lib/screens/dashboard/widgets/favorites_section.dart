import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../holiday/holiday_decor.dart' show ThemeTint;
import '../../../models/website.dart';
import '../../../theme/dash_theme.dart';
import '../../../widgets/website_card.dart' show MoveHandleIcon;

/// Dựng card của [site]; [handle] = tay nắm kéo thả (null = card tĩnh, dùng
/// làm bóng khi kéo).
typedef FavoriteCardBuilder = Widget Function(Website site, Widget? handle);

/// Khung "★ Favorites": site người dùng đã gắn sao (kể cả offline), kéo thả
/// để đổi thứ tự. Không gắn sao → ẩn khung.
class FavoritesSection extends StatelessWidget {
  final List<Website> sites;
  final FavoriteCardBuilder cardBuilder;

  /// Thả card [dragId] vào chỗ card [targetId].
  final void Function(int dragId, int targetId) onMove;

  /// Lề ngoài (chỉ áp khi có site).
  final EdgeInsets padding;

  /// Neo cho bước "Favorites" của hướng dẫn.
  final Key? frameKey;

  const FavoritesSection({
    super.key,
    required this.sites,
    required this.cardBuilder,
    required this.onMove,
    this.padding = EdgeInsets.zero,
    this.frameKey,
  });

  static const _gap = 12.0;
  static const _minCardW = 260.0;

  @override
  Widget build(BuildContext context) {
    if (sites.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      // Cùng kiểu khung phòng ban: viền ám nhẹ màu theme, bo 16.
      child: ThemeTint(
        builder: (context, tint, child) => Container(
          key: frameKey,
          padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tint.frame),
          ),
          child: child,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(3, 0, 3, 9),
              child: _Title(count: sites.length),
            ),
            // Dùng lại WebsiteCard (giống hệt card trong lưới). Độ rộng card
            // theo cùng quy tắc lưới (tối thiểu 260px); nhiều hơn số card vừa
            // 1 hàng → xuống hàng (không cuộn ngang, vì trên web chuột không
            // cuộn ngang được → site thứ 7+ bị khuất).
            LayoutBuilder(builder: (context, cons) => _rows(cons.maxWidth)),
          ],
        ),
      ),
    );
  }

  Widget _rows(double width) {
    final fit = ((width + _gap) / (_minCardW + _gap)).floor().clamp(1, 99);
    final cardW = (width - _gap * (fit - 1)) / fit;

    Widget rowOf(int start) {
      final end = (start + fit).clamp(0, sites.length);
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = start; i < end; i++) ...[
              if (i > start) const SizedBox(width: _gap),
              SizedBox(
                width: cardW,
                child: _FavSlot(
                  id: sites[i].id,
                  width: cardW,
                  onDrop: (dragId) => onMove(dragId, sites[i].id),
                  cardBuilder: (handle) => cardBuilder(sites[i], handle),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var s = 0; s < sites.length; s += fit) ...[
          if (s > 0) const SizedBox(height: _gap),
          rowOf(s),
        ],
      ],
    );
  }
}

/// ★ Favorites · số site (tooltip hướng dẫn kéo thả).
class _Title extends StatelessWidget {
  final int count;
  const _Title({required this.count});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Tooltip(
      message:
          'Site bạn đã gắn sao ★. Kéo thả để đổi thứ tự, bỏ sao để gỡ khỏi '
          'khung.',
      child: Row(
        children: [
          const Icon(LucideIcons.star, size: 15, color: Brand.yellow),
          const SizedBox(width: 7),
          Text(
            'Favorites',
            style: displayText(
              size: 15,
              weight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$count',
            style: TextStyle(
              color: c.muted,
              fontSize: 12.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// 1 ô trong Favorites: nhận thả (DragTarget); chỉ tay nắm ⠿ (cạnh trái card)
/// mới kéo được (Draggable).
/// - Giữ ⠿ rồi kéo: card bay theo chuột (bóng đổ), ô gốc mờ đi.
/// - Rê qua ô khác: ô đó hiện viền đậm → biết sẽ thả vào đâu.
/// - Phần còn lại của card bấm bình thường (mở site, nút sao/sửa/copy).
class _FavSlot extends StatefulWidget {
  final int id;
  final double width;
  final Widget Function(Widget? handle) cardBuilder;
  final ValueChanged<int> onDrop;

  const _FavSlot({
    required this.id,
    required this.width,
    required this.cardBuilder,
    required this.onDrop,
  });

  @override
  State<_FavSlot> createState() => _FavSlotState();
}

class _FavSlotState extends State<_FavSlot> {
  bool _dragging = false;

  void _setDragging(bool v) {
    if (mounted && _dragging != v) setState(() => _dragging = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final id = widget.id;

    final handle = Draggable<int>(
      data: id,
      maxSimultaneousDrags: 1,
      // Card bay theo chuột: cùng cỡ, có bóng, hơi trong suốt.
      feedback: Material(
        color: Colors.transparent,
        elevation: 12,
        shadowColor: Colors.black54,
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: .94,
          child: SizedBox(
            width: widget.width,
            child: IntrinsicHeight(
              child: widget.cardBuilder(const MoveHandleIcon()),
            ),
          ),
        ),
      ),
      onDragStarted: () => _setDragging(true),
      onDragEnd: (_) => _setDragging(false),
      child: const MoveHandleIcon(),
    );
    final card = widget.cardBuilder(handle);

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != id,
      onAcceptWithDetails: (d) => widget.onDrop(d.data),
      builder: (context, candidates, _) => Stack(
        fit: StackFit.expand,
        children: [
          Opacity(opacity: _dragging ? .3 : 1, child: card),
          // Viền chỉ chỗ thả.
          if (candidates.isNotEmpty)
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.text, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
