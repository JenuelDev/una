import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/app_bar_layout.dart';
import 'package:una/src/components/app_bar_morph.dart';
import 'package:una/src/components/app_bar_surface.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/theme/components/app_bar.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/system_overlay_style.dart';

/// The bar across the top of a screen: a logo or back button, a title, and
/// actions.
///
/// ```dart
/// UnaAppBar(
///   title: const Text('Settings'),
///   actions: [
///     UnaIconButton.ghost(
///       tooltip: 'Notifications',
///       onPressed: _openNotifications,
///       icon: const PhosphorIcon(PhosphorIconsRegular.bell),
///     ),
///   ],
/// )
/// ```
///
/// **Zones.** With a [middle], the bar has three zones: [leading] and
/// [title] start aligned, [middle] centred in the bar, [actions] end
/// aligned. Without one, [title] takes the space between [leading] and
/// [actions] — or, with [centerTitle], sits in the centre of the bar the
/// way a pushed page's title does on iOS.
///
/// **The leading button.** A bar that is given no [leading] shows the one
/// its place calls for: a `UnaCloseButton` on a full-screen dialog, a
/// `UnaBackButton` on a page that can be popped, a menu button over a
/// `UnaScaffold` with a drawer. [automaticallyImplyLeading] turns that off.
/// Likewise a bar with no [actions] over a `UnaScaffold` with an end drawer
/// shows the button that opens it, unless [automaticallyImplyActions] is
/// false.
///
/// **Under the toolbar.** [bottom] is a second row inside the same surface
/// and above the hairline: a `UnaTabBar`, a search field, a row of filter
/// chips. It adds its own height.
///
/// **The surface.** What the bar stands on follows two settings, each the
/// theme's with the bar's own over it: whether it is Liquid Glass
/// ([liquidGlass]) and whether it is [translucent].
///
/// - una's own bar has bare buttons and a hairline under it, on the bar
///   colour: over the blurred page when translucent, opaque when not.
/// - A bar of Liquid Glass has its buttons on capsules of glass and no
///   hairline. Translucent and with a [title], it is frosted glass with a
///   straight lower edge; translucent with no title, only the buttons, and
///   a soft blur of the page once it scrolls under them. Not translucent,
///   it is the bar colour, opaque.
///
/// A translucent bar blurs whatever scrolls beneath it, which is the
/// reason to put it in a `UnaScaffold` rather than a `Column`. With
/// [UnaAppBarSurfaceBehavior.whenScrolled] the bar is bare while the page is
/// at its top and takes its surface once content scrolls under it. A
/// [surfaceBuilder] replaces all of it with the app's own background,
/// under the same title and buttons. A primary bar also styles the
/// system's status bar so that its icons read on the bar.
///
/// The content is centred and capped at the width of a `UnaPageContainer`'s
/// padding box, so on a wide screen the bar's ends sit one page margin
/// outside the page content below it.
class UnaAppBar extends StatelessWidget {
  /// Creates an app bar.
  const UnaAppBar({
    this.leading,
    this.automaticallyImplyLeading = true,
    this.title,
    this.centerTitle,
    this.middle,
    this.actions = const [],
    this.automaticallyImplyActions = true,
    this.bottom,
    this.height,
    this.padding,
    this.backgroundColor,
    this.showBorder = true,
    this.surfaceBehavior,
    this.systemOverlayStyle,
    this.maxWidth,
    this.gap,
    this.actionsGap,
    this.primary = true,
    this.liquidGlass,
    this.translucent,
    this.surfaceBuilder,
    super.key,
  });

  /// The widget at the start: a logo, a back button.
  final Widget? leading;

  /// Whether a bar without a [leading] shows the button its place calls
  /// for: close, back, or the scaffold's menu.
  final bool automaticallyImplyLeading;

  /// The widget after [leading]: a title, a search field, a person's name.
  ///
  /// It is announced as the page's heading — unless the bar has a [middle]:
  /// a bar that carries the app's navigation is not headed by what sits
  /// beside its logo.
  final Widget? title;

  /// Whether [title] is centred in the bar instead of following [leading].
  /// Defaults to the theme's, which is false. A [middle] has the centre
  /// first.
  final bool? centerTitle;

  /// A widget centred in the bar, usually a `UnaNavigationBar`.
  final Widget? middle;

  /// The widgets at the end, usually icon buttons.
  final List<Widget> actions;

  /// Whether a bar without [actions] over a scaffold with an end drawer
  /// shows the button that opens it.
  final bool automaticallyImplyActions;

  /// A row under the toolbar, inside the bar's surface: a `UnaTabBar`, a
  /// search field, filter chips. It takes the bar's width; give it its own
  /// margins.
  final Widget? bottom;

