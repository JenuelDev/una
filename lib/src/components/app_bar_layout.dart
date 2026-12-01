import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/app_bar_surface.dart';
import 'package:una/src/components/back_button.dart';
import 'package:una/src/components/bar_button_scope.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/components/icon_button.dart';
import 'package:una/src/components/indicator_badge.dart';
import 'package:una/src/components/scaffold.dart';
import 'package:una/src/components/tooltip.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/icons/phosphor_icon.dart';
import 'package:una/src/icons/phosphor_icons_regular.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/theme/components/app_bar.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/components/layout.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/theme/form_factor.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/backdrop.dart';

// The parts `UnaAppBar` and `UnaSliverAppBar` are both made of: the toolbar
// row, the bar's surface, and the leading button a bar shows by itself.
// Internal.

/// How a bar at the top of the page is drawn. What it stands on is
/// decided after it ([appBarSurfaceSpec]).
enum AppBarMaterial {
  /// una's own bar: a panel of the bar colour — opaque, or translucent
  /// over the style's glass filter — with a hairline under it, and bare
  /// (ghost) buttons.
  frosted,

  /// Liquid Glass: the buttons on glass capsules, over a frosted panel
  /// with no hairline, an opaque one, or — a bar with no title — the soft
  /// scroll edge (`LiquidGlassScrollEdge`).
  liquid,

  /// A bar that would be Liquid Glass where the renderer has no shader
  /// filters (every browser), by default: una's own bar, opaque, with its
  /// hairline and no capsules. The scroll edge needs a graduated blur,
  /// which only shader filters draw in one pass; una draws it there too,
  /// from a snapshot, at the cost of a snapshot of the page every frame,
  /// when the theme asks for it (see `LiquidGlassTheme.webScrollEdge`) or
  /// the glass is asked for outright (`LiquidGlassMode.always`).
  solid,
}

/// How a bar at the top of the page is drawn in [context], its component
/// theme (or the bar itself) saying [mode].
///
/// Liquid Glass only at the phone and tablet form factors: a desktop's top
/// bar is una's own, as a Mac window's toolbar sits on its own material
/// rather than floating free over the content, unless the bar asks for
/// glass with [LiquidGlassMode.always].
///
/// Where the renderer has no shader filters — every browser — a bar that
/// would be Liquid Glass is solid, unless the glass is asked for outright
/// ([LiquidGlassMode.always], by the bar or, when the bar says nothing, by
/// the theme's `LiquidGlassTheme.mode`) or the theme's
/// `LiquidGlassTheme.webScrollEdge` is on: then its scroll edge is drawn
/// from a snapshot of the page.
AppBarMaterial appBarMaterial(BuildContext context, LiquidGlassMode? mode) {
  final theme = UnaTheme.of(context);
  if (theme.formFactor == FormFactor.desktop &&
      mode != LiquidGlassMode.always) {
    return AppBarMaterial.frosted;
  }
  if (!LiquidGlass.isActive(context, mode)) return AppBarMaterial.frosted;
  if (LiquidGlass.hasShaderFilters) return AppBarMaterial.liquid;
  // `auto` is the platform's glass where it can be afforded; `always` is
  // the glass, from the bar or from the app.
  return (mode ?? theme.liquidGlass.mode) == LiquidGlassMode.always ||
          theme.liquidGlass.webScrollEdge
      ? AppBarMaterial.liquid
      : AppBarMaterial.solid;
}

/// Whether a bar at the top of the page draws with Liquid Glass in
/// [context] (see [appBarMaterial]).
bool appBarUsesLiquidGlass(BuildContext context, LiquidGlassMode? mode) =>
    appBarMaterial(context, mode) == AppBarMaterial.liquid;

/// What a bar stands on.
enum AppBarSurfaceKind {
  /// A panel with a straight lower edge: the bar's colour, opaque, or a
  /// tint of it over the blurred page; una's own has a hairline under it.
  panel,

  /// Liquid Glass's soft scroll edge (`LiquidGlassScrollEdge`): the page
  /// under the bar blurred, with nothing over the blur and no edge of its
  /// own. A bar of Liquid Glass with no title has it.
  edge,

  /// Whatever the app builds (`UnaAppBar.surfaceBuilder`), or nothing.
  custom,
}

/// What a bar stands on in one place, resolved from its material, whether
/// it is translucent and whether it has a title (see [appBarSurfaceSpec]).
@immutable
class AppBarSurfaceSpec {
  /// A panel of [color], with [blur] and [saturation] of what is behind it
  /// and a hairline of [borderColor] under it.
  const AppBarSurfaceSpec.panel({
    required this.color,
    this.borderColor,
    this.blur = 0,
    this.saturation = 1,
  }) : kind = AppBarSurfaceKind.panel;

