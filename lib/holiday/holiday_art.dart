import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Hình vẽ dùng lại nhiều lần của trang trí ngày lễ.
///
/// Mọi hình nặng (gradient, blur, hàng trăm cánh hoa) chỉ vẽ **1 lần** thành
/// ảnh ([bake], [SpriteSheet]); mỗi khung hình sau đó chỉ dán ảnh.

// ============================================================
// ẢNH VẼ SẴN
// ============================================================

/// Độ nét ảnh vẽ sẵn: làm tròn theo bậc → phóng to / thu nhỏ trang không tạo
/// ảnh mới liên tục.
double bakeScale([double zoom = 1]) {
  final dpr =
      WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
  final s = dpr * zoom;
  for (final step in const [1.0, 1.5, 2.0]) {
    if (s <= step + .01) return step;
  }
  return 3;
}

final _baked = <String, ui.Image>{};

/// Lần cuối mỗi ảnh được dùng (ms, theo [_uptime]) → biết ảnh nào đã bỏ.
final _used = <String, int>{};
final _uptime = Stopwatch()..start();

/// Vẽ [paint] vào ảnh cỡ [size] (px logic) ở độ nét [scale]; gọi lại cùng
/// [key] → trả ảnh đã có. [paint] được phép gọi [bake] tiếp.
ui.Image bake(
  String key,
  Size size,
  double scale,
  void Function(Canvas) paint,
) {
  final id = '$key@$scale';
  _used[id] = _uptime.elapsedMilliseconds;
  final cached = _baked[id];
  if (cached != null) return cached;
  final w = (size.width * scale).round(), h = (size.height * scale).round();
  final rec = ui.PictureRecorder();
  final c = Canvas(rec)..scale(w / size.width, h / size.height);
  paint(c);
  final pic = rec.endRecording();
  final img = pic.toImageSync(w, h);
  pic.dispose();
  return _baked[id] = img;
}

/// Có sẵn ảnh [key] ở độ nét [scale] chưa (không vẽ).
bool isBaked(String key, double scale) => _baked.containsKey('$key@$scale');

/// Bỏ ngay ảnh [key] ở độ nét [scale] (tranh không còn hiện, vd chương truyện
/// đã qua) → không giữ RAM chờ tới lần dọn sau.
void forgetBaked(String key, double scale) {
  final id = '$key@$scale';
  _used.remove(id);
  _baked.remove(id)?.dispose();
}

/// Số ảnh vẽ sẵn đang giữ (để kiểm thử).
@visibleForTesting
int get bakedCount => _baked.length;

/// Đồng hồ (ms) dùng làm mốc cho [trimBaked].
@visibleForTesting
int get bakeClock => _uptime.elapsedMilliseconds;

/// Giải phóng mọi ảnh vẽ sẵn không được dùng từ mốc [since] (ms, đồng hồ của
/// [BakeJanitor]); ảnh xem trước theme (`thumb.`) nhỏ, giữ lại. Trả về số ảnh
/// đã giải phóng.
///
/// An toàn với ảnh đang hiện: lớp đã vẽ giữ bản riêng của nó; lần vẽ sau cần
/// lại thì [bake] tạo ảnh mới.
int trimBaked(int since) {
  var freed = 0;
  _baked.removeWhere((id, img) {
    if (id.startsWith('thumb.') || (_used[id] ?? 0) >= since) return false;
    if (id.startsWith('sheet:')) SpriteSheet._cache.remove(id.substring(6));
    _used.remove(id);
    img.dispose();
    freed++;
    return true;
  });
  return freed;
}

/// Dọn ảnh vẽ sẵn khi trang trí đổi hẳn diện mạo (đổi theme, sáng / tối, độ
/// nét, tắt hiệu ứng): ảnh của diện mạo cũ (vài MB mỗi tranh nền) không còn
/// nằm mãi trong RAM.
abstract final class BakeJanitor {
  static Object? _look = const _NoLook();
  static int _since = 0;
  static Timer? _timer;

  /// Báo diện mạo đang hiện (null = không có trang trí). Đổi → vài giây sau
  /// (đủ để diện mạo mới vẽ xong) bỏ mọi ảnh không được dùng kể từ lúc đổi.
  static void look(Object? look) {
    if (look == _look) return;
    final first = _look is _NoLook;
    _look = look;
    if (first) return;
    _since = _uptime.elapsedMilliseconds;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 4), () {
      _timer = null;
      trimBaked(_since);
    });
  }
}

class _NoLook {
  const _NoLook();
}

