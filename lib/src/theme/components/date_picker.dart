import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/raw_components/portal.dart';

part 'date_picker.g.theme.dart';

/// The theme of `UnaDatePicker` and `UnaDateRangePicker`: the button that shows
/// the date, and the popover or sheet it opens.
///
/// How the calendar inside looks is the theme's `UnaCalendarTheme`; a picker's
/// `calendarTheme` overrides it for one picker.
@themeGen
@immutable
class UnaDatePickerTheme with _$UnaDatePickerTheme {
  /// Creates a theme; a null field falls back to the app theme's.
  const UnaDatePickerTheme({
    bool canMerge = true,
    this.buttonVariant,
    this.width,
    this.popoverPadding,
    this.anchor,
    this.allowDeselection,
    this.closeOnSelection,
    this.sheetMaxWidth,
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

  /// Whether tapping the selected day clears the date.
  final bool? allowDeselection;

  /// Whether choosing a day closes the picker.
  final bool? closeOnSelection;

  /// The widest the content of the sheet is laid out, so that on a wide
  /// screen the calendar's cells stay a comfortable size.
  final double? sheetMaxWidth;

  /// How many rows of the wheels show in the sheet.
  final int? sheetWheelItems;

  /// Linearly interpolates between two themes.
  static UnaDatePickerTheme? lerp(
    UnaDatePickerTheme? a,
    UnaDatePickerTheme? b,
    double t,
  ) => _$UnaDatePickerTheme.lerp(a, b, t);
}
