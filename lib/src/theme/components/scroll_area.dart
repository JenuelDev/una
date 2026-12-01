import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'scroll_area.g.theme.dart';

/// {@template UnaScrollAreaTheme}
/// Theme for `UnaScrollArea` and `UnaScrollbar`.
/// {@endtemplate}
@themeGen
@immutable
class UnaScrollAreaTheme with _$UnaScrollAreaTheme {
  /// {@macro UnaScrollAreaTheme}
  const UnaScrollAreaTheme({
    bool canMerge = true,
    this.thickness,
    this.crossAxisMargin,
    this.mainAxisMargin,
    this.radius,
    this.thumbColor,
    this.thumbVisibility,
    this.fadeDuration,
    this.timeToFade,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaScrollbar.thickness}
  final double? thickness;

  /// {@macro UnaScrollbar.crossAxisMargin}
  final double? crossAxisMargin;

  /// {@macro UnaScrollbar.mainAxisMargin}
  final double? mainAxisMargin;

  /// {@macro UnaScrollbar.radius}
  final Radius? radius;

  /// {@macro UnaScrollbar.thumbColor}
  final Color? thumbColor;

  /// {@macro UnaScrollbar.thumbVisibility}
  final bool? thumbVisibility;

  /// {@macro UnaScrollbar.fadeDuration}
  final Duration? fadeDuration;

  /// {@macro UnaScrollbar.timeToFade}
  final Duration? timeToFade;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaScrollAreaTheme? lerp(
    UnaScrollAreaTheme? a,
    UnaScrollAreaTheme? b,
    double t,
  ) => _$UnaScrollAreaTheme.lerp(a, b, t);
}
