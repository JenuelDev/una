import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/app_bar_layout.dart';
import 'package:una/src/components/app_bar_morph.dart';
import 'package:una/src/components/app_bar_surface.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/theme/components/app_bar.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/backdrop.dart';
import 'package:una/src/utils/snapshot_scroll_edge.dart';
import 'package:una/src/utils/spring.dart';
import 'package:una/src/utils/system_overlay_style.dart';

/// An app bar that lives in a scroll view: it can scroll away with the
/// page, come back when the reader turns round, or carry a large title
/// that collapses into the toolbar.
///
/// Use it as the first sliver of the `CustomScrollView` that is a
/// `UnaScaffold`'s body, and give the scaffold no `appBar`:
///
/// ```dart
/// UnaScaffold(
///   body: CustomScrollView(
///     slivers: [
///       UnaSliverAppBar.large(title: const Text('Library')),
///       SliverList.builder(itemBuilder: _album),
///     ],
///   ),
/// )
/// ```
///
/// **The plain bar** looks like a `UnaAppBar`. [pinned], the default, keeps it
/// at the top; unpinned it scrolls away with the page, and with [floating]
/// it comes back as soon as the page is scrolled the other way, settling
/// fully in or out when the scrolling stops. With no [title] it is only
/// its buttons while the page is at its top — on capsules of Liquid Glass,
/// or on una's own bar as discs — and takes its surface as the page scrolls
/// under it (see [surfaceBehavior]).
///
/// **[UnaSliverAppBar.large]** sets the title large under the toolbar, at the
/// page margin, as it is on a top-level screen on iOS and Android. As the
/// page scrolls, the large title goes with it and dissolves as it passes
/// under the toolbar, and the same title comes in small. Until then the
/// bar is bare — only its buttons, over the page — and it takes its
/// surface (see `UnaAppBar`) as the small title comes in, on the same timer.
/// A `background` — a photograph, a gradient — fills the expanded area and
/// scrolls away with the page, behind the toolbar. With bouncing physics
/// the expanded area grows when the page is pulled down, the picture
/// stretching to fill it, and the title with it a little.
///
/// The bar follows the scroll at paint time: scrolling builds nothing and
/// lays out nothing in it. It is measured, so [bottom] can be any widget.
/// A primary bar covers the status bar itself and styles its icons.
///
/// Vertical, top-to-bottom scroll views only.
class UnaSliverAppBar extends StatefulWidget {
  /// Creates an app bar for a scroll view.
  const UnaSliverAppBar({
    this.leading,
    this.automaticallyImplyLeading = true,
    this.title,
    this.centerTitle,
    this.middle,
    this.actions = const [],
    this.automaticallyImplyActions = true,
    this.bottom,
    this.pinned = true,
    this.floating = false,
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
    this.overlapsContent = false,
    super.key,
  }) : _large = false,
       subtitle = null,
       largeTitleStyle = null,
       background = null,
       expandedHeight = null,
       stretch = false;

  /// Creates an app bar with a large title that collapses into the toolbar.
  const UnaSliverAppBar.large({
    required Widget this.title,
    this.subtitle,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.centerTitle,
    this.actions = const [],
    this.automaticallyImplyActions = true,
    this.bottom,
    this.background,
    this.expandedHeight,
    this.stretch = true,
    this.pinned = true,
    this.height,
    this.padding,
    this.backgroundColor,
    this.showBorder = true,
    this.systemOverlayStyle,
    this.maxWidth,
    this.gap,
    this.actionsGap,
    this.primary = true,
    this.liquidGlass,
    this.translucent,
    this.surfaceBuilder,
    this.largeTitleStyle,
    super.key,
  }) : _large = true,
       middle = null,
       floating = false,
       surfaceBehavior = null,
       overlapsContent = false;

  final bool _large;

  /// The widget at the start of the toolbar. See `UnaAppBar.leading`.
  final Widget? leading;

  /// Whether a bar without a [leading] shows the button its place calls
  /// for: close, back, or the scaffold's menu.
  final bool automaticallyImplyLeading;

  /// The title. In a large bar it is shown twice — large under the toolbar
  /// and small in it — so it should be a plain widget such as a `Text`.
  final Widget? title;

  /// A line under the large title, in the muted style. It is shown once,
  /// so a `Text` with a style of its own is how it is given another colour.
  final Widget? subtitle;

  /// The style of the large title, over the theme's
  /// `UnaAppBarTheme.largeTitleStyle`: a white title on a dark [background],
  /// say. The small title in the collapsed toolbar is the same [title]
  /// widget and keeps the bar's own style and colour, which is why the
  /// large one is not styled on the widget itself.
  final TextStyle? largeTitleStyle;

  /// Whether the small title is centred in the toolbar. Defaults to the
  /// theme's.
  final bool? centerTitle;

  /// A widget centred in the toolbar. See `UnaAppBar.middle`.
  final Widget? middle;

  /// The widgets at the end of the toolbar.
  final List<Widget> actions;

  /// Whether a bar without [actions] over a scaffold with an end drawer
  /// shows the button that opens it. See `UnaAppBar.automaticallyImplyActions`.
  final bool automaticallyImplyActions;

  /// A row at the bottom of the bar that stays when the bar collapses: a
  /// search field, a `UnaTabBar`, filter chips. Any height.
  final Widget? bottom;

  /// What fills the expanded area of a large bar, behind the toolbar and
  /// the titles: any widget — an image, a gradient, a map, a stack of
  /// them.
  ///
  /// It is shown as it is, and scrolls away with the page, under the
  /// toolbar, like the page's own first item. The bar adds nothing to it:
  /// titles that need a ground to be read on get one from the widget
  /// itself, a gradient over the picture's lower end.
  ///
  /// ```dart
  /// background: Stack(
  ///   fit: StackFit.expand,
  ///   children: [
  ///     Image.asset('assets/lake.jpg', fit: BoxFit.cover),
  ///     const DecoratedBox(
  ///       decoration: BoxDecoration(
  ///         gradient: LinearGradient(
  ///           begin: Alignment.topCenter,
  ///           end: Alignment.bottomCenter,
  ///           colors: [Color(0x00000000), Color(0x99000000)],
  ///           stops: [.5, 1],
  ///         ),
  ///       ),
  ///     ),
  ///   ],
  /// )
  /// ```
  final Widget? background;

  /// The height of the area under the toolbar of a large bar while it is
  /// fully expanded. Defaults to the theme's, and then to the height of the
  /// title and subtitle with the layout gaps above and below.
  final double? expandedHeight;

  /// Whether pulling the page down past its top grows the expanded area of
  /// a large bar. Only scroll physics that overscroll — bouncing ones — do.
  final bool stretch;

  /// Whether the toolbar (and [bottom]) stays at the top of the scroll view
  /// when the page is scrolled.
  final bool pinned;

  /// Whether an unpinned bar comes back as soon as the page is scrolled
  /// towards its start, wherever the page is.
  final bool floating;

  /// The toolbar's height. Defaults to the theme's.
  final double? height;

  /// Padding around the toolbar's content and the large title. Defaults to
  /// the theme's page margin.
  final EdgeInsetsGeometry? padding;

