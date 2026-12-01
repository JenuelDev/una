import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/theme/components/decorator.dart';

part 'resizable.g.theme.dart';

/// {@template UnaResizableTheme}
/// Theme for the `UnaResizablePanelGroup` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaResizableTheme with _$UnaResizableTheme {
  /// {@macro UnaResizableTheme}
  const UnaResizableTheme({
    bool canMerge = true,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.mainAxisSize,
    this.verticalDirection,
    this.showHandle,
    this.handleIcon,
    this.dividerSize,
    this.resetOnDoubleTap,
    this.handleDecoration,
    this.handlePadding,
    this.handleSize,
    this.dividerThickness,
    this.dividerColor,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaResizablePanelGroup.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@macro UnaResizablePanelGroup.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaResizablePanelGroup.mainAxisSize}
  final MainAxisSize? mainAxisSize;

  /// {@macro UnaResizablePanelGroup.verticalDirection}
  final VerticalDirection? verticalDirection;

  /// {@macro UnaResizablePanelGroup.showHandle}
  final bool? showHandle;

  /// {@macro UnaResizablePanelGroup.handleIcon}
  ///
  /// Has to be a constant: a widget built anew for each theme makes two
  /// otherwise equal themes unequal.
  final Widget? handleIcon;

  /// {@macro UnaResizablePanelGroup.dividerSize}
  final double? dividerSize;

  /// {@macro UnaResizablePanelGroup.resetOnDoubleTap}
  final bool? resetOnDoubleTap;

  /// {@macro UnaResizablePanelGroup.handleDecoration}
  final UnaDecoration? handleDecoration;

  /// {@macro UnaResizablePanelGroup.handlePadding}
  final EdgeInsetsGeometry? handlePadding;

  /// {@macro UnaResizablePanelGroup.handleSize}
  final double? handleSize;

  /// {@macro UnaResizablePanelGroup.dividerThickness}
  final double? dividerThickness;

  /// {@macro UnaResizablePanelGroup.dividerColor}
  final Color? dividerColor;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaResizableTheme? lerp(
    UnaResizableTheme? a,
    UnaResizableTheme? b,
    double t,
  ) => _$UnaResizableTheme.lerp(a, b, t);
}
