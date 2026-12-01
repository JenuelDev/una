import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/components/spinner.dart';

part 'spinner.g.theme.dart';

/// {@template UnaSpinnerTheme}
/// Theme for the `UnaSpinner` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaSpinnerTheme with _$UnaSpinnerTheme {
  /// {@macro UnaSpinnerTheme}
  const UnaSpinnerTheme({
    bool canMerge = true,
    this.variant,
    this.color,
    this.trackColor,
    this.size,
    this.strokeWidth,
    this.duration,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaSpinner.variant}
  ///
  /// Set here, it is the look of every spinner below that does not choose
  /// one: a button's `loading` spinner, a toast's, a search field's.
  final UnaSpinnerVariant? variant;

  /// {@macro UnaSpinner.color}
  final Color? color;

  /// {@macro UnaSpinner.trackColor}
  final Color? trackColor;

  /// {@macro UnaSpinner.size}
  final double? size;

  /// {@macro UnaSpinner.strokeWidth}
  final double? strokeWidth;

  /// {@macro UnaSpinner.duration}
  final Duration? duration;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaSpinnerTheme? lerp(
    UnaSpinnerTheme? a,
    UnaSpinnerTheme? b,
    double t,
  ) => _$UnaSpinnerTheme.lerp(a, b, t);
}
