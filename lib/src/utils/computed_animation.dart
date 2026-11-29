import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A number worked out by a callback, as an animation to hand to a
/// transition: its [value] is the callback's answer, and it notifies its
/// listeners when the listenable it was given does (merge several with
/// [Listenable.merge]).
///
/// Its status is always [AnimationStatus.forward] and it never reports a
/// status change.
@internal
class ComputedAnimation extends Animation<double> {
  /// An animation of `compute`, notifying when `source` does.
  ComputedAnimation(this._source, this._compute);

  final Listenable _source;
  final double Function() _compute;

  @override
  double get value => _compute();

  @override
  AnimationStatus get status => AnimationStatus.forward;

  @override
  void addListener(VoidCallback listener) => _source.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _source.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) {}

  @override
  void removeStatusListener(AnimationStatusListener listener) {}
}
