import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_stack/holiday/holiday_art.dart';

void main() {
  void dot(Canvas c) => c.drawCircle(const Offset(2, 2), 2, Paint());
  const size = Size(4, 4);

  testWidgets('trimBaked chỉ giải phóng ảnh không dùng từ mốc', (_) async {
    final old = bake('zz.old', size, 1, dot);
    final thumb = bake('thumb.zz', size, 1, dot);
    final sheet = SpriteSheet.of('zz.sheet', 1, () => [Sprite(size, dot)]);

    final mark = bakeClock + 1;
    while (bakeClock < mark) {}
    final kept = bake('zz.kept', size, 1, dot);

    expect(trimBaked(mark), 2); // zz.old + ảnh của sprite sheet
    expect(old.debugDisposed, isTrue);
    expect(sheet.image.debugDisposed, isTrue);
    expect(thumb.debugDisposed, isFalse);
    expect(identical(bake('zz.kept', size, 1, dot), kept), isTrue);
    expect(identical(bake('thumb.zz', size, 1, dot), thumb), isTrue);

    // Dùng lại sau khi dọn → vẽ lại ảnh mới, sprite sheet dựng lại.
    final again = bake('zz.old', size, 1, dot);
    expect(identical(again, old), isFalse);
    expect(again.debugDisposed, isFalse);
    final sheet2 = SpriteSheet.of('zz.sheet', 1, () => [Sprite(size, dot)]);
    expect(identical(sheet2, sheet), isFalse);
    expect(sheet2.image.debugDisposed, isFalse);
    expect(sheet2.rects, hasLength(1));
  });

  testWidgets('sprite sheet đang dùng không bị dọn', (_) async {
    final sheet = SpriteSheet.of('zz.live', 1, () => [Sprite(size, dot)]);
    final mark = bakeClock + 1;
    while (bakeClock < mark) {}
    expect(identical(SpriteSheet.of('zz.live', 1, () => []), sheet), isTrue);
    trimBaked(mark);
    expect(sheet.image.debugDisposed, isFalse);
    expect(identical(SpriteSheet.of('zz.live', 1, () => []), sheet), isTrue);
  });
}
