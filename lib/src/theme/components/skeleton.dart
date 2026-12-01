import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'skeleton.g.theme.dart';

/// {@template UnaSkeletonTheme}
/// Theme for the `UnaSkeleton` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaSkeletonTheme with _$UnaSkeletonTheme {
  /// {@macro UnaSkeletonTheme}
  const UnaSkeletonTheme({
    bool canMerge = true,
    this.color,
    this.highlightColor,
    this.borderRadius,
    this.duration,
    this.curve,
    this.animate,
    this.shimmer,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaSkeleton.color}
  final Color? color;

  /// {@macro UnaSkeleton.highlightColor}
  final Color? highlightColor;

  /// {@macro UnaSkeleton.borderRadius}
  final BorderRadiusGeometry? borderRadius;

  /// The duration of one pulse, or of one pass of the shimmer with the
  /// pause after it.
  final Duration? duration;

  /// The curve of the pulse, or of the shimmer's travel.
  final Curve? curve;

  /// {@macro UnaSkeleton.animate}
  final bool? animate;

  /// {@template UnaSkeleton.shimmer}
  /// Whether the skeleton shimmers — a band of the highlight colour sweeping
  /// across it — instead of pulsing as a whole. Defaults to the theme's
  /// `Motion.shimmer`.
  /// {@endtemplate}
  final bool? shimmer;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaSkeletonTheme? lerp(
    UnaSkeletonTheme? a,
    UnaSkeletonTheme? b,
    double t,
  ) => _$UnaSkeletonTheme.lerp(a, b, t);
}
