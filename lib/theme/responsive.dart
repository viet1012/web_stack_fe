import 'dart:html' as html;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Mốc responsive dùng chung toàn app.
abstract final class Bp {
  /// Điện thoại (dọc).
  static const phone = 600.0;

  /// Dưới mốc này: sidebar thành thanh chip phía trên.
  static const tablet = 900.0;

  /// Điện thoại rất hẹp (iPhone SE / Android 360px).
  static const tiny = 400.0;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static bool isPhone(BuildContext context) => width(context) < phone;
  static bool isTiny(BuildContext context) => width(context) < tiny;
}

/// Thiết bị có chuột thật (hover được). Máy tính bảng / điện thoại cảm ứng →
/// false, kể cả khi màn rộng (iPad ngang 1024px) → không dùng UI chỉ-hiện-khi-hover.
final bool kCanHover = () {
  try {
    return html.window.matchMedia('(hover: hover) and (pointer: fine)').matches;
  } catch (_) {
    return true;
  }
}();

/// Bọc dải cuộn NGANG: cho kéo bằng chuột / trackpad (mặc định web chỉ cho
/// kéo bằng cảm ứng → cửa sổ desktop hẹp không cuộn được chip bị khuất).
class DragScroll extends StatelessWidget {
  final Widget child;
  const DragScroll({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(
      dragDevices: const {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.mouse,
      },
      scrollbars: false,
    ),
    child: child,
  );
}
