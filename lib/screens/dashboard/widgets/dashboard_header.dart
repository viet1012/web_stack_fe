import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../holiday/holiday_decor.dart';
import '../../../theme/dash_theme.dart';
import '../../../theme/responsive.dart';
import '../../../widgets/dash_ui.dart' show hms;
import '../dashboard_tour.dart';
import 'header_buttons.dart';

/// Tình trạng chung hiện ở dòng dưới tiêu đề.
typedef SiteSummary = ({
  int online,
  int offline,
  int total,

  /// Độ trễ trung vị của các site online (ms), null = chưa có.
  int? medianMs,
  bool running,
  DateTime? lastRun,
});

/// Tiêu đề + tình trạng chung (trái) · cụm nút "xem" · nút "hành động" (phải).
class DashboardHeader extends StatelessWidget {
  final SiteSummary summary;
  final TourKeys tourKeys;
  final VoidCallback onHelp;

  final bool showPreview;
  final VoidCallback onTogglePreview;

  final ValueListenable<bool> coolingDown;
  final Animation<double> spin;
  final VoidCallback onRefresh;

  /// Search + filter đặt cùng hàng (màn rộng). null → toolbar riêng bên dưới.
  final Widget? tools;

  /// Nút "Thêm website" + avatar/đăng nhập ở góc phải (null = màn hẹp, nằm
  /// ở thanh trên cùng).
  final Widget? actions;

  const DashboardHeader({
    super.key,
    required this.summary,
    required this.tourKeys,
    required this.onHelp,
    required this.showPreview,
    required this.onTogglePreview,
    required this.coolingDown,
    required this.spin,
    required this.onRefresh,
    this.tools,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Title(),
              const SizedBox(height: 2),
              _StatusLine(key: tourKeys.status, summary: summary),
            ],
          ),
        ),
        if (tools != null) ...[const SizedBox(width: 12), tools!],
        const SizedBox(width: 8),
        // Cụm icon "xem": hướng dẫn · preview · lịch · theme · refresh (1 viền
        // chung).
        ToolGroup(
          children: [
            GroupIcon(
              key: tourKeys.help,
              tooltip: 'Hướng dẫn sử dụng (?)',
              onTap: onHelp,
              child: const Icon(LucideIcons.circleHelp),
            ),
            GroupIcon(
              key: tourKeys.preview,
              tooltip: showPreview
                  ? 'Ẩn preview tất cả site'
                  : 'Hiện preview tất cả site',
              active: showPreview,
              onTap: onTogglePreview,
              child: Icon(
                showPreview ? LucideIcons.image : LucideIcons.imageOff,
              ),
            ),
            CalendarButton(key: tourKeys.calendar),
            ThemeButton(key: tourKeys.theme),
            ValueListenableBuilder<bool>(
              key: tourKeys.refresh,
              valueListenable: coolingDown,
              builder: (_, cooling, _) => RefreshButton(
                spin: spin,
                running: summary.running,
                coolingDown: cooling,
                onTap: onRefresh,
              ),
            ),
          ],
        ),
        if (actions != null) ...[
          // Vách ngăn mảnh: nhóm "xem" (trái) ↔ nhóm "hành động" (phải).
          Container(
            width: 1,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: c.border,
          ),
          actions!,
        ],
      ],
    );
  }
}

/// "Website Dashboard" + chip ngày lễ (ngày thường → không chiếm chỗ).
class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final tiny = Bp.isTiny(context);
    return Row(
      children: [
        Flexible(
          child: ThemeTint(
            builder: (context, tint, _) => Text(
              'Website Dashboard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayText(
                size: tiny ? 18 : 21,
                weight: FontWeight.w700,
                color: tint.title,
                letterSpacing: -.3,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        HolidayBadge(compact: tiny),
      ],
    );
  }
}

/// `● 21/24 online · phản hồi ~180 ms · cập nhật lúc 10:20:30` (+ tooltip giải
/// thích).
class _StatusLine extends StatelessWidget {
  final SiteSummary summary;
  const _StatusLine({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final t = context.tone;
    final (:online, :offline, :total, :medianMs, :running, :lastRun) = summary;

    final updated = running
        ? 'đang kiểm tra…'
        : (lastRun != null ? 'cập nhật lúc ${hms(lastRun)}' : 'chưa kiểm tra');
    // medianMs = độ trễ trung vị của các site online, hiển thị dạng dễ hiểu
    // "phản hồi ~X ms"; giải thích chi tiết ở tooltip.
    final rest = [
      if (medianMs != null) 'phản hồi ~$medianMs ms',
      updated,
    ].join(' · ');
    final tip = [
      '$online/$total site đang hoạt động'
          '${offline > 0 ? ', $offline site không truy cập được' : ''}.',
      if (medianMs != null)
        'Phản hồi ~$medianMs ms: thời gian một site thường mất để trả lời '
            '(một nửa số site nhanh hơn, một nửa chậm hơn). Càng nhỏ càng nhanh.',
      'Tự kiểm tra lại mỗi 60 giây.',
    ].join('\n');

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: offline > 0 ? t.dotBad : t.dotOk,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Tooltip(
            message: tip,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$online/$total online',
                    style: TextStyle(
                      color: c.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(text: ' · $rest'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.muted,
                fontSize: 13,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
