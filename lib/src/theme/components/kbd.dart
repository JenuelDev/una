import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/utils/border.dart';

part 'kbd.g.theme.dart';

/// {@template UnaKbdTheme}
/// Theme for the `UnaKbd` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaKbdTheme with _$UnaKbdTheme {
  /// {@macro UnaKbdTheme}
  const UnaKbdTheme({
    bool canMerge = true,
    this.backgroundColor,
    this.foregroundColor,
    this.border,
    this.padding,
    this.textStyle,
    this.gap,
    this.minWidth,
    this.height,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaKbd.backgroundColor}
  final Color? backgroundColor;

  /// {@macro UnaKbd.foregroundColor}
  final Color? foregroundColor;

  /// {@macro UnaKbd.border}
  final UnaBorder? border;

  /// {@macro UnaKbd.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaKbd.textStyle}
  final TextStyle? textStyle;

  /// The gap between adjacent keys in a `UnaKbd` group.
  final double? gap;

  /// The minimum width of a single key cap.
  final double? minWidth;

  /// The height of a single key cap, shadcn's `h-5`.
  ///
  /// A key cap has a fixed height so it stays key-shaped wherever it is put —
  /// inside a button, a table row, or a line of prose.
  final double? height;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaKbdTheme? lerp(UnaKbdTheme? a, UnaKbdTheme? b, double t) =>
      _$UnaKbdTheme.lerp(a, b, t);
}