/// Dán ảnh [img] vào khung [dst]. Khung đúng cỡ ảnh ([scale] = độ nét lúc vẽ)
/// → làm tròn về pixel và chép thẳng, không phải nội suy.
void stamp(
  Canvas c,
  ui.Image img,
  Rect dst, {
  double opacity = 1,
  double? scale,
  FilterQuality? quality,
}) {
  // Có [quality] (canvas đang xoay, nghiêng) → không làm tròn về pixel.
  final exact =
      quality == null &&
      scale != null &&
      (dst.width * scale - img.width).abs() < 1;
  final paint = Paint()
    ..color = Color.fromRGBO(255, 255, 255, opacity)
    ..filterQuality =
        quality ?? (exact ? FilterQuality.none : FilterQuality.medium);
  if (exact && scale == 1) {
    c.drawImage(
      img,
      Offset(dst.left.roundToDouble(), dst.top.roundToDouble()),
      paint,
    );
    return;
  }
  c.drawImageRect(
    img,
    Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
    exact
        ? Rect.fromLTWH(
            (dst.left * scale).round() / scale,
            (dst.top * scale).round() / scale,
            img.width / scale,
            img.height / scale,
          )
        : dst,
    paint,
  );
}

/// Dán ảnh vẽ sẵn của 1 vật (khung thiết kế cao 120, rộng [width]) vào canvas
/// đã scale theo thiết kế; [k] = số px màn hình / 1 đơn vị thiết kế.
void stampProp(
  Canvas c,
  String key,
  double width,
  double k,
  void Function(Canvas) paint,
) {
  final size = Size(width, 120);
  stamp(c, bake('prop.$key', size, bakeScale(k), paint), Offset.zero & size);
}

/// 1 hình nhỏ trong [SpriteSheet]; [paint] vẽ với gốc toạ độ = điểm neo.
class Sprite {
  final Size size;

  /// Điểm neo tính từ góc trái trên (giữa hình, hoặc chỗ treo).
  final Offset anchor;
  final void Function(Canvas) paint;

  Sprite(this.size, this.paint, {Offset? anchor})
    : anchor = anchor ?? Offset(size.width / 2, size.height / 2);

  /// Hình treo: neo ở giữa mép trên.
  Sprite.hang(this.size, this.paint) : anchor = Offset(size.width / 2, 0);
}

/// Nhiều hình nhỏ gộp trong 1 ảnh → cả màn hình hạt rơi chỉ tốn 1 lệnh vẽ.
class SpriteSheet {
  final ui.Image image;
  final double scale;
  final List<Rect> rects;
  final List<Offset> anchors;

  const SpriteSheet._(this.image, this.scale, this.rects, this.anchors);

  static final _cache = <String, SpriteSheet>{};

  static SpriteSheet of(
    String key,
    double scale,
    List<Sprite> Function() build,
  ) {
    final id = '$key@$scale';
    final hit = _cache[id];
    if (hit != null) {
      _used['sheet:$id'] = _uptime.elapsedMilliseconds;
      return hit;
    }
    return _cache[id] = _build(key, scale, build());
  }

  static SpriteSheet _build(String key, double scale, List<Sprite> sprites) {
    const gap = 2.0;
    var w = gap, h = 0.0;
    for (final s in sprites) {
      w += s.size.width + gap;
      h = math.max(h, s.size.height);
    }
    final rects = <Rect>[], anchors = <Offset>[];
    final img = bake('sheet:$key', Size(w, h + gap * 2), scale, (c) {
      var x = gap;
      for (final s in sprites) {
        final r = Rect.fromLTWH(x, gap, s.size.width, s.size.height);
        c.save();
        c.clipRect(r);
        c.translate(x + s.anchor.dx, gap + s.anchor.dy);
        s.paint(c);
        c.restore();
        rects.add(
          Rect.fromLTRB(
            r.left * scale,
            r.top * scale,
            r.right * scale,
            r.bottom * scale,
          ),
        );
        anchors.add(s.anchor * scale);
        x += s.size.width + gap;
      }
    });
    return SpriteSheet._(img, scale, rects, anchors);
  }
}

/// Gom các hình của 1 khung rồi vẽ 1 lần bằng `drawRawAtlas`.
class SpriteBatch {
  Float32List _xf = Float32List(256 * 4);
  Float32List _src = Float32List(256 * 4);
  Int32List _col = Int32List(256);
  int _n = 0;

  int get length => _n;

