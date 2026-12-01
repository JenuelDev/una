import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'swipe_actions.g.theme.dart';

/// The theme of `UnaSwipeActions`.
///
/// ```dart
/// UnaThemeData(
///   swipeActionsTheme: const UnaSwipeActionsTheme(edgeShadowWidth: 0),
/// )
/// ```
@themeGen
@immutable
class UnaSwipeActionsTheme with _$UnaSwipeActionsTheme {
  /// Creates a theme; a null field falls back to the app theme's.
  const UnaSwipeActionsTheme({
    bool canMerge = true,
    this.edgeShadowColor,
    this.edgeShadowWidth,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The colour of the shadow the row casts onto the uncovered actions, at
  /// the row's edge. It fades out over [edgeShadowWidth]. Defaults to a
  /// light black wash, darker in a dark theme.
  final Color? edgeShadowColor;

  /// How far the edge shadow reaches into the actions. Zero draws none.
  final double? edgeShadowWidth;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaSwipeActionsTheme? lerp(
    UnaSwipeActionsTheme? a,
    UnaSwipeActionsTheme? b,
    double t,
  ) => _$UnaSwipeActionsTheme.lerp(a, b, t);
}
