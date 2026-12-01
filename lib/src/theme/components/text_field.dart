import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'text_field.g.theme.dart';

/// {@template UnaTextFieldTheme}
/// Theme for the `UnaTextField` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaTextFieldTheme with _$UnaTextFieldTheme {
  /// {@macro UnaTextFieldTheme}
  const UnaTextFieldTheme({
    bool canMerge = true,
    this.decoration,
    this.padding,
    this.style,
    this.cursorColor,
    this.cursorWidth,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorOpacityAnimates,
    this.placeholderStyle,
    this.alignment,
    this.placeholderAlignment,
    this.inputPadding,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.gap,
    this.constraints,
    this.scrollbarPadding,
    this.verticalGap,
    this.useBrowserContextMenu,
    this.useSystemContextMenu,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaTextField.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaTextField.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaTextField.style}
  final TextStyle? style;

  /// {@macro UnaTextField.cursorColor}
  final Color? cursorColor;

  /// {@macro UnaTextField.cursorWidth}
  final double? cursorWidth;

  /// {@macro UnaTextField.cursorHeight}
  final double? cursorHeight;

  /// {@macro UnaTextField.cursorRadius}
  final Radius? cursorRadius;

  /// {@macro UnaTextField.cursorOpacityAnimates}
  final bool? cursorOpacityAnimates;

  /// {@macro UnaTextField.placeholderStyle}
  final TextStyle? placeholderStyle;

  /// {@macro UnaTextField.alignment}
  final AlignmentGeometry? alignment;

  /// {@macro UnaTextField.placeholderAlignment}
  final AlignmentGeometry? placeholderAlignment;

  /// {@macro UnaTextField.inputPadding}
  final EdgeInsetsGeometry? inputPadding;

  /// {@macro UnaTextField.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@macro UnaTextField.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaTextField.gap}
  final double? gap;

  /// {@macro UnaTextField.constraints}
  final BoxConstraints? constraints;

  /// {@macro UnaTextField.scrollbarPadding}
  final EdgeInsetsGeometry? scrollbarPadding;

  /// {@macro UnaTextField.verticalGap}
  final double? verticalGap;

  /// {@macro UnaTextField.useBrowserContextMenu}
  final bool? useBrowserContextMenu;

  /// Whether a text field's selection menu is the operating system's own
  /// where it can draw one — iOS 16 and later — instead of the package's
  /// `UnaTextSelectionToolbar`. Defaults to false.
  ///
  /// The system's menu is not themed, but pasting from it does not raise
  /// iOS's "allow paste" dialog, which a paste from any menu drawn by the
  /// app does. It needs a `MediaQuery` whose
  /// `supportsShowingSystemContextMenu` is true, which `UnaApp` gives.
  final bool? useSystemContextMenu;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaTextFieldTheme? lerp(
    UnaTextFieldTheme? a,
    UnaTextFieldTheme? b,
    double t,
  ) => _$UnaTextFieldTheme.lerp(a, b, t);
}