  /// The bar's colour. Defaults to the theme's. See
  /// `UnaAppBar.backgroundColor`.
  final Color? backgroundColor;

  /// Whether a hairline is drawn under una's own bar while it has its
  /// surface. A bar of Liquid Glass has none.
  final bool showBorder;

  /// When the plain bar shows its surface. Defaults to the theme's. See
  /// `UnaAppBar.surfaceBehavior`.
  ///
  /// A bar with no [title] (nor [middle]) does not ask the theme, on
  /// Liquid Glass or off it: it is only its buttons while the page is at
  /// its top — on una's own bar as discs, which they stay — and takes its
  /// surface as the page scrolls under it. A bar that says
  /// [UnaAppBarSurfaceBehavior.always] itself keeps its surface at rest, with
  /// bare buttons on it.
  ///
  /// A large bar does not ask: it is bare until its title is in the
  /// toolbar. The one exception is an opaque bar of Liquid Glass with no
  /// [background], which is filled from the start, expanded area and all.
  final UnaAppBarSurfaceBehavior? surfaceBehavior;

  /// The style of the system's status bar over this bar. See
  /// `UnaAppBar.systemOverlayStyle`.
  final SystemUiOverlayStyle? systemOverlayStyle;

  /// The widest the bar's content box grows, its horizontal [padding]
  /// included, before it is centred. Defaults to the theme's: the page's
  /// width plus its margins, so the bar lines up with a `UnaPageContainer`.
  /// A screen whose columns are wider sets the bar to match them.
  final double? maxWidth;

  /// The gap between the toolbar's parts.
  final double? gap;

  /// The gap between two [actions].
  final double? actionsGap;

  /// Whether the bar is at the top of the screen and should extend under
  /// the status bar.
  final bool primary;

  /// Whether the bar is Liquid Glass. See `UnaAppBar.liquidGlass`.
  final LiquidGlassMode? liquidGlass;

  /// Whether the bar's surface is translucent. See `UnaAppBar.translucent`.
  final bool? translucent;

  /// Builds what the collapsed bar stands on, instead of the bar's own
  /// surface. See `UnaAppBar.surfaceBuilder`.
  ///
  /// The widget fills the collapsed bar's box — status bar, toolbar and
  /// [bottom] — at the top of the scroll view, also while a large bar is
  /// expanded below it. Its `UnaAppBarSurfaceState` says how far the page
  /// has scrolled, how far it is pulled down past its top, how far a large
  /// bar has collapsed and how much of its small title shows.
  final UnaAppBarSurfaceBuilder? surfaceBuilder;

  /// Whether the plain bar is laid *over* the slivers after it rather than
  /// above them: it takes no room in the scroll view, and the page starts
  /// at the top of the screen, under the bar. For a page that opens with a
  /// picture or a map, which then shows behind the bar: through a
  /// translucent bar, blurred; as it is behind a bar with a
  /// [surfaceBuilder] or one that shows its surface only once the page
  /// has scrolled ([surfaceBehavior]), as the soft scroll edge of a bar of
  /// Liquid Glass with no title does.
  ///
  /// The page is left to keep its own first lines clear of the bar:
  /// `UnaAppBar.heightOf` is how tall the bar is.
  final bool overlapsContent;

  @override
  State<UnaSliverAppBar> createState() => _SliverAppBarState();
}

