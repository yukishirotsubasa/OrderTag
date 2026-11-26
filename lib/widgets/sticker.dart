import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/providers.dart';

/// Unified sticker colours (design: feature-icon-style, scheme A).
const stickerFill = Color(0xFF185FA5);
const stickerOutline = Color(0xFF2C2C2A);
const _fontRatio = 0.55;
const _maxChars = 6;

bool _isDigits(String s) => s.isNotEmpty && RegExp(r'^\d+$').hasMatch(s);

TextPainter _textPainter(String text, double fontSize, Color color) {
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: fontSize,
        color: color,
        fontWeight: FontWeight.w500,
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
}

double _padH(double h) => h * 0.3;
double _maxTextWidth(double h) => h * _fontRatio * _maxChars;

/// Size of a sticker of [height]. Shared by on-screen widgets and export.
Size measureSticker(IconType type, String content, double height) {
  if (type != IconType.text) return Size(height, height);
  final tp = _textPainter(content, height * _fontRatio, Colors.white);
  final textW = math.min(tp.width, _maxTextWidth(height));
  final digits = _isDigits(content);
  final w = math.max(height, textW + 2 * (digits ? height * 0.2 : _padH(height)));
  return Size(w, height);
}

/// Paints a sticker into [rect]. Shared by on-screen widgets and export so
/// that both look identical.
void paintSticker(
  Canvas canvas,
  Rect rect,
  IconType type,
  String content, {
  ui.Image? image,
}) {
  final h = rect.height;
  final outer = RRect.fromRectAndRadius(rect, Radius.circular(h / 2));
  final ring = math.max(1.5, h * 0.07);
  final outline = math.max(1.0, h * 0.035);
  canvas.drawRRect(outer, Paint()..color = stickerOutline);
  canvas.drawRRect(outer.deflate(outline), Paint()..color = Colors.white);
  final inner = outer.deflate(outline + ring);

  switch (type) {
    case IconType.text:
      canvas.drawRRect(inner, Paint()..color = stickerFill);
      _paintCenteredText(canvas, rect, content, h * _fontRatio, Colors.white, _maxTextWidth(h));
    case IconType.emoji:
      _paintCenteredText(canvas, rect, content, h * 0.6, Colors.black, inner.width);
    case IconType.image:
      if (image == null) {
        canvas.drawRRect(inner, Paint()..color = const Color(0xFFD3D1C7));
      } else {
        canvas.save();
        canvas.clipRRect(inner);
        paintImage(canvas: canvas, rect: inner.outerRect, image: image, fit: BoxFit.cover);
        canvas.restore();
      }
  }
}

void _paintCenteredText(
  Canvas canvas,
  Rect rect,
  String text,
  double fontSize,
  Color color,
  double maxWidth,
) {
  final tp = _textPainter(text, fontSize, color);
  final scale = tp.width > maxWidth ? maxWidth / tp.width : 1.0;
  canvas.save();
  canvas.translate(rect.center.dx, rect.center.dy);
  canvas.scale(scale);
  tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  canvas.restore();
}

/// Decodes an icon picture (small size) for painting.
Future<ui.Image> loadStickerImage(String path, {int targetWidth = 256}) async {
  final bytes = await ui.ImmutableBuffer.fromFilePath(path);
  final codec = await ui.instantiateImageCodecFromBuffer(bytes, targetWidth: targetWidth);
  final frame = await codec.getNextFrame();
  return frame.image;
}

final stickerImageProvider = FutureProvider.family<ui.Image, String>((ref, fileName) {
  final store = ref.watch(imageStoreProvider);
  return loadStickerImage(store.file(fileName).path);
});

/// On-screen sticker for a style (or raw type/content in the editor preview).
class IconSticker extends ConsumerWidget {
  const IconSticker({
    super.key,
    required this.type,
    required this.content,
    required this.height,
    this.selected = false,
  });

  IconSticker.style(IconStyle style, {super.key, required this.height, this.selected = false})
    : type = style.type,
      content = style.content;

  final IconType type;
  final String content;
  final double height;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = type == IconType.image && content.isNotEmpty
        ? ref.watch(stickerImageProvider(content)).valueOrNull
        : null;
    final size = measureSticker(type, content, height);
    Widget sticker = CustomPaint(
      size: size,
      painter: _StickerPainter(type, content, image),
    );
    if (selected) {
      sticker = DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2.5),
          borderRadius: BorderRadius.circular(height),
        ),
        // DecoratedBox does not inset its child for the border, so the padding
        // covers border (2.5) + gap (3) = 5.5 — matches ImageCanvas' offset.
        child: Padding(padding: const EdgeInsets.all(5.5), child: sticker),
      );
    }
    return sticker;
  }
}

class _StickerPainter extends CustomPainter {
  _StickerPainter(this.type, this.content, this.image);

  final IconType type;
  final String content;
  final ui.Image? image;

  @override
  void paint(Canvas canvas, Size size) =>
      paintSticker(canvas, Offset.zero & size, type, content, image: image);

  @override
  bool shouldRepaint(_StickerPainter old) =>
      old.type != type || old.content != content || old.image != image;
}

/// Human readable name used in confirmation messages.
String styleLabel(IconStyle style) =>
    style.type == IconType.image ? '圖片圖標' : style.content;
