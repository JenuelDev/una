import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

// The shape of a bar's scroll edge along its length: how strong the blur
// and how dense the veil of page colour are at each distance from the
// screen's edge. Internal.
//
// One class for both ways the edge is drawn: the package's graduated blur
// on Impeller and the snapshot in a browser.
//
// Liquid Glass's edge is *soft*: strongest at the screen's edge and graded
// over the whole of its length, as iOS 26's soft scroll edge and
// `liquid_glass_widgets`' `GlassScrollEdgeEffect` are. Most of it is spent
// under the status bar; behind the toolbar there is a little left, and it
// is gone a few points below the bar. The page shows through the bar,
// which is the look: the buttons stand on capsules of glass, not on the
// edge. (The edge held at first, at full blur behind the whole toolbar; it
// read as a slab over the page, not as Liquid Glass.)

/// The profile of a scroll edge [extent] long.
class ScrollEdgeProfile {
  /// The profile of Liquid Glass's soft edge: graded over the whole of
  /// [extent], strongest at the screen's edge.
  const ScrollEdgeProfile.soft({required this.extent});

  /// How long the edge is, from the screen's edge.
  final double extent;

  /// How the edge's blur is graded: the remaining share of the edge,
  /// squared. The package's `GlassScrollEdgeEffect` gives its graduated
  /// blur the same `falloff`, so the page stays sharp until it is well
  /// inside the bar.
  static const softFalloff = 2.0;

  /// The edge's veil: the page colour's opacity at each share of the
  /// edge, the package's own curve for `GlassScrollEdgeStyle.soft`
  /// (`_kFadeCurves`). Opaque at the screen's edge, a third left at the
  /// middle, and a long faint tail that ends before the edge does, so
  /// there is no seam where it stops.
  static const _softStops = <double>[0, .15, .45, .75, .92, 1];
  static const _softVeil = <double>[1, .7, .3, .04, 0, 0];

  /// The blur at [distance] from the screen's edge, as a share of the
  /// strongest.
  double blurAt(double distance) {
    if (extent <= 0) return 0;
    final rest = (1 - distance / extent).clamp(0.0, 1.0);
    return math.pow(rest, softFalloff).toDouble();
  }

  /// The veil's opacity at [distance] from the screen's edge: densest at
  /// the edge and eased out, with no knee where it ends.
  double veilAt(double distance) {
    if (extent <= 0) return 0;
    final at = (distance / extent).clamp(0.0, 1.0);
    for (var i = 1; i < _softStops.length; i++) {
      if (at > _softStops[i]) continue;
      final t = (at - _softStops[i - 1]) / (_softStops[i] - _softStops[i - 1]);
      return _softVeil[i - 1] + (_softVeil[i] - _softVeil[i - 1]) * t;
    }
    return 0;
  }

  /// The places along the edge, as shares of [extent], that describe it
  /// well: [samples] steps down it and the corners of its veil.
  List<double> stops({int samples = 12}) {
    if (extent <= 0) return const [0, 1];
    return <double>{
      for (var i = 0; i <= samples; i++) i / samples,
      ..._softStops,
    }.toList()..sort();
  }

  /// The veil in [color] at [opacity], over [rect], whose top is the
  /// screen's edge — or its bottom, when [fromBottom].
  ui.Shader veil(
    ui.Rect rect,
    ui.Color color, {
    double opacity = 1,
    bool fromBottom = false,
  }) {
    final at = stops();
    final a = color.a * opacity;
    return ui.Gradient.linear(
      fromBottom ? rect.bottomCenter : rect.topCenter,
      fromBottom ? rect.topCenter : rect.bottomCenter,
      [
        for (final stop in at)
          color.withValues(alpha: a * veilAt(stop * extent)),
      ],
      at,
    );
  }
}

/// Paints a scroll edge's veil over the box it is given, whose top is the
/// screen's edge (its bottom, when [fromBottom]): the page [color] by the
/// edge's own profile.
class ScrollEdgeVeilPainter extends CustomPainter {
  /// Creates the painter of a veil.
  const ScrollEdgeVeilPainter({
    required this.color,
    this.opacity = 1,
    this.fromBottom = false,
  });

  /// The page colour the content fades into.
  final Color color;

  /// How much of the veil shows, from 0 to 1.
  final double opacity;

  /// Whether the screen's edge is at the bottom of the box.
  final bool fromBottom;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0 || size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ScrollEdgeProfile.soft(
          extent: size.height,
        ).veil(rect, color, opacity: opacity, fromBottom: fromBottom),
    );
  }

  @override
  bool shouldRepaint(ScrollEdgeVeilPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      oldDelegate.fromBottom != fromBottom;
}
