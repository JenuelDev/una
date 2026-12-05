import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/barrier.dart';
import 'package:una/src/utils/platform.dart';
import 'package:una/src/utils/pointer_kinds.dart';
import 'package:una/src/utils/release_velocity.dart';
import 'package:una/src/utils/shadow.dart';
import 'package:una/src/utils/swipe_away.dart';

// The drawer of a `UnaScaffold`: the route it is shown in and the gestures that
// move it. Internal; `UnaScaffold` is the public face.

/// The widest a drawer grows, and the share of a narrow screen it takes.
const _maxDrawerWidth = 360.0;
const _drawerWidthFraction = .85;

/// The speed, in logical pixels per second, above which a release decides
/// the drawer's fate by its direction rather than by where it is.
const _flingSpeed = 365.0;

/// The width of a drawer on a screen [available] wide.
double drawerWidthFor(double available) =>
    math.min(available * _drawerWidthFraction, _maxDrawerWidth);

/// Whether a drawer let go at [progress], moving at [opening] logical pixels
/// per second in the direction that opens it, ends up open.
bool drawerSettlesOpen(double progress, double opening) =>
    opening.abs() >= _flingSpeed ? opening > 0 : progress > .5;

/// Whether drawers slide under [motion]. With reduced motion, or none, they
/// fade in place and are not dragged.
bool drawerSlides(Motion motion) => !motion.reduced && !motion.smooth.isInstant;

/// The colour of the scrim behind a drawer.
///
/// The dialog's barrier is as light as it is because the page behind it is
/// also blurred. A drawer follows a finger, and a full-screen blur on every
/// frame of that is not worth its cost, so the scrim is deeper instead, as
/// a dialog's is in a phone's browser ([unblurredBarrierColor]).
Color _drawerScrimColor(UnaThemeData? theme) {
  return unblurredBarrierColor(
    theme?.primaryDialogTheme.barrierColor ?? const Color(0x1a000000),
  );
}

/// How long a drawer at [progress] takes to shut, and on what curve.
///
/// Thrown shut at [velocity] (progress per second) it leaves in a straight
/// line at that speed; let go at rest it accelerates away over what is left
/// of [full].
(Duration, Curve) drawerExit(
  double progress,
  double velocity,
  Duration full,
  Motion motion,
) {
  if (velocity > 0) {
    final micros = (progress / velocity * Duration.microsecondsPerSecond)
        .clamp(60000, math.max(full.inMicroseconds, 60000))
        .round();
    return (Duration(microseconds: micros), Curves.linear);
  }
  return (
    Duration(microseconds: (full.inMicroseconds * progress).round()),
    motion.exit,
  );
}

/// A drawer as a modal route: a panel against the start or the end edge of
/// the navigator, over a scrim.
///
/// Being a route is what makes the system back gesture, Escape and a tap on
/// the scrim close it, keeps the focus inside it and hides the page behind
/// it from assistive technology.
///
/// The panel's place is always linear in the route's animation value, and
/// the *value* is driven by whatever moves the drawer: a spring when it is
/// opened, the finger while it is dragged, a spring carrying the finger's
/// speed when it is let go. Nothing jumps when one hands over to another.
class ScaffoldDrawerRoute extends PopupRoute<void> {
  /// Creates the route of one drawer.
  ScaffoldDrawerRoute({
    required this.content,
    required this.atEnd,
    required this.motion,
    required this.theme,
    required this.semanticLabel,
    this.barrierLabel,
    this.initialProgress = 0,
    this.initialVelocity = 0,
  });

  /// The drawer's content. A listenable, because the scaffold that owns the
  /// drawer may be rebuilt with another one while it is open.
  final ValueListenable<Widget?> content;

  /// Whether the panel sits against the end edge rather than the start.
  final bool atEnd;

  /// The motion tokens where the drawer was opened.
  final Motion motion;

  /// The theme of the scaffold, when it is not the navigator's own: a
  /// drawer opened from a re-themed subtree keeps that theme.
  final UnaThemeData? theme;

  /// What assistive technology calls the drawer.
  final String semanticLabel;

  /// How far open the drawer already is when the route takes over, and how
  /// fast it is moving, in progress per second: where an edge drag let go
  /// of it.
  final double initialProgress;

  /// See [initialProgress].
  final double initialVelocity;

  /// The panel's laid-out width, for turning a drag in pixels into
  /// progress.
  double panelWidth = _maxDrawerWidth;

  @override
  final String? barrierLabel;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => _drawerScrimColor(theme ?? _navigatorTheme);

  // Linear, like the panel: the scrim of a drawer that is being dragged
  // follows the finger too.
  @override
  Curve get barrierCurve => Curves.linear;

