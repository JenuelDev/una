import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/popover.dart';
import 'package:una/src/components/select.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/theme.dart';

/// A single-choice [UnaSelect] that takes part in a `UnaForm`, with a
/// label, a description and validation.
///
/// For a field that holds several values, use [UnaSelectMultipleFormField].
class UnaSelectFormField<T> extends UnaFormField<T> {
  /// Creates a select form field, like [UnaSelect.new].
  ///
  /// [variant] is [UnaSelectVariant.primary], the default, or
  /// [UnaSelectVariant.search]; [UnaSelectFormField.withSearch] is the shortcut
  /// for the second.
  UnaSelectFormField({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,

    /// {@macro UnaSelect.variant}
    UnaSelectVariant variant = UnaSelectVariant.primary,

    /// {@macro UnaSelect.selectedOptionBuilder}
    UnaSelectedOptionBuilder<T>? selectedOptionBuilder,

    /// {@macro UnaSelect.options}
    Iterable<Widget>? options,

    /// The builder for the options of the [UnaSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,

    /// {@macro UnaSelect.onSearchChanged}
    ValueChanged<String>? onSearchChanged,

    /// {@macro UnaSelect.placeholder}
    Widget? placeholder,

    /// {@macro UnaSelect.closeOnTapOutside}
    bool closeOnTapOutside = true,

    /// {@macro UnaSelect.minWidth}
    double? minWidth,

    /// {@macro UnaSelect.maxWidth}
    double? maxWidth,

    /// {@macro UnaSelect.maxHeight}
    double? maxHeight,

    /// {@macro UnaSelect.decoration}
    UnaDecoration? decoration,

    /// {@macro UnaSelect.trailing}
    Widget? trailing,

    /// {@macro UnaSelect.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro UnaSelect.optionsPadding}
    EdgeInsetsGeometry? optionsPadding,

    /// {@macro UnaSelect.scrollController}
    ScrollController? scrollController,

    /// {@macro UnaSelect.anchor}
    AnchorBase? anchor,

    /// {@macro UnaPopover.filter}
    ImageFilter? filter,

    /// {@macro UnaSelect.searchDivider}
    Widget? searchDivider,

    /// {@macro UnaSelect.searchInputLeading}
    Widget? searchInputLeading,

    /// {@macro UnaSelect.searchPlaceholder}
    Widget? searchPlaceholder,

    /// {@macro UnaSelect.searchPadding}
    EdgeInsetsGeometry? searchPadding,

    /// {@macro UnaSelect.search}
    Widget? search,

    /// {@macro UnaSelect.clearSearchOnClose}
    bool? clearSearchOnClose,

    /// {@macro UnaSelect.controller}
    UnaPopoverController? controller,

    /// {@macro UnaSelect.header}
    Widget? header,

    /// {@macro UnaSelect.footer}
    Widget? footer,

    /// {@macro UnaSelect.allowDeselection}
    bool allowDeselection = false,

    /// {@macro UnaSelect.closeOnSelect}
    bool closeOnSelect = true,

    /// {@macro UnaSelect.itemCount}
    int? itemCount,

    /// {@macro UnaSelect.shrinkWrap}
    bool? shrinkWrap,

    /// {@macro UnaSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro UnaSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro UnaSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro UnaSelect.onTap}
    VoidCallback? onTap,
  }) : assert(
         variant == UnaSelectVariant.primary ||
             variant == UnaSelectVariant.search,
         '''The variant is not supported. Use primary or search or use UnaSelectMultipleFormField instead.''',
       ),
       super(
         decorationBuilder: (context) =>
             (UnaTheme.of(context).selectTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _SelectFormFieldState<T>;

           return UnaSelect<T>(
             variant: variant,
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             value: state.value,
             onChanged: state.didChange,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             controller: controller,
             header: header,
             footer: footer,
             allowDeselection: allowDeselection,
             closeOnSelect: closeOnSelect,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onTap: onTap,
           );
         },
       );

