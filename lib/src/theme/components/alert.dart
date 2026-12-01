import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'alert.g.theme.dart';

/// {@template UnaAlertTheme}
/// Theme for the `UnaAlert` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaAlertTheme with _$UnaAlertTheme {
  /// {@macro UnaAlertTheme}
  const UnaAlertTheme({
    bool canMerge = true,
    this.decoration,
    this.iconPadding,
    this.iconColor,
    this.iconSize,
    this.titleStyle,
    this.descriptionStyle,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.gap,
    this.successColor,
    this.successBackgroundColor,
    this.warningColor,
    this.warningBackgroundColor,
    this.infoColor,
    this.infoBackgroundColor,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaAlert.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaAlert.iconPadding}
  final EdgeInsetsGeometry? iconPadding;

  /// {@macro UnaAlert.iconColor}
  final Color? iconColor;

  /// {@macro UnaAlert.titleStyle}
  final TextStyle? titleStyle;

  /// {@macro UnaAlert.descriptionStyle}
  final TextStyle? descriptionStyle;

  /// {@macro UnaAlert.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@macro UnaAlert.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaAlert.iconSize}
  final double? iconSize;

  /// {@macro UnaAlert.gap}
  final double? gap;

  /// The colour of a success alert's icon and edge. Read from the primary
  /// alert theme: the tinted variants are that alert in another colour.
  final Color? successColor;

  /// The fill of a success alert.
  final Color? successBackgroundColor;

  /// The colour of a warning alert's icon and edge.
  final Color? warningColor;

  /// The fill of a warning alert.
  final Color? warningBackgroundColor;

  /// The colour of an info alert's icon and edge.
  final Color? infoColor;

  /// The fill of an info alert.
  final Color? infoBackgroundColor;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaAlertTheme? lerp(
    UnaAlertTheme? a,
    UnaAlertTheme? b,
    double t,
  ) => _$UnaAlertTheme.lerp(a, b, t);
}