  UnaThemeData? get _navigatorTheme {
    final context = navigator?.context;
    return context == null ? null : UnaTheme.maybeOf(context, listen: false);
  }

  @override
  Duration get transitionDuration =>
      motion.reduced ? motion.fast : motion.smooth.settleDuration;

  // It leaves faster than it arrives.
  @override
  Duration get reverseTransitionDuration =>
      motion.reduced ? motion.fast : motion.normal;

  bool get _slides => drawerSlides(motion);

  @override
  TickerFuture didPush() {
    final future = super.didPush();
    if (!_slides) return future;
    // On the surface spring, from wherever a drag left it.
    final controller = this.controller!;
    final from = initialProgress.clamp(0.0, 1.0);
    controller
      ..value = from
      ..animateWith(
        motion.smooth.simulation(
          start: from,
          end: 1,
          velocity: initialVelocity,
        ),
      );
    return future;
  }

  /// The speed, in progress per second, the drawer is thrown shut with.
  double _closingVelocity = 0;

  @override
  bool didPop(void result) {
    final controller = this.controller!;
    final from = controller.value;
    final popped = super.didPop(result);
    if (!_slides || from <= 0) return popped;
    final (duration, curve) = drawerExit(
      from,
      _closingVelocity,
      reverseTransitionDuration,
      motion,
    );
    controller.animateBack(0, duration: duration, curve: curve);
    return popped;
  }

  /// Closes the drawer whether or not it is the topmost route.
  void close() {
    if (!isActive) return;
    if (isCurrent) {
      navigator!.pop();
    } else {
      navigator!.removeRoute(this);
    }
  }

  /// A drag of the open drawer began.
  void dragStart() {
    if (!isActive || !_slides) return;
    controller!.stop();
  }

  /// The drawer was dragged [closing] logical pixels towards its edge
  /// (negative: back out of it).
  void dragBy(double closing) {
    if (!isActive || !_slides) return;
    final controller = this.controller!;
    controller.value = (controller.value - closing / panelWidth).clamp(
      0.0,
      1.0,
    );
  }

  /// The drawer was let go at [closingVelocity] logical pixels per second
  /// towards its edge.
  void dragEnd(double closingVelocity) {
    if (!isActive || !_slides) return;
    final controller = this.controller!;
    final opening = -closingVelocity;
    if (drawerSettlesOpen(controller.value, opening)) {
      controller.animateWith(
        motion.smooth.simulation(
          start: controller.value,
          end: 1,
          velocity: opening / panelWidth,
        ),
      );
    } else {
      _closingVelocity = opening < 0 ? -opening / panelWidth : 0;
      close();
    }
  }

  /// A drag was cancelled: settle on whichever side is nearer.
  void dragCancel() => dragEnd(0);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    Widget page = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _DrawerPanel(
        content: content,
        atEnd: atEnd,
        onWidth: (width) => panelWidth = width,
      ),
    );
    if (theme case final theme?) page = UnaTheme(data: theme, child: page);
    return page;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Called on every tick. Both branches hold the same animation from one
    // tick to the next, so updating them is a comparison, and the movement
    // itself is paint.
    if (!_slides) return FadeTransition(opacity: animation, child: child);
    // The gestures listen around the slide: over the whole screen, the
    // scrim too, wherever the panel has got to. Its state is kept from one
    // tick to the next.
    return _DrawerGestures(
      route: this,
      child: _DrawerSlide(progress: animation, atEnd: atEnd, child: child),
    );
  }
}

/// The gestures that move an open drawer: a drag towards its edge with a
/// finger, a pen or a mouse, from anywhere on the screen — the panel or
/// the scrim beside it — and, on a Mac, two fingers on the trackpad.
///
/// A [Listener] around the whole route rather than a gesture detector on
/// the panel: anything in the drawer that drags sideways itself (a slider)
/// is deeper and is asked first, and a drag that starts on the scrim moves
/// the drawer as one on the panel does, while a tap there still closes it.
class _DrawerGestures extends StatefulWidget {
  const _DrawerGestures({required this.route, required this.child});

  final ScaffoldDrawerRoute route;
  final Widget child;

  @override
  State<_DrawerGestures> createState() => _DrawerGesturesState();
}

class _DrawerGesturesState extends State<_DrawerGestures> {
  SwipeAwayRecognizer? _recognizer;

  ScaffoldDrawerRoute get _route => widget.route;

  /// 1 when the drawer's edge is the right one, -1 the left.
  double get _towardsEdge =>
      _route.atEnd == (Directionality.of(context) == TextDirection.ltr)
      ? 1
      : -1;

  bool get _mac => isMacPlatform();

