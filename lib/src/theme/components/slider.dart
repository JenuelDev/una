import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';

part 'slider.g.theme.dart';

/// {@template UnaSliderTheme}
/// Theme for the `UnaSlider` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaSliderTheme with _$UnaSliderTheme {
  /// {@macro UnaSliderTheme}
  const UnaSliderTheme({
    bool canMerge = true,
    this.liquidGlass,
    this.min,
    this.max,
    this.mouseCursor,
    this.disabledMouseCursor,
    this.thumbColor,
    this.disabledThumbColor,
    this.thumbBorderColor,
    this.disabledThumbBorderColor,
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.disabledActiveTrackColor,
    this.disabledInactiveTrackColor,
    this.trackHeight,
    this.thumbRadius,
    this.thumbPressScale,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// Whether the slider draws with Liquid Glass, over
  /// `UnaThemeData.liquidGlass.mode`; null follows the theme.
  final LiquidGlassMode? liquidGlass;

  /// {@macro UnaSlider.min}
  final double? min;

  /// {@macro UnaSlider.max}
  final double? max;

  /// {@macro UnaSlider.mouseCursor}
  final MouseCursor? mouseCursor;

  /// {@macro UnaSlider.disabledMouseCursor}
  final MouseCursor? disabledMouseCursor;

  /// {@macro UnaSlider.thumbColor}
  final Color? thumbColor;

  /// {@macro UnaSlider.disabledThumbColor}
  final Color? disabledThumbColor;

  /// {@macro UnaSlider.thumbBorderColor}
  final Color? thumbBorderColor;

  /// {@macro UnaSlider.disabledThumbBorderColor}
  final Color? disabledThumbBorderColor;

  /// {@macro UnaSlider.activeTrackColor}
  final Color? activeTrackColor;

  /// {@macro UnaSlider.inactiveTrackColor}
  final Color? inactiveTrackColor;

  /// {@macro UnaSlider.disabledActiveTrackColor}
  final Color? disabledActiveTrackColor;

  /// {@macro UnaSlider.disabledInactiveTrackColor}
  final Color? disabledInactiveTrackColor;

  /// {@macro UnaSlider.trackHeight}
  final double? trackHeight;

  /// {@macro UnaSlider.thumbRadius}
  final double? thumbRadius;

  /// The scale of a thumb while it is dragged; a paint-time transform that
  /// springs back on release. Defaults to a growth four times the theme's
  /// press shrink (1.12 for `Motion.lively`); 1 disables it.
  final double? thumbPressScale;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaSliderTheme? lerp(
    UnaSliderTheme? a,
    UnaSliderTheme? b,
    double t,
  ) => _$UnaSliderTheme.lerp(a, b, t);
}
