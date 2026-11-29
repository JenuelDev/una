import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/utils/scroll_edge_profile.dart';

// The soft scroll edge of a Liquid Glass bar where the renderer has no
// shader image filters (every browser). Internal.
//
// The package's graduated blur is a shader image filter, which only
// Impeller has. Without one, a graduated blur built from backdrop filters
// showed bands. This draws it from a snapshot instead: the page under the
// bar is taken at a third of its resolution, and Skia's own blur draws it
// a few times over, a sigma twice the last each time, each copy faded in
// down the edge where the blur reaches it. The page shows sharp where the
// blur ends, and the page colour is laid over it all.
//
// A blur of our own in a fragment shader was tried first: nine taps a side
// over a third-resolution image, spread 2.5 texels apart at the strongest,
// left the texels standing in stripes a texel wide, and taps close enough
// to hide them cost hundreds of reads a pixel.
//
// The snapshot is taken while the frame's scene is built, not while it is
// painted: by then everything under the bar has been painted this frame,
// whichever repaint boundaries were dirty. The page it is taken from is the
// one a `ScrollEdgeSource` marks — a `Scaffold` marks its body. A bar
// inside that page (a `SliverAppBar`) keeps itself out of the picture with
// a `ScrollEdgeExclusion`, or its own buttons would be blurred into its
// edge.
//
// Not for an edge inside the page it snapshots (a `SliverAppBar`'s): a
// snapshot taken while that page is halfway into the scene took its
// content out of the frames that followed, and an article vanished as its
// bar collapsed. That edge takes its snapshot after the frame and draws it
// in the next, asking for one more frame so that the page at rest is what
// it shows: a frame late, under a blur.

/// Texels of the snapshot per logical pixel. The edge is blurred by up to
/// a dozen points, so a third of the resolution loses nothing the eye can
/// see and makes the copy, and every blur of it, cheap.
const double _texScale = 1 / 3;

/// The blur a snapshot texel already has once it is drawn bilinearly at
/// the page's size: about half a texel, in logical pixels.
const double _texelSigma = .5 / _texScale;

/// The sigmas the snapshot is drawn at, the first as it is. Each is twice
/// the last: a blend of two Gaussians that far apart still reads as one.
const List<double> _levels = [_texelSigma, 3, 6, 12, 24, 48];

/// Where a [ScrollEdgeSource] registers itself for the edges around it.
class ScrollEdgeSourceHandle {
  _RenderScrollEdgeSource? _render;
}

/// Hands the [ScrollEdgeSourceHandle] of a page to the bars over it and in
/// it.
class ScrollEdgeSourceScope extends InheritedWidget {
  /// Hands [handle] to [child].
  const ScrollEdgeSourceScope({
    required this.handle,
    required super.child,
    super.key,
  });

  /// The page's handle.
  final ScrollEdgeSourceHandle handle;

  /// The handle above [context], if any.
  static ScrollEdgeSourceHandle? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ScrollEdgeSourceScope>()
      ?.handle;

  @override
  bool updateShouldNotify(ScrollEdgeSourceScope oldWidget) =>
      !identical(handle, oldWidget.handle);
}

/// The page a scroll edge takes its snapshot from: a layer of its own,
/// registered with [handle].
class ScrollEdgeSource extends SingleChildRenderObjectWidget {
  /// Marks [child] as the page under the bars.
  const ScrollEdgeSource({
    required this.handle,
    required super.child,
    super.key,
  });

  /// Where the page registers itself.
  final ScrollEdgeSourceHandle handle;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrollEdgeSource(handle);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderScrollEdgeSource).handle = handle;
  }
}

class _RenderScrollEdgeSource extends RenderProxyBox {
  _RenderScrollEdgeSource(this._handle);

  ScrollEdgeSourceHandle get handle => _handle;
  ScrollEdgeSourceHandle _handle;
  set handle(ScrollEdgeSourceHandle value) {
    if (identical(value, _handle)) return;
    if (identical(_handle._render, this)) _handle._render = null;
    _handle = value;
    if (attached) _handle._render = this;
  }