  /// The toolbar's height, not counting the safe area, [bottom] or the
  /// hairline under the bar. Defaults to the theme's.
  ///
  /// It is the height at the platform's own text size. With the text
  /// scaled up far enough that a line of the title no longer fits, the
  /// toolbar is as tall as that line; [heightOf] reports the result.
  final double? height;

  /// Padding around the toolbar's content. Defaults to the theme's page
  /// margin.
  final EdgeInsetsGeometry? padding;

  /// The bar's colour. Defaults to the theme's. A bar that is not
  /// [translucent] is filled with it at full opacity.
  final Color? backgroundColor;

  /// Whether a hairline is drawn under una's own bar. A bar of Liquid
  /// Glass has none.
  final bool showBorder;

  /// When the bar shows its surface. Defaults to the theme's, which is
  /// always.
  ///
  /// [UnaAppBarSurfaceBehavior.whenScrolled] needs a `UnaScaffold` above the
  /// bar: that is what tells it the page has scrolled.
  ///
  /// The soft scroll edge of a bar of Liquid Glass with no [title] does
  /// not ask the theme. It comes in as the page scrolls under the bar and
  /// is gone while the page is at its top, as on iOS: a picture the page
  /// starts with, under the bar, is shown as it is. A bar that says
  /// [UnaAppBarSurfaceBehavior.always] itself keeps its edge at rest. (Una's
  /// own `UnaSliverAppBar` with no title is bare at rest in the same way; a
  /// `UnaAppBar` keeps its panel.)
  final UnaAppBarSurfaceBehavior? surfaceBehavior;

  /// The style of the system's status bar over this bar. Defaults to
  /// transparent, with icons that read on the bar's fill. Only a [primary]
  /// bar sets one.
  final SystemUiOverlayStyle? systemOverlayStyle;

  /// The widest the bar's content box grows, its horizontal [padding]
  /// included, before it is centred. Defaults to the theme's: the page's
  /// width plus its margins, so the bar lines up with a `UnaPageContainer`.
  /// A screen whose columns are wider sets the bar to match them.
  final double? maxWidth;

  /// The gap between [leading], [title], [middle] and [actions].
  final double? gap;

  /// The gap between two [actions].
  final double? actionsGap;

  /// Whether the bar sits at the top of the screen and should extend under
  /// the status bar.
  final bool primary;

  /// Whether the bar is Liquid Glass: its buttons on capsules of glass
  /// and no hairline, over frosted glass, an opaque bar or — with no
  /// [title] — a soft blur of the page that scrolls under it (see
  /// [translucent]). Over `UnaAppBarTheme.liquidGlass`, which is over
  /// `UnaThemeData.liquidGlass`.
  ///
  /// [LiquidGlassMode.always] asks for the glass on every platform and form
  /// factor, and in a browser too (see `LiquidGlassTheme.webScrollEdge`
  /// for what the soft edge costs there). [LiquidGlassMode.never] keeps
  /// una's own bar.
  final LiquidGlassMode? liquidGlass;

  /// Whether the bar's surface is translucent. Over
  /// `UnaAppBarTheme.translucent`; with neither, a bar of Liquid Glass is and
  /// una's own bar is where the theme's bar colour is (the style's
  /// `barOpacity`).
  ///
  /// True is the page under the bar blurred and tinted with the bar's
  /// colour: a frosted bar. False is the bar's colour, opaque. On Liquid
  /// Glass a translucent bar with no [title] is not a panel at all: only
  /// its buttons, and the soft scroll edge.
  final bool? translucent;

  /// Builds what the bar stands on, instead of the bar's own surface: a
  /// gradient, a tint that comes in with the scroll, a picture. The bar
  /// lays its title and buttons out over it as it always does (on glass
  /// capsules where it is Liquid Glass), and draws no fill, hairline, blur
  /// or scroll edge of its own; a builder that returns null leaves the bar
  /// with nothing behind it, the page showing through as it is.
  ///
  /// The widget fills the bar's box, status bar included, and takes no
  /// touches. It is built again as its [UnaAppBarSurfaceState] changes: how
  /// far the page has scrolled under the bar, the bar's size, the height of
  /// the status bar in it.
  ///
  /// ```dart
  /// UnaAppBar(
  ///   title: const Text('Lofoten'),
  ///   surfaceBuilder: (context, state) => Opacity(
  ///     opacity: state.scrolledUnder,
  ///     child: const DecoratedBox(
  ///       decoration: BoxDecoration(
  ///         gradient: LinearGradient(
  ///           begin: Alignment.topCenter,
  ///           end: Alignment.bottomCenter,
  ///           colors: [Color(0x99000000), Color(0x00000000)],
  ///         ),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// The title and the bare buttons keep the theme's
  /// `UnaAppBarTheme.foregroundColor`: a bar on a dark picture is given a
  /// light one there. [surfaceBehavior] and [translucent] say nothing
  /// about such a bar.
  final UnaAppBarSurfaceBuilder? surfaceBuilder;

