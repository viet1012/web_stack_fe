import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../models/website.dart';
import '../../../theme/dash_theme.dart';
import '../../../widgets/dash_ui.dart' show displayHost;

/// Dải cảnh báo "N site offline: A (host), B (host)…". Không có site → ẩn.
class OfflineBanner extends StatelessWidget {
  final List<Website> sites;

  /// Lề ngoài (chỉ áp khi có site offline).
  final EdgeInsets padding;

  const OfflineBanner({
    super.key,
    required this.sites,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (sites.isEmpty) return const SizedBox.shrink();
    final t = context.tone;
    final banner = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: t.bannerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.offBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(LucideIcons.circleAlert, size: 18, color: t.offFg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${sites.length} site offline: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: sites
                        .map((w) => '${w.name} (${displayHost(w.url)})')
                        .join(', '),
                  ),
                ],
              ),
              style: TextStyle(color: t.bannerText, fontSize: 13, height: 1.45),
            ),
          ),
        ],
      ),
    );
    return Padding(padding: padding, child: banner);
  }
}