class _SliverAppBarState extends State<UnaSliverAppBar>
    with TickerProviderStateMixin {
  final _scroll = _BarScroll();

  // A bar with no expanded area takes its surface as the page scrolls
  // under it, with the scroll, as a `UnaAppBar` does: run on a timer as soon
  // as anything was under it, a surface popped in over the page's first
  // lines. A large bar takes its surface with its small title.
  late final _scrolledUnder = AnimationController(vsync: this);
  double? _underTarget;

  /// The largest step the surface takes with the scroll in one go (a jump
  /// further is eased): a `UnaAppBar`'s.
  static const _maxStep = .25;

  // The settle of a floating bar that the reader left half shown.
  late final _snap = SpringController(vsync: this, tolerance: .05);
  ScrollPosition? _position;

  // What an app's own surface is built from.
  late final Listenable _surfaceState = Listenable.merge([
    _scroll,
    _inlineTitle,
  ]);

  // A large bar's small title, in the toolbar: it comes in on a timer once
  // the large one is most of the way under the toolbar, and goes as it
  // comes back, as iOS's does, rather than with the scroll. The bar's
  // surface comes and goes with it.
  late final _inlineTitle = AnimationController(
    vsync: this,
    value: widget._large ? 0 : 1,
  );
  bool? _inlineShown;

  /// How long the small title takes to come in or go.
  static const _inlineDuration = Duration(milliseconds: 180);

  @override
  void initState() {
    super.initState();
    _snap.animation.addListener(_onSnapTick);
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    _followInlineTitle();
    final target = (_scroll.under / _BarScroll.underReach).clamp(0.0, 1.0);
    if (target == _underTarget) return;
    final first = _underTarget == null;
    _underTarget = target;
    // As it is laid out the first time there is nothing to fade from; and
    // a step the scroll takes is followed as it is.
    if (first ||
        ((target - _scrolledUnder.value).abs() <= _maxStep &&
            !_scrolledUnder.isAnimating)) {
      _scrolledUnder.value = target;
      return;
    }
    final motion = Motion.of(context);
    _scrolledUnder.animateTo(
      target,
      duration: motion.normal,
      curve: motion.standard,
    );
  }

  void _followInlineTitle() {
    final shown = !widget._large || _scroll.inlineTitle;
    if (shown == _inlineShown) return;
    final first = _inlineShown == null;
    _inlineShown = shown;
    final target = shown ? 1.0 : 0.0;
    // As it is laid out the first time there is nothing to come in from.
    if (first || Motion.of(context).normal == Duration.zero) {
      _inlineTitle.value = target;
      return;
    }
    _inlineTitle.animateTo(
      target,
      duration: _inlineDuration,
      curve: Curves.easeOut,
    );
  }

  @override
  void didUpdateWidget(UnaSliverAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget._large != widget._large) {
      _inlineShown = null;
      _followInlineTitle();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (identical(position, _position)) return;
    _position?.isScrollingNotifier.removeListener(_onScrollingChanged);
    _position = position;
    position?.isScrollingNotifier.addListener(_onScrollingChanged);
  }

  bool get _floats => widget.floating && !widget.pinned;

  void _onScrollingChanged() {
    final position = _position;
    if (position == null) return;
    if (widget._large && widget.pinned) {
      _settleLarge(position);
      return;
    }
    if (!_floats) return;
    if (position.isScrollingNotifier.value) {
      // The reader has it again.
      _snap.stop();
      return;
    }
    final hidden = _scroll.hidden;
    final full = _scroll.fullExtent;
    if (hidden <= 0 || hidden >= full) return;
    // Half shown: all the way in if most of it is, or if the page is too
    // near its top for the bar to be out; otherwise out.
    final show = hidden < full / 2 || position.pixels < full;
    final motion = Motion.of(context);
    _snap
      ..jumpTo(hidden)
      ..animateTo(show ? 0 : full, spring: motion.snappy);
  }

  /// A large bar does not rest half collapsed, with its subtitle peeking
  /// out between the toolbar and the page, as iOS's does not: when the page
  /// stops it goes the rest of the way, collapsed if most of it is and the
  /// page is long enough to let it, expanded otherwise.
  void _settleLarge(ScrollPosition position) {
    if (position.isScrollingNotifier.value) return;
    final collapse = _scroll.collapse;
    final expanded = _scroll.expandedExtent;
    if (expanded <= 0 || collapse <= 0 || collapse >= expanded) return;
    final rest = expanded - collapse;
    final canCollapse = position.maxScrollExtent >= position.pixels + rest;
    final target = collapse > expanded / 2 && canCollapse
        ? position.pixels + rest
        : position.pixels - collapse;
    final motion = Motion.of(context);
    if (motion.normal == Duration.zero) {
      position.jumpTo(target);
    } else {
      position.animateTo(
        target,
        duration: motion.normal,
        curve: motion.standard,
      );
    }
  }

  void _onSnapTick() {
    if (!_snap.isAnimating && _snap.value == _scroll.hidden) return;
    _scroll.requestHidden(_snap.value);
  }

  @override
  void dispose() {
    _position?.isScrollingNotifier.removeListener(_onScrollingChanged);
    _snap.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _scrolledUnder.dispose();
    _inlineTitle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final bar = theme.appBarTheme;
    final scheme = theme.colorScheme;
    final motion = Motion.of(context);
    final large = widget._large;
    final direction = Directionality.of(context);
    final material = appBarMaterial(
      context,
      widget.liquidGlass ?? bar.liquidGlass,
    );
    final liquid = material == AppBarMaterial.liquid;
    final background = large ? widget.background : null;
    final titled = widget.title != null || widget.middle != null;
    final spec = appBarSurfaceSpec(
      context,
      material: material,
      titled: titled,
      custom: widget.surfaceBuilder != null,
      translucent: widget.translucent,
      backgroundColor: widget.backgroundColor,
      showBorder: widget.showBorder,
    );
    final topInset = widget.primary
        ? appBarTopInset(context, liquid: liquid)
        : 0.0;
    // A large bar is bare — its buttons over the page, or the picture —
    // until its title is in the toolbar, and takes its surface with it.
    // Only an opaque bar of Liquid Glass is opaque from the start, large
    // title and all, unless a picture goes under it. A plain bar is asked,
    // as a `UnaAppBar` is — and una's own with no title, which is only its
    // buttons, is bare until the page scrolls under it, as the glass one
    // is clear: its panel over the page's first lines, or the picture the
    // page starts with, was a header with nothing in it.
    final always = large
        ? liquid && spec.isOpaque && background == null
        : appBarSurfaceBehavior(
                context,
                spec,
                widget.surfaceBehavior,
                bareAtRest: !titled && !liquid,
              ) ==
              UnaAppBarSurfaceBehavior.always;
    // Buttons that stand on the page at rest have a surface of their own,
    // and keep it once the bar's has come in: they do not change under the
    // finger.
    final bareButtons = !large && !titled && !liquid && !always && spec.isPanel;
    final visibility = always
        ? null
        : large
        ? _inlineTitle
        : _scrolledUnder;
    final title = widget.title;

    final implied = widget.leading == null && widget.automaticallyImplyLeading
        ? impliedLeading(context)
        : null;
    var leading = widget.leading ?? implied;
    var actions = widget.automaticallyImplyActions
        ? impliedActions(context, widget.actions)
        : widget.actions;
    // The parts before they go on capsules, for the bar's flight to the
    // next page's on Liquid Glass.
    final rawLeading = leading;
    final rawActions = actions;
    if (liquid) {
      (leading, actions) = liquidGlassBarSlots(
        context,
        leading: leading,
        actions: actions,
        actionsGap: widget.actionsGap,
        leadingIsButton: implied != null,
      );
    }
    final toolbarHeight = appBarToolbarHeight(
      context,
      appBarStyleHeight(context, widget.height, liquid: liquid),
    );
    final buttonVariant = appBarButtonVariant(
      material: material,
      overPage: widget.background != null || bareButtons,
    );
    // In a large bar the small title is there for assistive technology
    // all along, and for the eye once the large one has gone under.
    final smallTitle = large && title != null
        ? _InlineTitle(
            visibility: _inlineTitle,
            rises: !motion.reduced,
            child: title,
          )
        : title;
    final centered = widget.centerTitle ?? bar.centerTitle ?? false;
    // On Liquid Glass the toolbar's capsules stay in place between two
    // pages and turn into the next page's, as iOS 26's do.
    final toolbarRow = liquid && widget.middle == null
        ? BarMorph(
            height: toolbarHeight,
            leading: leading,
            rawLeading: rawLeading,
            title: smallTitle,
            actions: actions,
            rawActions: rawActions,
            buttonVariant: buttonVariant,
            centerTitle: centered,
            padding: widget.padding,
            maxWidth: widget.maxWidth,
            gap: widget.gap,
            actionsGap: widget.actionsGap,
          )
        : AppBarToolbar(
            // A floor, as in a `UnaAppBar`: a line of scaled text that needs
            // more room gets it.
            height: toolbarHeight,
            leading: leading,
            // Over a picture, or the page under a bar with no title, a
            // bare glyph would be lost: the buttons are discs, there and
            // once the bar has its surface.
            buttonVariant: buttonVariant,
            title: smallTitle,
            middle: widget.middle,
            actions: actions,
            centerTitle: centered,
            padding: widget.padding,
            maxWidth: widget.maxWidth,
            gap: widget.gap,
            actionsGap: widget.actionsGap,
          );
    final toolbar = Padding(
      padding: EdgeInsets.only(
        top: topInset,
        bottom: appBarBottomInset(context, liquid: liquid),
      ),
      child: toolbarRow,
    );

    Widget? expanded;
    var titleInset = 0.0;
    if (large) {
      final margin =
          (widget.padding ??
                  bar.padding ??
                  const EdgeInsets.symmetric(horizontal: 24))
              .resolve(direction);
      final gap = theme.layoutTheme.gapMd ?? 12;
      // More under the titles than over them, as under iOS's large title:
      // the toolbar is their own, what follows is the page's.
      final below = theme.layoutTheme.gapXl ?? 24;
      titleInset = direction == TextDirection.ltr ? margin.left : margin.right;
      final height = widget.expandedHeight ?? bar.expandedHeight;
      // Marked, so the bar knows where the titles are: they dissolve, and
      // the bar's surface and its small title come in, as the large one
      // goes under the toolbar.
      final titles = _TitleMark(
        part: _TitlePart.block,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The title is read once, from the toolbar, where it always is.
            _TitleMark(
              part: _TitlePart.line,
              child: ExcludeSemantics(
                child: DefaultTextStyle.merge(
                  style: (bar.largeTitleStyle ?? theme.textTheme.h3).merge(
                    widget.largeTitleStyle,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  child: title!,
                ),
              ),
            ),
            if (widget.subtitle case final subtitle?)
              Padding(
                padding: EdgeInsets.only(top: theme.layoutTheme.gapXs ?? 4),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.muted,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  child: subtitle,
                ),
              ),
          ],
        ),
      );
      final block = Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: widget.maxWidth ?? bar.maxWidth ?? double.infinity,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(margin.left, gap, margin.right, below),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: titles,
            ),
          ),
        ),
      );
      // As tall as it is asked to be, with the titles at its bottom start
      // corner, inside the page's margins.
      expanded = ConstrainedBox(
        constraints: BoxConstraints(minHeight: height ?? 0),
        child: Align(alignment: Alignment.bottomCenter, child: block),
      );
    }

    final edge = spec.kind == AppBarSurfaceKind.edge;
    final body = _SliverBarBody(
      scroll: _scroll,
      hairline: widget.showBorder ? 1 : 0,
      reduceMotion: motion.reduced,
      titleInset: titleInset,
      // A bar that is filled from the start has its large title on the
      // fill, not under it.
      panelBehind: always,
      children: [
        if (background != null)
          _BarPart(slot: _BarSlot.background, child: background),
        if (expanded != null)
          _BarPart(slot: _BarSlot.expanded, child: expanded),
        // What the bar stands on, over the picture and the titles, which
        // go under it.
        ...switch (spec.kind) {
          // As tall as the bar that shows, down to its lower edge.
          AppBarSurfaceKind.panel => [
            _BarPart(
              slot: _BarSlot.panel,
              child: _SliverBarPanel(
                scroll: _scroll,
                spec: spec,
                visibility: visibility,
              ),
            ),
          ],
          // On Liquid Glass with no title: the page under the collapsed
          // bar, blurred at the top of the screen and nothing more,
          // reaching its overhang below the bar. As tall as the
          // collapsed bar, not the whole box: stretched over that, only its
          // top showed once the bar had collapsed.
          AppBarSurfaceKind.edge => [
            _BarPart(
              slot: _BarSlot.edge,
              child: LiquidGlassScrollEdge(
                color: spec.color,
                visibility: visibility,
              ),
            ),
          ],
          // The app's own, in the collapsed bar's box.
          AppBarSurfaceKind.custom => [
            _BarPart(
              slot: _BarSlot.edge,
              child: AppBarCustomSurface(
                builder: widget.surfaceBuilder!,
                listenable: _surfaceState,
                stateOf: (size) => UnaAppBarSurfaceState(
                  size: size,
                  topInset: topInset,
                  scrollOffset: _scroll.offset,
                  overscroll: _scroll.overscroll,
                  collapse: _scroll.progress,
                  inlineTitle: _inlineTitle.value,
                ),
              ),
            ),
          ],
        },
        _BarPart(slot: _BarSlot.toolbar, child: toolbar),
        if (widget.bottom case final bottom?)
          _BarPart(slot: _BarSlot.bottom, child: bottom),
      ],
    );
    // The bar's box is always its full, expanded size; what shows of it is
    // cut at paint time.
    Widget result = ClipRect(
      clipper: _BarClipper(
        _scroll,
        overhang: edge ? LiquidGlassScrollEdge.defaultOverhang : 0,
      ),
      child: body,
    );

    if (widget.primary) {
      result = AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            widget.systemOverlayStyle ??
            systemOverlayStyleFor(
              // A bar with no panel, or none yet, stands on the page.
              spec.isPanel && always
                  ? surfaceBrightness(spec.color, scheme.background)
                  : theme.brightness,
            ),
        child: result,
      );
    }

    return _SliverBar(
      scroll: _scroll,
      pinned: widget.pinned,
      floating: _floats,
      overlaps: widget.overlapsContent,
      stretch: widget.stretch && !motion.reduced,
      tracksPast: background != null,
      tracksOffset: widget.surfaceBuilder != null,
      // A layer of its own: the viewport paints its slivers again on every
      // scroll frame, and without one the bar went with them, collapsed and
      // still or not. Its pieces repaint themselves when the bar moves.
      child: RepaintBoundary(
        // A scroll edge drawn from a snapshot takes its picture of the page
        // this bar is in: the bar itself, its buttons and title, stay out.
        child: ScrollEdgeExclusion(
          active: edge && !LiquidGlass.hasShaderFilters,
          child: Semantics(container: true, child: result),
        ),
      ),
    );
  }
}