  // A layer of its own, so the page can be snapshot on its own. It also
  // keeps the page from repainting with the bars laid over it.
  @override
  bool get isRepaintBoundary => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _handle._render = this;
  }

  @override
  void detach() {
    if (identical(_handle._render, this)) _handle._render = null;
    super.detach();
  }

  /// [bounds] of the page, in its own coordinates, at [pixelRatio] texels
  /// per logical pixel; null before the page has a layer.
  ui.Image? snapshot(Rect bounds, double pixelRatio) {
    final layer = this.layer;
    if (layer is! OffsetLayer || !layer.attached) return null;
    return layer.toImageSync(bounds, pixelRatio: pixelRatio);
  }
}

/// Whether a scroll edge is taking its snapshot: the layers that must not
/// be in it (the edge itself, a bar inside the page) add nothing then.
bool _taking = false;

/// Keeps [child] out of the snapshot a scroll edge takes of the page it is
/// in, while [active]: a bar inside the page, whose own buttons and title
/// would otherwise be blurred into its edge.
class ScrollEdgeExclusion extends SingleChildRenderObjectWidget {
  /// Keeps [child] out of the edge's snapshot while [active].
  const ScrollEdgeExclusion({
    required this.active,
    required super.child,
    super.key,
  });

  /// Whether a shader edge may be taking snapshots of the page.
  final bool active;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrollEdgeExclusion(active);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderScrollEdgeExclusion).active = active;
  }
}

class _RenderScrollEdgeExclusion extends RenderProxyBox {
  _RenderScrollEdgeExclusion(this._active);

  bool get active => _active;
  bool _active;
  set active(bool value) {
    if (value == _active) return;
    _active = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _active;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_active) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final exclusion = (layer as _ExclusionLayer?) ?? _ExclusionLayer();
    layer = exclusion;
    context.pushLayer(exclusion, super.paint, offset);
  }
}

class _ExclusionLayer extends OffsetLayer {
  // Asked every frame, so that a snapshot never takes it from the last.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (_taking) return;
    super.addToScene(builder);
  }
}

/// The scroll edge drawn from a snapshot: the page under the box, blurred
/// by up to [maxSigma] at the screen's edge and faded into [color].
/// Without a page to take it from, the veil of [color] alone.
class SnapshotScrollEdge extends LeafRenderObjectWidget {
  /// Creates the edge.
  const SnapshotScrollEdge({
    required this.color,
    required this.maxSigma,
    required this.strength,
    required this.fromBottom,
    required this.fade,
    super.key,
  });

  /// The page colour the content fades into.
  final Color color;

  /// The sigma at the screen's edge, and down the bar, at full [strength].
  final double maxSigma;

  /// How much of the box, at its far end, the edge lets go over (see
  /// [ScrollEdgeProfile]).
  final double fade;

  /// How much of the edge shows, from 0 to 1: the blur's strength and the
  /// veil's opacity.
  final double strength;

  /// Whether the screen's edge is at the bottom of the box.
  final bool fromBottom;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSnapshotScrollEdge(
        handle: ScrollEdgeSourceScope.maybeOf(context),
        color: color,
        maxSigma: maxSigma,
        strength: strength,
        fromBottom: fromBottom,
        fade: fade,
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSnapshotScrollEdge)
      ..handle = ScrollEdgeSourceScope.maybeOf(context)
      ..color = color
      ..maxSigma = maxSigma
      ..strength = strength
      ..fromBottom = fromBottom
      ..fade = fade;
  }
}

class _RenderSnapshotScrollEdge extends RenderBox {
  _RenderSnapshotScrollEdge({
    required this.handle,
    required Color color,
    required double maxSigma,
    required double strength,
    required bool fromBottom,
    required double fade,
  }) : _color = color,
       _maxSigma = maxSigma,
       _strength = strength,
       _fromBottom = fromBottom,
       _fade = fade;

  ScrollEdgeSourceHandle? handle;

  Color get color => _color;
  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  double get maxSigma => _maxSigma;
  double _maxSigma;
  set maxSigma(double value) {
    if (value == _maxSigma) return;
    _maxSigma = value;
    markNeedsPaint();
  }

