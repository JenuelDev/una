import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'divider.g.theme.dart';

/// {@template UnaDividerTheme}
/// Theme for the `UnaDivider` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaDividerTheme with _$UnaDividerTheme {
  /// {@macro UnaDividerTheme}
  const UnaDividerTheme({
    bool canMerge = true,
    this.verticalMargin,
    this.horizontalMargin,
    this.thickness,
    this.color,
    this.borderRadius,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaDivider.color}
  final Color? color;

  /// {@macro UnaDivider.thickness}
  final double? thickness;

  /// The margin (or space) around the vertical divider.
  final EdgeInsetsGeometry? verticalMargin;

  /// The margin (or space) around the horizontal divider.
  final EdgeInsetsGeometry? horizontalMargin;

  /// {@macro UnaDivider.borderRadius}
  final BorderRadiusGeometry? borderRadius;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaDividerTheme? lerp(
    UnaDividerTheme? a,
    UnaDividerTheme? b,
    double t,
  ) => _$UnaDividerTheme.lerp(a, b, t);
}