/// Where a bar is in its travel, written by its sliver at layout and read
/// by the bar's pieces at paint.
class _BarScroll extends ChangeNotifier {
  /// How much of the expanded area has gone under the toolbar.
  double collapse = 0;

  /// How far the page is pulled down past its top.
  double stretch = 0;

  /// How far the whole bar has moved up off the top (unpinned bars).
  double away = 0;

  /// How much of a floating bar is out of sight.
  double hidden = 0;

  /// Whether the page has scrolled at all.
  bool scrolled = false;

  /// How far the page has scrolled on under a pinned bar since it
  /// collapsed, up to the height of what stays: a large bar's picture goes
  /// that much further, under the toolbar and away.
  double past = 0;

  /// How far the page has scrolled under the bar's place, up to
  /// [underReach]: past that nothing of the bar follows it, and a bar that
  /// is collapsed and pinned is not told that the page moved.
  double under = 0;

  /// How far the page scrolls under a bar with no expanded area for its
  /// surface to come in all the way: a `UnaAppBar`'s.
  static const underReach = UnaAppBarSurfaceState.scrolledUnderExtent;

  /// How far the page has scrolled, and how far it is pulled down past its
  /// top, for a bar with a surface of the app's own; 0 for any other,
  /// which is not told that the page moved once it has collapsed.
  double offset = 0;
  double overscroll = 0;

  /// The heights the bar measured: its expanded area, everything that
  /// stays when that is gone, and both together.
  double expandedExtent = 0;
  double pinnedExtent = 0;

  /// Whether the heights changed since the pieces were last told: what
  /// they paint depends on them as much as on the scroll.
  bool _measured = false;

  /// Where a large bar's title line starts and how tall it is, and where
  /// its titles (title and subtitle) end, in the expanded area; zero
  /// without them.
  double titleTop = 0;
  double titleLine = 0;
  double titlesBottom = 0;

  /// Records what the bar's layout measured.
  void measure({
    required double expanded,
    required double pinned,
    double titleTop = 0,
    double titleLine = 0,
    double titlesBottom = 0,
  }) {
    if (expanded == expandedExtent &&
        pinned == pinnedExtent &&
        titleTop == this.titleTop &&
        titleLine == this.titleLine &&
        titlesBottom == this.titlesBottom) {
      return;
    }
    expandedExtent = expanded;
    pinnedExtent = pinned;
    this.titleTop = titleTop;
    this.titleLine = titleLine;
    this.titlesBottom = titlesBottom;
    _measured = true;
  }

  /// From 0 to 1 as [collapse] goes from [from] to [to], which is never
  /// past the end of the collapse.
  double _ramp(double from, double to) {
    final end = math.min(to, expandedExtent);
    final start = math.min(from, end);
    if (end <= start) return collapse >= end ? 1 : 0;
    return ((collapse - start) / (end - start)).clamp(0.0, 1.0);
  }

  bool get _titled => titleLine > 0;

  double get fullExtent => expandedExtent + pinnedExtent;

  /// The height of the bar that shows.
  double get visibleExtent => fullExtent - collapse + stretch;

  /// A floating bar's settle asks for this much to be hidden.
  double? requestedHidden;

