import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_stack/holiday/backdrop_art.dart';
import 'package:web_stack/holiday/story/story.dart';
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

  for (final theme in HolidayTheme.values) {
    final backdrop = backdropOf(theme);
    if (backdrop == null) continue;
    test('vẽ được tranh nền ${theme.name}', () {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      for (final dark in const [true, false]) {
        for (final k in backdrop.corners) {
          k.paint(c, dark);
        }
        for (final s in backdrop.scenes) {
          s.paint(c, dark);
        }
        backdrop.strip?.paint(c, dark);
      }
      rec.endRecording().dispose();
    });
  }

  for (final occasion in VnHoliday.values) {
    test('vẽ được câu chuyện ${occasion.name}', () {
      final telling = [
        for (final theme in occasion.themes)
          if (storyOf(occasion, theme) != null) theme,
      ];
      // 2 dịp Tết: chỉ "Giao thừa" kể chuyện, các theme khác giữ nguyên tranh.
      expect(telling, switch (occasion) {
        VnHoliday.tet || VnHoliday.newYear => [HolidayTheme.giaoThua],
        _ => occasion.themes,
      });
      final chapters = storyOf(occasion, telling.first)!.chapters;
      expect(chapters, hasLength(5));
      // Tên tranh là khoá ảnh vẽ sẵn → trùng thì 2 chương ra cùng 1 hình.
      expect({for (final ch in chapters) ch.scene.name}, hasLength(5));
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      for (final ch in chapters) {
        expect(ch.when, isNotEmpty);
        expect(ch.what, isNotEmpty);
        for (final dark in const [true, false]) {
          ch.scene.paint(c, dark);
        }
      }
      rec.endRecording().dispose();
    });
  }
}
