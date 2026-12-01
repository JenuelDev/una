import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/form/text_controller_field_state.dart';
import 'package:una/src/components/text_field.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/clipboard/clipboard_service.dart';

/// A [UnaTextField] that takes part in a `UnaForm`, with a label, a
/// description and validation.
class UnaTextFormField extends UnaFormField<String> {
  /// Creates a text input form field.
  UnaTextFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    String? Function(String)? validator,
    String? initialValue,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    this.controller,
    super.label,
    super.error,
    super.description,
    void Function(String)? onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.focusNode,

    /// {@macro UnaTextField.decoration}
    UnaDecoration? decoration,

    /// {@macro UnaTextField.placeholder}
    Widget? placeholder,

    /// {@macro UnaTextField.magnifierConfiguration}
    TextMagnifierConfiguration? magnifierConfiguration,

    /// {@macro UnaTextField.keyboardType}
    TextInputType? keyboardType,

    /// {@macro UnaTextField.textInputAction}
    TextInputAction? textInputAction,

    /// {@macro UnaTextField.textCapitalization}
    TextCapitalization textCapitalization = TextCapitalization.none,

    /// {@macro UnaTextField.style}
    TextStyle? style,

    /// {@macro UnaTextField.strutStyle}
    StrutStyle? strutStyle,

    /// {@macro UnaTextField.textAlign}
    TextAlign textAlign = TextAlign.start,

    /// {@macro UnaTextField.textDirection}
    TextDirection? textDirection,

    /// {@macro UnaTextField.autofocus}
    bool autofocus = false,

    /// {@macro UnaTextField.obscuringCharacter}
    String obscuringCharacter = '•',

    /// {@macro UnaTextField.obscureText}
    bool obscureText = false,

    /// {@macro UnaTextField.autocorrect}
    bool autocorrect = true,

    /// {@macro UnaTextField.smartDashesType}
    SmartDashesType? smartDashesType,

    /// {@macro UnaTextField.smartQuotesType}
    SmartQuotesType? smartQuotesType,

    /// {@macro UnaTextField.enableSuggestions}
    bool enableSuggestions = true,

    /// {@macro UnaTextField.maxLines}
    int? maxLines = 1,

    /// {@macro UnaTextField.minLines}
    int? minLines,

    /// {@macro UnaTextField.expands}
    bool expands = false,

    /// {@macro UnaFormField.readOnly}
    super.readOnly,

    /// {@macro UnaTextField.showCursor}
    bool? showCursor,

    /// {@macro UnaTextField.maxLength}
    int? maxLength,

    /// {@macro UnaTextField.maxLengthEnforcement}
    MaxLengthEnforcement? maxLengthEnforcement,

    /// {@macro UnaTextField.onEditingComplete}
    VoidCallback? onEditingComplete,

    /// {@macro UnaTextField.onSubmitted}
    ValueChanged<String>? onSubmitted,

    /// {@macro UnaTextField.onAppPrivateCommand}
    AppPrivateCommandCallback? onAppPrivateCommand,

    /// {@macro UnaTextField.inputFormatters}
    List<TextInputFormatter>? inputFormatters,

    /// {@macro UnaTextField.cursorWidth}
    double? cursorWidth,

    /// {@macro UnaTextField.cursorHeight}
    double? cursorHeight,

    /// {@macro UnaTextField.cursorRadius}
    Radius? cursorRadius,

    /// {@macro UnaTextField.cursorOpacityAnimates}
    bool? cursorOpacityAnimates,

    /// {@macro UnaTextField.cursorColor}
    Color? cursorColor,

    /// {@macro UnaTextField.selectionHeightStyle}
    ui.BoxHeightStyle selectionHeightStyle = ui.BoxHeightStyle.tight,

    /// {@macro UnaTextField.selectionWidthStyle}
    ui.BoxWidthStyle selectionWidthStyle = ui.BoxWidthStyle.tight,

    /// {@macro UnaTextField.keyboardAppearance}
    Brightness? keyboardAppearance,

    /// {@macro UnaTextField.scrollPadding}
    EdgeInsets? scrollPadding,

    /// {@macro UnaTextField.enableInteractiveSelection}
    bool? enableInteractiveSelection,

    /// {@macro UnaTextField.selectionControls}
    TextSelectionControls? selectionControls,

    /// {@macro UnaTextField.dragStartBehavior}
    DragStartBehavior dragStartBehavior = DragStartBehavior.start,

    /// {@macro UnaTextField.onTap}
    GestureTapCallback? onTap,

    /// {@macro UnaTextField.onTapAlwaysCalled}
    bool onTapAlwaysCalled = false,

    /// {@macro UnaTextField.onTapOutside}
    TapRegionCallback? onTapOutside,

    /// {@macro UnaTextField.mouseCursor}
    MouseCursor? mouseCursor,

    /// {@macro UnaTextField.scrollPhysics}
    ScrollPhysics? scrollPhysics,

