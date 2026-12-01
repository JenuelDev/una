import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// One frame of a spinner: how far into its animation it is, at the
/// variant's own pace, and how opaque it is (below 1 only while a spinner
/// held still by reduced motion breathes).
typedef SpinnerFrame = ({Duration time, double opacity});

/// The painter of a `UnaSpinner` variant other than the ring: one colour, a
/// square box, everything drawn from [frame] at paint time so the painter
/// follows its clock without being rebuilt.
///
/// The drawing is centred and scaled to the smaller side of the box. A
/// translucent colour is painted opaque inside one layer that carries the
/// alpha, so shapes that overlap (a dot over its trail, a drop over its
/// neck) are not blended twice.
abstract class SpinnerPainter extends CustomPainter {
  /// Creates a spinner painter.
  SpinnerPainter({required this.color, required this.frame, super.repaint});

  /// The colour everything is drawn in.
  final Color color;

  /// The frame to paint now.
  final SpinnerFrame Function() frame;

  /// One cycle of this variant: what a `UnaSpinner`'s `duration` replaces.
  Duration get cycle;

  /// The moment a spinner held still by reduced motion shows.
  Duration get restingTime;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2;
    if (radius <= 0) return;
    final (:time, :opacity) = frame();
    final alpha = color.a * opacity.clamp(0.0, 1.0);
    if (alpha <= 0) return;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);
    final layered = alpha < 1;
    if (layered) {
      canvas.saveLayer(
        Rect.fromCircle(center: Offset.zero, radius: radius + 1),
        Paint()..color = Color.fromRGBO(0, 0, 0, alpha),
      );
    }
    paintFrame(
      canvas,
      radius,
      time.inMicroseconds / Duration.microsecondsPerSecond,
      layered ? color.withValues(alpha: 1) : color,
    );
    if (layered) canvas.restore();
    canvas.restore();
  }

  /// Paints the spinner [seconds] into its animation, centred on the
  /// origin in a circle of [radius].
  @protected
  void paintFrame(Canvas canvas, double radius, double seconds, Color color);

  @override
  bool shouldRepaint(SpinnerPainter oldDelegate) =>
      oldDelegate.runtimeType != runtimeType ||
      oldDelegate.color != color ||
      oldDelegate.frame != frame;
}

/// una's own spinner: a ring of dots with a wave running round it.
///
/// Eight dots sit on a ring that drifts slowly the other way. Once per
/// [cycle] a swell runs round clockwise: a dot grows and brightens as it
/// nears, is largest as it passes — stretched a little along the ring, as
/// if by its speed — and settles back over the next few. Every change is
/// eased at both ends (a smootherstep up and another down), so the wave
/// flows round the ring rather than stepping from dot to dot; nothing is
/// switched on or off between frames.
class UnaSpinnerPainter extends SpinnerPainter {
  /// Creates the una painter.
  UnaSpinnerPainter({
    required super.color,
    required super.frame,
    super.repaint,
  });

  @override
  Duration get cycle => const Duration(milliseconds: 1200);

  @override
  Duration get restingTime => const Duration(milliseconds: 180);

  static const _dots = 8;

  /// The share of a lap a dot takes to rise ahead of the swell, and to
  /// settle behind it. Two dots' spacing to rise keeps a frame's change
  /// small enough to read as motion, not a blink.
  static const _rise = .25;
  static const _settle = .6;

  /// How fast the ring drifts against the swell, in laps per second.
  static const _drift = .08;

  /// Ken Perlin's smootherstep: 0 to 1 with no speed at either end.
  static double _ease(double x) {
    final t = x.clamp(0.0, 1.0);
    return t * t * t * (t * (t * 6 - 15) + 10);
  }

  /// How lit a dot is with the swell [behind] the share of a lap past it.
  static double _lit(double behind) {
    if (behind <= _settle) return _ease(1 - behind / _settle);
    final ahead = 1 - behind;
    if (ahead <= _rise) return _ease(1 - ahead / _rise);
    return 0;
  }

  @override
  void paintFrame(Canvas canvas, double radius, double seconds, Color color) {
    final lap = seconds / (cycle.inMicroseconds / 1e6);
    final swell = lap - lap.floorToDouble();
    final drift = -seconds * _drift * math.pi * 2;
    final orbit = radius * .6;
    final small = radius * .075;
    final large = radius * .175;
    final dot = Paint();
    for (var i = 0; i < _dots; i++) {
      final place = i / _dots;
      final behind = (swell - place) % 1;
      final lit = _lit(behind);
      final angle = place * math.pi * 2 + drift - math.pi / 2;
      final centre = Offset.fromDirection(angle, orbit);
      final r = small + (large - small) * lit;
      // Stretched along the ring by up to a quarter as it passes.
      final stretch = 1 + .25 * lit;
      dot.color = color.withValues(alpha: color.a * (.45 + .55 * lit));
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..rotate(angle + math.pi / 2)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 2 * r * stretch,
            height: 2 * r / math.sqrt(stretch),
          ),
          dot,
        )
        ..restore();
    }
  }
}