  void add(
    SpriteSheet sheet,
    int sprite,
    double x,
    double y, {
    double rot = 0,
    double size = 1,
    double alpha = 1,
  }) {
    if (alpha <= .01) return;
    if (_n == _col.length) _grow();
    final s = size / sheet.scale;
    final a = sheet.anchors[sprite], r = sheet.rects[sprite];
    final cos = math.cos(rot) * s, sin = math.sin(rot) * s;
    final i = _n * 4;
    _xf[i] = cos;
    _xf[i + 1] = sin;
    _xf[i + 2] = x - cos * a.dx + sin * a.dy;
    _xf[i + 3] = y - sin * a.dx - cos * a.dy;
    _src[i] = r.left;
    _src[i + 1] = r.top;
    _src[i + 2] = r.right;
    _src[i + 3] = r.bottom;
    _col[_n] = ((alpha.clamp(0, 1) * 255).round() << 24) | 0xFFFFFF;
    _n++;
  }

  void _grow() {
    final cap = _col.length * 2;
    _xf = Float32List(cap * 4)..setAll(0, _xf);
    _src = Float32List(cap * 4)..setAll(0, _src);
    _col = Int32List(cap)..setAll(0, _col);
  }

  void flush(Canvas c, SpriteSheet sheet) {
    if (_n == 0) return;
    c.drawRawAtlas(
      sheet.image,
      Float32List.sublistView(_xf, 0, _n * 4),
      Float32List.sublistView(_src, 0, _n * 4),
      Int32List.sublistView(_col, 0, _n),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
    _n = 0;
  }
}

Paint blurPaint(Color color, double sigma) => Paint()
  ..color = color
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

// ============================================================
// HOA
// ============================================================

enum Bloom {
  /// Mai vàng miền Nam.
  mai(
    [Color(0xFFFFA000), Color(0xFFFFC928), Color(0xFFFFE57F)],
    Color(0xFFD84315),
    Color(0xFFBF360C),
  ),

  /// Đào phai miền Bắc.
  dao(
    [Color(0xFFD81B60), Color(0xFFF48FB1), Color(0xFFFCD5E2)],
    Color(0xFFAD1457),
    Color(0xFFFFE082),
  ),

  /// Mơ đỏ Nhật (ume).
  ume(
    [Color(0xFF9F1239), Color(0xFFE11D48), Color(0xFFFB7185)],
    Color(0xFF881337),
    Color(0xFFFFE08A),
  ),

  /// Anh đào / mơ trắng: cánh xẻ đầu, hồng rất nhạt.
  sakura(
    [Color(0xFFEC5F91), Color(0xFFF9AFC8), Color(0xFFFFDCE7)],
    Color(0xFFDB2777),
    Color(0xFFFFD166),
  );

  const Bloom(this.petal, this.core, this.stamen);

  /// Trong → ngoài.
  final List<Color> petal;
  final Color core;
  final Color stamen;
}

Path petalPath(double r, {bool notch = false}) {
  final p = Path()..moveTo(0, 0);
  if (notch) {
    p
      ..cubicTo(-r * .62, -r * .28, -r * .52, -r * .92, -r * .16, -r)
      ..lineTo(0, -r * .84)
      ..lineTo(r * .16, -r)
      ..cubicTo(r * .52, -r * .92, r * .62, -r * .28, 0, 0);
  } else {
    p
      ..cubicTo(-r * .78, -r * .30, -r * .60, -r * 1.02, 0, -r)
      ..cubicTo(r * .60, -r * 1.02, r * .78, -r * .30, 0, 0);
  }
  return p..close();
}

/// Lệch -1..1 cố định theo ([a], [b]) → mỗi bông hơi khác nhau mà không cần
/// truyền thêm `Random`.
double _jitter(double a, int b) {
  final s = math.sin(a * 91.7 + b * 47.3) * 43758.5453;
  return (s - s.floorToDouble()) * 2 - 1;
}

/// Đài hoa nhọn (mai: đài đỏ thắm lộ giữa các cánh — nét riêng của mai).
Path _sepal(double r) => Path()
  ..moveTo(0, 0)
  ..quadraticBezierTo(-r * .2, -r * .38, 0, -r * .66)
  ..quadraticBezierTo(r * .2, -r * .38, 0, 0)
  ..close();

/// Bông hoa 5 cánh có đài, nhị, tâm tại [p].
///
/// Hoa lớn (r ≥ 6) có thêm gân cánh, ánh sáng trên cánh, đài hoa, lớp cánh
/// sau (đào) và chùm nhị cong; hoa nhỏ chỉ vẽ phần chính cho gọn nét.
void paintBloom(Canvas c, Offset p, double r, double rot, Bloom b) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  final detail = r >= 6;
  final round = Rect.fromCircle(center: Offset.zero, radius: r);
  final path = petalPath(r, notch: b == Bloom.sakura);

