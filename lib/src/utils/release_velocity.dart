import 'package:flutter/gestures.dart';

// The speed a drag is let go at, measured so that a slow frame does not
// read as a stopped finger. Internal.
//
// Flutter's `VelocityTracker` takes a gap of more than 40 ms between two
// moves as the finger having stopped, and then reports no speed at all. A
// browser delivers pointer moves once per frame, so while frames take
// longer than that — Safari on a phone, under glass — every drag was let go
// "at rest": a flick dismissed nothing, and a back swipe let go short of
// the middle sprang back. This one measures the last stretch of the
// movement whatever the gaps in it, and calls the finger stopped only when
// it rested before it lifted.

/// How long a finger rests before lifting for its release to count as
/// still.
const _rested = Duration(milliseconds: 80);

/// How far back from the last move the release speed is measured.
const _window = Duration(milliseconds: 100);

/// How far back a move may be and still pair with the last one, when no
/// other move is inside [_window].
const _longestGap = Duration(milliseconds: 200);

/// A [VelocityTracker] that measures a release over slow frames; see the
/// comment at the top of this file. The recognizers below tell it when the
/// pointer lifted.
class ReleaseVelocityTracker extends VelocityTracker {
  /// Creates a tracker for a pointer of [kind].
  ReleaseVelocityTracker(super.kind) : super.withKind();

  final List<(Duration, Offset)> _samples = [];

  /// When the pointer lifted, if it has.
  Duration? releasedAt;

  @override
  void addPosition(Duration time, Offset position) {
    super.addPosition(time, position);
    _samples.add((time, position));
    if (_samples.length > 24) _samples.removeAt(0);
  }

  @override
  VelocityEstimate? getVelocityEstimate() {
    if (_samples.length < 2) return null;
    final (lastTime, lastPosition) = _samples.last;
    final released = releasedAt;
    if (released != null && released - lastTime > _rested) {
      return VelocityEstimate(
        pixelsPerSecond: Offset.zero,
        confidence: 1,
        duration: released - lastTime,
        offset: Offset.zero,
      );
    }
    var first = _samples.length - 2;
    if (lastTime - _samples[first].$1 > _longestGap) return null;
    while (first > 0 && lastTime - _samples[first - 1].$1 <= _window) {
      first--;
    }
    final (firstTime, firstPosition) = _samples[first];
    final duration = lastTime - firstTime;
    if (duration <= Duration.zero) return null;
    final offset = lastPosition - firstPosition;
    final seconds = duration.inMicroseconds / Duration.microsecondsPerSecond;
    return VelocityEstimate(
      pixelsPerSecond: offset / seconds,
      confidence: 1,
      duration: duration,
      offset: offset,
    );
  }
}

/// The [ReleaseVelocityTracker]s of one recognizer, told of each lift.
class _Trackers {
  final Map<int, ReleaseVelocityTracker> _byPointer = {};

  VelocityTracker build(PointerEvent event) =>
      _byPointer[event.pointer] = ReleaseVelocityTracker(event.kind);

  void before(PointerEvent event) {
    if (event is PointerUpEvent) {
      _byPointer[event.pointer]?.releasedAt = event.timeStamp;
    }
  }

  void after(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _byPointer.remove(event.pointer);
    }
  }
}

/// A [HorizontalDragGestureRecognizer] whose release is measured by a
/// [ReleaseVelocityTracker].
class ReleaseHorizontalDragGestureRecognizer
    extends HorizontalDragGestureRecognizer {
  /// Creates the recognizer.
  ReleaseHorizontalDragGestureRecognizer({
    super.debugOwner,
    super.supportedDevices,
    super.allowedButtonsFilter,
  }) {
    velocityTrackerBuilder = _trackers.build;
  }

  final _trackers = _Trackers();

  @override
  void handleEvent(PointerEvent event) {
    _trackers.before(event);
    super.handleEvent(event);
    _trackers.after(event);
  }
}

/// A [VerticalDragGestureRecognizer] whose release is measured by a
/// [ReleaseVelocityTracker].
class ReleaseVerticalDragGestureRecognizer
    extends VerticalDragGestureRecognizer {
  /// Creates the recognizer.
  ReleaseVerticalDragGestureRecognizer({
    super.debugOwner,
    super.supportedDevices,
    super.allowedButtonsFilter,
  }) {
    velocityTrackerBuilder = _trackers.build;
  }

  final _trackers = _Trackers();

  @override
  void handleEvent(PointerEvent event) {
    _trackers.before(event);
    super.handleEvent(event);
    _trackers.after(event);
  }
}

/// A [PanGestureRecognizer] whose release is measured by a
/// [ReleaseVelocityTracker].
class ReleasePanGestureRecognizer extends PanGestureRecognizer {
  /// Creates the recognizer.
  ReleasePanGestureRecognizer({
    super.debugOwner,
    super.supportedDevices,
    super.allowedButtonsFilter,
  }) {
    velocityTrackerBuilder = _trackers.build;
  }

  final _trackers = _Trackers();

  @override
  void handleEvent(PointerEvent event) {
    _trackers.before(event);
    super.handleEvent(event);
    _trackers.after(event);
  }
}