  double get strength => _strength;
  double _strength;
  set strength(double value) {
    if (value == _strength) return;
    _strength = value;
    markNeedsPaint();
  }

  bool get fromBottom => _fromBottom;
  bool _fromBottom;
  set fromBottom(bool value) {
    if (value == _fromBottom) return;
    _fromBottom = value;
    markNeedsPaint();
  }

  double get fade => _fade;
  double _fade;
  set fade(double value) {
    if (value == _fade) return;
    _fade = value;
    markNeedsPaint();
  }

  final _layer = LayerHandle<_ScrollEdgeLayer>();

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  // A layer every frame the edge shows: it is what takes the snapshot.
  @override
  bool get alwaysNeedsCompositing => true;

  /// Whether this edge is inside the page it snapshots.
  bool _isInside(RenderObject source) {
    var node = parent;
    while (node != null) {
      if (identical(node, source)) return true;
      node = node.parent;
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_strength <= 0 || size.isEmpty) {
      _layer.layer = null;
      return;
    }
    final source = handle?._render;
    Rect? region;
    if (source != null && source.attached && attached) {
      region = MatrixUtils.transformRect(
        getTransformTo(source),
        Offset.zero & size,
      );
    }
    final layer = _layer.layer ??= _ScrollEdgeLayer();
    layer
      ..rect = offset & size
      ..source = source
      ..deferred = source != null && _isInside(source)
      ..region = region
      ..color = _color
      ..sigma = _maxSigma * _strength
      ..veilAlpha = _strength
      ..fade = _fade
      ..fromBottom = _fromBottom;
    context.addLayer(layer);
  }
}

class _ScrollEdgeLayer extends Layer {
  Rect rect = Rect.zero;
  _RenderScrollEdgeSource? source;
  Rect? region;
  Color color = const Color(0x00000000);
  double sigma = 0;
  double veilAlpha = 0;
  double fade = 0;
  bool fromBottom = false;

  /// The edge's shape down [rect].
  ScrollEdgeProfile get _profile =>
      ScrollEdgeProfile(extent: rect.height, fade: fade);

  /// Whether the snapshot is taken after the frame rather than while the
  /// scene is built: the edge is inside the page it snapshots.
  bool deferred = false;

  ui.Image? _image;
  ui.Picture? _picture;

  /// A deferred edge's snapshot, taken after the last frame, for the next.
  ui.Image? _next;
  bool _snapshotScheduled = false;
  bool _followUp = false;