  // đài hoa nằm sau, lộ ra ở khe giữa 2 cánh
  if (detail && (b == Bloom.mai || b == Bloom.dao)) {
    final sepal = Paint()
      ..color = b == Bloom.mai
          ? const Color(0xFFC62828)
          : const Color(0xFF8E2442);
    final shape = _sepal(r);
    for (var i = 0; i < 5; i++) {
      c.save();
      c.rotate((i + .5) * 2 * math.pi / 5);
      c.drawPath(shape, sepal);
      c.restore();
    }
  }

  // đào: thêm 1 lớp cánh sau, đậm hơn → bông đầy đặn
  if (detail && b == Bloom.dao) {
    final back = Paint()
      ..shader = RadialGradient(
        colors: [b.petal[0], b.petal[1]],
      ).createShader(round);
    for (var i = 0; i < 5; i++) {
      c.save();
      c.rotate((i + .5) * 2 * math.pi / 5);
      c.scale(.98);
      c.drawPath(path, back);
      c.restore();
    }
  }

  final fill = Paint()
    ..shader = RadialGradient(
      colors: [b.core.withValues(alpha: .9), ...b.petal],
      stops: const [0, .16, .55, 1],
    ).createShader(round);
  final edge = Paint()
    ..color = b.petal.first.withValues(alpha: .45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(.25, r * .04);
  final vein = Paint()
    ..color = b.petal.first.withValues(alpha: .22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(.2, r * .025)
    ..strokeCap = StrokeCap.round;
  final shine = Paint()..color = Colors.white.withValues(alpha: .38);
  for (var i = 0; i < 5; i++) {
    final j = _jitter(rot, i);
    c.save();
    c.rotate(i * 2 * math.pi / 5 + j * .08);
    // mai: cánh thon, tách nhau → lộ đài đỏ giữa các cánh
    c.scale((1 + j * .05) * (b == Bloom.mai ? .8 : 1), 1 + j * .05);
    c.drawPath(path, fill);
    c.drawPath(path, edge);
    if (detail) {
      for (final s in const [-1.0, 0.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(0, -r * .14)
            ..quadraticBezierTo(s * r * .2, -r * .5, s * r * .26, -r * .8),
          vein,
        );
      }
      c.drawOval(
        Rect.fromCenter(
          center: Offset(-r * .16, -r * .7),
          width: r * .2,
          height: r * .34,
        ),
        shine,
      );
    }
    c.restore();
  }

  // quầng nhuỵ + chùm nhị cong
  if (detail) {
    c.drawCircle(
      Offset.zero,
      r * .42,
      Paint()
        ..shader = RadialGradient(
          colors: [b.core.withValues(alpha: .5), b.core.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * .42)),
    );
  }
  final count = detail ? 16 : 9;
  final hair = Paint()
    ..color = (detail ? _mixColor(b.stamen, b.core, .45) : b.core).withValues(
      alpha: .8,
    )
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(.25, r * .04)
    ..strokeCap = StrokeCap.round;
  final tip = Paint()..color = b.stamen;
  for (var i = 0; i < count; i++) {
    final a = i * 2 * math.pi / count + .3 + _jitter(rot, i + 9) * .12;
    final len =
        r *
        (detail
            ? .38 + .16 * (_jitter(rot, i + 30) * .5 + .5)
            : (i.isEven ? .44 : .34));
    final e = Offset(math.cos(a), math.sin(a)) * len;
    if (detail) {
      final bend = Offset(math.cos(a + .5), math.sin(a + .5)) * len * .22;
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(
            e.dx * .5 + bend.dx,
            e.dy * .5 + bend.dy,
            e.dx,
            e.dy,
          ),
        hair,
      );
    } else {
      c.drawLine(Offset.zero, e, hair);
    }
    c.drawCircle(e, r * (detail ? .06 : .07), tip);
  }
  c.drawCircle(Offset.zero, r * .12, Paint()..color = b.core);
  if (detail) {
    c.drawCircle(
      Offset.zero,
      r * .07,
      Paint()..color = const Color(0xFFC5D86D),
    );
  }
  c.restore();
}

Color _mixColor(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// Bông hé nở nhìn nghiêng (3 cánh + đài), gốc tại [p], hướng [rot] (0 =
/// ngửa lên).
void _paintSideBloom(Canvas c, Offset p, double r, double rot, Bloom b) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  final path = petalPath(r);
  final light = Paint()
    ..shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [b.petal[0], b.petal[1], b.petal[2]],
    ).createShader(Rect.fromLTRB(-r, -r, r, 0));
  for (final (a, k) in const [(0.0, .92), (-.62, .9), (.62, .9)]) {
    c.save();
    c.rotate(a);
    c.scale(k * .75, k);
    c.drawPath(path, light);
    c.restore();
  }
  // vài sợi nhị ló khỏi miệng hoa
  final hair = Paint()
    ..color = b.core.withValues(alpha: .7)
    ..strokeWidth = math.max(.25, r * .04);
  for (final a in const [-.25, 0.0, .25]) {
    final e = Offset(math.sin(a), -math.cos(a)) * r * .95;
    c.drawLine(Offset(0, -r * .3), e, hair);
    c.drawCircle(e, r * .07, Paint()..color = b.stamen);
  }
  c.save();
  c.scale(.95, 1);
  c.rotate(0);
  c.drawPath(
    petalPath(r * .9),
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [b.petal[0], b.petal[2]],
      ).createShader(Rect.fromLTRB(-r, -r, r, 0)),
  );
  c.restore();
  // đài ôm gốc
  c.drawPath(
    Path()
      ..moveTo(-r * .32, -r * .12)
      ..quadraticBezierTo(0, r * .32, r * .32, -r * .12)
      ..quadraticBezierTo(0, r * .05, -r * .32, -r * .12)
      ..close(),
    Paint()
      ..color = b == Bloom.mai
          ? const Color(0xFFC62828)
          : const Color(0xFF8E2442),
  );
  c.restore();
}

