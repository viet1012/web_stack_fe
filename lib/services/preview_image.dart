import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/painting.dart';

/// Ảnh sau khi thu nhỏ: cạnh dài tối đa 1280px (card chỉ rộng ~300–400px).
const _maxSide = 1280;

/// Mở hộp chọn file ảnh của trình duyệt → thu nhỏ → JPEG data URL.
/// Trả về null nếu người dùng huỷ. Lỗi → `error` là thông báo tiếng Việt.
///
/// data URL (~100–250 KB) được gửi kèm body /api/submissions; BE kiểm tra
/// magic bytes, encode lại JPEG rồi lưu file, trả về `previewUrl`.
///
/// [onFile] gọi khi người dùng ĐÃ chọn file (trước khi thu nhỏ) → lúc này mới
/// hiện spinner; đang mở hộp chọn file / huỷ thì không.
Future<({String? dataUrl, String? error})?> pickPreviewImage({
  void Function()? onFile,
}) async {
  final file = await _pickFile();
  if (file == null) return null;
  onFile?.call();
  return _shrink(file);
}

/// Icon website: cạnh dài tối đa 256px, PNG (giữ nền trong suốt).
/// BE (/api/submissions, field `customIcon`) encode lại PNG rồi trả
/// `customIconUrl`.
Future<({String? dataUrl, String? error})?> pickIconImage({
  void Function()? onFile,
}) async {
  final file = await _pickFile();
  if (file == null) return null;
  onFile?.call();
  return _shrink(file, maxSide: 256, png: true);
}

Future<html.File?> _pickFile() {
  final input = html.FileUploadInputElement()
    ..accept = 'image/png,image/jpeg,image/webp';
  final picked = Completer<html.File?>();
  void done(html.File? f) {
    if (!picked.isCompleted) picked.complete(f);
  }

  input.onChange.first.then((_) {
    final files = input.files;
    done(files != null && files.isNotEmpty ? files.first : null);
  });
  // Bấm Huỷ trong hộp chọn file: không có `change` → nghe `cancel`
  // (Chrome/Edge 113+, Firefox 91+), tránh treo Future mãi.
  input.on['cancel'].first.then((_) => done(null));
  input.click();
  return picked.future;
}

/// Nghe Ctrl+V toàn trang: clipboard có ảnh (vd. vừa chụp bằng Snipping
/// Tool / Print Screen) → [onStart] rồi [onDone] với ảnh đã thu nhỏ.
/// Clipboard chỉ có chữ → bỏ qua, ô nhập vẫn dán chữ như thường.
/// Nhớ `cancel()` subscription khi đóng dialog.
StreamSubscription<html.ClipboardEvent> listenPastedImage({
  required void Function() onStart,
  required void Function(({String? dataUrl, String? error}) r) onDone,
}) {
  return html.document.onPaste.listen((e) async {
    final file = _imageFromClipboard(e.clipboardData);
    if (file == null) return;
    e.preventDefault();
    onStart();
    onDone(await _shrink(file));
  });
}

html.File? _imageFromClipboard(html.DataTransfer? data) {
  if (data == null) return null;
  for (final f in data.files ?? const <html.File>[]) {
    if (f.type.startsWith('image/')) return f;
  }
  final items = data.items;
  final n = items?.length ?? 0;
  for (var i = 0; i < n; i++) {
    final it = items![i];
    if (it.kind == 'file' && (it.type ?? '').startsWith('image/')) {
      final f = it.getAsFile();
      if (f != null) return f;
    }
  }
  return null;
}

/// Thu nhỏ cạnh dài còn [maxSide] + nén JPEG (hoặc PNG khi [png]).
Future<({String? dataUrl, String? error})> _shrink(
  html.File file, {
  int maxSide = _maxSide,
  bool png = false,
}) async {
  if (!file.type.startsWith('image/')) {
    return (dataUrl: null, error: 'Chỉ nhận ảnh PNG, JPG hoặc WebP');
  }
  // Không giới hạn dung lượng ảnh gốc: luôn thu nhỏ còn cạnh dài 1280px +
  // nén JPEG (~100–300 KB) trước khi gửi.

  // Blob URL thay cho FileReader → không phải base64 cả file gốc (ảnh vài MB
  // base64 rất chậm + tốn RAM); trình duyệt decode thẳng từ file.
  final src = html.Url.createObjectUrlFromBlob(file);
  try {
    final img = html.ImageElement(src: src);
    await Future.any([
      img.onLoad.first,
      img.onError.first.then((_) => throw StateError('decode failed')),
    ]);
    final w = img.naturalWidth;
    final h = img.naturalHeight;
    if (w == 0 || h == 0) throw StateError('empty image');

    final long = w > h ? w : h;
    final scale = long > maxSide ? maxSide / long : 1.0;
    final cw = (w * scale).round().clamp(1, maxSide);
    final ch = (h * scale).round().clamp(1, maxSide);
    final canvas = html.CanvasElement(width: cw, height: ch);
    canvas.context2D
      ..imageSmoothingQuality = 'high'
      ..drawImageScaled(img, 0, 0, cw, ch);
    return (
      dataUrl: png
          ? canvas.toDataUrl('image/png')
          : canvas.toDataUrl('image/jpeg', .85),
      error: null,
    );
  } catch (_) {
    return (dataUrl: null, error: 'Không đọc được ảnh này, thử ảnh khác');
  } finally {
    html.Url.revokeObjectUrl(src);
  }
}

/// data URL được giải mã 1 lần rồi giữ lại → cùng 1 MemoryImage (cùng bytes)
/// → ImageCache dùng lại, không decode lại mỗi lần card rebuild.
final Map<String, Uint8List> _bytes = {};

ImageProvider previewImageProvider(String src) {
  if (!src.startsWith('data:')) return NetworkImage(src);
  final bytes = _bytes.putIfAbsent(src, () {
    if (_bytes.length > 40) _bytes.clear();
    final comma = src.indexOf(',');
    return base64Decode(src.substring(comma + 1));
  });
  return MemoryImage(bytes);
}