  /// How much of the title line is under the toolbar when it starts to
  /// dissolve, and when the small title takes over: iOS's figures (11 and
  /// 33 points of a 41-point line), as shares of the line.
  static const _dissolveFrom = 11 / 41;
  static const _inlineFrom = 33 / 41;

  /// The sigma of the blur of a large title that has dissolved.
  static const _titleSigma = 6.0;

  /// Whether the small title shows: once the large one is most of the way
  /// under the toolbar. A bar with no large title always shows it.
  bool get inlineTitle {
    if (expandedExtent <= 0) return true;
    if (_titled) {
      return collapse >=
          math.min(titleTop + titleLine * _inlineFrom, expandedExtent);
    }
    return collapse >= expandedExtent;
  }

  /// How much of the large titles shows: they dissolve in place as they
  /// go under the toolbar, and are gone once the last line is under it.
  double get titles {
    if (_titled) {
      return 1 - _ramp(titleTop + titleLine * _dissolveFrom, titlesBottom);
    }
    return (1 - (progress - .35) / .5).clamp(0.0, 1.0);
  }

  /// The sigma of the blur the large titles dissolve through.
  double get titleBlur => _titleSigma * (1 - titles);

  /// How far collapsed the expanded area is, from 0 to 1.
  double get progress =>
      expandedExtent <= 0 ? 1 : (collapse / expandedExtent).clamp(0.0, 1.0);

  void update({
    required double collapse,
    required double stretch,
    required double away,
    required double hidden,
    required bool scrolled,
    double under = 0,
    double past = 0,
    double offset = 0,
    double overscroll = 0,
  }) {
    if (!_measured &&
        offset == this.offset &&
        overscroll == this.overscroll &&
        under == this.under &&
        past == this.past &&
        collapse == this.collapse &&
        stretch == this.stretch &&
        away == this.away &&
        hidden == this.hidden &&
        scrolled == this.scrolled) {
      return;
    }
    _measured = false;
    this.collapse = collapse;
    this.stretch = stretch;
    this.away = away;
    this.hidden = hidden;
    this.scrolled = scrolled;
    this.under = under;
    this.past = past;
    this.offset = offset;
    this.overscroll = overscroll;
    notifyListeners();
  }

  VoidCallback? onRequest;

  void requestHidden(double value) {
    requestedHidden = value;
    onRequest?.call();
  }
}

/// Cuts the bar to the part of it that shows.
class _BarClipper extends CustomClipper<Rect> {
  _BarClipper(this.scroll, {this.overhang = 0}) : super(reclip: scroll);

  final _BarScroll scroll;

  /// How far below the bar its scroll edge reaches.
  final double overhang;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    0,
    0,
    size.width,
    math.max(scroll.visibleExtent, 0) + overhang,
  );

  @override
  Rect getApproximateClipRect(Size size) => Offset.zero & size;

  @override
  bool shouldReclip(_BarClipper oldClipper) =>
      !identical(oldClipper.scroll, scroll) || oldClipper.overhang != overhang;
}

/// The sliver: one box, always laid out at the bar's full height.
class _SliverBar extends SingleChildRenderObjectWidget {
  const _SliverBar({
    required this.scroll,
    required this.pinned,
    required this.floating,
    required this.overlaps,
    required this.stretch,
    required this.tracksPast,
    required this.tracksOffset,
    required super.child,
  });

  /// Whether the bar is told how far the page has scrolled, wherever it
  /// is: a bar with a surface of the app's own.
  final bool tracksOffset;

  final _BarScroll scroll;
  final bool pinned;
  final bool floating;
  final bool overlaps;
  final bool stretch;

  /// Whether the bar has something that goes on with the page once it has
  /// collapsed (a picture), and so is told how far the page has gone.
  final bool tracksPast;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSliverBar(
    scroll: scroll,
    pinned: pinned,
    floating: floating,
    overlaps: overlaps,
    stretch: stretch,
    tracksPast: tracksPast,
    tracksOffset: tracksOffset,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSliverBar renderObject) {
    renderObject
      ..pinned = pinned
      ..floating = floating
      ..overlaps = overlaps
      ..stretch = stretch
      ..tracksPast = tracksPast
      ..tracksOffset = tracksOffset;
  }
}

class _RenderSliverBar extends RenderSliverSingleBoxAdapter {
  _RenderSliverBar({
    required this.scroll,
    required bool pinned,
    required bool floating,
    required bool overlaps,
    required bool stretch,
    required bool tracksPast,
    required bool tracksOffset,
  }) : _tracksOffset = tracksOffset,
       _pinned = pinned,
       _floating = floating,
       _overlaps = overlaps,
       _stretch = stretch,
       _tracksPast = tracksPast;

  final _BarScroll scroll;

  bool get pinned => _pinned;
  bool _pinned;
  set pinned(bool value) {
    if (value == _pinned) return;
    _pinned = value;
    markNeedsLayout();
  }

  bool get floating => _floating;
  bool _floating;
  set floating(bool value) {
    if (value == _floating) return;
    _floating = value;
    _lastScrollOffset = null;
    markNeedsLayout();
  }

  bool get stretch => _stretch;
  bool _stretch;
  set stretch(bool value) {
    if (value == _stretch) return;
    _stretch = value;
    markNeedsLayout();
  }

  /// Whether the bar is told how far the page has scrolled on since it
  /// collapsed: only a bar with a picture, which goes that far with it. A
  /// bar that is collapsed and pinned is otherwise not told that the page
  /// moved, and paints nothing.
  bool get tracksPast => _tracksPast;
  bool _tracksPast;
  set tracksPast(bool value) {
    if (value == _tracksPast) return;
    _tracksPast = value;
    markNeedsLayout();
  }

  /// Whether the bar is told how far the page has scrolled, wherever it
  /// is: only a bar with a surface of the app's own, which is built from
  /// it.
  bool get tracksOffset => _tracksOffset;
  bool _tracksOffset;
  set tracksOffset(bool value) {
    if (value == _tracksOffset) return;
    _tracksOffset = value;
    markNeedsLayout();
  }

  /// Whether the bar is laid over the slivers after it: it takes no room
  /// in the scroll view, so the next sliver starts where the bar does.
  bool get overlaps => _overlaps;
  bool _overlaps;
  set overlaps(bool value) {
    if (value == _overlaps) return;
    _overlaps = value;
    markNeedsLayout();
  }

