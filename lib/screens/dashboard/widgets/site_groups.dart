import 'package:flutter/material.dart';

import '../../../holiday/holiday_decor.dart' show ThemeTint;
import '../../../models/website.dart';
import '../../../theme/dash_theme.dart';

/// Lưới auto-fill minmax(260px, 1fr). Mỗi nhóm phòng ban là 1 khung rộng
/// đúng số card của nó (tối đa = số cột); các khung được xếp first-fit vào
/// hàng còn chỗ → nhóm 1–2 site không để trống cả hàng. Cột card luôn thẳng
/// hàng giữa các khung.
class SiteGroupsGrid extends StatelessWidget {
  /// (phòng ban, site) theo thứ tự hiển thị.
  final List<(String, List<Website>)> groups;
  final Widget Function(Website site) cardBuilder;
  final Widget Function(String dept) headerBuilder;

  const SiteGroupsGrid({
    super.key,
    required this.groups,
    required this.cardBuilder,
    required this.headerBuilder,
  });

  /// Khoảng cách giữa card trong khung / giữa các khung.
  static const gap = 12.0;
  static const blockGap = 14.0;

  /// Lề trong khung (+1px viền).
  static const framePad = 11.0;
  static const minW = 260.0;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, cons) {
        final width = cons.crossAxisExtent;
        // 1 cột = 1 card + phần khung; khung span n = n cột + (n-1) blockGap.
        const overhead = framePad * 2 + 2;
        final cols = ((width + blockGap) / (minW + overhead + blockGap))
            .floor()
            .clamp(1, 99);
        final colW = (width - blockGap * (cols - 1)) / cols;
        final rows = _pack(cols);

        return SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, r) => Padding(
            padding: EdgeInsets.only(
              bottom: r == rows.length - 1 ? 0 : blockGap,
            ),
            // Các khung trên cùng hàng CAO BẰNG NHAU (mép trên/dưới thẳng).
            // Card không còn AnimatedSize nên IntrinsicHeight an toàn; chỉ
            // chạy khi rebuild lưới (không chạy khi hover).
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (dept, sites, span)) in rows[r].indexed) ...[
                    if (i > 0) const SizedBox(width: blockGap),
                    SizedBox(
                      width: span * colW + (span - 1) * blockGap,
                      child: _block(
                        dept,
                        sites,
                        span,
                        span * colW + (span - 1) * blockGap,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// First-fit: đặt khung vào hàng đầu tiên còn đủ cột, giữ thứ tự phòng ban.
  List<List<(String, List<Website>, int)>> _pack(int cols) {
    final rows = <List<(String, List<Website>, int)>>[];
    final free = <int>[];
    for (final (dept, sites) in groups) {
      final span = sites.length.clamp(1, cols);
      var r = free.indexWhere((f) => f >= span);
      if (r < 0) {
        rows.add([]);
        free.add(cols);
        r = rows.length - 1;
      }
      rows[r].add((dept, sites, span));
      free[r] -= span;
    }
    return rows;
  }

  Widget _block(String dept, List<Website> sites, int span, double blockW) {
    final lines = (sites.length / span).ceil();
    // Trừ lề trong + viền 1px mỗi bên.
    final inner = blockW - framePad * 2 - 2;
    final cardW = (inner - gap * (span - 1)) / span;

    return ThemeTint(
      builder: (context, tint, child) => Container(
        padding: const EdgeInsets.fromLTRB(framePad, 9, framePad, framePad),
        decoration: BoxDecoration(
          // Không dùng màu phòng ban: viền chỉ ám nhẹ màu theme.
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
            child: headerBuilder(dept),
          ),
          if (lines == 1)
            // 1 hàng card (khung nằm chung hàng với khung khác): card giãn
            // hết chiều cao khung → card ở các khung cạnh nhau cũng bằng nhau.
            Expanded(child: _cardLine(sites, 0, span, cardW))
          else
            for (var l = 0; l < lines; l++)
              Padding(
                padding: EdgeInsets.only(bottom: l == lines - 1 ? 0 : gap),
                // Card trong cùng hàng cao bằng nhau.
                child: IntrinsicHeight(child: _cardLine(sites, l, span, cardW)),
              ),
        ],
      ),
    );
  }

  /// 1 hàng card, card giãn theo chiều cao hàng (ảnh preview bám đáy card).
  Widget _cardLine(List<Website> sites, int l, int span, double cardW) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var j = 0; j < span && l * span + j < sites.length; j++) ...[
        if (j > 0) const SizedBox(width: gap),
        SizedBox(width: cardW, child: cardBuilder(sites[l * span + j])),
      ],
    ],
  );
}

/// Tiêu đề khung phòng ban: `KVH  ● 3/3` — chấm xanh nếu tất cả online, đỏ
/// nếu có site offline.
class DeptGroupHeader extends StatelessWidget {
  final String name;
  final int online;
  final int offline;
  final int total;

  const DeptGroupHeader({
    super.key,
    required this.name,
    required this.online,
    required this.offline,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    return Row(
      children: [
        // Tên phòng ban dài + khung hẹp (điện thoại) → cắt "…" thay vì tràn.
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayText(
              size: 15,
              weight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: offline > 0
              ? '$online/$total online · $offline offline'
              : '$online/$total online',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: offline > 0 ? t.dotBad : t.dotOk,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$online/$total',
                style: TextStyle(
                  color: c.muted,
                  fontSize: 12.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card hiện dần lần lượt (stagger) — chỉ lần tải đầu ([enabled]).
class Entrance extends StatefulWidget {
  final int index;
  final bool enabled;
  final Widget child;

  const Entrance({
    super.key,
    required this.index,
    required this.enabled,
    required this.child,
  });

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> {
  late bool _shown = !widget.enabled;

  @override
  void initState() {
    super.initState();
    if (!_shown) {
      final delay = Duration(milliseconds: 40 * widget.index.clamp(0, 16));
      Future.delayed(delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return widget.child;
    final d = Motion.of(context, const Duration(milliseconds: 320));
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: d,
      curve: Motion.curve,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, .04),
        duration: d,
        curve: Motion.curve,
        child: widget.child,
      ),
    );
  }
}
