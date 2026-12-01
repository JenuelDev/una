import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/form/text_controller_field_state.dart';
import 'package:una/src/components/textarea.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/clipboard/clipboard_service.dart';

/// A [UnaTextarea] that takes part in a `UnaForm`, with a label, a
/// description and validation.
class UnaTextareaFormField extends UnaFormField<String> {
  /// Creates a textarea form field.
  UnaTextareaFormField({
    super.key,
    super.id,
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
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.focusNode,
    void Function(String)? onChanged,

    /// {@macro UnaTextarea.decoration}
    UnaDecoration? decoration,

    /// {@macro UnaTextarea.placeholder}
    Widget? placeholder,

    /// {@macro UnaTextarea.placeholderStyle}
    TextStyle? placeholderStyle,

    /// {@macro UnaTextarea.alignment}
    AlignmentGeometry? alignment,

    /// {@macro UnaTextarea.placeholderAlignment}
    AlignmentGeometry? placeholderAlignment,

    /// {@macro UnaTextarea.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro UnaTextarea.inputPadding}
    EdgeInsetsGeometry? inputPadding,

    /// {@macro UnaTextarea.gap}
    double? gap,

    /// {@macro UnaTextarea.constraints}
    BoxConstraints? constraints,

    /// {@macro UnaTextarea.mainAxisAlignment}
    MainAxisAlignment? mainAxisAlignment,

    /// {@macro UnaTextarea.crossAxisAlignment}
    CrossAxisAlignment? crossAxisAlignment,

    /// {@macro UnaTextarea.readOnly}
    bool readOnly = false,

    /// {@macro UnaTextarea.autofocus}
    bool autofocus = false,

    /// {@macro UnaTextarea.showCursor}
    bool? showCursor,

    /// {@macro UnaTextarea.onTapAlwaysCalled}
    bool onTapAlwaysCalled = false,

    /// {@macro UnaTextarea.onTapOutside}
    TapRegionCallback? onTapOutside,

    /// {@macro UnaTextarea.onTap}
    GestureTapCallback? onTap,

    /// {@macro UnaTextarea.scrollController}
    ScrollController? scrollController,

    /// {@macro UnaTextarea.scrollPhysics}
    ScrollPhysics? scrollPhysics,

    /// {@macro UnaTextarea.mouseCursor}
    MouseCursor? mouseCursor,

    /// {@macro UnaTextarea.magnifierConfiguration}
    TextMagnifierConfiguration? magnifierConfiguration,

    /// {@macro UnaTextarea.cursorWidth}
    double? cursorWidth,

    /// {@macro UnaTextarea.cursorHeight}
    double? cursorHeight,

    /// {@macro UnaTextarea.cursorRadius}
    Radius? cursorRadius,

    /// {@macro UnaTextarea.cursorOpacityAnimates}
    bool? cursorOpacityAnimates,

    /// {@macro UnaTextarea.cursorColor}
    Color? cursorColor,

    /// {@macro UnaTextarea.selectionColor}
    Color? selectionColor,

    /// {@macro UnaTextarea.keyboardAppearance}
    Brightness? keyboardAppearance,

    /// {@macro UnaTextarea.textDirection}
    TextDirection? textDirection,

    /// {@macro UnaTextarea.textAlign}
    TextAlign textAlign = TextAlign.start,

    /// {@macro UnaTextarea.onEditingComplete}
    VoidCallback? onEditingComplete,

    /// {@macro UnaTextarea.onSubmitted}
    ValueChanged<String>? onSubmitted,

    /// {@macro UnaTextarea.onAppPrivateCommand}
    AppPrivateCommandCallback? onAppPrivateCommand,

    /// {@macro UnaTextarea.style}
    TextStyle? style,

    /// {@macro UnaTextarea.strutStyle}
    StrutStyle? strutStyle,

    /// {@macro UnaTextarea.scribbleEnabled}
    bool scribbleEnabled = true,

    /// {@macro UnaTextarea.stylusHandwritingEnabled}
    bool stylusHandwritingEnabled = true,

    /// {@macro UnaTextarea.enableIMEPersonalizedLearning}
    bool enableIMEPersonalizedLearning = true,

    /// {@macro UnaTextarea.contextMenuBuilder}
    EditableTextContextMenuBuilder? contextMenuBuilder,

    /// {@macro UnaTextarea.spellCheckConfiguration}
    SpellCheckConfiguration? spellCheckConfiguration,

    /// {@macro UnaTextarea.contentInsertionConfiguration}
    ContentInsertionConfiguration? contentInsertionConfiguration,

    /// {@macro UnaTextarea.selectionControls}
    TextSelectionControls? selectionControls,

    /// {@macro UnaTextarea.enableInteractiveSelection}
    bool? enableInteractiveSelection,

    /// {@macro UnaTextarea.selectionHeightStyle}
    ui.BoxHeightStyle selectionHeightStyle = ui.BoxHeightStyle.tight,

    /// {@macro UnaTextarea.selectionWidthStyle}
    ui.BoxWidthStyle selectionWidthStyle = ui.BoxWidthStyle.tight,

    /// {@macro UnaTextarea.clipBehavior}
    Clip clipBehavior = Clip.hardEdge,

    /// {@macro UnaTextarea.dragStartBehavior}
    DragStartBehavior dragStartBehavior = DragStartBehavior.start,

    /// {@macro UnaTextarea.minHeight}
    double minHeight = 80,

    /// {@macro UnaTextarea.maxHeight}
    double maxHeight = 500,

    /// {@macro UnaTextarea.resizable}
    bool resizable = true,

    /// {@macro UnaTextarea.onHeightChanged}
    ValueChanged<double>? onHeightChanged,

    /// {@macro UnaTextarea.resizeHandleBuilder}
    WidgetBuilder? resizeHandleBuilder,

    /// {@macro UnaTextarea.groupId}
    Object? groupId,

    /// {@macro UnaKeyboardToolbar.toolbarBuilder}
    WidgetBuilder? keyboardToolbarBuilder,

    /// {@macro UnaTextField.leading}
    Widget? leading,

    /// {@macro UnaTextField.trailing}
    Widget? trailing,

    /// {@macro UnaTextField.top}
    Widget? top,

    /// {@macro UnaTextField.bottom}
    Widget? bottom,

    /// {@macro UnaTextField.onLineCountChanged}
    ValueChanged<int>? onLineCountChanged,

    /// {@macro UnaTextField.verticalGap}
    double? verticalGap,

    /// {@macro UnaTextField.useBrowserContextMenu}
    bool? useBrowserContextMenu,

    /// {@macro UnaTextField.onPasteFiles}
    ValueChanged<List<ClipboardItem>>? onPasteFiles,

    /// {@macro UnaTextField.onPasteFilesError}
    ValueChanged<Object>? onPasteFilesError,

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
           state as _TextareaFormFieldState;
           return UnaTextarea(
             key: state.textareaKey,
             controller: state.controller,
             restorationId: restorationId,
             enabled: state.enabled,
             focusNode: state.focusNode,
             readOnly: readOnly,
             decoration: state.decoration,
             style: style,
             cursorColor: cursorColor,
             selectionColor: selectionColor,
             textAlign: textAlign,
             textDirection: textDirection,
             keyboardAppearance: keyboardAppearance,
             autofocus: autofocus,
             showCursor: showCursor,
             placeholder: placeholder,
             placeholderStyle: placeholderStyle,
             placeholderAlignment: placeholderAlignment,
             alignment: alignment,
             padding: padding,
             inputPadding: inputPadding,
             gap: gap,
             constraints: constraints,
             mainAxisAlignment: mainAxisAlignment,
             crossAxisAlignment: crossAxisAlignment,
             onEditingComplete: onEditingComplete,
             onSubmitted: onSubmitted,
             onAppPrivateCommand: onAppPrivateCommand,
             scrollController: scrollController,
             scrollPhysics: scrollPhysics,
             mouseCursor: mouseCursor,
             magnifierConfiguration: magnifierConfiguration,
             cursorWidth: cursorWidth,
             cursorHeight: cursorHeight,
             cursorRadius: cursorRadius,
             cursorOpacityAnimates: cursorOpacityAnimates,
             scribbleEnabled: scribbleEnabled,
             stylusHandwritingEnabled: stylusHandwritingEnabled,
             enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
             contextMenuBuilder: contextMenuBuilder,
             spellCheckConfiguration: spellCheckConfiguration,
             contentInsertionConfiguration: contentInsertionConfiguration,
             selectionControls: selectionControls,
             enableInteractiveSelection: enableInteractiveSelection,
             selectionHeightStyle: selectionHeightStyle,
             selectionWidthStyle: selectionWidthStyle,
             clipBehavior: clipBehavior,
             dragStartBehavior: dragStartBehavior,
             onTap: onTap,
             onTapAlwaysCalled: onTapAlwaysCalled,
             onTapOutside: onTapOutside,
             minHeight: minHeight,
             maxHeight: maxHeight,
             resizable: resizable,
             onHeightChanged: onHeightChanged,
             resizeHandleBuilder: resizeHandleBuilder,
             strutStyle: strutStyle,
             groupId: groupId,
             keyboardToolbarBuilder: keyboardToolbarBuilder,
             top: top,
             bottom: bottom,
             leading: leading,
             trailing: trailing,
             onLineCountChanged: onLineCountChanged,
             verticalGap: verticalGap,
             useBrowserContextMenu: useBrowserContextMenu,
             onPasteFiles: onPasteFiles,
             onPasteFilesError: onPasteFilesError,
             showCounter: showCounter,
           );
         },
       );

  /// Controls the text. When null, the field creates its own controller.
  final TextEditingController? controller;

  @override
  UnaFormFieldState<UnaTextareaFormField, String> createState() =>
      _TextareaFormFieldState();
}

/// The state of a [UnaTextareaFormField].
class _TextareaFormFieldState
    extends UnaFormFieldState<UnaTextareaFormField, String>
    with TextControllerFieldState<UnaTextareaFormField> {
  /// The key of the inner [UnaTextarea].
  final GlobalKey<State<StatefulWidget>> textareaKey = GlobalKey();

  @override
  TextEditingController? controllerOf(UnaTextareaFormField widget) =>
      widget.controller;
}