  /// The soft scroll edge of Liquid Glass, over a page of [color].
  const AppBarSurfaceSpec.edge({required this.color})
    : kind = AppBarSurfaceKind.edge,
      borderColor = null,
      blur = 0,
      saturation = 1;

  /// The app's own surface.
  const AppBarSurfaceSpec.custom()
    : kind = AppBarSurfaceKind.custom,
      color = const Color(0x00000000),
      borderColor = null,
      blur = 0,
      saturation = 1;

  /// Which of the three it is.
  final AppBarSurfaceKind kind;

  /// A panel's fill; the page colour under an edge.
  final Color color;

  /// The colour of the hairline under a panel; null for none.
  final Color? borderColor;

  /// The sigma of the blur of what is behind a panel; 0 for none.
  final double blur;

  /// How much what is behind a panel is saturated.
  final double saturation;

  /// Whether it is a panel.
  bool get isPanel => kind == AppBarSurfaceKind.panel;

  /// Whether it is a panel nothing shows through.
  bool get isOpaque => isPanel && color.a >= 1;
}

/// The sigma of the blur of a frosted bar of Liquid Glass, and of una's
/// own translucent bar in a style that names none.
const _frostSigma = 20.0;

/// The tint over the blur of a frosted bar of Liquid Glass: iOS's
/// scroll-under surface as `liquid_glass_widgets` draws it.
const _frostTintLight = Color(0x38ffffff);
const _frostTintDark = Color(0x4d1c1c1e);

/// How much of its colour una's own bar keeps when it is asked to be
/// translucent in a style whose bar colour is opaque.
const _translucentOpacity = .8;

/// What a bar of [material] stands on in [context].
///
/// - [custom] (the bar has a `surfaceBuilder`): the app's own, whatever
///   else is said.
/// - Liquid Glass, translucent: with a title ([titled]) a frosted panel
///   with a straight edge and no hairline; with none, the soft scroll edge.
/// - Liquid Glass, not translucent: the bar colour, opaque, no hairline.
/// - una's own bar, translucent: the bar colour as the theme has it (or at
///   80 % where the style's is opaque) over the blurred page, with a
///   hairline.
/// - una's own bar, not translucent: the bar colour, opaque, with a
///   hairline. So is a bar that would be glass where it cannot be afforded
///   ([AppBarMaterial.solid]), whatever [translucent] says.
///
/// [translucent] is the bar's own answer, over the theme's
/// (`UnaAppBarTheme.translucent`); with neither, glass is translucent and
/// una's own bar is where its colour is.
AppBarSurfaceSpec appBarSurfaceSpec(
  BuildContext context, {
  required AppBarMaterial material,
  required bool titled,
  bool custom = false,
  bool? translucent,
  Color? backgroundColor,
  bool showBorder = true,
}) {
  if (custom) return const AppBarSurfaceSpec.custom();
  final theme = UnaTheme.of(context);
  final bar = theme.appBarTheme;
  final scheme = theme.colorScheme;
  final fill = backgroundColor ?? bar.backgroundColor ?? scheme.card;
  final liquid = material == AppBarMaterial.liquid;
  final seeThrough =
      material != AppBarMaterial.solid &&
      (translucent ?? bar.translucent ?? (liquid || fill.a < 1));
  if (liquid) {
    if (!seeThrough) {
      return AppBarSurfaceSpec.panel(color: fill.withValues(alpha: 1));
    }
    if (!titled) return AppBarSurfaceSpec.edge(color: scheme.background);
    final tint = theme.brightness == Brightness.dark
        ? _frostTintDark
        : _frostTintLight;
    return AppBarSurfaceSpec.panel(
      color: theme.liquidGlass.tintFromColorScheme
          ? fill.withValues(alpha: tint.a)
          : tint,
      blur: _frostSigma,
    );
  }
  final border = showBorder ? bar.borderColor ?? scheme.border : null;
  if (!seeThrough) {
    return AppBarSurfaceSpec.panel(
      color: fill.withValues(alpha: 1),
      borderColor: border,
    );
  }
  // The style's own glass where it has one for its bars; a bar asked to be
  // translucent in a style with none is given one.
  final themed = (bar.blur ?? 0) > 0;
  final styleBlur = theme.style.glassBlur;
  return AppBarSurfaceSpec.panel(
    color: fill.a < 1 ? fill : fill.withValues(alpha: _translucentOpacity),
    borderColor: border,
    blur: themed
        ? bar.blur!
        : styleBlur > 0
        ? styleBlur
        : _frostSigma,
    saturation: themed ? bar.saturation ?? 1 : theme.style.glassSaturation,
  );
}