  // A floating bar: how much of it is out of sight, and the scroll offset
  // that was measured against.
  double _hidden = 0;
  double? _lastScrollOffset;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    scroll.onRequest = markNeedsLayout;
  }

  @override
  void detach() {
    scroll.onRequest = null;
    super.detach();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      geometry = SliverGeometry.zero;
      return;
    }
    assert(
      constraints.axisDirection == AxisDirection.down,
      'A UnaSliverAppBar goes at the top of a vertical scroll view that is not '
      'reversed.',
    );
    child.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final full = child.size.height;
    final expanded = math.min(scroll.expandedExtent, full);
    final offset = constraints.scrollOffset;

    // How far the bar has moved from fully shown.
    final double shift;
    if (pinned) {
      shift = math.min(offset, expanded);
    } else if (floating) {
      final last = _lastScrollOffset;
      final requested = scroll.requestedHidden;
      scroll.requestedHidden = null;
      if (requested != null) {
        _hidden = requested;
      } else if (last != null) {
        // It goes out as the page goes on and comes back as soon as the
        // page turns round.
        _hidden += offset - last;
      } else {
        _hidden = offset;
      }
      // Never more hidden than the page has scrolled: at the top of the
      // page the bar is in its place.
      _hidden = _hidden.clamp(0.0, math.min(full, offset));
      _lastScrollOffset = offset;
      shift = _hidden;
    } else {
      shift = math.min(offset, full);
    }
    final collapse = math.min(shift, expanded);
    final away = shift - collapse;
    final pulled = stretch && constraints.overlap < 0 && expanded > 0
        ? -constraints.overlap
        : 0.0;

    final visible = full - shift + pulled;
    geometry = SliverGeometry(
      // Laid over the page, it is no part of what scrolls: the first item
      // of the page is at the top of the scroll view, under the bar.
      scrollExtent: overlaps ? 0 : full,
      paintOrigin: pulled > 0 ? constraints.overlap : 0,
      paintExtent: visible.clamp(0.0, constraints.remainingPaintExtent),
      layoutExtent: overlaps
          ? 0
          : (full - offset).clamp(0.0, constraints.remainingPaintExtent),
      maxPaintExtent: full + pulled,
      maxScrollObstructionExtent: pinned ? full - expanded : 0,
      hasVisualOverflow: true,
    );
    (child.parentData! as SliverPhysicalParentData).paintOffset = Offset(
      0,
      -away,
    );
    _away = away;
    // In a layout callback: an app's own surface is built from what the
    // bar learns here, and asks to be laid out again in this frame.
    invokeLayoutCallback<SliverConstraints>(
      (constraints) => scroll.update(
        collapse: collapse,
        stretch: pulled,
        away: away,
        hidden: floating ? _hidden : 0,
        scrolled: offset > 0,
        under: offset.clamp(0.0, _BarScroll.underReach),
        past: pinned && tracksPast
            ? (offset - expanded).clamp(0.0, full - expanded)
            : 0,
        offset: tracksOffset ? offset : 0,
        overscroll: tracksOffset && constraints.overlap < 0
            ? -constraints.overlap
            : 0,
      ),
    );
  }

  double _away = 0;

  @override
  double childMainAxisPosition(RenderBox child) => -_away;
}

/// A bar's panel: its fill over the part of the bar that shows, down to
/// the bar's lower edge wherever the collapse has it, with its blur of what
/// is behind — the page, and the bar's own picture and titles, which it is
/// painted after — and its hairline along that edge.
class _SliverBarPanel extends StatelessWidget {
  const _SliverBarPanel({
    required this.scroll,
    required this.spec,
    required this.visibility,
  });

  final _BarScroll scroll;
  final AppBarSurfaceSpec spec;
  final Animation<double>? visibility;

  @override
  Widget build(BuildContext context) {
    final Widget fill = _SliverBarFill(
      scroll: scroll,
      visibility: visibility,
      color: spec.color,
      borderColor: spec.borderColor,
    );
    final filter = Backdrop.filterFor(
      blur: spec.blur,
      saturation: spec.saturation,
    );
    if (filter == null) return fill;
    return ClipRect(
      clipper: _BarClipper(scroll),
      child: switch (visibility) {
        null => BackdropFilter(filter: filter, child: fill),
        // Not an opacity around a filter: the filter's own result is
        // faded.
        final visibility => FadingBackdrop(
          visibility: visibility,
          filter: filter,
          child: fill,
        ),
      },
    );
  }
}

/// The panel's fill and hairline, drawn over the part of the bar that
/// shows.
class _SliverBarFill extends LeafRenderObjectWidget {
  const _SliverBarFill({
    required this.scroll,
    required this.visibility,
    required this.color,
    required this.borderColor,
  });

  final _BarScroll scroll;
  final Animation<double>? visibility;
  final Color color;
  final Color? borderColor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverBarFill(scroll, visibility, color, borderColor);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverBarFill renderObject,
  ) {
    renderObject
      ..visibility = visibility
      ..color = color
      ..borderColor = borderColor;
  }
}

class _RenderSliverBarFill extends RenderBox {
  _RenderSliverBarFill(
    this.scroll,
    this._visibility,
    this._color,
    this._borderColor,
  );

  final _BarScroll scroll;

  Animation<double>? get visibility => _visibility;
  Animation<double>? _visibility;
  set visibility(Animation<double>? value) {
    if (identical(value, _visibility)) return;
    if (attached) _visibility?.removeListener(markNeedsPaint);
    _visibility = value;
    if (attached) _visibility?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  Color get color => _color;
  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  Color? get borderColor => _borderColor;
  Color? _borderColor;
  set borderColor(Color? value) {
    if (value == _borderColor) return;
    _borderColor = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    scroll.addListener(markNeedsPaint);
    _visibility?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    scroll.removeListener(markNeedsPaint);
    _visibility?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    final shown = (_visibility?.value ?? 1).clamp(0.0, 1.0);
    if (shown <= 0) return;
    final height = math.max<double>(scroll.visibleExtent, 0);
    final rect = Rect.fromLTWH(offset.dx, offset.dy, size.width, height);
    context.canvas.drawRect(
      rect,
      Paint()..color = _color.withValues(alpha: _color.a * shown),
    );
    if (_borderColor case final border?) {
      context.canvas.drawRect(
        Rect.fromLTRB(rect.left, rect.bottom - 1, rect.right, rect.bottom),
        Paint()..color = border.withValues(alpha: border.a * shown),
      );
    }
  }
}

/// Which part of a large bar's titles a [_TitleMark] marks.
enum _TitlePart { line, block }

/// Marks where a large bar's title line ([_TitlePart.line]) or its titles
/// ([_TitlePart.block]) are, for the bar to measure. It paints nothing.
class _TitleMark extends SingleChildRenderObjectWidget {
  const _TitleMark({required this.part, required super.child});

  final _TitlePart part;

  @override
  _RenderTitleMark createRenderObject(BuildContext context) =>
      _RenderTitleMark(part);

  @override
  void updateRenderObject(BuildContext context, _RenderTitleMark mark) {
    mark.part = part;
  }
}

class _RenderTitleMark extends RenderProxyBox {
  _RenderTitleMark(this.part);

  _TitlePart part;

  /// Its size, kept for the bar, which may not read a descendant's.
  Size laidOutSize = Size.zero;

  @override
  void performLayout() {
    super.performLayout();
    laidOutSize = size;
  }
}

/// The [_RenderTitleMark] of [part] in [root], a few boxes down.
_RenderTitleMark? _markIn(RenderObject root, _TitlePart part) {
  _RenderTitleMark? found;
  void visit(RenderObject child) {
    if (found != null) return;
    if (child is _RenderTitleMark && child.part == part) {
      found = child;
    } else {
      child.visitChildren(visit);
    }
  }

  root.visitChildren(visit);
  return found;
}

enum _BarSlot { panel, edge, background, expanded, toolbar, bottom }

class _BarPartData extends ContainerBoxParentData<RenderBox> {
  _BarSlot? slot;
}

class _BarPart extends ParentDataWidget<_BarPartData> {
  const _BarPart({required this.slot, required super.child});

