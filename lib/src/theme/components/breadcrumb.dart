import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/raw_components/portal.dart';

part 'breadcrumb.g.theme.dart';

/// {@template UnaBreadcrumbTheme}
/// Theme for the `UnaBreadcrumb` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaBreadcrumbTheme with _$UnaBreadcrumbTheme {
  /// {@macro UnaBreadcrumbTheme}
  const UnaBreadcrumbTheme({
    bool canMerge = true,
    this.separator,
    this.ellipsis,
    this.separatorSize,
    this.separatorColor,
    this.ellipsisSize,
    this.spacing,
    this.itemTextStyle,
    this.linkTextStyle,
    this.linkNormalTextColor,
    this.linkHoverTextColor,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.dropdownMenuBackgroundColor,
    this.dropdownMenuPadding,
    this.dropdownTextStyle,
    this.dropdownItemPadding,
    this.dropdownMenuAnchor,
    this.dropdownArrowGap,
    this.lastItemTextColor,
    this.showDropdownArrow,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The widget between items. Defaults to `UnaBreadcrumbSeparator`.
  final Widget? separator;

  /// The widget `UnaBreadcrumbEllipsis` shows for collapsed items. Defaults
  /// to Lucide's ellipsis icon at `ellipsisSize`.
  final Widget? ellipsis;

  /// {@macro UnaBreadcrumb.separatorSize}
  final double? separatorSize;

  /// {@macro UnaBreadcrumb.separatorColor}
  final Color? separatorColor;

  /// {@macro UnaBreadcrumb.ellipsisSize}
  final double? ellipsisSize;

  /// {@macro UnaBreadcrumb.spacing}
  final double? spacing;

  /// {@macro UnaBreadcrumb.itemTextStyle}
  final TextStyle? itemTextStyle;

  /// {@macro UnaBreadcrumb.linkTextStyle}
  final TextStyle? linkTextStyle;

  /// {@macro UnaBreadcrumb.linkNormalTextColor}
  final Color? linkNormalTextColor;

  /// {@macro UnaBreadcrumb.linkHoverTextColor}
  final Color? linkHoverTextColor;

  /// {@macro UnaBreadcrumb.wrapAlignment}
  final WrapAlignment? mainAxisAlignment;

  /// {@macro UnaBreadcrumb.wrapCrossAxisAlignment}
  final WrapCrossAlignment? crossAxisAlignment;

  /// {@macro UnaBreadcrumb.dropdownMenuBackgroundColor}
  final Color? dropdownMenuBackgroundColor;

  /// {@macro UnaBreadcrumb.dropdownMenuPadding}
  final EdgeInsetsGeometry? dropdownMenuPadding;

  /// {@macro UnaBreadcrumb.dropdownTextStyle}
  final TextStyle? dropdownTextStyle;

  /// {@macro UnaBreadcrumb.dropdownItemPadding}
  final EdgeInsetsGeometry? dropdownItemPadding;

  /// {@macro UnaBreadcrumb.dropdownMenuAnchor}
  final AnchorBase? dropdownMenuAnchor;

  /// {@macro UnaBreadcrumb.dropdownArrowGap}
  final double? dropdownArrowGap;

  /// {@macro UnaBreadcrumb.lastItemTextColor}
  final Color? lastItemTextColor;

  /// {@macro UnaBreadcrumb.showDropdownArrow}
  final bool? showDropdownArrow;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaBreadcrumbTheme? lerp(
    UnaBreadcrumbTheme? a,
    UnaBreadcrumbTheme? b,
    double t,
  ) => _$UnaBreadcrumbTheme.lerp(a, b, t);
}
