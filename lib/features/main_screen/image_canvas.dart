import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/sticker.dart';

/// Zoomable menu image with icons pinned to normalized image coordinates.
/// Icons keep a fixed on-screen size regardless of zoom.
class ImageCanvas extends ConsumerStatefulWidget {
  const ImageCanvas({
    super.key,
    required this.image,
    required this.movingIconId,
    required this.onTapImage,
    required this.onTapIcon,
    required this.onIconDragged,
  });

  final RecordImage image;
  final int? movingIconId;
  final void Function(Offset normalized) onTapImage;
  final void Function(PlacedIcon icon) onTapIcon;
  final void Function(PlacedIcon icon, Offset normalized) onIconDragged;

  @override
  ConsumerState<ImageCanvas> createState() => _ImageCanvasState();
}

class _ImageCanvasState extends ConsumerState<ImageCanvas> {
  final _controller = TransformationController();
  int? _draggingId;
  Offset _dragScreenPos = Offset.zero;

  @override
  void didUpdateWidget(ImageCanvas old) {
    super.didUpdateWidget(old);
    if (old.image.id != widget.image.id) _controller.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Rect _imageRect(Size viewport) {
    final fitted = applyBoxFit(
      BoxFit.contain,
      Size(widget.image.width.toDouble(), widget.image.height.toDouble()),
      viewport,
    ).destination;
    return Alignment.center.inscribe(fitted, Offset.zero & viewport);
  }

  Offset _toNormalized(Offset childPoint, Rect rect) => Offset(
    ((childPoint.dx - rect.left) / rect.width).clamp(0.0, 1.0),
    ((childPoint.dy - rect.top) / rect.height).clamp(0.0, 1.0),
  );

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(imageStoreProvider);
    final icons = ref.watch(placedIconsProvider(widget.image.id)).valueOrNull ?? const [];
    final styles = {
      for (final s in ref.watch(iconStylesProvider).valueOrNull ?? const <IconStyle>[]) s.id: s,
    };
    final settings = ref.watch(settingsProvider).valueOrNull;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        final rect = _imageRect(viewport);

        return ClipRect(
          child: Stack(
            children: [
              InteractiveViewer(
                transformationController: _controller,
                minScale: 1,
                maxScale: 8,
                child: SizedBox.fromSize(
                  size: viewport,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      if (rect.contains(d.localPosition)) {
                        widget.onTapImage(_toNormalized(d.localPosition, rect));
                      }
                    },
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: rect,
                          child: Image.file(
                            store.file(widget.image.fileName),
                            fit: BoxFit.fill,
                            gaplessPlayback: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Stack(
                  children: [
                    for (final icon in icons)
                      if (styles[icon.styleId] case final style?)
                        _buildIcon(icon, style, settings, rect),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIcon(PlacedIcon icon, IconStyle style, AppSetting? settings, Rect rect) {
    final matrix = _controller.value;
    final childPoint = rect.topLeft + Offset(icon.x * rect.width, icon.y * rect.height);
    final screen = _draggingId == icon.id
        ? _dragScreenPos
        : MatrixUtils.transformPoint(matrix, childPoint);
    final height = iconHeightFor(style, settings);
    final selected = widget.movingIconId == icon.id;
    final size = measureSticker(style.type, style.content, height);
    // Selection ring adds 2.5 border + 3 padding on each side.
    final extra = selected ? 5.5 : 0.0;

    return Positioned(
      left: screen.dx - size.width / 2 - extra,
      top: screen.dy - size.height / 2 - extra,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Count the touch-slop distance too, so the icon ends under the finger.
        dragStartBehavior: DragStartBehavior.down,
        onTap: () => widget.onTapIcon(icon),
        onPanStart: (_) => setState(() {
          _draggingId = icon.id;
          _dragScreenPos = screen;
        }),
        onPanUpdate: (d) => setState(() => _dragScreenPos += d.delta),
        onPanEnd: (_) {
          final child = MatrixUtils.transformPoint(Matrix4.inverted(matrix), _dragScreenPos);
          widget.onIconDragged(icon, _toNormalized(child, rect));
          setState(() => _draggingId = null);
        },
        child: IconSticker.style(style, height: height, selected: selected),
      ),
    );
  }
}