/// When a bar standing on [spec] shows it: [own] is the bar's own answer.
///
/// A panel asks the bar, then the theme, and is always there otherwise.
/// The soft edge of Liquid Glass shows once the page has scrolled under
/// it, as on iOS, whatever the theme says — at the top it would only blur
/// the page's own first lines, or the picture the page starts with —
/// unless the bar says always itself: the page knows it put a picture
/// under its buttons, the theme cannot. An app's own surface is the app's
/// to show or hide.
///
/// [bareAtRest] says the same of a panel: una's own `UnaSliverAppBar` with no
/// title, which is only its buttons while the page is at its top, takes
/// its panel as the page scrolls under it, unless it says always itself.
UnaAppBarSurfaceBehavior appBarSurfaceBehavior(
  BuildContext context,
  AppBarSurfaceSpec spec,
  UnaAppBarSurfaceBehavior? own, {
  bool bareAtRest = false,
}) => switch (spec.kind) {
  AppBarSurfaceKind.custom => UnaAppBarSurfaceBehavior.always,
  AppBarSurfaceKind.edge =>
    own == UnaAppBarSurfaceBehavior.always
        ? UnaAppBarSurfaceBehavior.always
        : UnaAppBarSurfaceBehavior.whenScrolled,
  AppBarSurfaceKind.panel when bareAtRest =>
    own == UnaAppBarSurfaceBehavior.always
        ? UnaAppBarSurfaceBehavior.always
        : UnaAppBarSurfaceBehavior.whenScrolled,
  AppBarSurfaceKind.panel =>
    own ??
        UnaTheme.of(context).appBarTheme.surfaceBehavior ??
        UnaAppBarSurfaceBehavior.always,
};

/// The space above a primary bar's toolbar in [context]: the status bar,
/// or — where there is none (a browser, a desktop window, a phone frame in
/// a page) — a small margin at the phone and tablet form factors, and for
/// a bar of floating glass at any: a phone's bar is laid out to sit under
/// a status bar, and without one its title and buttons met the top of the
/// window.
double appBarTopInset(BuildContext context, {required bool liquid}) {
  final top = MediaQuery.paddingOf(context).top;
  if (top > 0) return top;
  // A filled bar's toolbar has room around its buttons of its own (see
  // [appBarStyleHeight]); capsules of glass float, and need the margin.
  if (!liquid) return 0;
  return UnaTheme.of(context).layoutTheme.gap(GapSize.sm);
}

/// The space under a bar's toolbar in [context]: the small gap under the
/// capsules of a bar of Liquid Glass, which are as tall as its toolbar and
/// would otherwise meet the straight lower edge of the bar's panel, or the
/// row under them. una's own bar has the room inside its toolbar (see
/// [appBarStyleHeight]).
double appBarBottomInset(BuildContext context, {required bool liquid}) =>
    liquid ? UnaTheme.of(context).layoutTheme.gap(GapSize.sm) : 0;

/// The constraints a `UnaScaffold` lays its app bar out with: the screen's
/// width, and how far the scaffold's banner reaches below the bar
/// ([below]). A bar of Liquid Glass reaches its scroll edge down under the
/// banner as well, so the page scrolled under the two is blurred as one.
///
/// Constraints rather than an inherited value: the banner is laid out
/// first, and a new [below] lays the bar out again in the same frame.
@immutable
class ScaffoldBarConstraints extends BoxConstraints {
  /// [constraints] with the banner's height under the bar.
  ScaffoldBarConstraints.from(BoxConstraints constraints, {required this.below})
    : super(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
        minHeight: constraints.minHeight,
        maxHeight: constraints.maxHeight,
      );

  /// How far below the bar the scaffold's banner reaches.
  final double below;

  /// How far below the bar a bar laid out with [constraints] has
  /// something of the scaffold's under it: 0 outside a scaffold.
  static double belowOf(BoxConstraints constraints) =>
      constraints is ScaffoldBarConstraints ? constraints.below : 0;

  @override
  bool operator ==(Object other) =>
      other is ScaffoldBarConstraints && other.below == below && super == other;

  @override
  int get hashCode => Object.hash(super.hashCode, below);
}