void _paintBud(Canvas c, Offset p, double r, double rot, Bloom b) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  c.drawOval(
    Rect.fromCenter(
      center: Offset(0, -r * .5),
      width: r * 1.3,
      height: r * 1.6,
    ),
    Paint()..color = b.petal[1],
  );
  c.drawArc(
    Rect.fromCenter(center: Offset(0, r * .1), width: r * 1.4, height: r),
    0,
    math.pi,
    true,
    Paint()
      ..color = b == Bloom.mai
          ? const Color(0xFF9CCC65)
          : const Color(0xFF7B3F4C),
  );
  c.restore();
}

void _paintLeaf(Canvas c, Offset p, double r, double rot, Color color) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  c.drawPath(
    Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-r * .45, -r * .6, 0, -r * 1.5)
      ..quadraticBezierTo(r * .45, -r * .6, 0, 0),
    Paint()..color = color,
  );
  c.restore();
}

/// Cành hoa mọc từ [from] theo hướng [angle] (rad, 0 = sang phải), gãy khúc tự
/// nhiên, cố định theo [seed].
void paintBranch(
  Canvas c, {
  required Offset from,
  required double angle,
  required double length,
  required double width,
  required int seed,
  required Bloom bloom,
  required double bloomSize,
  Bloom? accent,
  double droop = 0,
  Color bark = const Color(0xFF4E342E),
  List<Offset>? perches,
}) {
  final rnd = math.Random(seed);
  // Chi tiết thêm (vỏ sần, hoa hé nở) bốc số riêng → dáng cành, chỗ hoa của
  // mọi tranh cũ giữ nguyên như trước.
  final tex = math.Random(seed + 7919);
  final spots = <(Offset, double)>[]; // vị trí hoa, hướng cành
  final tips = <(Offset, double)>[];
  final light = Color.lerp(bark, const Color(0xFFD7B49E), .45)!;
  final dark = Color.lerp(bark, Colors.black, .35)!;
  // cành non: đào đỏ nâu, mai xanh nâu
  final twig = Color.lerp(
    bark,
    bloom == Bloom.mai ? const Color(0xFF7A7040) : const Color(0xFF8E3B46),
    .55,
  )!;
  final lichen = Paint()
    ..color = const Color(0xFF9BA88A).withValues(alpha: .55);
  final knots = <(Offset, double)>[];

  void grow(Offset p, double a, double len, double w, int depth) {
    final n = depth == 0 ? 9 : 5;
    final pts = [p];
    var q = p, ang = a, side = rnd.nextBool() ? 1.0 : -1.0;
    for (var i = 0; i < n; i++) {
      ang += (rnd.nextDouble() - .5) * .55 + droop / n;
      q += Offset(math.cos(ang), math.sin(ang)) * (len / n);
      pts.add(q);
      if (depth < 2 && i > 0 && i < n - 1 && rnd.nextDouble() < .72) {
        side = -side;
        knots.add((q, w * (1 - i / n)));
        grow(
          q,
          ang + side * (.45 + rnd.nextDouble() * .55),
          len * (.30 + rnd.nextDouble() * .22) * (1 - i / (n * 1.8)),
          w * (1 - i / n) * .55 + .5,
          depth + 1,
        );
      }
      if (depth > 0 || i > 2) spots.add((q, ang));
      if (depth == 1 && i == n ~/ 2) perches?.add(q);
    }
    tips.add((q, ang));
    for (var i = 0; i < n; i++) {
      final sw = w + (w * .22 - w) * i / n;
      final body = sw < 2.4 ? twig : bark;
      // bóng mặt dưới → cành tròn khối
      c.drawLine(
        pts[i] + Offset(sw * .12, sw * .2),
        pts[i + 1] + Offset(sw * .12, sw * .2),
        Paint()
          ..color = dark.withValues(alpha: .55)
          ..strokeWidth = math.max(.8, sw * .9)
          ..strokeCap = StrokeCap.round,
      );
      c.drawLine(
        pts[i],
        pts[i + 1],
        Paint()
          ..color = body
          ..strokeWidth = math.max(.8, sw)
          ..strokeCap = StrokeCap.round,
      );
      c.drawLine(
        pts[i] + Offset(-sw * .15, -sw * .22),
        pts[i + 1] + Offset(-sw * .15, -sw * .22),
        Paint()
          ..color = light.withValues(alpha: .6)
          ..strokeWidth = math.max(.3, sw * .25)
          ..strokeCap = StrokeCap.round,
      );
      // vỏ sần: vệt nứt ngắn + đốm địa y trên cành to
      if (sw > 5) {
        final mid = Offset.lerp(
          pts[i],
          pts[i + 1],
          .3 + tex.nextDouble() * .4,
        )!;
        final dir = pts[i + 1] - pts[i];
        final unit = dir / math.max(1, dir.distance);
        c.drawLine(
          mid - unit * sw * .5 + Offset(0, sw * .08),
          mid + unit * sw * .5 + Offset(0, sw * .08),
          Paint()
            ..color = dark.withValues(alpha: .5)
            ..strokeWidth = math.max(.4, sw * .12)
            ..strokeCap = StrokeCap.round,
        );
        if (tex.nextDouble() < .35) {
          c.drawCircle(
            mid + Offset(-sw * .1, -sw * .15),
            sw * (.1 + tex.nextDouble() * .08),
            lichen,
          );
        }
      }
    }
  }

  grow(from, angle, length, width, 0);

  // mắt cành ở chỗ rẽ nhánh
  for (final (p, w) in knots) {
    if (w < 3) continue;
    c.drawOval(
      Rect.fromCenter(center: p, width: w * .55, height: w * .4),
      Paint()..color = dark.withValues(alpha: .6),
    );
  }

  Offset near(Offset p, double k) =>
      p + Offset(rnd.nextDouble() - .5, rnd.nextDouble() - .5) * bloomSize * k;

  for (final (p, a) in spots) {
    if (bloom != Bloom.ume && rnd.nextDouble() < .45) {
      _paintLeaf(
        c,
        near(p, 1),
        bloomSize * (.5 + rnd.nextDouble() * .3),
        a + rnd.nextDouble() * 3,
        bloom == Bloom.mai
            ? (rnd.nextBool()
                  ? const Color(0xFF9CCC65)
                  : const Color(0xFFB5651D))
            : const Color(0xFF7CB36B),
      );
    }
    if (rnd.nextDouble() < .5) {
      _paintBud(c, near(p, 1.8), bloomSize * .32, a + rnd.nextDouble(), bloom);
    }
  }
  for (final (p, a) in spots) {
    if (rnd.nextDouble() < .22) continue;
    final kind = accent != null && rnd.nextDouble() < .25 ? accent : bloom;
    final at = near(p, 1.3);
    final size = bloomSize * (.62 + rnd.nextDouble() * .5);
    final spin = rnd.nextDouble() * 6;
    // ~1/6 số bông đang hé nở, nhìn nghiêng, chĩa ra khỏi cành
    if (bloomSize >= 6 && kind != Bloom.sakura && tex.nextDouble() < .17) {
      final side = tex.nextBool() ? 1 : -1;
      _paintSideBloom(
        c,
        at,
        size * .9,
        // rot 0 = hoa ngửa lên → cộng π/2 để chĩa theo hướng cành, lệch ra
        // 1 bên
        a + math.pi / 2 + side * (.5 + tex.nextDouble() * .6),
        kind,
      );
      continue;
    }
    paintBloom(c, at, size, spin, kind);
  }
  for (final (p, a) in tips) {
    _paintBud(c, p, bloomSize * .36, a + math.pi / 2, bloom);
  }
}