    /// {@macro UnaTextField.scrollController}
    ScrollController? scrollController,

    /// {@macro UnaTextField.autofillHints}
    Iterable<String>? autofillHints,

    /// {@macro UnaTextField.clipBehavior}
    Clip clipBehavior = Clip.hardEdge,

    /// {@macro UnaTextField.scribbleEnabled}
    bool scribbleEnabled = true,

    /// {@macro UnaTextField.enableIMEPersonalizedLearning}
    bool enableIMEPersonalizedLearning = true,

    /// {@macro UnaTextField.contentInsertionConfiguration}
    ContentInsertionConfiguration? contentInsertionConfiguration,

    /// {@macro UnaTextField.contextMenuBuilder}
    EditableTextContextMenuBuilder? contextMenuBuilder,

    /// {@macro UnaTextField.undoController}
    UndoHistoryController? undoController,

    /// {@macro UnaTextField.spellCheckConfiguration}
    SpellCheckConfiguration? spellCheckConfiguration,

    /// {@macro UnaTextField.selectionColor}
    Color? selectionColor,

    /// {@macro UnaTextField.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro UnaTextField.leading}
    Widget? leading,

    /// {@macro UnaTextField.trailing}
    Widget? trailing,

    /// {@macro UnaTextField.mainAxisAlignment}
    MainAxisAlignment? mainAxisAlignment,

    /// {@macro UnaTextField.crossAxisAlignment}
    CrossAxisAlignment? crossAxisAlignment,

    /// {@macro UnaTextField.placeholderStyle}
    TextStyle? placeholderStyle,

    /// {@macro UnaTextField.alignment}
    AlignmentGeometry? alignment,

    /// {@macro UnaTextField.placeholderAlignment}
    AlignmentGeometry? placeholderAlignment,

    /// {@macro UnaTextField.inputPadding}
    EdgeInsetsGeometry? inputPadding,

    /// {@macro UnaTextField.gap}
    double? gap,

    /// {@macro UnaTextField.constraints}
    BoxConstraints? constraints,

    /// {@macro UnaTextField.groupId}
    Object? groupId,

    /// {@macro UnaKeyboardToolbar.toolbarBuilder}
    WidgetBuilder? keyboardToolbarBuilder,

    /// {@macro UnaTextField.top}
    Widget? top,

    /// {@macro UnaTextField.bottom}
    Widget? bottom,

    /// {@macro UnaTextField.onLineCountChanged}
    ValueChanged<int>? onLineCountChanged,

    /// {@macro UnaTextField.editableTextSize}
    Size? editableTextSize,

    /// {@macro UnaTextField.useBrowserContextMenu}
    bool? useBrowserContextMenu,

    /// {@macro UnaTextField.onPasteFiles}
    ValueChanged<List<ClipboardItem>>? onPasteFiles,

    /// {@macro UnaTextField.onPasteFilesError}
    ValueChanged<Object>? onPasteFilesError,

    /// {@macro UnaTextField.clearable}
    bool clearable = false,

    /// {@macro UnaTextField.revealable}
    bool revealable = false,

