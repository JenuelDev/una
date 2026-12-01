import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'collapsible.g.theme.dart';

/// {@template UnaCollapsibleTheme}
/// Theme for the `UnaCollapsible` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaCollapsibleTheme with _$UnaCollapsibleTheme {
  /// {@macro UnaCollapsibleTheme}
  const UnaCollapsibleTheme({
    bool canMerge = true,
    this.crossAxisAlignment,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaCollapsible.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaCollapsibleTheme? lerp(
    UnaCollapsibleTheme? a,
    UnaCollapsibleTheme? b,
    double t,
  ) => _$UnaCollapsibleTheme.lerp(a, b, t);
}