  /// Whether a bar at the top of the page is drawn with Liquid Glass in
  /// [context]: a `UnaAppBar` or a `UnaSliverAppBar` whose own mode is
  /// [liquidGlass], null for one that leaves it to its theme.
  ///
  /// A bar of Liquid Glass and una's own are laid out differently — the
  /// glass floats, in a shorter toolbar, on capsules — and a page that is
  /// laid out for both asks here which it has. The answer follows the
  /// theme's Liquid Glass mode, the platform, the form factor (a desktop's
  /// top bar is una's own) and the renderer (see
  /// `LiquidGlassTheme.webScrollEdge`), as the bar does.
  static bool usesLiquidGlass(
    BuildContext context, {
    LiquidGlassMode? liquidGlass,
  }) => appBarUsesLiquidGlass(
    context,
    liquidGlass ?? UnaTheme.of(context).appBarTheme.liquidGlass,
  );

  /// The height a [UnaAppBar] without a `bottom` takes in [context],
  /// including the status bar when [primary], at the text scale of
  /// [context].
  static double heightOf(BuildContext context, {bool primary = true}) {
    final theme = UnaTheme.of(context);
    final liquid = appBarUsesLiquidGlass(
      context,
      theme.appBarTheme.liquidGlass,
    );
    return appBarToolbarHeight(
          context,
          appBarStyleHeight(context, null, liquid: liquid),
        ) +
        appBarBottomInset(context, liquid: liquid) +
        // The hairline under the bar.
        1 +
        (primary ? appBarTopInset(context, liquid: liquid) : 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final bar = theme.appBarTheme;
    final material = appBarMaterial(context, liquidGlass ?? bar.liquidGlass);
    final liquid = material == AppBarMaterial.liquid;
    final toolbarHeight = appBarToolbarHeight(
      context,
      appBarStyleHeight(context, height, liquid: liquid),
    );
    final spec = appBarSurfaceSpec(
      context,
      material: material,
      titled: title != null || middle != null,
      custom: surfaceBuilder != null,
      translucent: translucent,
      backgroundColor: backgroundColor,
      showBorder: showBorder,
    );
    final topInset = primary ? appBarTopInset(context, liquid: liquid) : 0.0;
    final behavior = appBarSurfaceBehavior(context, spec, surfaceBehavior);

    final implied = leading == null && automaticallyImplyLeading
        ? impliedLeading(context)
        : null;
    var effectiveLeading = leading ?? implied;
    var effectiveActions = automaticallyImplyActions
        ? impliedActions(context, actions)
        : actions;
    // The parts before they go on capsules, for the bar's flight to the
    // next page's on Liquid Glass.
    final rawLeading = effectiveLeading;
    final rawActions = effectiveActions;
    if (liquid) {
      (effectiveLeading, effectiveActions) = liquidGlassBarSlots(
        context,
        leading: effectiveLeading,
        actions: effectiveActions,
        actionsGap: actionsGap,
        leadingIsButton: implied != null,
      );
    }
    final buttonVariant = appBarButtonVariant(material: material);
    final centered = centerTitle ?? bar.centerTitle ?? false;
    // On Liquid Glass the toolbar's capsules stay in place between two
    // pages and turn into the next page's, as iOS 26's do.
    final toolbar = liquid && middle == null
        ? BarMorph(
            height: toolbarHeight,
            leading: effectiveLeading,
            rawLeading: rawLeading,
            title: title,
            actions: effectiveActions,
            rawActions: rawActions,
            buttonVariant: buttonVariant,
            centerTitle: centered,
            padding: padding,
            maxWidth: maxWidth,
            gap: gap,
            actionsGap: actionsGap,
          )
        : AppBarToolbar(
            height: toolbarHeight,
            leading: effectiveLeading,
            buttonVariant: buttonVariant,
            title: title,
            middle: middle,
            actions: effectiveActions,
            centerTitle: centered,
            padding: padding,
            maxWidth: maxWidth,
            gap: gap,
            actionsGap: actionsGap,
          );
    final bottomInset = appBarBottomInset(context, liquid: liquid);
    final toolbarRow = bottomInset > 0
        ? Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: toolbar,
          )
        : toolbar;
    final content = bottom == null
        ? toolbarRow
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [toolbarRow, bottom!],
          );

