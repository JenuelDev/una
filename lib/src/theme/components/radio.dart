import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'radio.g.theme.dart';

/// {@template UnaRadioTheme}
/// Theme for the `UnaRadio` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaRadioTheme with _$UnaRadioTheme {
  /// {@macro UnaRadioTheme}
  const UnaRadioTheme({
    bool canMerge = true,
    this.color,
    this.decoration,
    this.checkedDecoration,
    this.size,
    this.padding,
    this.circleSize,
    this.axis,
    this.spacing,
    this.runSpacing,
    this.alignment,
    this.runAlignment,
    this.crossAxisAlignment,
    this.radioPadding,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaRadio.color}
  final Color? color;

  /// {@macro UnaRadio.size}
  final double? size;

  /// {@macro UnaRadio.decoration}
  final UnaDecoration? decoration;

  /// The decoration while selected, when it differs from [decoration]: the
  /// reference fills the circle with the primary (`data-checked:bg-primary
  /// data-checked:border-primary`) and draws a primary-foreground dot, so the
  /// selected radio cannot keep the unchecked outline. Null means "same as
  /// [decoration]".
  final UnaDecoration? checkedDecoration;

  /// {@macro UnaRadio.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaRadio.circleSize}
  final double? circleSize;

  /// {@macro UnaRadioGroup.axis}
  final Axis? axis;

  /// {@macro UnaRadioGroup.spacing}
  final double? spacing;

  /// {@macro UnaRadioGroup.runSpacing}
  final double? runSpacing;

  /// {@macro UnaRadioGroup.alignment}
  final WrapAlignment? alignment;

  /// {@macro UnaRadioGroup.runAlignment}
  final WrapAlignment? runAlignment;

  /// {@macro UnaRadioGroup.crossAxisAlignment}
  final WrapCrossAlignment? crossAxisAlignment;

  /// {@macro UnaRadio.radioPadding}
  final EdgeInsetsGeometry? radioPadding;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaRadioTheme? lerp(
    UnaRadioTheme? a,
    UnaRadioTheme? b,
    double t,
  ) => _$UnaRadioTheme.lerp(a, b, t);
}
