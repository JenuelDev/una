import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
// ignore: implementation_imports
import 'package:liquid_glass_widgets/src/engine/internal/transform_tracking_repaint_boundary_mixin.dart';
import 'package:una/src/utils/scroll_edge_profile.dart';

// The blur of a Liquid Glass bar's scroll edge on Impeller: the package's
// graduated blur, with una's own render object around its shader. Internal.
//
// It is graded as `liquid_glass_widgets`' `GlassScrollEdgeEffect` grades
// its `ProgressiveBlur`: strongest at the screen's edge, over the whole of
// the box, with a `falloff` of 2 (`ScrollEdgeProfile.softFalloff`). The
// shader (`progressive_blur.frag`, 1.21) takes the rectangle the gradient
// runs over as uniforms; here that is the box itself.
//
// Not the package's widget: it blurs across and then down, and since the
// strength changes down the edge the rows that are to be blurred less came
// up sharp, in thin streaks above a line of text. Here the passes run down
// first. Nor two blurs side by side, one flat and one graded, which was how
// an edge held at full strength down the bar was first drawn: where the two
// met a line showed across the bar, on one copy of the backdrop or two.

/// The asset the package ships its graduated blur in.
const _shaderAsset =
    'packages/liquid_glass_widgets/shaders/progressive_blur.frag';

/// The backdrop under its box blurred by [maxSigma] at the top of the box
/// and graded to sharp at its bottom (see `ScrollEdgeProfile.soft`) — or
/// from the bottom up, when [fromBottom].
///
/// Until the shader has loaded, and wherever it cannot (a test), it is the
/// package's own `ProgressiveBlur` over the box.
class ScrollEdgeBlur extends StatefulWidget {
  /// Creates the blur of a scroll edge.
  const ScrollEdgeBlur({
    required this.maxSigma,
    this.fromBottom = false,
    super.key,
  });

  /// The sigma of the blur at the screen's edge.
  final double maxSigma;

  /// Whether the screen's edge is at the bottom of the box.
  final bool fromBottom;

  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// Compiles the shader, so the first bar is drawn with it. Safe to call
  /// again; never throws.
  static Future<void> preload() => _loading ??= () async {
    try {
      _program = await ui.FragmentProgram.fromAsset(_shaderAsset);
    } on Object {
      // The package's own blur stands in.
    }
  }();

  @override
  State<ScrollEdgeBlur> createState() => _ScrollEdgeBlurState();
}

class _ScrollEdgeBlurState extends State<ScrollEdgeBlur> {
  // One per pass: across, then down.
  ui.FragmentShader? _across;
  ui.FragmentShader? _down;

  @override
  void initState() {
    super.initState();
    _makeShaders();
    if (_across == null) {
      ScrollEdgeBlur.preload().then((_) {
        if (mounted && ScrollEdgeBlur._program != null) {
          setState(_makeShaders);
        }
      });
    }
  }

  void _makeShaders() {
    final program = ScrollEdgeBlur._program;
    if (program == null || _across != null) return;
    _across = program.fragmentShader();
    _down = program.fragmentShader();
  }

