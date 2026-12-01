import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'tooltip.g.theme.dart';

/// {@template UnaTooltipTheme}
/// Theme for the `UnaTooltip` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaTooltipTheme with _$UnaTooltipTheme {
  /// {@macro UnaTooltipTheme}
  const UnaTooltipTheme({
    bool canMerge = true,
    this.waitDuration,
    this.showDuration,
    this.padding,
    this.decoration,
    this.anchor,
    this.longPressDuration,
    this.textStyle,
    this.maxWidth,
    this.showArrow,
    this.arrowSize,
    this.arrowRadius,
    this.filter,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaTooltip.waitDuration}
  final Duration? waitDuration;

  /// {@macro UnaTooltip.showDuration}
  final Duration? showDuration;

  /// {@macro UnaTooltip.anchor}
  final AnchorBase? anchor;

  /// {@macro UnaTooltip.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaTooltip.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaTooltip.longPressDuration}
  final Duration? longPressDuration;

  /// The text style of the tooltip's content, `text-xs` on the inverted
  /// surface's `text-background`.
  final TextStyle? textStyle;

  /// The widest the tooltip may grow, `max-w-xs`.
  final double? maxWidth;

  /// {@macro UnaTooltip.showArrow}
  final bool? showArrow;

  /// The edge length of the arrow's rotated square, `size-2.5`.
  final double? arrowSize;

  /// The corner radius of the arrow's tip, `rounded-[2px]` — zero in the
  /// square styles.
  final double? arrowRadius;

  /// {@macro UnaTooltip.filter}
  final ImageFilter? filter;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaTooltipTheme? lerp(
    UnaTooltipTheme? a,
    UnaTooltipTheme? b,
    double t,
  ) => _$UnaTooltipTheme.lerp(a, b, t);
}