  final _BarSlot slot;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _BarPartData;
    if (data.slot == slot) return;
    data.slot = slot;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _SliverBarBody;
}

/// The bar's parts, laid out once at their expanded places and painted
/// wherever the scroll has them.
class _SliverBarBody extends MultiChildRenderObjectWidget {
  const _SliverBarBody({
    required this.scroll,
    required this.hairline,
    required this.reduceMotion,
    required this.titleInset,
    required this.panelBehind,
    required super.children,
  });

  final _BarScroll scroll;
  final double hairline;
  final bool reduceMotion;
  final double titleInset;
  final bool panelBehind;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSliverBarBody(
    scroll: scroll,
    hairline: hairline,
    reduceMotion: reduceMotion,
    textDirection: Directionality.of(context),
    titleInset: titleInset,
    panelBehind: panelBehind,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverBarBody renderObject,
  ) {
    renderObject
      ..hairline = hairline
      ..reduceMotion = reduceMotion
      ..textDirection = Directionality.of(context)
      ..titleInset = titleInset
      ..panelBehind = panelBehind;
  }
}

class _RenderSliverBarBody extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BarPartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BarPartData> {
  _RenderSliverBarBody({
    required this.scroll,
    required double hairline,
    required bool reduceMotion,
    required TextDirection textDirection,
    required double titleInset,
    required bool panelBehind,
  }) : _panelBehind = panelBehind,
       _hairline = hairline,
       _reduceMotion = reduceMotion,
       _textDirection = textDirection,
       _titleInset = titleInset;

  final _BarScroll scroll;

  /// Whether the panel is painted behind the large titles rather than
  /// over them: a bar that is filled from the start, whose titles stand on
  /// the fill and go under the toolbar's lower edge. Otherwise the panel
  /// comes in over titles that are on their way out, cut at the bar's top.
  bool get panelBehind => _panelBehind;
  bool _panelBehind;
  set panelBehind(bool value) {
    if (value == _panelBehind) return;
    _panelBehind = value;
    markNeedsPaint();
  }

  double get hairline => _hairline;
  double _hairline;
  set hairline(double value) {
    if (value == _hairline) return;
    _hairline = value;
    markNeedsLayout();
  }

  bool get reduceMotion => _reduceMotion;
  bool _reduceMotion;
  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    markNeedsPaint();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// How far the large title's start is from the bar's start edge.
  double get titleInset => _titleInset;
  double _titleInset;
  set titleInset(double value) {
    if (value == _titleInset) return;
    _titleInset = value;
    markNeedsPaint();
  }

