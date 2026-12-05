import 'dart:async';

import 'package:flutter/services.dart';

/// Single entry point for haptic feedback, so intensity is chosen in one place.
///
/// | method      | meaning                                        |
/// |-------------|------------------------------------------------|
/// | [tick]      | selection / toggle / page detent               |
/// | [tap]       | small completion (drop, reorder, saved)        |
/// | [confirm]   | action committed (place, move, delete)         |
/// | [error]     | something failed                               |
abstract final class Haptics {
  static final _clock = Stopwatch()..start();
  static int _lastMs = -1000;

  /// A [tick] is dropped when any haptic fired within this window, so bursts
  /// (fast page flings, a tap right before a page jump) do not buzz.
  static const _tickGapMs = 60;

  static void _stamp() => _lastMs = _clock.elapsedMilliseconds;

  static void tick() {
    if (_clock.elapsedMilliseconds - _lastMs < _tickGapMs) return;
    _stamp();
    unawaited(HapticFeedback.selectionClick());
  }

  static void tap() {
    _stamp();
    unawaited(HapticFeedback.lightImpact());
  }

  static void confirm() {
    _stamp();
    unawaited(HapticFeedback.mediumImpact());
  }

  static void error() {
    _stamp();
    unawaited(HapticFeedback.heavyImpact());
  }
}
