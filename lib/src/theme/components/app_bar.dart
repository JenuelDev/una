import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';

part 'app_bar.g.theme.dart';

/// When an app bar shows its surface: its panel (the fill, the blur of
/// what scrolls beneath and the hairline under it) or, for a bar of Liquid
/// Glass with no title, its soft scroll edge.
enum UnaAppBarSurfaceBehavior {
  /// The surface is always there.
  always,

  /// The bar is bare while the page is at its top and takes its surface
  /// once content has scrolled under it — the way a large title sits on
  /// the page until the page moves.
  whenScrolled,
}

/// The theme of `UnaAppBar`: every value the widget does not set itself.
@themeGen
@immutable
class UnaAppBarTheme with _$UnaAppBarTheme {
  /// Creates a theme; a null field falls back to the app theme's.
  const UnaAppBarTheme({
    bool canMerge = true,
    this.liquidGlass,
    this.translucent,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.blur,
    this.saturation,
    this.padding,
    this.maxWidth,
    this.gap,
    this.titleStyle,
    this.centerTitle,
    this.surfaceBehavior,
    this.largeTitleStyle,
    this.expandedHeight,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// Whether the app bar draws with Liquid Glass, over
  /// `UnaThemeData.liquidGlass.mode`; null follows the theme.
  final LiquidGlassMode? liquidGlass;

  /// Whether the bar's surface is translucent: the page under it blurred
  /// and tinted with the bar's colour. False is a bar of its colour,
  /// opaque. A top bar's setting only; see `UnaAppBar.translucent`.
  ///
  /// Null follows the material: a bar of Liquid Glass is translucent, and
  /// una's own bar is where its [backgroundColor] is.
  final bool? translucent;

  /// The bar's height, not counting the safe area above it.
  final double? height;

  /// The bar's colour. A translucent one blurs what scrolls beneath; a
  /// bar that is not [translucent] is filled with it at full opacity.
  final Color? backgroundColor;

  /// The colour of the bar's icons and text.
  final Color? foregroundColor;

  /// The colour of the hairline under the bar.
  final Color? borderColor;

  /// The sigma of the backdrop blur under una's own bar when it is
  /// translucent.
  final double? blur;

  /// How much the backdrop is saturated.
  final double? saturation;

  /// Padding around the bar's content.
  final EdgeInsetsGeometry? padding;

  /// The widest the bar's content grows before it is centred.
  final double? maxWidth;

  /// The gap between the bar's leading, middle and trailing parts.
  final double? gap;

  /// The style of the bar's title.
  final TextStyle? titleStyle;

  /// Whether the title is centred in the bar rather than set after the
  /// leading widget.
  final bool? centerTitle;

  /// When a bar shows its panel. The soft scroll edge of a bar of Liquid
  /// Glass with no title does not ask the theme, nor does the panel of
  /// una's own `UnaSliverAppBar` with no title: each shows once the page has
  /// scrolled under it, unless the bar itself says
  /// [UnaAppBarSurfaceBehavior.always].
  final UnaAppBarSurfaceBehavior? surfaceBehavior;

  /// The style of the large title of a `UnaSliverAppBar.large`, under
  /// `UnaSliverAppBar.largeTitleStyle`. The small title in the collapsed bar
  /// keeps [titleStyle] and [foregroundColor].
  final TextStyle? largeTitleStyle;

  /// The height of the area under the toolbar of a `UnaSliverAppBar.large`
  /// while it is fully expanded. Null fits the large title, with the layout
  /// gap above and below it.
  final double? expandedHeight;

  /// Linearly interpolates between two themes.
  static UnaAppBarTheme? lerp(UnaAppBarTheme? a, UnaAppBarTheme? b, double t) =>
      _$UnaAppBarTheme.lerp(a, b, t);
}
