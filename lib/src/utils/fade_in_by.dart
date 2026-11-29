import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A fade that is finished by [end] of the way: 0 at the start, 1 from
/// [end] on, linear between. An [end] of 0 or less is fully there at once.
@internal
class FadeInBy extends Animatable<double> {
  /// A fade that reaches 1 at [end].
  const FadeInBy(this.end);

  /// The fraction of the way by which the fade is complete.
  final double end;

  @override
  double transform(double t) => end <= 0 ? 1 : (t / end).clamp(0.0, 1.0);
}
