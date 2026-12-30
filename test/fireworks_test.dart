import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_stack/holiday/holiday_clock.dart';
import 'package:web_stack/holiday/holiday_fireworks.dart';

void main() {
  test('pháo hoa nền: vẽ được mọi pha (bay, nổ, chữ IT PRO), mọi cỡ màn', () {
    addTearDown(() => HolidayClock.lite = false);
    for (final lite in [false, true]) {
      HolidayClock.lite = lite;
      for (final dark in [true, false]) {
        final painter = FireworksPainter(dark: dark, run: false);
        for (final size in const [
          Size(1600, 900),
          Size(390, 780),
          Size(1, 1),
        ]) {
          // 2 chu kỳ chữ "IT PRO" (15 s), bước 1/30 s.
          for (var t = 0.0; t < 32; t += 1 / 30) {
            final rec = ui.PictureRecorder();
            painter.paintAt(Canvas(rec), size, 1000 + t);
            rec.endRecording().dispose();
          }
        }
      }
    }
  });
}
