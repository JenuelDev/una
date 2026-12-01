import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'icon_tile.g.theme.dart';

/// The theme of `UnaIconTile`: every value the widget does not set itself.
@themeGen
@immutable
class UnaIconTileTheme with _$UnaIconTileTheme {
  /// Creates a theme; a null field falls back to the app theme's.
  const UnaIconTileTheme({
    bool canMerge = true,
    this.size,
    this.iconSize,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The tile's width and height.
  final double? size;

  /// The size of the icon inside it.
  final double? iconSize;

  /// The corner radius.
  final BorderRadius? borderRadius;

  /// The tile's fill.
  final Color? backgroundColor;

  /// The icon's colour.
  final Color? foregroundColor;

  /// Linearly interpolates between two themes.
  static UnaIconTileTheme? lerp(
    UnaIconTileTheme? a,
    UnaIconTileTheme? b,
    double t,
  ) => _$UnaIconTileTheme.lerp(a, b, t);
}