// ============================================================
// ĐỒ TREO NGÀY TẾT
// ============================================================

const _tetGold = Color(0xFFFFCB57);

/// Bao lì xì treo bằng sợi chỉ từ [top], dài chỉ [thread], cỡ [s] (1 = cao
/// ~20).
void paintLiXi(
  Canvas c,
  Offset top,
  double s, {
  double thread = 12,
  double rot = 0,
}) {
  c.save();
  c.translate(top.dx, top.dy);
  c.rotate(rot);
  c.drawLine(
    Offset.zero,
    Offset(0, thread),
    Paint()
      ..color = _tetGold
      ..strokeWidth = .8,
  );
  c.translate(0, thread);
  c.scale(s);
  final body = RRect.fromLTRBR(-7, 0, 7, 20, const Radius.circular(1.6));
  c.drawRRect(
    body,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEF4A5C), Color(0xFFB71C33)],
      ).createShader(body.outerRect),
  );
  c.drawPath(
    Path()
      ..moveTo(-7, .5)
      ..lineTo(0, 7)
      ..lineTo(7, .5)
      ..close(),
    Paint()..color = const Color(0xFF9E1428),
  );
  c.drawRRect(
    body.deflate(1.3),
    Paint()
      ..color = _tetGold.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .5,
  );
  c.drawCircle(const Offset(0, 7), 2.6, Paint()..color = _tetGold);
  // chữ Phúc cách điệu: ô vuông xoay
  c.save();
  c.translate(0, 14);
  c.rotate(math.pi / 4);
  c.drawRect(
    const Rect.fromLTRB(-2.6, -2.6, 2.6, 2.6),
    Paint()
      ..color = _tetGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9,
  );
  c.restore();
  c.restore();
}

