import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'calendar/work_calendar.dart';
import 'holiday/vn_holiday.dart';
import 'screens/dashboard/dashboard.dart';
import 'theme/dash_theme.dart';
import 'widgets/dash_ui.dart' show messengerKey;
import 'widgets/theme_curtain.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // DEBUG: in đầy đủ MỌI lỗi (kèm "The relevant error-causing widget was:
  // file:line") thay vì "Another exception was thrown" rút gọn.
  // Xoá khối này khi đã sửa xong overflow.
  if (kDebugMode) {
    FlutterError.onError = (details) =>
        FlutterError.dumpErrorToConsole(details, forceReport: true);
  }
  // Font đã đóng gói trong assets/google_fonts/ → không gọi ra fonts.gstatic.com
  // (máy trong mạng nội bộ không có Internet sẽ mất hết chữ).
  GoogleFonts.config.allowRuntimeFetching = false;

  // Debug web (DDC) nạp thư viện lucide_icons (hàng nghìn icon) ở lần đọc
  // non-const ĐẦU TIÊN. Nếu lần đó nằm sâu trong cây widget → Stack Overflow.
  // Đọc 1 icon ở đây (stack còn nông) để thư viện được khởi tạo sẵn.
  debugPrint('icons ready: ${LucideIcons.x.codePoint}');

  // Font + cài đặt đã lưu tải SONG SONG (trước đây lần lượt từng bước).
  await Future.wait([
    _bootFonts(),
    ThemeController.load(),
    HolidayController.load(),
    WorkShiftController.load(),
  ]);
  runApp(const MyApp());
}

/// Tải trước mọi weight đang dùng → không bị nhảy chữ / giật khi lần đầu
/// đổi mục (mỗi weight Google Fonts tải riêng). Tối đa 2s rồi vẫn chạy app.
///
/// web/index.html `<link rel="preload">` đúng các file này để trình duyệt tải
/// ngay từ đầu, song song với main.dart.js → tới đây thường đã có sẵn.
/// Thêm / bớt weight thì sửa cả 2 nơi.
Future<void> _bootFonts() async {
  try {
    await GoogleFonts.pendingFonts([
      for (final w in [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
      ])
        GoogleFonts.inter(fontWeight: w),
      for (final w in [FontWeight.w500, FontWeight.w600, FontWeight.w700])
        GoogleFonts.spaceGrotesk(fontWeight: w),
      GoogleFonts.jetBrainsMono(),
    ]).timeout(const Duration(seconds: 2));
  } catch (_) {}
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // ThemeData theo (chủ đề, sáng/tối) — dựng 1 lần rồi dùng lại.
  static final _cache = <(String, Brightness), ThemeData>{};
  static ThemeData _theme(DashPalette p, Brightness b) =>
      _cache.putIfAbsent((p.id, b), () => buildDashTheme(b, p));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        ThemeController.mode,
        ThemeController.palette,
      ]),
      builder: (context, _) => MaterialApp(
        title: 'IT PRO', // tiêu đề tab trình duyệt
        debugShowCheckedModeBanner: false,
        // Báo lỗi SSO khi mở site (openWebsite không có BuildContext)
        scaffoldMessengerKey: messengerKey,
        theme: _theme(ThemeController.palette.value, Brightness.light),
        darkTheme: _theme(ThemeController.palette.value, Brightness.dark),
        themeMode: ThemeController.mode.value,
        // Đổi theme tức thì. Animate (lerp ThemeData) bắt toàn bộ cây
        // rebuild + layout mỗi frame trong suốt animation → giật.
        themeAnimationDuration: Duration.zero,
        // Hiệu ứng rèm cửa khi đổi theme (che frame rebuild nặng).
        builder: (context, child) => ThemeCurtain(child: child!),
        home: const Dashboard(),
      ),
    );
  }
}
