import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/raw_components/portal.dart';

part 'time_picker.g.theme.dart';

/// The theme of `UnaTimePicker`: the button that shows a time, and the popover
/// it opens on a desktop.
@themeGen
@immutable
class UnaTimePickerTheme with _$UnaTimePickerTheme {
  /// Creates a theme; a null field falls back to the app theme's.
  const UnaTimePickerTheme({
    bool canMerge = true,
    this.buttonVariant,
    this.width,
    this.popoverPadding,
    this.anchor,
    this.allowDeselection,
    this.sheetWheelItems,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The button the trigger is; null makes it a field.
  final UnaButtonVariant? buttonVariant;

  /// The width of the trigger; null makes it as wide as its content.
  final double? width;

  /// The padding inside the popover.
  final EdgeInsetsGeometry? popoverPadding;

  /// Where the popover sits against the button.
  final AnchorBase? anchor;

  /// Whether the time can be cleared: the sheet offers a Clear.
  final bool? allowDeselection;

  /// How many rows of the wheels show in the sheet.
  final int? sheetWheelItems;

  /// Linearly interpolates between two themes.
  static UnaTimePickerTheme? lerp(
    UnaTimePickerTheme? a,
    UnaTimePickerTheme? b,
    double t,
  ) => _$UnaTimePickerTheme.lerp(a, b, t);
}