  SwipeAwayRecognizer get _drag => _recognizer ??=
      SwipeAwayRecognizer(
          towardsLeaving: () => _towardsEdge,
          // A click on a row of the drawer is not a drag of it.
          mouseSlop: kTouchSlop,
          debugOwner: this,
          supportedDevices: {
            ...touchPointerKinds,
            PointerDeviceKind.mouse,
            // Two fingers on a Mac's trackpad, in an app.
            PointerDeviceKind.trackpad,
          },
        )
        ..onStart = ((_) => _route.dragStart())
        ..onUpdate = ((details) =>
            _route.dragBy(_towardsEdge * (details.primaryDelta ?? 0)))
        ..onEnd = ((details) => _route.dragEnd(
          _towardsEdge * details.velocity.pixelsPerSecond.dx,
        ))
        ..onCancel = _route.dragCancel;

  // Two fingers on a Mac's trackpad, in a browser.
  late final _scrollSwipe = ScrollSwipe(
    direction: () => _towardsEdge,
    canStart: () => mounted && _route.isCurrent,
    onStart: () {
      _route.dragStart();
      return true;
    },
    onUpdate: _route.dragBy,
    onEnd: (peak, last) {
      if (!mounted) return;
      // Fingers that turned back leave it open; a flick shuts it; without
      // either, the middle decides.
      _route.dragEnd(
        last < 0
            ? -2 * _flingSpeed
            : peak >= _flingSpeed
            ? peak
            : 0,
      );
    },
  );

  @override
  void dispose() {
    _recognizer?.dispose();
    _scrollSwipe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (event) {
      if (_route.isCurrent) _drag.addPointer(event);
    },
    onPointerPanZoomStart: (event) {
      if (_mac && _route.isCurrent) _drag.addPointerPanZoom(event);
    },
    onPointerSignal: _scrollSwipe.handle,
    child: widget.child,
  );
}

/// The panel: the drawer's surface against its edge.
class _DrawerPanel extends StatelessWidget {
  /// Creates the panel of a drawer.
  const _DrawerPanel({
    required this.content,
    required this.atEnd,
    this.onWidth,
  });

  /// What the panel shows.
  final ValueListenable<Widget?> content;

  /// Whether the panel sits against the end edge rather than the start.
  final bool atEnd;

  /// Told the panel's width whenever it is laid out.
  final ValueChanged<double>? onWidth;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sheet = theme.sheetTheme;
    final direction = Directionality.of(context);
    // The physical side the panel is on.
    final onRight = atEnd == (direction == TextDirection.ltr);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = drawerWidthFor(constraints.maxWidth);
        onWidth?.call(width);
        final edge = BorderSide(color: theme.colorScheme.border);
        final media = MediaQuery.of(context);

        // Square, as a sheet from a side is: the sheet theme's radius is for
        // the sheets that come from the top and the bottom.
        Widget panel = DecoratedBox(
          decoration: BoxDecoration(
            color: sheet.backgroundColor ?? theme.colorScheme.background,
          ),
          // A hairline where the panel meets the page, drawn over the
          // content's last point.
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                left: onRight ? edge : BorderSide.none,
                right: onRight ? BorderSide.none : edge,
              ),
            ),
            // The content is inset from the screen's edge the panel is on,
            // and from nothing on the side that faces the page.
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  left: onRight ? 0 : media.padding.left,
                  right: onRight ? media.padding.right : 0,
                ),
              ),
              child: ValueListenableBuilder<Widget?>(
                valueListenable: content,
                builder: (context, content, _) =>
                    content ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
        final shadows =
            sheet.shadows ?? theme.primaryDialogTheme.shadows ?? const [];
        if (shadows.isNotEmpty) {
          panel = DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShadowDecoration.box(shadows: shadows),
            child: panel,
          );
        }

        return Align(
          alignment: onRight ? Alignment.centerRight : Alignment.centerLeft,
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            // All of it is the drawer: a tap on a gap in its content is
            // not a tap on the scrim behind it.
            child: MetaData(behavior: HitTestBehavior.opaque, child: panel),
          ),
        );
      },
    );
  }
}

/// What a drawer looks like while an edge drag is pulling it out: the scrim
/// and the panel, both following [progress].
///
/// It is shown in the navigator's overlay, not as a route. Pushing a route
/// cancels every pointer that is down, the dragging finger included, so the
/// route is only pushed once the finger has let go.
class DrawerDragPreview extends StatelessWidget {
  /// Creates the preview of a drawer being dragged open.
  const DrawerDragPreview({
    required this.progress,
    required this.content,
    required this.atEnd,
    required this.onWidth,
    this.theme,
    super.key,
  });

  /// How far open the drawer is, from 0 to 1.
  final Animation<double> progress;

  /// What the panel shows.
  final ValueListenable<Widget?> content;