/// The style height of a bar's toolbar: [height] when the caller gives
/// one, otherwise the theme's — and for a filled bar at least an icon
/// button with the small gap above and below it.
///
/// A phone's toolbar is 44, the height of iOS's bar, which draws its
/// buttons as bare glyphs; una's buttons show a disc on hover and press,
/// and in a 44-point bar that disc met the bar's edges. Material's bar is
/// 64 around a 40-point state layer. A bar of Liquid Glass keeps iOS's
/// height: its capsules float over the page and the bar has no edge.
double appBarStyleHeight(
  BuildContext context,
  double? height, {
  required bool liquid,
}) {
  if (height != null) return height;
  final theme = UnaTheme.of(context);
  final styled = theme.appBarTheme.height ?? 64;
  if (liquid) return styled;
  return math.max(
    styled,
    theme.style.iconButtonSize + 2 * theme.layoutTheme.gap(GapSize.sm),
  );
}

/// Whether [leading] is a button, which iOS 26 puts on a capsule of glass:
/// a logo or a title at the start of the bar stands on the page bare.
bool _isBarButton(Widget leading) => switch (leading) {
  UnaIconButton() || UnaButton() || UnaBackButton() || UnaCloseButton() => true,
  // A button kept on a layer of its own, as a bar that repaints while it
  // scrolls keeps its buttons, or with a badge or a tooltip.
  RepaintBoundary(:final child?) ||
  UnaIndicatorBadge(:final child?) ||
  UnaTooltip(:final child) ||
  KeyedSubtree(:final child) => _isBarButton(child),
  _ => false,
};

/// The variant a bar gives the buttons in it that name none (see
/// `BarButtonScope`): ghost on the bar's own surface and on a capsule of
/// Liquid Glass, which is the surface there; an outline — a solid disc
/// with a hairline — where una's own bar is bare over the page
/// ([overPage]): over a picture the bar is drawn on, or a bar with no title
/// before the page has scrolled, where a bare glyph would be lost.
UnaButtonVariant appBarButtonVariant({
  required AppBarMaterial material,
  bool overPage = false,
}) => overPage && material != AppBarMaterial.liquid
    ? UnaButtonVariant.outline
    : UnaButtonVariant.ghost;

/// Whether [widget], at an end of a bar whose buttons take [barVariant], is
/// an icon button with no surface of its own: its glyph, not its box, then
/// stands on the bar's margin, as a bar's title does. Seen through the
/// wrappers a bar's buttons come in.
bool _isBareIconButton(Widget widget, UnaButtonVariant barVariant) =>
    switch (widget) {
      UnaIconButton(:final variant) => (variant ?? barVariant) == .ghost,
      UnaBackButton() || UnaCloseButton() => barVariant == .ghost,
      RepaintBoundary(:final child?) ||
      UnaIndicatorBadge(:final child?) ||
      UnaTooltip(:final child) ||
      KeyedSubtree(:final child) => _isBareIconButton(child, barVariant),
      _ => false,
    };

/// A bar's [leading] and [actions] as iOS 26 puts them on Liquid Glass:
/// the leading button on a capsule of its own and all the actions on one
/// shared capsule, [actionsGap] apart. A leading widget that is not a
/// button (a logo) has no capsule; [leadingIsButton] says it is one
/// anyway, for a button the bar put there itself.
(Widget?, List<Widget>) liquidGlassBarSlots(
  BuildContext context, {
  required Widget? leading,
  required List<Widget> actions,
  double? actionsGap,
  bool leadingIsButton = false,
}) {
  final theme = UnaTheme.of(context);
  return (
    leading == null || !(leadingIsButton || _isBarButton(leading))
        ? leading
        : LiquidGlassBarGroup(children: [leading]),
    actions.isEmpty
        ? actions
        : [
            LiquidGlassBarGroup(
              gap: actionsGap ?? theme.layoutTheme.gapSm ?? 8,
              children: actions,
            ),
          ],
  );
}

/// The button a bar shows at its start when it was given none: a close
/// button on a full-screen dialog, a back button on a page that can be
/// popped, a menu button under a scaffold with a drawer (its own, or one
/// around the navigator it is in) — or nothing.
Widget? impliedLeading(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route is PageRoute && route.fullscreenDialog) {
    return const UnaCloseButton();
  }
  if (route?.impliesAppBarDismissal ?? false) return const UnaBackButton();
  final scaffold = UnaScaffold.withDrawerOf(context);
  if (scaffold != null) {
    return UnaIconButton.ghost(
      icon: const PhosphorIcon(PhosphorIconsRegular.list),
      semanticLabel: UnaLocalizations.of(context).navigation.openMenu,
      onPressed: scaffold.openDrawer,
    );
  }
  return null;
}

