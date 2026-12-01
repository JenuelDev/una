import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'otp_field.g.theme.dart';

/// {@template UnaOtpFieldTheme}
/// Theme for the `UnaOtpField` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaOtpFieldTheme with _$UnaOtpFieldTheme {
  /// {@macro UnaOtpFieldTheme}
  const UnaOtpFieldTheme({
    bool canMerge = true,
    this.gap,
    this.style,
    this.width,
    this.height,
    this.padding,
    this.decoration,
    this.firstBorderRadius,
    this.lastBorderRadius,
    this.singleBorderRadius,
    this.middleBorderRadius,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaOtpField.gap}
  final double? gap;

  /// {@macro UnaOtpFieldSlot.style}
  final TextStyle? style;

  /// {@macro UnaOtpFieldSlot.width}
  final double? width;

  /// {@macro UnaOtpFieldSlot.height}
  final double? height;

  /// {@macro UnaOtpFieldSlot.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaOtpFieldSlot.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaOtpFieldSlot.firstBorderRadius}
  final BorderRadius? firstBorderRadius;

  /// {@macro UnaOtpFieldSlot.lastBorderRadius}
  final BorderRadius? lastBorderRadius;

  /// {@macro UnaOtpFieldSlot.singleBorderRadius}
  final BorderRadius? singleBorderRadius;

  /// {@macro UnaOtpFieldSlot.middleBorderRadius}
  final BorderRadius? middleBorderRadius;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaOtpFieldTheme? lerp(
    UnaOtpFieldTheme? a,
    UnaOtpFieldTheme? b,
    double t,
  ) => _$UnaOtpFieldTheme.lerp(a, b, t);
}
