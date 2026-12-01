import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'pagination.g.theme.dart';

/// {@template UnaPaginationTheme}
/// Theme for the `UnaPagination` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaPaginationTheme with _$UnaPaginationTheme {
  /// {@macro UnaPaginationTheme}
  const UnaPaginationTheme({
    bool canMerge = true,
    this.gap,
    this.mainAxisAlignment,
    this.siblingCount,
    this.boundaryCount,
    this.showEdges,
    this.ellipsisTextStyle,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The gap between pagination items.
  final double? gap;

  /// {@macro UnaPagination.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@macro UnaPagination.siblingCount}
  final int? siblingCount;

  /// {@macro UnaPagination.boundaryCount}
  final int? boundaryCount;

  /// {@macro UnaPagination.showEdges}
  final bool? showEdges;

  /// The style of the ellipsis shown in place of skipped pages.
  final TextStyle? ellipsisTextStyle;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaPaginationTheme? lerp(
    UnaPaginationTheme? a,
    UnaPaginationTheme? b,
    double t,
  ) => _$UnaPaginationTheme.lerp(a, b, t);
}
