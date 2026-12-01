import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'select.g.theme.dart';

/// {@template UnaSelectTheme}
/// Theme for the `UnaSelect` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaSelectTheme with _$UnaSelectTheme {
  /// {@macro UnaSelectTheme}
  const UnaSelectTheme({
    bool canMerge = true,
    this.decoration,
    this.placeholderStyle,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.minHeight,
    this.padding,
    this.optionsPadding,
    this.anchor,
    this.searchPadding,
    this.clearSearchOnClose,
    this.shadows,
    this.filter,
    this.popoverDecoration,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaSelect.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaSelect.placeholderStyle}
  final TextStyle? placeholderStyle;

  /// {@macro UnaSelect.minWidth}
  final double? minWidth;

  /// {@macro UnaSelect.maxWidth}
  final double? maxWidth;

  /// {@macro UnaSelect.maxHeight}
  final double? maxHeight;

  /// {@macro UnaSelect.minHeight}
  final double? minHeight;

  /// {@macro UnaSelect.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaSelect.optionsPadding}
  final EdgeInsetsGeometry? optionsPadding;

  /// {@macro UnaSelect.anchor}
  final AnchorBase? anchor;

  /// {@macro UnaSelect.searchPadding}
  final EdgeInsetsGeometry? searchPadding;

  /// {@macro UnaSelect.clearSearchOnClose}
  final bool? clearSearchOnClose;

  /// {@macro UnaPopover.filter}
  final ImageFilter? filter;

  /// The decoration of the options popover, as opposed to [decoration] which
  /// styles the trigger. Menus can carry their own palette (see
  /// `UnaThemeData.menuColorScheme`), so the options surface cannot simply
  /// fall back to the page's `UnaPopoverTheme`.
  final UnaDecoration? popoverDecoration;

  /// {@macro UnaPopover.shadows}
  final List<BoxShadow>? shadows;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaSelectTheme? lerp(
    UnaSelectTheme? a,
    UnaSelectTheme? b,
    double t,
  ) => _$UnaSelectTheme.lerp(a, b, t);

  // The generated `==` compares lists by identity, so a theme built with a
  // non-const list would never equal its own rebuild, and UnaAnimatedTheme
  // would re-lerp on every frame. Compare the lists by value, then let the
  // generated `==` compare everything else against a copy that shares them.
  @override
  bool operator ==(Object other) =>
      other is UnaSelectTheme &&
      listEquals(shadows, other.shadows) &&
      super == other.copyWith(shadows: shadows);

  // Equal themes must hash alike, and the lists may differ in identity.
  @override
  int get hashCode => Object.hash(
    runtimeType,
    Object.hashAll(shadows ?? const []),
  );
}