    Widget surface(_PageScroll? scroll, double edgeBelow) => AppBarSurface(
      spec: spec,
      reserveHairline: showBorder,
      padding: EdgeInsets.only(top: topInset),
      visibility: behavior == UnaAppBarSurfaceBehavior.always
          ? null
          : scroll?.under,
      custom: switch ((surfaceBuilder, scroll)) {
        (final builder?, final scroll?) => AppBarCustomSurface(
          builder: builder,
          listenable: scroll.offset,
          stateOf: (size) => UnaAppBarSurfaceState(
            size: size,
            topInset: topInset,
            scrollOffset: scroll.offset.value,
          ),
        ),
        _ => null,
      },
      edgeBelow: edgeBelow,
      child: content,
    );

    // A bar that is always there, on a surface of una's own, hears nothing
    // of the page.
    final follows =
        behavior != UnaAppBarSurfaceBehavior.always || surfaceBuilder != null;
    Widget surfaceFor(double edgeBelow) => follows
        ? _ScrolledUnder(builder: (scroll) => surface(scroll, edgeBelow))
        : surface(null, edgeBelow);

    Widget result = Semantics(
      container: true,
      // The soft scroll edge reaches down under a scaffold's banner too,
      // which the scaffold says in the bar's constraints; so does the
      // app's own surface. Every bar of Liquid Glass is built in layout:
      // its toolbar is a `Hero`, and one in a page that was opened under
      // another, and so never laid out, has no box to fly to when that
      // page is swiped away.
      child: liquid || !spec.isPanel
          ? LayoutBuilder(
              builder: (context, constraints) =>
                  surfaceFor(ScaffoldBarConstraints.belowOf(constraints)),
            )
          : surfaceFor(0),
    );
    if (primary) {
      result = AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            systemOverlayStyle ??
            systemOverlayStyleFor(
              // A bar with no panel, or none yet, stands on the page.
              spec.isPanel && behavior == UnaAppBarSurfaceBehavior.always
                  ? surfaceBrightness(spec.color, theme.colorScheme.background)
                  : theme.brightness,
            ),
        child: result,
      );
    }
    return result;
  }
}

/// What a bar hears of the page under the nearest `UnaScaffold`.
class _PageScroll {
  _PageScroll(this.under, this.offset);

  /// Up to 1 while the page has scrolled away from its top, and back to 0
  /// when it returns.
  final Animation<double> under;

  /// How far the page has scrolled under the bar.
  final ValueListenable<double> offset;
}

/// Follows the page under the nearest `UnaScaffold` as it scrolls away from
/// its top and back.
///
/// The builder runs once: what it builds follows the animation at paint
/// time.
class _ScrolledUnder extends StatefulWidget {
  const _ScrolledUnder({required this.builder});

  final Widget Function(_PageScroll scroll) builder;

  @override
  State<_ScrolledUnder> createState() => _ScrolledUnderState();
}

class _ScrolledUnderState extends State<_ScrolledUnder>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  final _offset = ValueNotifier<double>(0);
  late final _scroll = _PageScroll(_controller, _offset);
  ScrollNotificationObserverState? _observer;
  double _target = 0;

  /// How far the page scrolls under the bar for its surface to come in
  /// all the way. Tied to the scroll, the surface rises with the page as
  /// iOS's scroll edge does; run on a timer as soon as anything was under
  /// it, a blur popped in over the page's first lines.
  static const _reach = UnaAppBarSurfaceState.scrolledUnderExtent;

  /// The largest step the surface takes with the scroll in one go; a jump
  /// further (a page restored mid-way, a programmatic scroll) is eased.
  static const _maxStep = .25;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final observer = ScrollNotificationObserver.maybeOf(context);
    if (identical(observer, _observer)) return;
    _observer?.removeListener(_onScroll);
    _observer = observer?..addListener(_onScroll);
  }

  void _onScroll(ScrollNotification notification) {
    // The page's own scroll view, not one nested inside it.
    if (notification is! ScrollUpdateNotification || notification.depth != 0) {
      return;
    }
    final metrics = notification.metrics;
    final under = switch (metrics.axisDirection) {
      AxisDirection.down => metrics.extentBefore,
      // A reversed list, a conversation: its start is at the bottom.
      AxisDirection.up => metrics.extentAfter,
      // A carousel in the page says nothing about what is under the bar.
      AxisDirection.left || AxisDirection.right => null,
    };
    if (under == null) return;
    _offset.value = math.max(under, 0);
    final target = (under / _reach).clamp(0.0, 1.0);
    if (target == _target) return;
    _target = target;
    if ((target - _controller.value).abs() <= _maxStep &&
        !_controller.isAnimating) {
      _controller.value = target;
      return;
    }
    final motion = Motion.of(context);
    _controller.animateTo(
      target,
      duration: motion.normal,
      curve: motion.standard,
    );
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    _controller.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_scroll);
}
