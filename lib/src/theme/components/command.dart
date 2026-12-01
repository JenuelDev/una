import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'command.g.theme.dart';

/// {@template UnaCommandTheme}
/// Theme for the `UnaCommand` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaCommandTheme with _$UnaCommandTheme {
  /// {@macro UnaCommandTheme}
  const UnaCommandTheme({
    bool canMerge = true,
    this.liquidGlass,
    this.backgroundColor,
    this.decoration,
    this.padding,
    this.searchPadding,
    this.optionsPadding,
    this.groupHeadingStyle,
    this.groupHeadingPadding,
    this.itemPadding,
    this.itemTextStyle,
    this.itemSelectedBackgroundColor,
    this.itemSelectedForegroundColor,
    this.itemForegroundColor,
    this.itemBorderRadius,
    this.itemGap,
    this.height,
    this.width,
    this.emptyPadding,
    this.emptyTextStyle,
    this.searchDecoration,
    this.searchHeight,
    this.searchIconColor,
    this.searchIconSize,
    this.searchGap,
    this.searchInputPadding,
    this.listMaxHeight,
    this.groupPadding,
    this.dialogItemBorderRadius,
    this.itemIconSize,
    this.surfaceFilter,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// Whether the command palette in a dialog draws with Liquid Glass, over
  /// `UnaThemeData.liquidGlass.mode`; null follows the theme.
  final LiquidGlassMode? liquidGlass;

  /// {@macro UnaCommand.backgroundColor}
  final Color? backgroundColor;

  /// {@macro UnaCommand.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaCommand.padding}
  final EdgeInsetsGeometry? padding;

  /// The padding around the search field.
  final EdgeInsetsGeometry? searchPadding;

  /// The padding around the scrollable option list.
  final EdgeInsetsGeometry? optionsPadding;

  /// The style of a `UnaCommandGroup` heading.
  final TextStyle? groupHeadingStyle;

  /// The padding around a `UnaCommandGroup` heading.
  final EdgeInsetsGeometry? groupHeadingPadding;

  /// The padding inside a `UnaCommandItem`.
  final EdgeInsetsGeometry? itemPadding;

  /// The text style of a `UnaCommandItem`.
  final TextStyle? itemTextStyle;

  /// The background color of the highlighted item.
  final Color? itemSelectedBackgroundColor;

  /// The content color of the highlighted item.
  final Color? itemSelectedForegroundColor;

  /// The content color of a non-highlighted item.
  final Color? itemForegroundColor;

  /// The corner radius of an item.
  final BorderRadiusGeometry? itemBorderRadius;

  /// The gap between an item's leading widget, label and trailing widget.
  final double? itemGap;

  /// {@macro UnaCommand.height}
  final double? height;

  /// {@macro UnaCommand.width}
  final double? width;

  /// The padding around the empty state.
  final EdgeInsetsGeometry? emptyPadding;

  /// The style of the empty state's text, `.cn-command-empty`'s `text-sm`.
  final TextStyle? emptyTextStyle;

  /// The decoration of the box around the search field — shadcn's
  /// `.cn-command-input-group`: an `--input` wash inside a soft outline,
  /// with no focus ring.
  final UnaDecoration? searchDecoration;

  /// The height of the search box, `.cn-command-input-group`'s `h-8!`.
  final double? searchHeight;

  /// The colour of the search icon (`.cn-command-input-icon`'s `opacity-50`
  /// over the addon's muted foreground).
  final Color? searchIconColor;

  /// The size of the search icon, `size-4`.
  final double? searchIconSize;

  /// The gap between the search icon and the input's text.
  final double? searchGap;

  /// The padding inside the search box, around icon and text.
  final EdgeInsetsGeometry? searchInputPadding;

  /// The tallest the scrollable list may grow, `.cn-command-list`'s
  /// `max-h-72`. The palette shrinks below it when the results are shorter.
  final double? listMaxHeight;

  /// The padding around each group of items, `.cn-command-group`'s `p-1`.
  final EdgeInsetsGeometry? groupPadding;

  /// The corner radius of an item inside a command *dialog*, where shadcn
  /// rounds a step past the inline [itemBorderRadius]
  /// (`in-data-[slot=dialog-content]:rounded-lg!`).
  final BorderRadiusGeometry? dialogItemBorderRadius;

  /// The size of an item's leading icon,
  /// `[&_svg:not([class*='size-'])]:size-4`.
  final double? itemIconSize;

  /// {@macro UnaCommand.surfaceFilter}
  final ImageFilter? surfaceFilter;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaCommandTheme? lerp(
    UnaCommandTheme? a,
    UnaCommandTheme? b,
    double t,
  ) => _$UnaCommandTheme.lerp(a, b, t);
}
