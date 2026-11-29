import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

// The shape of a bar's soft scroll edge along its length: how strong the
// blur and how dense the veil of page colour are at each distance from the
// screen's edge. Internal.
//
// One profile for every way the edge is drawn — the package's graduated
// blur on Impeller, the snapshot in a browser, the gradient alone under a
// transparent bar — so they are the same edge.
//
// The edge is in two parts. Over the bar itself it holds: the blur is at
// full strength behind the title, the buttons and whatever row is under
// them, however tall the bar. It lets go over [ScrollEdgeProfile.fade]
// points, a few at the bar's lower edge and the rest past it, so the page
// dissolves into the bar rather than meeting a line. A blur graded over the
// whole height instead was spent before it reached the toolbar: under the
// status bar it was strong, and behind the title, where the page has to be
// out of the way, there was next to none.

/// The profile of a scroll edge [extent] long, the last [fade] of it eased
/// out.
class ScrollEdgeProfile {
  /// The profile of an edge [extent] long, from the screen's edge to where
  /// it ends, of which the last [fade] is the ease-out.
  const ScrollEdgeProfile({
    required this.extent,
    required double fade,
    this.density = 1,
  }) : fade = fade > extent ? extent : fade;

  /// How dense the veil is, as a share of the veil that lies over a blur:
  /// above 1 for an edge with no blur, which has only its veil to set the
  /// title apart from the page under it. Never denser than opaque.
  final double density;

  /// How long the edge is, from the screen's edge.
  final double extent;

  /// How much of [extent], at its far end, the edge lets go over.
  final double fade;

  /// How much of a bar's own box, at its lower edge, is part of the
  /// ease-out: the blur starts to let go just above the bar's edge, so it is
  /// well on its way where the bar ends.
  static const lead = 8.0;

  /// How fast the edge lets go: its strength is the remaining share of the
  /// ease-out to this power. The package's graduated blur takes it as its
  /// `falloff`.
  ///
  /// Steep, on purpose. A bar that keeps its edge while the page is at
  /// rest — one with a row under its toolbar — has the page's first line a
  /// few points under it, and with a square the top of that line was out
  /// of focus: at 2 a third of the blur was left eight points below the
  /// bar, at 3 an eighth.
  static const falloff = 3.0;

  /// The veil's opacity at the screen's edge and where the ease-out starts.
  static const _veilEdge = .8;
  static const _veilHold = .55;

  /// How long the edge holds at full strength.
  double get hold => extent - fade;

  /// The blur at [distance] from the screen's edge, as a share of the
  /// strongest.
  double blurAt(double distance) {
    if (distance <= hold) return 1;
    if (fade <= 0 || distance >= extent) return 0;
    final rest = 1 - (distance - hold) / fade;
    return math.pow(rest, falloff).toDouble();
  }

  /// The veil's opacity at [distance] from the screen's edge: densest at
  /// the edge, lighter down the bar, and eased out with the blur, so the
  /// fade has no knee where it ends.
  double veilAt(double distance) {
    if (extent <= 0) return 0;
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
  /// ease-out.
  List<double> stops({int samples = 12}) {
    if (extent <= 0) return const [0, 1];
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
/// edge's own profile, or a [gradient] of the caller's.
///
/// It follows [visibility] at paint time: nothing is rebuilt while it runs.
class ScrollEdgeVeilPainter extends CustomPainter {
  /// Creates the painter of a veil.
  ScrollEdgeVeilPainter({
    required this.color,
    required this.fade,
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

  /// How much of the box, at its far end, the veil eases out over.
  final double fade;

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
            ScrollEdgeProfile(
              extent: size.height,
              fade: fade,
              density: density,
            ).veil(rect, color, opacity: shown, fromBottom: fromBottom),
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