    /// {@macro UnaTextField.showCounter}
    bool showCounter = false,
  }) : super(
         initialValue: controller != null ? controller.text : initialValue,
         validator: validator == null ? null : (v) => validator(v ?? ''),
         onChanged: onChanged == null ? null : (v) => onChanged(v ?? ''),
         decorationBuilder: (context) =>
             (UnaTheme.of(context).textFieldTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _TextFormFieldState;
           return UnaTextField(
             key: state.inputKey,
             controller: state.controller,
             restorationId: restorationId,
             enabled: state.enabled,
             focusNode: state.focusNode,
             decoration: state.decoration,
             style: style,
             cursorColor: cursorColor,
             selectionColor: selectionColor,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             textCapitalization: textCapitalization,
             autofocus: autofocus,
             obscureText: obscureText,
             autocorrect: autocorrect,
             magnifierConfiguration: magnifierConfiguration,
             smartDashesType: smartDashesType,
             smartQuotesType: smartQuotesType,
             enableSuggestions: enableSuggestions,
             maxLines: maxLines,
             minLines: minLines,
             expands: expands,
             onEditingComplete: onEditingComplete,
             onSubmitted: onSubmitted,
             onAppPrivateCommand: onAppPrivateCommand,
             inputFormatters: inputFormatters,
             cursorWidth: cursorWidth,
             cursorHeight: cursorHeight,
             cursorRadius: cursorRadius,
             selectionHeightStyle: selectionHeightStyle,
             selectionWidthStyle: selectionWidthStyle,
             scrollPadding: scrollPadding,
             dragStartBehavior: dragStartBehavior,
             scrollController: scrollController,
             scrollPhysics: scrollPhysics,
             autofillHints: autofillHints,
             clipBehavior: clipBehavior,
             scribbleEnabled: scribbleEnabled,
             enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
             contentInsertionConfiguration: contentInsertionConfiguration,
             contextMenuBuilder: contextMenuBuilder,
             selectionControls: selectionControls,
             mouseCursor: mouseCursor,
             enableInteractiveSelection: enableInteractiveSelection,
             undoController: undoController,
             spellCheckConfiguration: spellCheckConfiguration,
             placeholder: placeholder,
             onTap: onTap,
             onTapAlwaysCalled: onTapAlwaysCalled,
             onTapOutside: onTapOutside,
             keyboardAppearance: keyboardAppearance,
             cursorOpacityAnimates: cursorOpacityAnimates,
             readOnly: readOnly,
             strutStyle: strutStyle,
             textAlign: textAlign,
             textDirection: textDirection,
             obscuringCharacter: obscuringCharacter,
             showCursor: showCursor,
             maxLength: maxLength,
             maxLengthEnforcement: maxLengthEnforcement,
             padding: padding,
             leading: leading,
             trailing: trailing,
             mainAxisAlignment: mainAxisAlignment,
             crossAxisAlignment: crossAxisAlignment,
             alignment: alignment,
             placeholderStyle: placeholderStyle,
             placeholderAlignment: placeholderAlignment,
             inputPadding: inputPadding,
             gap: gap,
             constraints: constraints,
             groupId: groupId,
             keyboardToolbarBuilder: keyboardToolbarBuilder,
             top: top,
             bottom: bottom,
             onLineCountChanged: onLineCountChanged,
             editableTextSize: editableTextSize,
             useBrowserContextMenu: useBrowserContextMenu,
             onPasteFiles: onPasteFiles,
             onPasteFilesError: onPasteFilesError,
             clearable: clearable,
             revealable: revealable,
             showCounter: showCounter,
           );
         },
       );

  /// Creates a form field for a password: its text is obscured, a trailing
  /// button shows and hides it, and autocorrect and suggestions are off.
  /// See [UnaTextField.password].
  ///
  /// ```dart
  /// UnaTextFormField.password(
  ///   label: const Text('Password'),
  ///   validator: (value) =>
  ///       value.length < 8 ? 'At least 8 characters' : null,
  /// )
  /// ```
  UnaTextFormField.password({
    String? id,
    Key? key,
    void Function(String?)? onSaved,
    String? forceErrorText,
    String? Function(String)? validator,
    String? initialValue,
    bool enabled = true,
    AutovalidateMode? autovalidateMode,
    String? restorationId,
    TextEditingController? controller,
    Widget? label,
    Widget Function(String)? error,
    Widget? description,
    void Function(String)? onChanged,
    VoidCallback? onReset,
    FocusNode? focusNode,
    UnaDecoration? decoration,
    Widget? placeholder,
    TextInputAction? textInputAction,
    bool autofocus = false,
    int? maxLength,
    VoidCallback? onEditingComplete,
    ValueChanged<String>? onSubmitted,
    List<TextInputFormatter>? inputFormatters,
    Iterable<String>? autofillHints = const [AutofillHints.password],
    Widget? leading,
    Widget? trailing,
    bool clearable = false,
    bool showCounter = false,
    WidgetBuilder? keyboardToolbarBuilder,
  }) : this(
         id: id,
         key: key,
         onSaved: onSaved,
         forceErrorText: forceErrorText,
         validator: validator,
         initialValue: initialValue,
         enabled: enabled,
         autovalidateMode: autovalidateMode,
         restorationId: restorationId,
         controller: controller,
         label: label,
         error: error,
         description: description,
         onChanged: onChanged,
         onReset: onReset,
         focusNode: focusNode,
         decoration: decoration,
         placeholder: placeholder,
         textInputAction: textInputAction,
         autofocus: autofocus,
         maxLength: maxLength,
         onEditingComplete: onEditingComplete,
         onSubmitted: onSubmitted,
         inputFormatters: inputFormatters,
         autofillHints: autofillHints,
         leading: leading,
         trailing: trailing,
         clearable: clearable,
         showCounter: showCounter,
         keyboardToolbarBuilder: keyboardToolbarBuilder,
         obscureText: true,
         revealable: true,
         autocorrect: false,
         enableSuggestions: false,
         keyboardType: TextInputType.visiblePassword,
       );

  /// Controls the text. When null, the field creates its own controller.
  final TextEditingController? controller;

  @override
  UnaFormFieldState<UnaTextFormField, String> createState() =>
      _TextFormFieldState();
}

/// The state of a [UnaTextFormField].
class _TextFormFieldState extends UnaFormFieldState<UnaTextFormField, String>
    with TextControllerFieldState<UnaTextFormField> {
  /// The key of the inner [UnaTextField], for reaching its [UnaTextFieldState].
  final GlobalKey<UnaTextFieldState> inputKey = GlobalKey<UnaTextFieldState>();

  @override
  TextEditingController? controllerOf(UnaTextFormField widget) =>
      widget.controller;
}
