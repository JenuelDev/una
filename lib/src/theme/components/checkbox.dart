import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'checkbox.g.theme.dart';

/// {@template UnaCheckboxTheme}
/// Theme for the `UnaCheckbox` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaCheckboxTheme with _$UnaCheckboxTheme {
  /// {@macro UnaCheckboxTheme}
  const UnaCheckboxTheme({
    bool canMerge = true,
    this.color,
    this.uncheckedColor,
    this.decoration,
    this.checkedDecoration,
    this.size,
    this.padding,
    this.crossAxisAlignment,
    this.checkboxPadding,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaCheckbox.color}
  final Color? color;

  /// {@macro UnaCheckbox.uncheckedColor}
  final Color? uncheckedColor;

  /// {@macro UnaCheckbox.size}
  final double? size;

  /// {@macro UnaCheckbox.decoration}
  final UnaDecoration? decoration;

  /// The decoration while checked, when it differs from [decoration] —
  /// shadcn recolours the outline with the fill (`data-checked:border-primary`)
  /// so a checked control has no pale halo. Null means "same as [decoration]".
  final UnaDecoration? checkedDecoration;

  /// {@macro UnaCheckbox.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaCheckbox.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaCheckbox.checkboxPadding}
  final EdgeInsetsGeometry? checkboxPadding;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaCheckboxTheme? lerp(
    UnaCheckboxTheme? a,
    UnaCheckboxTheme? b,
    double t,
  ) => _$UnaCheckboxTheme.lerp(a, b, t);
}
