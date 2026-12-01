import 'dart:math' as math;

// The shape of a bar's scroll edge along its length: how strong the blur
// is at each distance from the screen's edge. Internal.
//
// The edge is a blur and nothing else. The package's `GlassScrollEdgeEffect`
// lays a veil of the page colour over its blur, and una's did too at first:
// over a picture, or a page that is not the page colour, it was a white
// wash at the top of the screen. A bar that wants one builds it itself
// (`UnaAppBar.surfaceBuilder`).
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

  /// The blur at [distance] from the screen's edge, as a share of the
  /// strongest.
  double blurAt(double distance) {
    if (extent <= 0) return 0;
    final rest = (1 - distance / extent).clamp(0.0, 1.0);
    return math.pow(rest, softFalloff).toDouble();
  }

  /// The places along the edge, as shares of [extent], that describe it
  /// well: [samples] even steps down it.
  List<double> stops({int samples = 12}) {
    if (extent <= 0) return const [0, 1];
    return [for (var i = 0; i <= samples; i++) i / samples];
  }
}