/// [actions], or — when there are none and a scaffold around the bar has
/// an end drawer (see [impliedLeading]) — the button that opens it.
List<Widget> impliedActions(BuildContext context, List<Widget> actions) {
  if (actions.isNotEmpty) return actions;
  final scaffold = UnaScaffold.withDrawerOf(context, end: true);
  if (scaffold == null) return actions;
  return [
    UnaIconButton.ghost(
      icon: const PhosphorIcon(PhosphorIconsRegular.list),
      semanticLabel: UnaLocalizations.of(context).navigation.openMenu,
      onPressed: scaffold.openEndDrawer,
    ),
  ];
}

/// The fills of the discs a bar's buttons are where the bar is bare over
/// the page or a picture: the outline button's own, made opaque over the
/// page colour. A style's outline fill may be a wash (the default look's
/// is the card at 90 %, shadcn's dark one 30 % of the input colour), and
/// the picture showed through the buttons. Each state's fill is opaque, so
/// hover and press still show and fade between solid colours.
final _solidDiscsOf = Expando<UnaButtonTheme>();
UnaButtonTheme _solidDiscs(UnaThemeData theme) => _solidDiscsOf[theme] ??= () {
  final outline = theme.outlineButtonTheme;
  final page = theme.colorScheme.background.withValues(alpha: 1);
  final rest = Color.alphaBlend(
    outline.backgroundColor ?? const Color(0x00000000),
    page,
  );
  Color? over(Color? fill) =>
      fill == null ? null : Color.alphaBlend(fill, rest);
  return UnaButtonTheme(
    backgroundColor: rest,
    hoverBackgroundColor: over(outline.hoverBackgroundColor),
    pressedBackgroundColor: over(outline.pressedBackgroundColor),
  );
}();

/// The least a pulled-out button at an end keeps from the edge of the bar.
const _minEdgeMargin = 4.0;

/// The row of a bar: [leading], [title], [middle] and [actions], in the
/// bar's text and icon styles, inside the bar's margins.
class AppBarToolbar extends StatelessWidget {
  /// Creates the row of a bar.
  const AppBarToolbar({
    required this.height,
    this.leading,
    this.title,
    this.middle,
    this.actions = const [],
    this.centerTitle = false,
    this.buttonVariant = UnaButtonVariant.ghost,
    this.padding,
    this.maxWidth,
    this.gap,
    this.actionsGap,
    super.key,
  });

  /// The row's height.
  final double height;

  /// The widget at the start.
  final Widget? leading;

  /// The widget after [leading], or in the middle with [centerTitle].
  final Widget? title;

  /// A widget centred in the bar.
  final Widget? middle;

  /// The widgets at the end.
  final List<Widget> actions;

  /// Whether [title] is centred in the bar. A [middle] has the centre
  /// first.
  final bool centerTitle;

  /// The variant of the buttons in the row that name none (see
  /// [appBarButtonVariant]).
  ///
  /// An icon button at either end that has no surface of its own — ghost —
  /// stands with its *glyph*, not its box, on the row's margin, as the
  /// title does: the box is moved out towards the edge by its own inner
  /// inset, as far as the margin allows. A button with a surface (an
  /// outline disc, a capsule of glass) stands with its edge on it.
  final UnaButtonVariant buttonVariant;

  /// Padding around the row. Defaults to the theme's.
  final EdgeInsetsGeometry? padding;

  /// The widest the row grows. Defaults to the theme's.
  final double? maxWidth;

  /// The gap between the row's parts. Defaults to the theme's.
  final double? gap;

  /// The gap between two [actions]. Defaults to the theme's small gap.
  final double? actionsGap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final bar = theme.appBarTheme;
    final effectiveGap = gap ?? bar.gap ?? 24;
    final foreground = bar.foregroundColor ?? theme.colorScheme.foreground;
    // A page's bar is headed by its title. In a navigation bar — one with
    // a [middle] — the title's place holds a search field or a product
    // name, and the bar is chrome, not a heading.
    final heading = title == null || middle != null
        ? title
        // A node of its own: merged into the bar's, it would make a
        // heading of everything else that is read there.
        : Semantics(header: true, container: true, child: title);

