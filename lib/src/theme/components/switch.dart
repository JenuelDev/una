import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'switch.g.theme.dart';

/// {@template UnaSwitchTheme}
/// Theme for the `UnaSwitch` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaSwitchTheme with _$UnaSwitchTheme {
  /// {@macro UnaSwitchTheme}
  const UnaSwitchTheme({
    bool canMerge = true,
    this.liquidGlass,
    this.thumbColor,
    this.uncheckedTrackColor,
    this.checkedTrackColor,
    this.width,
    this.height,
    this.margin,
    this.thumbStretch,
    this.decoration,
    this.padding,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// Whether the switch draws with Liquid Glass, over
  /// `UnaThemeData.liquidGlass.mode`; null follows the theme.
  final LiquidGlassMode? liquidGlass;

  /// {@macro UnaSwitch.thumbColor}
  final Color? thumbColor;

  /// {@macro UnaSwitch.uncheckedTrackColor}
  final Color? uncheckedTrackColor;

  /// {@macro UnaSwitch.checkedTrackColor}
  final Color? checkedTrackColor;

  /// {@macro UnaSwitch.width}
  final double? width;

  /// {@macro UnaSwitch.height}
  final double? height;

  /// {@macro UnaSwitch.margin}
  final double? margin;

  /// How far the thumb stretches as it crosses the track, as a fraction of
  /// its size: 0.25 makes it a quarter wider mid-travel. Defaults to 0.25, and
  /// to 0 with reduced motion.
  final double? thumbStretch;

  /// {@macro UnaSwitch.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaSwitch.padding}
  final EdgeInsetsGeometry? padding;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaSwitchTheme? lerp(
    UnaSwitchTheme? a,
    UnaSwitchTheme? b,
    double t,
  ) => _$UnaSwitchTheme.lerp(a, b, t);
}
