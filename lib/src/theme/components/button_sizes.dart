// The theme for an individual size of UnaButton.
import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'button_sizes.g.theme.dart';

/// {@template UnaButtonSizeTheme}
/// The metrics of one `UnaButton` size: its height, padding and icon size.
/// {@endtemplate}
@themeGen
@immutable
class UnaButtonSizeTheme with _$UnaButtonSizeTheme {
  /// {@macro UnaButtonSizeTheme}
  const UnaButtonSizeTheme({
    bool canMerge = true,
    required this.height,
    required this.padding,
    this.width,
    this.iconSize,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The button's height.
  final double height;

  /// The padding around the button's content.
  final EdgeInsetsGeometry padding;

  /// A fixed width. The icon sizes set it to make a square button. Null lets
  /// the button size itself to its content.
  final double? width;

  /// Size handed to icons inside the button, shadcn's
  /// `[&_svg:not([class*='size-'])]:size-4`.
  ///
  /// Null falls back to the ambient [IconTheme]; an icon that sets its own
  /// size always wins, as the `:not` in the reference selector does.
  final double? iconSize;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaButtonSizeTheme? lerp(
    UnaButtonSizeTheme? a,
    UnaButtonSizeTheme? b,
    double t,
  ) {
    return _$UnaButtonSizeTheme.lerp(a, b, t);
  }
}

/// {@template UnaButtonSizesTheme}
/// The theme for the predefined sizes of `UnaButton`.
/// {@endtemplate}
@themeGen
@immutable
class UnaButtonSizesTheme with _$UnaButtonSizesTheme {
  /// {@macro UnaButtonSizesTheme}
  const UnaButtonSizesTheme({
    bool canMerge = true,
    this.regular,
    this.sm,
    this.lg,
    this.icon,
    this.iconSm,
    this.iconLg,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The default size, shadcn's `size-default`.
  final UnaButtonSizeTheme? regular;

  /// The small size, shadcn's `size-sm`.
  final UnaButtonSizeTheme? sm;

  /// The large size, shadcn's `size-lg`.
  final UnaButtonSizeTheme? lg;

  /// The square sizes, shadcn's `size-icon`, `size-icon-sm` and
  /// `size-icon-lg`.
  ///
  /// Separate from [sm]/[lg] because the reference sizes an icon button's
  /// glyph independently of a text button's at the same step.
  final UnaButtonSizeTheme? icon;

  /// The small square size, shadcn's `size-icon-sm`. See [icon].
  final UnaButtonSizeTheme? iconSm;

  /// The large square size, shadcn's `size-icon-lg`. See [icon].
  final UnaButtonSizeTheme? iconLg;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaButtonSizesTheme? lerp(
    UnaButtonSizesTheme? a,
    UnaButtonSizesTheme? b,
    double t,
  ) => _$UnaButtonSizesTheme.lerp(a, b, t);
}
