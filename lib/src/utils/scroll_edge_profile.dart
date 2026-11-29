import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

// The shape of a bar's scroll edge along its length: how strong the blur
// and how dense the veil of page colour are at each distance from the
// screen's edge. Internal.
//
// One class for every way an edge is drawn — the package's graduated blur
// on Impeller, the snapshot in a browser, the gradient alone under a
// transparent bar — in two shapes.
//
// Liquid Glass's edge is *soft* ([ScrollEdgeProfile.soft]): strongest at
// the screen's edge and graded over the whole of its length, as iOS 26's
// soft scroll edge and `liquid_glass_widgets`' `GlassScrollEdgeEffect`
// are. Most of it is spent under the status bar; behind the toolbar there
// is a little left, and it is gone a few points below the bar. The page
// shows through the bar, which is the look: the buttons stand on capsules
// of glass, not on the edge.
//
// A transparent bar that is not glass has no blur and no capsules, only
// the veil for its title to stand on, so its edge *holds*: at strength
// down the bar and let go over [ScrollEdgeProfile.fade] at its end. (The
// glass edge held too at first, at full blur behind the whole toolbar; it
// read as a slab over the page, not as Liquid Glass.)

/// The profile of a scroll edge [extent] long.
class ScrollEdgeProfile {
  /// The profile of an edge that holds: [extent] long, from the screen's
  /// edge to where it ends, of which the last [fade] is the ease-out.
  const ScrollEdgeProfile({
    required this.extent,
    required double fade,
    this.density = 1,
  }) : fade = fade > extent ? extent : fade,
       isSoft = false;

  /// The profile of Liquid Glass's soft edge: graded over the whole of
  /// [extent], strongest at the screen's edge.
  const ScrollEdgeProfile.soft({required this.extent, this.density = 1})
    : fade = extent,
      isSoft = true;

  /// Whether the edge is graded over its whole length rather than held.
  final bool isSoft;

  /// How dense the veil is, as a share of the veil that lies over a blur:
  /// above 1 for an edge with no blur, which has only its veil to set the
  /// title apart from the page under it. Never denser than opaque.
  final double density;

  /// How long the edge is, from the screen's edge.
  final double extent;

  /// How much of [extent], at its far end, the edge lets go over: all of
  /// it when the edge [isSoft].
  final double fade;

  /// How much of a bar's own box, at its lower edge, is part of the
  /// ease-out of an edge that holds.
  static const lead = 8.0;

  /// How fast an edge that holds lets go: its strength is the remaining
  /// share of the ease-out to this power.
  static const falloff = 3.0;

  /// How the soft edge's blur is graded: the remaining share of the edge,
  /// squared. The package's `GlassScrollEdgeEffect` gives its graduated
  /// blur the same `falloff`, so the page stays sharp until it is well
  /// inside the bar.
  static const softFalloff = 2.0;

  /// The soft edge's veil: the page colour's opacity at each share of the
  /// edge, the package's own curve for `GlassScrollEdgeStyle.soft`
  /// (`_kFadeCurves`). Opaque at the screen's edge, a third left at the
  /// middle, and a long faint tail that ends before the edge does, so
  /// there is no seam where it stops.
  static const _softStops = <double>[0, .15, .45, .75, .92, 1];
  static const _softVeil = <double>[1, .7, .3, .04, 0, 0];

  /// The veil's opacity at the screen's edge and where the ease-out
  /// starts, of an edge that holds.
  static const _veilEdge = .8;
  static const _veilHold = .55;

  /// How long the edge holds at full strength: not at all when it
  /// [isSoft].
  double get hold => extent - fade;

  /// The blur at [distance] from the screen's edge, as a share of the
  /// strongest.
  double blurAt(double distance) {
    if (extent <= 0) return 0;
    if (isSoft) {
      final rest = (1 - distance / extent).clamp(0.0, 1.0);
      return math.pow(rest, softFalloff).toDouble();
    }
    if (distance <= hold) return 1;
    if (fade <= 0 || distance >= extent) return 0;
    final rest = 1 - (distance - hold) / fade;
    return math.pow(rest, falloff).toDouble();
  }