/// Đèn lồng đỏ treo từ [top], cỡ [s] (1 = cao ~36 kể cả tua).
void paintLantern(Canvas c, Offset top, double s, {double thread = 8}) {
  c.save();
  c.translate(top.dx, top.dy);
  c.drawLine(
    Offset.zero,
    Offset(0, thread),
    Paint()
      ..color = _tetGold
      ..strokeWidth = .8,
  );
  c.translate(0, thread);
  c.scale(s);
  c.drawCircle(
    const Offset(0, 14),
    20,
    blurPaint(const Color(0xFFFF6A3D).withValues(alpha: .3), 8),
  );
  const body = Rect.fromLTRB(-11, 3, 11, 25);
  c.drawOval(
    body,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.25, -.25),
        colors: [Color(0xFFFF8A65), Color(0xFFE53935), Color(0xFF9E1B1B)],
        stops: [0, .55, 1],
      ).createShader(body),
  );
  final rib = Paint()
    ..color = const Color(0xFF8E1616).withValues(alpha: .55)
    ..style = PaintingStyle.stroke
    ..strokeWidth = .7;
  for (final w in const [7.0, 15.0]) {
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: w, height: 22),
      rib,
    );
  }
  final cap = Paint()..color = _tetGold;
  c.drawRect(const Rect.fromLTRB(-5, 0, 5, 3.5), cap);
  c.drawRect(const Rect.fromLTRB(-5, 24.5, 5, 28), cap);
  final tassel = Paint()
    ..color = const Color(0xFFE53935)
    ..strokeWidth = .9;
  for (var i = -2; i <= 2; i++) {
    c.drawLine(const Offset(0, 28), Offset(i * 1.2, 37), tassel);
  }
  c.restore();
}

// ============================================================
// PHONG CẢNH NHẬT
// ============================================================

const fujiSize = Size(820, 300);

