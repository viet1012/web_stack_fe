import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Ảnh tự vừa khung:
/// - Tỉ lệ ảnh gần tỉ lệ khung (ảnh chụp màn hình) → `cover`, phủ kín.
/// - Lệch nhiều (logo vuông, ảnh dọc…) → `contain`, hiện trọn ảnh; phần trống
///   phía sau lấp bằng chính ảnh đó phóng to + làm mờ (không viền đen).
class AutoFitImage extends StatefulWidget {
  final ImageProvider image;
  final Widget Function(BuildContext)? errorBuilder;

  /// Lệch tỉ lệ tối đa (tương đối) vẫn dùng cover. 0.25 = lệch ≤ 25%.
  final double tolerance;

  const AutoFitImage({
    super.key,
    required this.image,
    this.errorBuilder,
    this.tolerance = .25,
  });

  @override
  State<AutoFitImage> createState() => _AutoFitImageState();
}

class _AutoFitImageState extends State<AutoFitImage> {
  ImageStream? _stream;
  late final _listener = ImageStreamListener(_onImage, onError: _onError);

  /// width / height của ảnh; null = chưa biết.
  double? _ratio;
  bool _error = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(AutoFitImage old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) _resolve();
  }

  void _resolve() {
    final s = widget.image.resolve(createLocalImageConfiguration(context));
    if (s.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = s..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool _) {
    final w = info.image.width, h = info.image.height;
    info.dispose();
    if (!mounted || h == 0) return;
    setState(() {
      _error = false;
      _ratio = w / h;
    });
  }

  void _onError(Object _, StackTrace? _) {
    if (mounted) setState(() => _error = true);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return widget.errorBuilder?.call(context) ?? const SizedBox.expand();
    }
    final ratio = _ratio;
    if (ratio == null) return const SizedBox.expand();

    return LayoutBuilder(
      builder: (context, box) {
        final boxRatio = box.maxWidth / box.maxHeight;
        final cover =
            !boxRatio.isFinite ||
            (ratio - boxRatio).abs() / boxRatio <= widget.tolerance;

        if (cover) {
          return Image(
            image: widget.image,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
          );
        }

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Image(
                  image: widget.image,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.low,
                ),
              ),
              const ColoredBox(color: Color(0x40000000)),
              Image(
                image: widget.image,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
              ),
            ],
          ),
        );
      },
    );
  }
}