  /// Whether the panel sits against the end edge rather than the start.
  final bool atEnd;

  /// Told the panel's width whenever it is laid out.
  final ValueChanged<double> onWidth;

  /// The scaffold's theme, when it is not the overlay's own.
  final UnaThemeData? theme;

  @override
  Widget build(BuildContext context) {
    final scrim = _drawerScrimColor(theme ?? UnaTheme.of(context));
    Widget preview = IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: progress,
            builder: (context, _) => ColoredBox(
              color: scrim.withValues(
                alpha: scrim.a * progress.value.clamp(0.0, 1.0),
              ),
            ),
          ),
          _DrawerSlide(
            progress: progress,
            atEnd: atEnd,
            child: _DrawerPanel(
              content: content,
              atEnd: atEnd,
              onWidth: onWidth,
            ),
          ),
        ],
      ),
    );
    if (theme case final theme?) {
      preview = UnaTheme(data: theme, child: preview);
    }
    return preview;
  }
}

/// Paints its child moved off its edge by what is left of [progress].
///
/// The child fills the screen; the panel inside it is against one edge and
/// [drawerWidthFor] wide, so it is fully hidden one panel-width out.
class _DrawerSlide extends SingleChildRenderObjectWidget {
  /// Creates a slide driven by [progress].
  const _DrawerSlide({
    required this.progress,
    required this.atEnd,
    required super.child,
  });

  /// How far in the child is, from 0 (out of sight) to 1 (in place).
  final Animation<double> progress;

  /// Whether the child leaves towards the end edge rather than the start.
  final bool atEnd;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderDrawerSlide(
    progress: progress,
    atEnd: atEnd,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDrawerSlide renderObject,
  ) {
    renderObject
      ..progress = progress
      ..atEnd = atEnd
      ..textDirection = Directionality.of(context);
  }
}

/// The render object of a [_DrawerSlide].
class _RenderDrawerSlide extends RenderProxyBox {
  /// Creates the render object of a [_DrawerSlide].
  _RenderDrawerSlide({
    required Animation<double> progress,
    required bool atEnd,
    required TextDirection textDirection,
  }) : _progress = progress,
       _atEnd = atEnd,
       _textDirection = textDirection;

  /// See [_DrawerSlide.progress].
  Animation<double> get progress => _progress;
  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) _progress.removeListener(markNeedsPaint);
    _progress = value;
    if (attached) _progress.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  /// See [_DrawerSlide.atEnd].
  bool get atEnd => _atEnd;
  bool _atEnd;
  set atEnd(bool value) {
    if (value == _atEnd) return;
    _atEnd = value;
    markNeedsPaint();
  }

  /// The direction that says which edge is the end.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsPaint);
    super.detach();
  }

  Offset get _shift {
    final hidden = 1 - _progress.value.clamp(0.0, 1.0);
    if (hidden == 0) return Offset.zero;
    final onRight = _atEnd == (_textDirection == TextDirection.ltr);
    // The panel's own width, so a dragged panel stays under the finger.
    final travel = drawerWidthFor(size.width) * hidden;
    return Offset(onRight ? travel : -travel, 0);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    context.paintChild(child, offset + _shift);
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final shift = _shift;
    transform.translateByDouble(shift.dx, shift.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return result.addWithPaintOffset(
      offset: _shift,
      position: position,
      hitTest: (result, transformed) =>
          super.hitTestChildren(result, position: transformed),
    );
  }
}

/// A strip along one edge of a scaffold that opens its drawer when a finger
/// drags inwards from it.
class DrawerEdgeDragArea extends StatelessWidget {
  /// Creates the strip.
  const DrawerEdgeDragArea({
    required this.onUpdate,
    required this.onEnd,
    required this.onCancel,
    super.key,
  });

  /// The finger moved by this many logical pixels, positive rightwards.
  final ValueChanged<double> onUpdate;

  /// The finger let go at this many logical pixels per second, positive
  /// rightwards.
  final ValueChanged<double> onEnd;

  /// The drag was cancelled.
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      // The strip lies over the page; taps and vertical scrolls in it still
      // belong to what is under it.
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      gestures: {
        ReleaseHorizontalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              ReleaseHorizontalDragGestureRecognizer
            >(
              () => ReleaseHorizontalDragGestureRecognizer(
                debugOwner: this,
                // A finger or a pen drags a drawer out of its edge. A
                // mouse opens it with the button; once it is open, any
                // pointer drags it shut.
                supportedDevices: touchPointerKinds,
              ),
              (recognizer) => recognizer
                ..onUpdate = ((details) => onUpdate(details.primaryDelta!))
                ..onEnd = ((details) => onEnd(details.primaryVelocity!))
                ..onCancel = onCancel,
            ),
      },
    );
  }
}
