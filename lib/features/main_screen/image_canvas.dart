import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/haptics.dart';
import '../../widgets/sticker.dart';

/// Minimum touch target (dp) for picking up an icon.
const _minHitSize = 44.0;

/// Zoomable menu image with icons pinned to normalized image coordinates.
/// Icons keep a fixed on-screen size regardless of zoom.
///
/// Gestures are resolved from raw pointers instead of per-icon recognizers:
/// a one-finger touch that starts on an icon drags (or taps) that icon, but
/// as soon as a second finger lands the icon gesture is cancelled and the
/// pinch zoom goes to the [InteractiveViewer].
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

  // Latest layout data, refreshed on every build and read by pointer handlers.
  Rect _rect = Rect.zero;
  List<PlacedIcon> _icons = const [];
  Map<int, IconStyle> _styles = const {};
  AppSetting? _settings;

  // Pointer session.
  final _pointers = <int, Offset>{};
  PlacedIcon? _candidate; // icon under the first finger
  Offset _downPos = Offset.zero;
  bool _moved = false; // the first finger travelled beyond touch slop
  bool _multi = false; // a second finger joined during this session
  int? _draggingId;
  Offset _dragScreenPos = Offset.zero;
  Offset _dragOffset = Offset.zero;
  bool _lockPan = false; // finger is on an icon: do not pan the image

  @override
  void didUpdateWidget(ImageCanvas old) {
    super.didUpdateWidget(old);
    if (old.image.id != widget.image.id) {
      _controller.value = Matrix4.identity();
      _resetSession();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ layout

  Rect _imageRect(Size viewport) {
    final fitted = applyBoxFit(
      BoxFit.contain,
      Size(widget.image.width.toDouble(), widget.image.height.toDouble()),
      viewport,
    ).destination;
    return Alignment.center.inscribe(fitted, Offset.zero & viewport);
  }

  Offset _normalize(Offset childPoint) => Offset(
    ((childPoint.dx - _rect.left) / _rect.width).clamp(0.0, 1.0),
    ((childPoint.dy - _rect.top) / _rect.height).clamp(0.0, 1.0),
  );

  Offset _iconCenter(PlacedIcon icon) => MatrixUtils.transformPoint(
    _controller.value,
    _rect.topLeft + Offset(icon.x * _rect.width, icon.y * _rect.height),
  );

  PlacedIcon? _hitIcon(Offset screenPos) {
    PlacedIcon? best;
    var bestDistance = double.infinity;
    for (final icon in _icons) {
      final style = _styles[icon.styleId];
      if (style == null) continue;
      final size = measureSticker(style.type, style.content, iconHeightFor(style, _settings));
      final center = _iconCenter(icon);
      final hit = Rect.fromCenter(
        center: center,
        width: math.max(size.width, _minHitSize),
        height: math.max(size.height, _minHitSize),
      );
      final distance = (screenPos - center).distance;
      if (hit.contains(screenPos) && distance < bestDistance) {
        best = icon;
        bestDistance = distance;
      }
    }
    return best;
  }

  // --------------------------------------------------------------- pointers

  void _resetSession() {
    _candidate = null;
    _draggingId = null;
    _moved = false;
    _lockPan = false;
  }

  void _onPointerDown(PointerDownEvent e) {
    _pointers[e.pointer] = e.localPosition;
    if (_pointers.length == 1) {
      _multi = false;
      _moved = false;
      _downPos = e.localPosition;
      _candidate = _hitIcon(e.localPosition);
      if (_candidate != null) setState(() => _lockPan = true);
    } else {
      // Second finger: hand the gesture over to pinch zoom.
      _multi = true;
      if (_candidate != null || _draggingId != null || _lockPan) {
        setState(_resetSession);
      }
    }
  }

  void _onPointerMove(PointerMoveEvent e) {
    _pointers[e.pointer] = e.localPosition;
    if (_multi || _pointers.length != 1) return;
    if (!_moved && (e.localPosition - _downPos).distance > kTouchSlop) _moved = true;
    final candidate = _candidate;
    if (_moved && candidate != null) {
      if (_draggingId == null) {
        _draggingId = candidate.id;
        _dragOffset = _iconCenter(candidate) - _downPos;
      }
      setState(() => _dragScreenPos = e.localPosition + _dragOffset);
    }
  }

  void _onPointerUp(PointerUpEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.isNotEmpty) return; // still pinching
    final wasMulti = _multi;
    final candidate = _candidate;
    final wasDragging = _draggingId != null;
    final dragPos = _dragScreenPos;
    final moved = _moved;
    _multi = false;
    setState(_resetSession);
    if (wasMulti) return;

    if (wasDragging && candidate != null) {
      // Only the committed drop vibrates. Pick-up does not: a late second
      // finger cancels the drag (see _onPointerDown) and would leave a false buzz.
      Haptics.confirm();
      widget.onIconDragged(candidate, _normalize(_toChild(dragPos)));
    } else if (!moved) {
      if (candidate != null) {
        widget.onTapIcon(candidate);
      } else {
        final child = _toChild(e.localPosition);
        if (_rect.contains(child)) widget.onTapImage(_normalize(child));
      }
    }
  }

  void _onPointerCancel(PointerCancelEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.isEmpty) {
      _multi = false;
      setState(_resetSession);
    }
  }

  Offset _toChild(Offset screen) =>
      MatrixUtils.transformPoint(Matrix4.inverted(_controller.value), screen);

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(imageStoreProvider);
    _icons = ref.watch(placedIconsProvider(widget.image.id)).valueOrNull ?? const [];
    _styles = {
      for (final s in ref.watch(iconStylesProvider).valueOrNull ?? const <IconStyle>[]) s.id: s,
    };
    _settings = ref.watch(settingsProvider).valueOrNull;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        _rect = _imageRect(viewport);

        return Listener(
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: ClipRect(
            child: Stack(
              children: [
                InteractiveViewer(
                  transformationController: _controller,
                  minScale: 1,
                  maxScale: 8,
                  panEnabled: !_lockPan,
                  child: SizedBox.fromSize(
                    size: viewport,
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: _rect,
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
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Stack(
                      children: [
                        for (final icon in _icons)
                          if (_styles[icon.styleId] case final style?) _buildIcon(icon, style),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon(PlacedIcon icon, IconStyle style) {
    final screen = _draggingId == icon.id ? _dragScreenPos : _iconCenter(icon);
    final height = iconHeightFor(style, _settings);
    final selected = widget.movingIconId == icon.id;
    final size = measureSticker(style.type, style.content, height);
    // Selection ring adds 2.5 border + 3 gap on each side.
    final extra = selected ? 5.5 : 0.0;

    return Positioned(
      left: screen.dx - size.width / 2 - extra,
      top: screen.dy - size.height / 2 - extra,
      child: IconSticker.style(style, height: height, selected: selected),
    );
  }
}
