import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'badge.g.theme.dart';

/// {@template UnaBadgeTheme}
/// Theme for the `UnaBadge` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaBadgeTheme with _$UnaBadgeTheme {
  /// {@macro UnaBadgeTheme}
  const UnaBadgeTheme({
    bool canMerge = true,
    this.borderRadius,
    this.borderColor,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.textStyle,
    this.iconSize,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaBadge.borderRadius}
  final BorderRadius? borderRadius;

  /// The colour of the badge's outline; null draws none.
  final Color? borderColor;

  /// {@macro UnaBadge.backgroundColor}
  final Color? backgroundColor;

  /// {@macro UnaBadge.foregroundColor}
  final Color? foregroundColor;

  /// {@macro UnaBadge.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaBadge.textStyle}
  final TextStyle? textStyle;

  /// The size of the badge's icons. Defaults to 12.
  final double? iconSize;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaBadgeTheme? lerp(
    UnaBadgeTheme? a,
    UnaBadgeTheme? b,
    double t,
  ) => _$UnaBadgeTheme.lerp(a, b, t);
}
