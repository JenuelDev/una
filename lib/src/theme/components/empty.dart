import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'empty.g.theme.dart';

/// {@template UnaEmptyTheme}
/// Theme for the `UnaEmpty` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaEmptyTheme with _$UnaEmptyTheme {
  /// {@macro UnaEmptyTheme}
  const UnaEmptyTheme({
    bool canMerge = true,
    this.padding,
    this.gap,
    this.iconSize,
    this.iconColor,
    this.titleStyle,
    this.descriptionStyle,
    this.crossAxisAlignment,
    this.mainAxisAlignment,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaEmpty.padding}
  final EdgeInsetsGeometry? padding;

  /// The vertical gap between the icon, title, description and actions.
  final double? gap;

  /// {@macro UnaEmpty.iconSize}
  final double? iconSize;

  /// The color applied to the icon.
  final Color? iconColor;

  /// {@macro UnaEmpty.titleStyle}
  final TextStyle? titleStyle;

  /// {@macro UnaEmpty.descriptionStyle}
  final TextStyle? descriptionStyle;

  /// {@macro UnaEmpty.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaEmpty.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaEmptyTheme? lerp(
    UnaEmptyTheme? a,
    UnaEmptyTheme? b,
    double t,
  ) => _$UnaEmptyTheme.lerp(a, b, t);
}