  void _snapshotAfterFrame() {
    if (_snapshotScheduled) return;
    _snapshotScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _snapshotScheduled = false;
      final source = this.source;
      final region = this.region;
      if (!attached ||
          source == null ||
          !source.attached ||
          region == null ||
          region.isEmpty) {
        return;
      }
      ui.Image? image;
      _taking = true;
      try {
        image = source.snapshot(region, _texScale);
      } finally {
        _taking = false;
      }
      if (image == null) return;
      _next?.dispose();
      _next = image;
      // One more frame to show it: the page may have moved in the frame
      // just drawn. Not after a frame that was only that, or it would
      // never stop.
      if (_followUp) {
        _followUp = false;
      } else {
        _followUp = true;
        SchedulerBinding.instance.scheduleFrame();
      }
    });
  }

  // Drawn anew every frame: the page under it may have moved without the
  // edge being painted again.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (_taking) return;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final source = this.source;
    final region = this.region;
    ui.Image? image;
    final ready =
        source != null &&
        source.attached &&
        region != null &&
        !region.isEmpty &&
        sigma > 0;
    if (ready && deferred) {
      // Last frame's snapshot, or the one shown until a newer is taken.
      image = _next ?? _image;
      _next = null;
      _snapshotAfterFrame();
    } else if (ready) {
      _taking = true;
      try {
        image = source.snapshot(region, _texScale);
      } finally {
        _taking = false;
      }
    }
    if (image != null) _drawBlurred(canvas, image);

    // The page colour over it.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _profile.veil(
          rect,
          color,
          opacity: veilAlpha,
          fromBottom: fromBottom,
        ),
    );

    final picture = recorder.endRecording();
    builder.addPicture(Offset.zero, picture);
    // Last frame's are no longer drawn — unless a deferred edge showed the
    // same snapshot again.
    _picture?.dispose();
    if (!identical(_image, image)) _image?.dispose();
    _picture = picture;
    _image = image;
  }

  /// [image], the page under [rect], blurred by [sigma] at the screen's
  /// edge and less towards the far end, over the page colour.
  ///
  /// Drawn once per level, from the sharpest: each copy is the page colour
  /// with the snapshot blurred over it, opaque, shown where the edge's
  /// blur has reached its level and faded in over the stretch from the
  /// level before. So between two levels the edge is a blend of the two,
  /// and every level is Skia's own Gaussian blur, which is smooth at any
  /// sigma. The whole fades out where the blur is lighter than the
  /// snapshot can show, and the page underneath, sharp, takes over.
  void _drawBlurred(Canvas canvas, ui.Image image) {
    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    // The snapshot holds the page's content, not the background it is
    // painted on: text on a plain page blurred to nothing would otherwise
    // stay sharp beneath.
    final background = Paint()..color = color.withValues(alpha: 1);
    final from = fromBottom ? rect.bottomCenter : rect.topCenter;
    final to = fromBottom ? rect.topCenter : rect.bottomCenter;

    // The blur at [d], from 0 at the screen's edge to 1 at the far end:
    // held down the bar, let go at its end.
    final profile = _profile;
    final extent = rect.height;
    double sigmaAt(double d) => sigma * profile.blurAt(d * extent);

    // Closely spaced where the blur changes: each level comes in over a
    // short stretch of the ease-out.
    final stops = profile.stops(samples: 24);
    Shader mask(double Function(double sigma) alphaOf) => ui.Gradient.linear(
      from,
      to,
      [
        for (final stop in stops)
          Color.from(
            alpha: alphaOf(sigmaAt(stop)).clamp(0.0, 1.0),
            red: 0,
            green: 0,
            blue: 0,
          ),
      ],
      stops,
    );

    Paint snapshotPaint(double blur) => Paint()
      // Bilinear: a paint's default, nearest, draws every texel as a block
      // three points square.
      ..filterQuality = FilterQuality.low
      ..imageFilter = blur == 0
          ? null
          : ui.ImageFilter.blur(
              sigmaX: blur,
              sigmaY: blur,
              // The page goes on past the snapshot's sides.
              tileMode: TileMode.clamp,
            );

    // The sharpest copy is the snapshot as it is, everywhere; each level
    // after it is faded in over the stretch from the level before.
    canvas
      ..saveLayer(rect, Paint())
      ..drawRect(rect, background)
      ..drawImageRect(image, src, rect, snapshotPaint(0));
    for (var i = 1; i < _levels.length && _levels[i - 1] < sigma; i++) {
      final level = _levels[i];
      final lower = math.log(_levels[i - 1]);
      final span = math.log(level) - lower;
      canvas
        ..saveLayer(rect, Paint())
        ..drawRect(rect, background)
        ..drawImageRect(
          image,
          src,
          rect,
          snapshotPaint(
            math.sqrt(level * level - _texelSigma * _texelSigma),
          ),
        )
        ..drawRect(
          rect,
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = mask((s) => s <= 0 ? 0 : (math.log(s) - lower) / span),
        )
        ..restore();
    }
    // Where the blur is lighter than about a texel and a half the snapshot
    // cannot show it: the sharp page underneath shows instead.
    canvas
      ..drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = mask((s) {
            final t = ((s - _texelSigma) / (1.8 * _texelSigma)).clamp(
              0.0,
              1.0,
            );
            return t * t * (3 - 2 * t);
          }),
      )
      ..restore();
  }

  @override
  void dispose() {
    _picture?.dispose();
    _image?.dispose();
    _next?.dispose();
    _next = null;
    _picture = null;
    _image = null;
    super.dispose();
  }
}