  /// How much the large title grows when the page is pulled down, at most,
  /// and the pull that takes it there.
  static const _titleGrowth = .1;
  static const _titleGrowthPull = 240.0;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BarPartData) child.parentData = _BarPartData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    scroll.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    scroll.removeListener(markNeedsPaint);
    super.detach();
  }

  RenderBox? _part(_BarSlot slot) {
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _BarPartData;
      if (data.slot == slot) return child;
      child = data.nextSibling;
    }
    return null;
  }

  double _toolbarHeight = 0;
  double _expandedHeight = 0;

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final loose = BoxConstraints(minWidth: width, maxWidth: width);
    double layout(_BarSlot slot) {
      final part = _part(slot);
      if (part == null) return 0;
      part.layout(loose, parentUsesSize: true);
      return part.size.height;
    }

    final toolbar = _toolbarHeight = layout(_BarSlot.toolbar);
    final expanded = _expandedHeight = layout(_BarSlot.expanded);
    final bottom = layout(_BarSlot.bottom);
    // The picture is behind the toolbar as well as the title.
    _part(_BarSlot.background)?.layout(
      BoxConstraints.tightFor(width: width, height: toolbar + expanded),
    );
    (_part(_BarSlot.toolbar)?.parentData as _BarPartData?)?.offset =
        Offset.zero;
    (_part(_BarSlot.expanded)?.parentData as _BarPartData?)?.offset = Offset(
      0,
      toolbar,
    );
    (_part(_BarSlot.bottom)?.parentData as _BarPartData?)?.offset = Offset(
      0,
      toolbar + expanded,
    );
    (_part(_BarSlot.background)?.parentData as _BarPartData?)?.offset =
        Offset.zero;
    // The scroll edge is as tall as the collapsed bar: it shows only once
    // content is under it, which is once the bar has collapsed.
    _part(_BarSlot.edge)?.layout(
      BoxConstraints.tightFor(
        width: width,
        height: toolbar + bottom + hairline,
      ),
    );
    (_part(_BarSlot.edge)?.parentData as _BarPartData?)?.offset = Offset.zero;
    // The panel is the whole bar's: it shows down to wherever the bar's
    // lower edge is.
    _part(_BarSlot.panel)?.layout(
      BoxConstraints.tightFor(
        width: width,
        height: toolbar + expanded + bottom + hairline,
      ),
    );
    (_part(_BarSlot.panel)?.parentData as _BarPartData?)?.offset = Offset.zero;
    // Where the titles are in the expanded area, unscaled.
    var titleTop = 0.0;
    var titleLine = 0.0;
    var titlesBottom = 0.0;
    if (_part(_BarSlot.expanded) case final part?) {
      final line = _markIn(part, _TitlePart.line);
      final block = _markIn(part, _TitlePart.block);
      if (line != null && block != null) {
        final lineRect = MatrixUtils.transformRect(
          line.getTransformTo(part),
          Offset.zero & line.laidOutSize,
        );
        final blockRect = MatrixUtils.transformRect(
          block.getTransformTo(part),
          Offset.zero & block.laidOutSize,
        );
        titleTop = lineRect.top;
        titleLine = lineRect.height;
        titlesBottom = blockRect.bottom;
      }
    }
    scroll.measure(
      expanded: expanded,
      pinned: toolbar + bottom + hairline,
      titleTop: titleTop,
      titleLine: titleLine,
      titlesBottom: titlesBottom,
    );
    size = constraints.constrain(
      Size(width, toolbar + expanded + bottom + hairline),
    );
  }

  /// How far the parts under the toolbar are from their expanded places.
  double get _lift => scroll.stretch - scroll.collapse;

  double get _titleScale => reduceMotion
      ? 1
      : 1 + _titleGrowth * (scroll.stretch / _titleGrowthPull).clamp(0.0, 1.0);

  /// Where the expanded area is painted: lifted with the scroll and, pulled
  /// down, grown from the start of its last line — the corner the title
  /// hangs from.
  Matrix4 _expandedTransform(RenderBox expanded) {
    final transform = Matrix4.translationValues(0, _toolbarHeight + _lift, 0);
    final scale = _titleScale;
    if (scale == 1) return transform;
    final anchor = Offset(
      textDirection == TextDirection.ltr ? titleInset : size.width - titleInset,
      expanded.size.height,
    );
    return transform
      ..translateByDouble(anchor.dx, anchor.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-anchor.dx, -anchor.dy, 0, 1);
  }

  /// Where the picture is painted: with the page, up under the toolbar and
  /// away — past the end of the collapse too, when the toolbar stays — and
  /// grown from the top to cover when the page is pulled down.
  Matrix4 _backgroundTransform() {
    if (scroll.stretch <= 0) {
      return Matrix4.translationValues(0, -scroll.collapse - scroll.past, 0);
    }
    final full = _toolbarHeight + _expandedHeight;
    final scale = full <= 0 ? 1.0 : (full + scroll.stretch) / full;
    return Matrix4.identity()
      ..translateByDouble(size.width / 2, 0, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-size.width / 2, 0, 0, 1);
  }

  void _paintMoved(
    PaintingContext context,
    Offset offset,
    RenderBox part,
    Matrix4 transform,
  ) {
    // A plain move needs no layer.
    final move = MatrixUtils.getAsTranslation(transform);
    if (move != null) {
      context.paintChild(part, offset + move);
    } else {
      context.pushTransform(
        needsCompositing,
        offset,
        transform,
        (context, offset) => context.paintChild(part, offset),
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final toolbar = _part(_BarSlot.toolbar);
    final expanded = _part(_BarSlot.expanded);
    final bottom = _part(_BarSlot.bottom);
    final background = _part(_BarSlot.background);
    // What is left of the expanded area, under the toolbar.
    final window = Rect.fromLTWH(
      0,
      _toolbarHeight,
      size.width,
      math.max(_expandedHeight + _lift, 0),
    );

    final panel = _part(_BarSlot.panel);
    if (panel != null && panelBehind) context.paintChild(panel, offset);

    // The picture goes with the page: what is left of it, above the page.
    final pictureBottom =
        _toolbarHeight + _expandedHeight + _lift - scroll.past;
    if (background != null && pictureBottom > 0) {
      context.pushClipRect(
        needsCompositing,
        offset,
        Rect.fromLTRB(0, 0, size.width, pictureBottom),
        (context, offset) =>
            _paintMoved(context, offset, background, _backgroundTransform()),
      );
    }

    // The large titles dissolve as they go under the toolbar: thinner and
    // out of focus, where they are.
    final titleFade = scroll.titles;
    if (expanded != null && window.height > 0) {
      final alpha = (titleFade * 255).round();
      final sigma = scroll.titleBlur;
      // Going under the bar, the titles are cut at its top, not at the
      // toolbar's lower edge — unless the bar is filled already.
      final clip = Rect.fromLTRB(
        0,
        panelBehind ? window.top : 0,
        size.width,
        window.bottom,
      );
      void paintTitle(PaintingContext context, Offset offset) =>
          context.pushClipRect(
            needsCompositing,
            offset,
            clip,
            (context, offset) => _paintMoved(
              context,
              offset,
              expanded,
              _expandedTransform(expanded),
            ),
          );

      if (alpha >= 255) {
        paintTitle(context, offset);
      } else if (alpha > 0) {
        context.pushOpacity(offset, alpha, (context, offset) {
          if (sigma < .05) return paintTitle(context, offset);
          context.pushLayer(
            ImageFilterLayer(
              imageFilter: ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: TileMode.decal,
              ),
            ),
            paintTitle,
            offset,
          );
        });
      }
    }

    // What the bar stands on, over the picture and the titles: they go
    // under the bar, blurred by a frosted one, hidden by an opaque one.
    if (panel != null && !panelBehind) context.paintChild(panel, offset);
    if (_part(_BarSlot.edge) case final edge?) {
      context.paintChild(edge, offset);
    }

    if (bottom != null) {
      context.paintChild(
        bottom,
        offset + Offset(0, _toolbarHeight + _expandedHeight + _lift),
      );
    }
    if (toolbar != null) context.paintChild(toolbar, offset);
  }

  // The titles dissolve through layers of their own.
  @override
  bool get alwaysNeedsCompositing => _part(_BarSlot.expanded) != null;

  Matrix4 _transformOf(RenderBox child) {
    final data = child.parentData! as _BarPartData;
    return switch (data.slot) {
      _BarSlot.toolbar ||
      _BarSlot.edge ||
      _BarSlot.panel ||
      null => Matrix4.identity(),
      _BarSlot.background => _backgroundTransform(),
      _BarSlot.expanded => _expandedTransform(child),
      _BarSlot.bottom => Matrix4.translationValues(
        0,
        _toolbarHeight + _expandedHeight + _lift,
        0,
      ),
    };
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transformOf(child));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hit(_BarSlot slot) {
      final part = _part(slot);
      if (part == null) return false;
      return result.addWithPaintTransform(
        transform: _transformOf(part),
        position: position,
        hitTest: (result, transformed) =>
            part.hitTest(result, position: transformed),
      );
    }

    if (hit(_BarSlot.toolbar) || hit(_BarSlot.bottom)) return true;
    // What has gone under the toolbar cannot be touched.
    if (position.dy >= _toolbarHeight && hit(_BarSlot.expanded)) return true;
    return hit(_BarSlot.background);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    // In reading order, whatever order they are painted in.
    for (final slot in const [
      _BarSlot.toolbar,
      _BarSlot.expanded,
      _BarSlot.bottom,
      _BarSlot.background,
    ]) {
      final part = _part(slot);
      if (part != null) visitor(part);
    }
  }
}

/// A large bar's small title, in the toolbar: [child] shown by
/// [visibility], sharp and in place at 1 and, on the way there, rising a
/// little from below as it comes into focus, as iOS's does. It follows the
/// animation at paint time, and is read by assistive technology all along.
class _InlineTitle extends SingleChildRenderObjectWidget {
  const _InlineTitle({
    required this.visibility,
    required this.rises,
    required super.child,
  });

  final Animation<double> visibility;

  /// Whether it moves as it comes in; a plain fade when motion is reduced.
  final bool rises;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderInlineTitle(visibility, rises: rises);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderInlineTitle renderObject,
  ) {
    renderObject
      ..visibility = visibility
      ..rises = rises;
  }
}

class _RenderInlineTitle extends RenderProxyBox {
  _RenderInlineTitle(this._visibility, {required bool rises}) : _rises = rises;

  /// How far below its place the title starts, as a share of its height,
  /// and the sigma of the blur it starts with.
  static const _rise = .45;
  static const _sigma = 5.0;

  Animation<double> get visibility => _visibility;
  Animation<double> _visibility;
  set visibility(Animation<double> value) {
    if (identical(value, _visibility)) return;
    if (attached) _visibility.removeListener(markNeedsPaint);
    _visibility = value;
    if (attached) _visibility.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  bool get rises => _rises;
  bool _rises;
  set rises(bool value) {
    if (value == _rises) return;
    _rises = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _visibility.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _visibility.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final shown = _visibility.value.clamp(0.0, 1.0);
    final alpha = (shown * 255).round();
    if (alpha <= 0) return;
    if (alpha >= 255) return context.paintChild(child, offset);
    final hidden = 1 - shown;
    final at = _rises
        ? offset + Offset(0, size.height * _rise * hidden)
        : offset;
    final sigma = _rises ? _sigma * hidden : 0.0;
    context.pushOpacity(at, alpha, (context, offset) {
      if (sigma < .05) return context.paintChild(child, offset);
      context.pushLayer(
        ImageFilterLayer(
          imageFilter: ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.decal,
          ),
        ),
        (context, offset) => context.paintChild(child, offset),
        offset,
      );
    });
  }
}
