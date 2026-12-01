import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'textarea.g.theme.dart';

/// {@template UnaTextareaTheme}
/// Theme for the `UnaTextarea` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaTextareaTheme with _$UnaTextareaTheme {
  /// {@macro UnaTextareaTheme}
  const UnaTextareaTheme({
    bool canMerge = true,
    this.decoration,
    this.padding,
    this.style,
    this.placeholderStyle,
    this.placeholderAlignment,
    this.alignment,
    this.inputPadding,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.gap,
    this.constraints,
    this.minHeight,
    this.maxHeight,
    this.resizable,
    this.resizeHandleBuilder,
    this.scrollbarPadding,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaTextarea.decoration}
  final UnaDecoration? decoration;

  /// {@macro UnaTextarea.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaTextarea.style}
  final TextStyle? style;

  /// {@macro UnaTextarea.placeholderStyle}
  final TextStyle? placeholderStyle;

  /// {@macro UnaTextarea.placeholderAlignment}
  final AlignmentGeometry? placeholderAlignment;

  /// {@macro UnaTextarea.alignment}
  final AlignmentGeometry? alignment;

  /// {@macro UnaTextarea.inputPadding}
  final EdgeInsetsGeometry? inputPadding;

  /// {@macro UnaTextarea.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@macro UnaTextarea.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaTextarea.gap}
  final double? gap;

  /// {@macro UnaTextarea.constraints}
  final BoxConstraints? constraints;

  /// {@macro UnaTextarea.minHeight}
  final double? minHeight;

  /// {@macro UnaTextarea.maxHeight}
  final double? maxHeight;

  /// {@macro UnaTextarea.resizable}
  final bool? resizable;

  /// {@macro UnaTextarea.resizeHandleBuilder}
  final WidgetBuilder? resizeHandleBuilder;

  /// {@macro UnaTextarea.scrollbarPadding}
  final EdgeInsetsGeometry? scrollbarPadding;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaTextareaTheme? lerp(
    UnaTextareaTheme? a,
    UnaTextareaTheme? b,
    double t,
  ) => _$UnaTextareaTheme.lerp(a, b, t);
}
