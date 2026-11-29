import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:una/src/utils/release_velocity.dart';

// What takes something away sideways under a finger: a page going back, a
// drawer going shut. Internal.

/// A drag that takes something away: sideways towards [towardsLeaving]
/// only, so a drag the other way is left to whatever else wants it, and
/// never started by a tap, even when nothing else is listening.
class SwipeAwayRecognizer extends ReleaseHorizontalDragGestureRecognizer {
  /// Creates the recognizer.
  SwipeAwayRecognizer({
    required this.towardsLeaving,
    this.mouseSlop,
    super.debugOwner,
    super.supportedDevices,
  }) {
    onlyAcceptDragOnThreshold = true;
    // Any movement at the release counts, not only a fling: below the
    // fling distance a recognizer reports no speed at all, and an
    // unhurried swipe let go short of the middle sprang back.
    minFlingDistance = 0;
    minFlingVelocity = 0;
  }

  /// 1 when leaving is towards the right, -1 towards the left.
  final double Function() towardsLeaving;

  /// How far a mouse moves before its drag is one; null is the platform's,
  /// a pixel, which a click on a row under the pointer rarely stays within.
  final double? mouseSlop;

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) {
    if (!super.hasSufficientGlobalDistanceToAccept(
      pointerDeviceKind,
      deviceTouchSlop,
    )) {
      return false;
    }
    final moved = globalDistanceMoved * towardsLeaving();
    final slop = pointerDeviceKind == PointerDeviceKind.mouse
        ? mouseSlop ?? 0
        : 0;
    return moved > slop;
  }
}

/// Two fingers on a Mac's trackpad, in a browser: scroll events, with no
/// touch-down and no lift. A swipe starts once the scroll is clearly
/// sideways towards [direction], follows it, and is let go when the
/// scrolling stops — the momentum the system adds after the fingers lift
/// carries it on, as a flick would.
///
/// Every event that is part of it is registered with the
/// `PointerSignalResolver`, the ones before it starts too, so the browser
/// does not take the same scroll as a step back through its history.
class ScrollSwipe {
  /// Creates the swipe; hand it the pointer signals with [handle].
  ScrollSwipe({
    required this.direction,
    required this.canStart,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
  });

  /// 1 when the swipe goes to the right, -1 to the left.
  final double Function() direction;

  /// Whether a swipe may start now.
  final bool Function() canStart;

  /// The swipe starts; false refuses it.
  final bool Function() onStart;

  /// The fingers moved by this many logical pixels along [direction].
  final void Function(double delta) onUpdate;

  /// The scrolling stopped, momentum and all: the fastest the fingers went
  /// along [direction] and how fast the last event was, in logical pixels
  /// per second. A last speed below zero is fingers that turned back.
  final void Function(double peak, double last) onEnd;

  /// How long after the last event the swipe counts as let go.
  static const _idle = Duration(milliseconds: 120);

  Timer? _timer;
  bool _swiping = false;
  double _pending = 0;
  double _peak = 0;
  double _recent = 0;
  Duration? _last;

  /// Whether a swipe is under way.
  bool get isSwiping => _swiping;

  /// Takes [event] if it is a trackpad's scroll and part of a swipe.
  void handle(PointerSignalEvent event) {
    if (event is! PointerScrollEvent ||
        event.kind != PointerDeviceKind.trackpad ||
        defaultTargetPlatform != TargetPlatform.macOS) {
      return;
    }
    // A scroll to the start is the fingers moving towards the end.
    final along = -event.scrollDelta.dx * direction();
    final across = event.scrollDelta.dy.abs();
    if (!_swiping) {
      if (!canStart()) return;
      if (along <= 0 || along.abs() < across * 2) {
        _pending = 0;
        return;
      }
      _pending += along;
      // Claimed even before it starts.
      GestureBinding.instance.pointerSignalResolver.register(event, (_) {});
      if (_pending < kTouchSlop) return;
      _swiping = true;
      _peak = 0;
      _recent = 0;
      _last = null;
      if (!onStart()) {
        _swiping = false;
        return;
      }
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {});
    onUpdate(along);
    // The speed, from the gap since the last event.
    final last = _last;
    _last = event.timeStamp;
    if (last != null) {
      final seconds =
          (event.timeStamp - last).inMicroseconds /
          Duration.microsecondsPerSecond;
      if (seconds > 0) {
        final speed = along / seconds;
        _recent = speed;
        if (speed > _peak) _peak = speed;
      }
    }
    _timer?.cancel();
    _timer = Timer(_idle, _ended);
  }

  void _ended() {
    _timer = null;
    if (!_swiping) return;
    _swiping = false;
    _pending = 0;
    onEnd(_peak, _recent);
  }

  /// Stops listening; a swipe under way is not reported any further.
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _swiping = false;
  }
}