  @override
  void dispose() {
    _across?.dispose();
    _down?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.maxSigma <= 0) return const SizedBox.expand();
    final across = _across;
    final down = _down;
    if (across == null ||
        down == null ||
        !ui.ImageFilter.isShaderFilterSupported) {
      return lg.ProgressiveBlur(
        maxSigma: widget.maxSigma,
        falloff: ScrollEdgeProfile.softFalloff,
        direction: widget.fromBottom
            ? lg.ProgressiveBlurDirection.bottomToTop
            : lg.ProgressiveBlurDirection.topToBottom,
      );
    }
    // The clip bounds what the filter writes: a backdrop filter otherwise
    // reaches to the nearest clip above it, and the shader holds its
    // strength outside its rectangle rather than stopping there.
    return ClipRect(
      child: _ScrollEdgeBlurLayer(
        across: across,
        down: down,
        maxSigma: widget.maxSigma,
        fromBottom: widget.fromBottom,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ScrollEdgeBlurLayer extends SingleChildRenderObjectWidget {
  const _ScrollEdgeBlurLayer({
    required this.across,
    required this.down,
    required this.maxSigma,
    required this.fromBottom,
    required this.devicePixelRatio,
  }) : super(child: const SizedBox.expand());

  final ui.FragmentShader across;
  final ui.FragmentShader down;
  final double maxSigma;
  final bool fromBottom;
  final double devicePixelRatio;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrollEdgeBlur(
        across: across,
        down: down,
        maxSigma: maxSigma,
        fromBottom: fromBottom,
        devicePixelRatio: devicePixelRatio,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScrollEdgeBlur renderObject,
  ) => renderObject.update(
    across: across,
    down: down,
    maxSigma: maxSigma,
    fromBottom: fromBottom,
    devicePixelRatio: devicePixelRatio,
  );
}

// As the package's own render object: the rectangle is resolved at paint,
// and the layer under it asks for a repaint when something above moved the
// box without painting it (a route transition, a bar scrolling away).
class _RenderScrollEdgeBlur extends RenderProxyBox
    with TransformTrackingRenderObjectMixin {
  _RenderScrollEdgeBlur({
    required ui.FragmentShader across,
    required ui.FragmentShader down,
    required double maxSigma,
    required bool fromBottom,
    required double devicePixelRatio,
  }) : _across = across,
       _down = down,
       _maxSigma = maxSigma,
       _fromBottom = fromBottom,
       _devicePixelRatio = devicePixelRatio;

  ui.FragmentShader _across;
  ui.FragmentShader _down;
  double _maxSigma;
  bool _fromBottom;
  double _devicePixelRatio;

  ui.ImageFilter? _filter;
  Offset? _filterOrigin;
  Size? _filterSize;

  void update({
    required ui.FragmentShader across,
    required ui.FragmentShader down,
    required double maxSigma,
    required bool fromBottom,
    required double devicePixelRatio,
  }) {
    if (identical(across, _across) &&
        identical(down, _down) &&
        maxSigma == _maxSigma &&
        fromBottom == _fromBottom &&
        devicePixelRatio == _devicePixelRatio) {
      return;
    }
    _across = across;
    _down = down;
    _maxSigma = maxSigma;
    _fromBottom = fromBottom;
    _devicePixelRatio = devicePixelRatio;
    _filter = null;
    markNeedsPaint();
  }

  final _blur = LayerHandle<BackdropFilterLayer>();

  @override
  void onTransformChanged() => markNeedsPaint();

  @override
  void dispose() {
    _blur.layer = null;
    _filter = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) {
      _blur.layer = null;
      super.paint(context, offset);
      return;
    }
    // Where the box is in the backdrop: what the shader's fragment
    // coordinate is measured in.
    final origin = localToGlobal(Offset.zero);
    var filter = _filter;
    if (filter == null || origin != _filterOrigin || size != _filterSize) {
      _configure(_across, 0, origin);
      _configure(_down, 1, origin);
      // Down first, then across. The strength changes down the edge, so
      // the pass that blurs down reaches into rows that are to be blurred
      // less; blurred across first (as the package orders its passes) those
      // rows came up sharp, in thin streaks above a line of text. Blurred
      // across last, each row is as soft sideways as it is meant to be.
      filter = _filter = ui.ImageFilter.compose(
        outer: ui.ImageFilter.shader(_across),
        inner: ui.ImageFilter.shader(_down),
      );
      _filterOrigin = origin;
      _filterSize = size;
    }
    final blur = (_blur.layer ??= BackdropFilterLayer())..filter = filter;
    context.pushLayer(blur, super.paint, offset);
  }

  /// The shader's uniforms after the texture's size, which the engine
  /// sets: the strongest sigma, how it is graded, the edge it is strongest
  /// at (0 top, 1 bottom), the pass's axis, and the rectangle the gradient
  /// runs over, in device pixels: the box.
  void _configure(ui.FragmentShader shader, double axis, Offset origin) {
    final ratio = _devicePixelRatio;
    shader
      ..setFloat(2, _maxSigma * ratio)
      ..setFloat(3, ScrollEdgeProfile.softFalloff)
      ..setFloat(4, _fromBottom ? 1 : 0)
      ..setFloat(5, axis)
      ..setFloat(6, origin.dx * ratio)
      ..setFloat(7, origin.dy * ratio)
      ..setFloat(8, size.width * ratio)
      ..setFloat(9, size.height * ratio);
  }
}