    final actionsRow = actions.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: actionsGap ?? theme.layoutTheme.gapSm ?? 8,
            children: actions,
          );

    final Widget content;
    if (middle != null) {
      content = Row(
        spacing: effectiveGap,
        children: [
          Expanded(
            child: Row(
              spacing: effectiveGap - 4,
              children: [
                ?leading,
                if (heading != null) Flexible(child: heading),
              ],
            ),
          ),
          middle!,
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: actionsRow,
            ),
          ),
        ],
      );
    } else if (centerTitle) {
      // Centred in the bar, not in what the buttons leave over, and pushed
      // aside rather than under them when it is too long for that.
      content = NavigationToolbar(
        leading: leading,
        middle: heading,
        trailing: actionsRow,
        middleSpacing: effectiveGap / 2,
      );
    } else {
      content = Row(
        spacing: effectiveGap / 2,
        children: [
          ?leading,
          Expanded(child: heading ?? const SizedBox.shrink()),
          ?actionsRow,
        ],
      );
    }

    final direction = Directionality.of(context);
    var effectivePadding =
        (padding ?? bar.padding ?? const EdgeInsets.symmetric(horizontal: 24))
            .resolve(direction);
    final inset =
        (theme.style.iconButtonSize - theme.style.iconButtonIconSize) / 2;
    double pulled(double margin) {
      // Never right up against the edge.
      final room = margin - _minEdgeMargin;
      return margin - inset.clamp(0.0, room < 0 ? 0.0 : room);
    }

    final ltr = direction == TextDirection.ltr;
    final alignStart =
        leading != null && _isBareIconButton(leading!, buttonVariant);
    final alignEnd =
        actions.isNotEmpty && _isBareIconButton(actions.last, buttonVariant);
    if (alignStart || alignEnd) {
      final left = ltr ? alignStart : alignEnd;
      final right = ltr ? alignEnd : alignStart;
      effectivePadding = effectivePadding.copyWith(
        left: left ? pulled(effectivePadding.left) : null,
        right: right ? pulled(effectivePadding.right) : null,
      );
    }

    return SizedBox(
      height: height,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth ?? bar.maxWidth ?? double.infinity,
          ),
          child: Padding(
            padding: effectivePadding,
            child: DefaultTextStyle.merge(
              style: (bar.titleStyle ?? theme.textTheme.large).copyWith(
                color: foreground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: IconTheme.merge(
                data: IconThemeData(color: foreground),
                child: BarButtonScope(
                  variant: buttonVariant,
                  outlineStyle: buttonVariant == UnaButtonVariant.outline
                      ? _solidDiscs(theme)
                      : null,
                  // A bar in a colour of its own — light on a dark scrim —
                  // draws its bare buttons in it too.
                  foregroundColor: foreground == theme.colorScheme.foreground
                      ? null
                      : foreground,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The height of a bar's toolbar at the text scale of [context], for a
/// style height of [height].
///
/// A style height is the height at the platform's own text size: it is a
/// floor, not a size, once the user has scaled the text. The toolbar keeps
/// its height for as long as a line of its title fits, which with the
/// shipped styles is up to a little over twice the text size, and is as
/// tall as that line from there on. At a scale of 1 or less it is exactly
/// [height].
double appBarToolbarHeight(BuildContext context, double height) {
  final scaler = MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
  if (scaler == TextScaler.noScaling) return height;
  final theme = UnaTheme.of(context);
  final style = theme.appBarTheme.titleStyle ?? theme.textTheme.large;
  final fontSize = style.fontSize ?? 14;
  final line = scaler.scale(fontSize) * (style.height ?? 1.2);
  return math.max(height, line.ceilToDouble());
}

/// A bar's content on what it stands on ([spec]): a panel, the soft scroll
/// edge of Liquid Glass, or the app's own surface.
///
/// With a [visibility], a panel or an edge is shown by that much, from 0
/// (a bare bar: only the content) to 1. It follows the animation at paint
/// time: nothing is rebuilt while it runs.
class AppBarSurface extends StatelessWidget {
  /// Creates the surface of a bar around [child].
  const AppBarSurface({
    required this.child,
    required this.spec,
    this.reserveHairline = true,
    this.padding = EdgeInsets.zero,
    this.visibility,
    this.custom,
    this.edgeBelow = 0,
    super.key,
  });

  /// What the bar stands on.
  final AppBarSurfaceSpec spec;

  /// The app's own surface, for [AppBarSurfaceKind.custom].
  final Widget? custom;

  /// Whether a point is kept under the content for the hairline, drawn or
  /// not, so the bar is as tall whatever it stands on.
  final bool reserveHairline;

  /// How far past the bar's own box its scroll edge reaches on Liquid
  /// Glass, or the app's own surface: a scaffold's banner under the bar.
  final double edgeBelow;

  /// The bar's content.
  final Widget child;

  /// Padding between the surface's edge and the content: the status bar.
  final EdgeInsets padding;

  /// How much of the surface shows, from 0 to 1. Null is all of it, always.
  final Animation<double>? visibility;

  @override
  Widget build(BuildContext context) {
    final visibility = this.visibility;
    final behind = switch (spec.kind) {
      AppBarSurfaceKind.panel => AppBarPanel(
        spec: spec,
        visibility: visibility,
      ),
      AppBarSurfaceKind.edge => LiquidGlassScrollEdge(
        color: spec.color,
        visibility: visibility,
      ),
      AppBarSurfaceKind.custom => custom,
    };
    return Stack(
      // The scroll edge reaches below the bar.
      clipBehavior: Clip.none,
      children: [
        if (behind != null)
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            bottom: spec.isPanel ? 0 : -edgeBelow,
            child: behind,
          ),
        Padding(
          // The hairline is added to the height rather than taken from
          // it, so a 64-point bar has 64 points for its content.
          padding: padding + EdgeInsets.only(bottom: reserveHairline ? 1 : 0),
          child: child,
        ),
      ],
    );
  }
}

/// A bar's panel, filling its box: the fill of [spec] over its blur of
/// what is behind, and its hairline along the bottom, shown by
/// [visibility].
class AppBarPanel extends StatelessWidget {
  /// Creates a panel from [spec].
  const AppBarPanel({required this.spec, this.visibility, super.key});

  /// The panel's fill, blur and hairline.
  final AppBarSurfaceSpec spec;

  /// How much of the panel shows, from 0 to 1. Null is all of it, always.
  final Animation<double>? visibility;

  @override
  Widget build(BuildContext context) {
    final visibility = this.visibility;
    final Widget fill = _FadingFill(
      visibility: visibility ?? kAlwaysCompleteAnimation,
      color: spec.color,
      borderColor: spec.borderColor,
      child: const SizedBox.expand(),
    );
    final filter = Backdrop.filterFor(
      blur: spec.blur,
      saturation: spec.saturation,
    );
    if (filter == null) return fill;
    return ClipRect(
      child: visibility == null
          ? BackdropFilter(filter: filter, child: fill)
          // Not an opacity around a filter: the filter's own result is
          // faded.
          : FadingBackdrop(visibility: visibility, filter: filter, child: fill),
    );
  }
}

/// The app's own surface under a bar: [builder]'s widget, which takes no
/// touches, built again whenever [listenable] says that what [stateOf]
/// answers has changed.
///
/// It is built during layout, as a `LayoutBuilder`'s child is, so a
/// `UnaSliverAppBar`, which learns where it is in its own layout, shows the
/// surface for the frame being drawn rather than the one before.
class AppBarCustomSurface extends StatelessWidget {
  /// Creates the app's surface under a bar.
  const AppBarCustomSurface({
    required this.builder,
    required this.listenable,
    required this.stateOf,
    super.key,
  });

  /// The app's builder.
  final UnaAppBarSurfaceBuilder builder;

  /// What tells that the bar's state has changed.
  final Listenable listenable;

  /// The bar's state, for a surface of the given size.
  final UnaAppBarSurfaceState Function(Size size) stateOf;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: _SurfaceBuilder(
      surfaceBuilder: builder,
      listenable: listenable,
      stateOf: stateOf,
    ),
  );
}

class _SurfaceBuilder extends AbstractLayoutBuilder<UnaAppBarSurfaceState> {
  const _SurfaceBuilder({
    required this.surfaceBuilder,
    required this.listenable,
    required this.stateOf,
  });

  final UnaAppBarSurfaceBuilder surfaceBuilder;
  final Listenable listenable;
  final UnaAppBarSurfaceState Function(Size size) stateOf;

  @override
  Widget Function(BuildContext context, UnaAppBarSurfaceState state)
  get builder =>
      (context, state) =>
          surfaceBuilder(context, state) ?? const SizedBox.shrink();

  @override
  _RenderSurfaceBuilder createRenderObject(BuildContext context) =>
      _RenderSurfaceBuilder(listenable, stateOf);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSurfaceBuilder renderObject,
  ) {
    renderObject
      ..listenable = listenable
      ..stateOf = stateOf;
  }
}

class _RenderSurfaceBuilder extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<UnaAppBarSurfaceState, RenderBox> {
  _RenderSurfaceBuilder(this._listenable, this._stateOf);

  Listenable get listenable => _listenable;
  Listenable _listenable;
  set listenable(Listenable value) {
    if (identical(value, _listenable)) return;
    if (attached) _listenable.removeListener(markNeedsLayout);
    _listenable = value;
    if (attached) _listenable.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  UnaAppBarSurfaceState Function(Size size) get stateOf => _stateOf;
  UnaAppBarSurfaceState Function(Size size) _stateOf;
  set stateOf(UnaAppBarSurfaceState Function(Size size) value) {
    if (value == _stateOf) return;
    _stateOf = value;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listenable.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _listenable.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  UnaAppBarSurfaceState get layoutInfo => _stateOf(constraints.biggest);

  @override
  void performLayout() {
    runLayoutCallback();
    size = constraints.biggest;
    child?.layout(BoxConstraints.tight(size));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child?.hitTest(result, position: position) ?? false;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child case final child?) context.paintChild(child, offset);
  }
}

/// A fill and a hairline under it, shown by [visibility].
class _FadingFill extends SingleChildRenderObjectWidget {
  const _FadingFill({
    required this.visibility,
    required this.color,
    required this.borderColor,
    required super.child,
  });

  final Animation<double> visibility;
  final Color color;
  final Color? borderColor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFadingFill(visibility, color, borderColor);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFadingFill renderObject,
  ) {
    renderObject
      ..visibility = visibility
      ..color = color
      ..borderColor = borderColor;
  }
}

class _RenderFadingFill extends RenderProxyBox {
  _RenderFadingFill(this._visibility, this._color, this._borderColor);

  Animation<double> get visibility => _visibility;
  Animation<double> _visibility;
  set visibility(Animation<double> value) {
    if (identical(value, _visibility)) return;
    if (attached) _visibility.removeListener(markNeedsPaint);
    _visibility = value;
    if (attached) _visibility.addListener(markNeedsPaint);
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
    _visibility.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _visibility.removeListener(markNeedsPaint);
    super.detach();
  }

  // A bar that shows its panel is in the way of what is under it, as a
  // filled box is.
  @override
  bool hitTestSelf(Offset position) => _visibility.value > 0;

  @override
  void paint(PaintingContext context, Offset offset) {
    final shown = _visibility.value.clamp(0.0, 1.0);
    if (shown > 0) {
      final rect = offset & size;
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
    super.paint(context, offset);
  }
}

/// A backdrop filter whose result is shown by [visibility].
///
/// Not an opacity around a filter: under an opacity layer a backdrop filter
/// samples that layer, which is empty. The filter's own output is faded.
class FadingBackdrop extends SingleChildRenderObjectWidget {
  /// Creates a backdrop filter shown by [visibility].
  const FadingBackdrop({
    required this.visibility,
    required this.filter,
    required super.child,
    super.key,
  });

  /// How much of the filter's result shows, from 0 to 1.
  final Animation<double> visibility;

  /// The filter at full strength.
  final ImageFilter filter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFadingBackdrop(visibility, filter);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderBackdropFilter renderObject,
  ) {
    (renderObject as _RenderFadingBackdrop)
      ..visibility = visibility
      ..base = filter;
  }
}

// A `RenderBackdropFilter`, so that whatever counts the backdrop filters on
// screen counts this one.
class _RenderFadingBackdrop extends RenderBackdropFilter {
  _RenderFadingBackdrop(this._visibility, this._base)
    : super(
        filter: Backdrop.faded(_base, _visibility.value) ?? _base,
        enabled: _visibility.value > 0,
      );

  Animation<double> get visibility => _visibility;
  Animation<double> _visibility;
  set visibility(Animation<double> value) {
    if (identical(value, _visibility)) return;
    if (attached) _visibility.removeListener(_follow);
    _visibility = value;
    if (attached) _visibility.addListener(_follow);
    _follow();
  }

  ImageFilter get base => _base;
  ImageFilter _base;
  set base(ImageFilter value) {
    if (identical(value, _base)) return;
    _base = value;
    _follow();
  }

  void _follow() {
    final shown = _visibility.value.clamp(0.0, 1.0);
    enabled = shown > 0;
    if (shown > 0) filter = Backdrop.faded(_base, shown)!;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _visibility.addListener(_follow);
    _follow();
  }

  @override
  void detach() {
    _visibility.removeListener(_follow);
    super.detach();
  }
}
