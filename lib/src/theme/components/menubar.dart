import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/utils/border.dart';

part 'menubar.g.theme.dart';

/// {@template UnaMenubarTheme}
/// Theme for the `UnaMenubar` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaMenubarTheme with _$UnaMenubarTheme {
  /// {@macro UnaMenubarTheme}
  const UnaMenubarTheme({
    bool canMerge = true,
    this.borderRadius,
    this.padding,
    this.backgroundColor,
    this.border,
    this.constraints,
    this.contextMenuPadding,
    this.shadows,
    this.decoration,
    this.filter,
    this.anchor,
    this.buttonVariant,
    this.buttonSize,
    this.buttonMouseCursor,
    this.buttonWidth,
    this.buttonHeight,
    this.buttonPadding,
    this.buttonBackgroundColor,
    this.buttonSelectedBackgroundColor,
    this.buttonHoverBackgroundColor,
    this.buttonForegroundColor,
    this.buttonHoverForegroundColor,
    this.buttonPressedBackgroundColor,
    this.buttonPressedForegroundColor,
    this.buttonShadows,
    this.stripShadows,
    this.buttonGradient,
    this.buttonTextDecoration,
    this.buttonHoverTextDecoration,
    this.buttonDecoration,
    this.buttonGap,
    this.buttonMainAxisAlignment,
    this.buttonCrossAxisAlignment,
    this.buttonExpands,
    this.selectOnHover,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaMenubar.borderRadius}
  final BorderRadiusGeometry? borderRadius;

  /// {@macro UnaMenubar.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaMenubar.backgroundColor}
  final Color? backgroundColor;

  /// {@macro UnaMenubar.border}
  final UnaBorder? border;

  /// {@macro UnaContextMenu.constraints}
  final BoxConstraints? constraints;

  /// {@macro UnaContextMenu.padding}
  final EdgeInsetsGeometry? contextMenuPadding;

  /// {@macro UnaPopover.shadows}
  final List<BoxShadow>? shadows;

  /// {@macro UnaPopover.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaPopover.filter}
  final ImageFilter? filter;

  /// Where a menu opens against its trigger. Defaults to below the trigger,
  /// aligned to its start edge.
  final AnchorBase? anchor;

  /// {@macro UnaButton.variant}
  final UnaButtonVariant? buttonVariant;

  /// {@macro UnaButton.size}
  final UnaButtonSize? buttonSize;

  /// {@macro UnaButton.mouseCursor}
  final MouseCursor? buttonMouseCursor;

  /// {@macro UnaButton.width}
  final double? buttonWidth;

  /// The height of a trigger, 32 by default.
  final double? buttonHeight;

  /// {@macro UnaButton.padding}
  final EdgeInsetsGeometry? buttonPadding;

  /// {@macro UnaButton.backgroundColor}
  final Color? buttonBackgroundColor;

  /// The fill behind the trigger whose menu is open, the scheme's accent
  /// by default. It travels from trigger to trigger as the open menu
  /// changes.
  final Color? buttonSelectedBackgroundColor;

  /// {@macro UnaButton.hoverBackgroundColor}
  final Color? buttonHoverBackgroundColor;

  /// {@macro UnaButton.foregroundColor}
  final Color? buttonForegroundColor;

  /// {@macro UnaButton.hoverForegroundColor}
  final Color? buttonHoverForegroundColor;

  /// {@macro UnaButton.pressedBackgroundColor}
  final Color? buttonPressedBackgroundColor;

  /// {@macro UnaButton.pressedForegroundColor}
  final Color? buttonPressedForegroundColor;

  /// {@macro UnaButton.shadows}
  final List<BoxShadow>? buttonShadows;

  /// {@macro UnaMenubar.stripShadows}
  final List<BoxShadow>? stripShadows;

  /// {@macro UnaButton.gradient}
  final Gradient? buttonGradient;

  /// {@macro UnaButton.textDecoration}
  final TextDecoration? buttonTextDecoration;

  /// {@macro UnaButton.hoverTextDecoration}
  final TextDecoration? buttonHoverTextDecoration;

  /// {@macro UnaButton.decoration}
  final UnaDecoration? buttonDecoration;

  /// {@macro UnaButton.gap}
  final double? buttonGap;

  /// {@macro UnaButton.mainAxisAlignment}
  final MainAxisAlignment? buttonMainAxisAlignment;

  /// {@macro UnaButton.crossAxisAlignment}
  final CrossAxisAlignment? buttonCrossAxisAlignment;

  /// {@macro UnaButton.expands}
  final bool? buttonExpands;

  /// {@macro UnaMenubar.selectOnHover}
  final bool? selectOnHover;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaMenubarTheme? lerp(
    UnaMenubarTheme? a,
    UnaMenubarTheme? b,
    double t,
  ) => _$UnaMenubarTheme.lerp(a, b, t);

  // The generated `==` compares lists by identity, so a theme built with a
  // non-const list would never equal its own rebuild, and UnaAnimatedTheme
  // would re-lerp on every frame. Compare the lists by value, then let the
  // generated `==` compare everything else against a copy that shares them.
  @override
  bool operator ==(Object other) =>
      other is UnaMenubarTheme &&
      listEquals(shadows, other.shadows) &&
      listEquals(buttonShadows, other.buttonShadows) &&
      listEquals(stripShadows, other.stripShadows) &&
      super ==
          other.copyWith(
            shadows: shadows,
            buttonShadows: buttonShadows,
            stripShadows: stripShadows,
          );

  // Equal themes must hash alike, and the lists may differ in identity.
  @override
  int get hashCode => Object.hash(
    runtimeType,
    Object.hashAll(shadows ?? const []),
    Object.hashAll(buttonShadows ?? const []),
    Object.hashAll(stripShadows ?? const []),
  );
}