  /// Creates a select form field with a search input, like
  /// [UnaSelect.withSearch].
  UnaSelectFormField.withSearch({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.forceErrorText,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    UnaSelectedOptionBuilder<T>? selectedOptionBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [UnaSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxWidth,
    double? maxHeight,
    UnaDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    ScrollController? scrollController,
    AnchorBase? anchor,

    /// {@macro UnaPopover.filter}
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    UnaPopoverController? controller,

    /// {@macro UnaSelect.header}
    Widget? header,

    /// {@macro UnaSelect.footer}
    Widget? footer,
    bool allowDeselection = false,
    bool closeOnSelect = true,

    /// {@macro UnaSelect.itemCount}
    int? itemCount,

    /// {@macro UnaSelect.shrinkWrap}
    bool? shrinkWrap,

    /// {@macro UnaSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro UnaSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro UnaSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro UnaSelect.onTap}
    VoidCallback? onTap,
  }) : super(
         decorationBuilder: (context) =>
             (UnaTheme.of(context).selectTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _SelectFormFieldState<T>;

           return UnaSelect<T>.withSearch(
             options: options,
             allowDeselection: allowDeselection,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             value: state.value,
             onChanged: state.didChange,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             controller: controller,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onTap: onTap,
           );
         },
       );

  @override
  UnaFormFieldState<UnaSelectFormField<T>, T> createState() =>
      _SelectFormFieldState<T>();
}

/// The state of a [UnaSelectFormField].
class _SelectFormFieldState<T>
    extends UnaFormFieldState<UnaSelectFormField<T>, T> {}

/// A multiple-choice [UnaSelect] that takes part in a `UnaForm`, with a
/// label, a description and validation. Its value is the set of selected
/// options.
class UnaSelectMultipleFormField<T> extends UnaFormField<Set<T>> {
  /// Creates a multiple select form field, like [UnaSelect.multiple].
  ///
  /// [variant] is [UnaSelectVariant.multiple], the default, or
  /// [UnaSelectVariant.multipleWithSearch];
  /// [UnaSelectMultipleFormField.withSearch] is the shortcut for the second.
  UnaSelectMultipleFormField({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,

    /// {@macro UnaSelect.variant}
    UnaSelectVariant variant = UnaSelectVariant.multiple,

    /// {@macro UnaSelect.selectedOptionsBuilder}
    UnaSelectedOptionBuilder<List<T>>? selectedOptionsBuilder,

    /// {@macro UnaSelect.options}
    Iterable<Widget>? options,

    /// The builder for the options of the [UnaSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,

    /// {@macro UnaSelect.onSearchChanged}
    ValueChanged<String>? onSearchChanged,

    /// {@macro UnaSelect.placeholder}
    Widget? placeholder,

    /// {@macro UnaSelect.closeOnTapOutside}
    bool closeOnTapOutside = true,

    /// {@macro UnaSelect.minWidth}
    double? minWidth,

    /// {@macro UnaSelect.maxWidth}
    double? maxWidth,

    /// {@macro UnaSelect.maxHeight}
    double? maxHeight,

    /// {@macro UnaSelect.decoration}
    UnaDecoration? decoration,

    /// {@macro UnaSelect.trailing}
    Widget? trailing,

    /// {@macro UnaSelect.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro UnaSelect.optionsPadding}
    EdgeInsetsGeometry? optionsPadding,

    /// {@macro UnaSelect.scrollController}
    ScrollController? scrollController,

    /// {@macro UnaSelect.anchor}
    AnchorBase? anchor,

    /// {@macro UnaPopover.filter}
    ImageFilter? filter,

    /// {@macro UnaSelect.searchDivider}
    Widget? searchDivider,

    /// {@macro UnaSelect.searchInputLeading}
    Widget? searchInputLeading,

    /// {@macro UnaSelect.searchPlaceholder}
    Widget? searchPlaceholder,

    /// {@macro UnaSelect.searchPadding}
    EdgeInsetsGeometry? searchPadding,

    /// {@macro UnaSelect.search}
    Widget? search,

    /// {@macro UnaSelect.clearSearchOnClose}
    bool? clearSearchOnClose,

    /// {@macro UnaSelect.controller}
    UnaPopoverController? controller,

    /// {@macro UnaSelect.header}
    Widget? header,

    /// {@macro UnaSelect.footer}
    Widget? footer,

    /// {@macro UnaSelect.allowDeselection}
    bool allowDeselection = true,

    /// {@macro UnaSelect.closeOnSelect}
    bool closeOnSelect = true,

    /// {@macro UnaSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro UnaSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro UnaSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro UnaSelect.onTap}
    VoidCallback? onTap,
  }) : assert(
         variant == UnaSelectVariant.multiple ||
             variant == UnaSelectVariant.multipleWithSearch,
         '''The variant is not supported. Use multiple or multipleWithSearch or use UnaSelectFormField instead.''',
       ),
       super(
         decorationBuilder: (context) =>
             (UnaTheme.of(context).selectTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _SelectMultipleFormFieldState<T>;

           return UnaSelect<T>.multiple(
             variant: variant,
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             values: state.value ?? const {},
             onValuesChanged: state.didChange,
             focusNode: state.focusNode,
             placeholder: placeholder,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             controller: controller,
             header: header,
             footer: footer,
             allowDeselection: allowDeselection,
             closeOnSelect: closeOnSelect,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onTap: onTap,
           );
         },
       );

  /// Creates a multiple select form field with a search input, like
  /// [UnaSelect.multipleWithSearch].
  UnaSelectMultipleFormField.withSearch({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,
    UnaSelectedOptionBuilder<List<T>>? selectedOptionsBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [UnaSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxWidth,
    double? maxHeight,
    UnaDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    ScrollController? scrollController,
    AnchorBase? anchor,

    /// {@macro UnaPopover.filter}
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    UnaPopoverController? controller,

    /// {@macro UnaSelect.header}
    Widget? header,

    /// {@macro UnaSelect.footer}
    Widget? footer,
    bool closeOnSelect = true,

    /// {@macro UnaSelect.allowDeselection}
    bool allowDeselection = true,

    /// {@macro UnaSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro UnaSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro UnaSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro UnaSelect.onTap}
    VoidCallback? onTap,
  }) : super(
         decorationBuilder: (context) =>
             (UnaTheme.of(context).selectTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _SelectMultipleFormFieldState<T>;

           return UnaSelect<T>.multipleWithSearch(
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             values: state.value ?? const {},
             onValuesChanged: state.didChange,
             focusNode: state.focusNode,
             placeholder: placeholder,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             controller: controller,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             allowDeselection: allowDeselection,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onTap: onTap,
           );
         },
       );

  @override
  UnaFormFieldState<UnaSelectMultipleFormField<T>, Set<T>> createState() =>
      _SelectMultipleFormFieldState<T>();
}

/// The state of a [UnaSelectMultipleFormField].
class _SelectMultipleFormFieldState<T>
    extends UnaFormFieldState<UnaSelectMultipleFormField<T>, Set<T>> {}
