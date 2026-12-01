import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'accordion.g.theme.dart';

/// {@template UnaAccordionTheme}
/// Theme for the `UnaAccordion` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaAccordionTheme with _$UnaAccordionTheme {
  /// {@macro UnaAccordionTheme}
  const UnaAccordionTheme({
    bool canMerge = true,
    this.icon,
    this.padding,
    this.underlineTitleOnHover,
    this.titleStyle,
    this.maintainState,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaAccordionItem.icon}
  ///
  /// A theme is compared on every rebuild, so a widget given here has to be
  /// a constant. It is drawn 16 points large in the foreground colour unless
  /// it says otherwise.
  final Widget? icon;

  /// {@macro UnaAccordionItem.padding}
  final EdgeInsetsGeometry? padding;

  /// {@macro UnaAccordionItem.underlineTitleOnHover}
  final bool? underlineTitleOnHover;

  /// {@macro UnaAccordionItem.titleStyle}
  final TextStyle? titleStyle;

  /// {@macro UnaAccordion.maintainState}
  final bool? maintainState;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaAccordionTheme? lerp(
    UnaAccordionTheme? a,
    UnaAccordionTheme? b,
    double t,
  ) => _$UnaAccordionTheme.lerp(a, b, t);
}