/// Bình minh đầu năm: mặt trời đỏ, núi Phú Sĩ phủ tuyết, dải mây kasumi. Chân
/// núi tan dần vào nền.
void paintFuji(Canvas c, {required bool dark}) {
  final w = fujiSize.width, h = fujiSize.height;
  c.saveLayer(Offset.zero & fujiSize, Paint());

  const sun = Offset(548, 112);
  c.drawCircle(
    sun,
    80,
    blurPaint(const Color(0xFFFF5A4E).withValues(alpha: dark ? .38 : .28), 13),
  );
  final disk = Rect.fromCircle(center: sun, radius: 72);
  c.drawCircle(
    sun,
    72,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [Color(0xFFEF4444), Color(0xFFB4232B)]
            : const [Color(0xFFF0585A), Color(0xFFF58F86)],
      ).createShader(disk),
  );

  // sườn núi thoải dần ra 2 bên
  final fuji = Path()
    ..moveTo(0, h)
    ..cubicTo(170, 268, 262, 176, 332, 84)
    ..lineTo(346, 80)
    ..lineTo(358, 85)
    ..lineTo(372, 79)
    ..lineTo(386, 85)
    ..cubicTo(456, 176, 560, 268, 760, h)
    ..close();
  final bounds = fuji.getBounds();
  c.drawPath(
    fuji,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [Color(0xFF51679A), Color(0xFF2B3A5E), Color(0xFF1A2338)]
            : const [Color(0xFF6E88BD), Color(0xFFA9BCDF), Color(0xFFDCE5F4)],
        stops: const [0, .5, 1],
      ).createShader(bounds),
  );
  c.save();
  c.clipPath(fuji);
  // tuyết: viền răng cưa chảy theo sườn
  final snow = Path()
    ..moveTo(300, 60)
    ..lineTo(420, 60)
    ..lineTo(446, 162)
    ..lineTo(424, 140)
    ..lineTo(414, 168)
    ..lineTo(398, 136)
    ..lineTo(384, 182)
    ..lineTo(368, 142)
    ..lineTo(352, 176)
    ..lineTo(338, 138)
    ..lineTo(320, 170)
    ..lineTo(306, 142)
    ..lineTo(268, 172)
    ..close();
  c.drawPath(
    snow,
    Paint()..color = dark ? const Color(0xFFDDE6F5) : const Color(0xFFFFFFFF),
  );
  // mặt khuất nắng
  c.drawPath(
    Path()
      ..moveTo(332, 70)
      ..lineTo(352, 84)
      ..lineTo(338, 130)
      ..lineTo(300, 200)
      ..lineTo(210, h)
      ..lineTo(0, h)
      ..lineTo(0, 70)
      ..close(),
    Paint()
      ..color = const Color(0xFF1E2B4D).withValues(alpha: dark ? .30 : .10),
  );
  c.restore();

  // mây kasumi: các dải bo tròn so le, viền vàng
  void cloud(double x, double y, double k, double a) {
    final fill = Paint()
      ..color = (dark ? const Color(0xFF2A3348) : Colors.white).withValues(
        alpha: a,
      );
    final line = Paint()
      ..color = const Color(0xFFE3B65B).withValues(alpha: a * .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    var shape = Path();
    for (final (dx, dy, len) in const [
      (28.0, 0.0, 120.0),
      (0.0, 13.0, 190.0),
      (56.0, 26.0, 150.0),
    ]) {
      shape = Path.combine(
        PathOperation.union,
        shape,
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + dx * k, y + dy * k, len * k, 14.5 * k),
            Radius.circular(7.25 * k),
          ),
        ),
      );
    }
    c.drawPath(shape, fill);
    c.drawPath(shape, line);
  }

  cloud(560, 150, 1.05, .92);
  cloud(150, 188, .95, .88);
  cloud(404, 214, .8, .8);

  // đàn sếu bay
  final bird = Paint()
    ..color = dark ? const Color(0xFFE8EDF7) : const Color(0xFF475569)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;
  for (final (x, y, k) in const [
    (196.0, 92.0, 1.0),
    (226.0, 74.0, .78),
    (166.0, 70.0, .68),
  ]) {
    c.drawPath(
      Path()
        ..moveTo(x - 13 * k, y - 5 * k)
        ..quadraticBezierTo(x - 5 * k, y - 8 * k, x, y)
        ..quadraticBezierTo(x + 5 * k, y - 8 * k, x + 13 * k, y - 5 * k),
      bird,
    );
  }

  // tan dần ở chân núi
  c.drawRect(
    Offset.zero & fujiSize,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.black, Colors.black, Colors.black.withValues(alpha: 0)],
        stops: const [0, .62, 1],
      ).createShader(Rect.fromLTWH(0, 0, w, h)),
  );
  c.restore();
}

/// 1 ô hoạ tiết sóng seigaiha, lặp ngang liền mạch; tan dần lên trên.
const seigaihaSize = Size(56, 84);

void paintSeigaiha(Canvas c, {required bool dark}) {
  const r = 28.0;
  final area = Offset.zero & seigaihaSize;
  c.saveLayer(area, Paint());
  final a = dark ? const Color(0xFF16233C) : const Color(0xFFE6EEFA);
  final b = dark ? const Color(0xFF2F4A78) : const Color(0xFFB4C8E8);
  for (var row = 0; row < 7; row++) {
    final y = 28.0 + row * r / 2;
    for (
      var x = row.isEven ? 0.0 : -r;
      x <= seigaihaSize.width + r;
      x += r * 2
    ) {
      for (final (k, col) in [
        (1.0, b),
        (.9, a),
        (.68, b),
        (.58, a),
        (.36, b),
        (.26, a),
      ]) {
        c.drawCircle(Offset(x, y), r * k, Paint()..color = col);
      }
    }
  }
  c.drawRect(
    area,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0),
          Colors.black.withValues(alpha: dark ? .85 : .9),
        ],
      ).createShader(area),
  );
  c.restore();
}
