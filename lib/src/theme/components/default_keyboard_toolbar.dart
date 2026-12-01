import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'default_keyboard_toolbar.g.theme.dart';

/// {@template UnaDefaultKeyboardToolbarTheme}
/// Theme for the `UnaDefaultKeyboardToolbar` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaDefaultKeyboardToolbarTheme with _$UnaDefaultKeyboardToolbarTheme {
  /// {@macro UnaDefaultKeyboardToolbarTheme}
  const UnaDefaultKeyboardToolbarTheme({
    bool canMerge = true,
    this.backgroundColor,
    this.doneText,
    this.showPreviousButton,
    this.showNextButton,
    this.showDoneButton,
    this.hideThreshold,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaDefaultKeyboardToolbar.backgroundColor}
  final Color? backgroundColor;

  /// {@macro UnaDefaultKeyboardToolbar.doneText}
  final String? doneText;

  /// {@macro UnaDefaultKeyboardToolbar.showPreviousButton}
  final bool? showPreviousButton;

  /// {@macro UnaDefaultKeyboardToolbar.showNextButton}
  final bool? showNextButton;

  /// {@macro UnaDefaultKeyboardToolbar.showDoneButton}
  final bool? showDoneButton;

  /// {@macro UnaKeyboardToolbar.hideThreshold}
  final double? hideThreshold;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaDefaultKeyboardToolbarTheme? lerp(
    UnaDefaultKeyboardToolbarTheme? a,
    UnaDefaultKeyboardToolbarTheme? b,
    double t,
  ) => _$UnaDefaultKeyboardToolbarTheme.lerp(a, b, t);
}
