import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/motion.dart';

part 'progress_bar.g.theme.dart';

/// {@template UnaProgressBarTheme}
/// Theme for the `UnaProgressBar` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaProgressBarTheme with _$UnaProgressBarTheme {
  /// {@macro UnaProgressBarTheme}
  const UnaProgressBarTheme({
    bool canMerge = true,
    this.trackColor,
    this.color,
    this.borderRadius,
    this.innerBorderRadius,
    this.spring,
    this.height,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaProgressBar.trackColor}
  final Color? trackColor;

  /// {@macro UnaProgressBar.color}
  final Color? color;

  /// {@macro UnaProgressBar.borderRadius}
  final BorderRadius? borderRadius;

  /// {@macro UnaProgressBar.innerBorderRadius}
  final BorderRadius? innerBorderRadius;

  /// The spring a determinate bar glides to a new value with. Defaults to the
  /// theme's `Motion.smooth`; `MotionSpring.instant` moves it at once.
  final MotionSpring? spring;

  /// {@macro UnaProgressBar.height}
  final double? height;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaProgressBarTheme? lerp(
    UnaProgressBarTheme? a,
    UnaProgressBarTheme? b,
    double t,
  ) => _$UnaProgressBarTheme.lerp(a, b, t);
}