  /// The veil's opacity at [distance] from the screen's edge: densest at
  /// the edge and eased out, with no knee where it ends.
  double veilAt(double distance) {
    if (extent <= 0) return 0;
    if (isSoft) {
      final at = (distance / extent).clamp(0.0, 1.0);
      for (var i = 1; i < _softStops.length; i++) {
        if (at > _softStops[i]) continue;
        final t =
            (at - _softStops[i - 1]) / (_softStops[i] - _softStops[i - 1]);
        final veil = _softVeil[i - 1] + (_softVeil[i] - _softVeil[i - 1]) * t;
        return math.min(veil * density, 1);
      }
      return 0;
    }
    final edge = math.min(_veilEdge * density, 1);
    final held = math.min(_veilHold * density, 1);
    if (distance <= hold) {
      if (hold <= 0) return held.toDouble();
      return edge + (held - edge) * (distance / hold);
    }
    if (fade <= 0 || distance >= extent) return 0;
    final rest = 1 - (distance - hold) / fade;
    // As the blur lets go, so the two are one edge.
    return (held * math.pow(rest, falloff)).toDouble();
  }

  /// The places along the edge, as shares of [extent], that describe it
  /// well: its two ends, where the hold ends, and [samples] steps down the
  /// ease-out — and, of a soft edge, the corners of its veil.
  List<double> stops({int samples = 12}) {
    if (extent <= 0) return const [0, 1];
    if (isSoft) {
      return <double>{
        for (var i = 0; i <= samples; i++) i / samples,
        ..._softStops,
      }.toList()..sort();
    }
    final from = hold / extent;
    return [
      if (from > 0) 0,
      for (var i = 0; i <= samples; i++) from + (1 - from) * i / samples,
    ];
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
/// edge's own profile — soft, or with a [fade], held — or a [gradient] of
/// the caller's.
///
/// It follows [visibility] at paint time: nothing is rebuilt while it runs.
class ScrollEdgeVeilPainter extends CustomPainter {
  /// Creates the painter of a veil.
  ScrollEdgeVeilPainter({
    required this.color,
    this.fade,
    this.opacity = 1,
    this.density = 1,
    this.visibility,
    this.gradient,
    this.fromBottom = false,
  }) : super(repaint: visibility);

  /// How dense the veil is (see [ScrollEdgeProfile.density]).
  final double density;

  /// The page colour the content fades into.
  final Color color;

  /// How much of the box, at its far end, the veil of an edge that holds
  /// eases out over; null is the soft edge, graded over the whole box.
  final double? fade;

  /// How much of the veil shows, from 0 to 1.
  final double opacity;

  /// How much of the veil shows, as an animation; null is all of it.
  final Animation<double>? visibility;

  /// A gradient to paint over the box in place of the veil's own.
  final Gradient? gradient;

  /// Whether the screen's edge is at the bottom of the box.
  final bool fromBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = opacity * (visibility?.value ?? 1).clamp(0.0, 1.0);
    if (shown <= 0 || size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader =
            // Scaled, not `withOpacity`, which replaces every stop's own
            // alpha: a gradient that fades to nothing came out solid.
            (shown >= 1 ? gradient : gradient?.scale(shown))?.createShader(
              rect,
            ) ??
            (switch (fade) {
              null => ScrollEdgeProfile.soft(
                extent: size.height,
                density: density,
              ),
              final fade => ScrollEdgeProfile(
                extent: size.height,
                fade: fade,
                density: density,
              ),
            }).veil(rect, color, opacity: shown, fromBottom: fromBottom),
    );
  }

  @override
  bool shouldRepaint(ScrollEdgeVeilPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.fade != fade ||
      oldDelegate.opacity != opacity ||
      oldDelegate.density != density ||
      oldDelegate.gradient != gradient ||
      oldDelegate.fromBottom != fromBottom ||
      !identical(oldDelegate.visibility, visibility);
}
