import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_stack/holiday/vn_holiday.dart';

/// Vẽ thử mọi phần của mọi bộ hình riêng: bắt lỗi lúc chạy (đường vẽ sai,
/// chia cho 0, chỉ số ngoài mảng…) mà phân tích tĩnh không thấy.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final theme in HolidayTheme.values) {
    final kit = theme.kit;
    if (kit == null) continue;
    test('vẽ được bộ hình ${theme.name}', () {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      for (final dark in const [true, false]) {
        for (final d in kit.drops) {
          d.paint(c, dark);
        }
        for (final h in kit.hangs) {
          h.paint(c, dark);
        }
        for (final s in kit.scenes) {
          s.paint(c, dark);
        }
        kit.strip?.paint(c, dark);
      }
      for (var v = 0.0; v < 1; v += 1 / 60) {
        for (final k in const [1.0, 1.5]) {
          kit.prop(c, v, k);
          kit.companion(c, v, k);
        }
      }
      rec.endRecording().dispose();
    });
  }
}
