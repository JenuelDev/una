import 'package:flutter/widgets.dart';
import 'package:una/src/components/checkbox.dart';
import 'package:una/src/components/control_affinity.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/theme.dart';

/// A [UnaCheckbox] that takes part in a `UnaForm`, with a label, a
/// description and validation.
class UnaCheckboxFormField extends UnaFormField<bool> {
  /// Creates a checkbox form field.
  UnaCheckboxFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    void Function(bool)? onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    required bool super.initialValue,
    super.focusNode,

    /// {@macro UnaCheckbox.decoration}
    UnaDecoration? decoration,

    /// Returns an error message for the value, or null when it is valid.
    String? Function(bool)? validator,

    /// {@macro UnaCheckbox.size}
    double? size,

    /// {@macro UnaCheckbox.icon}
    Widget? icon,

    /// {@macro UnaCheckbox.color}
    Color? color,

    /// {@macro UnaCheckbox.label}
    Widget? inputLabel,

    /// {@macro UnaCheckbox.description}
    Widget? inputDescription,

    /// {@macro UnaCheckbox.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro UnaCheckbox.controlAffinity}
    ControlAffinity controlAffinity = ControlAffinity.leading,

    /// {@macro UnaCheckbox.crossAxisAlignment}
    CrossAxisAlignment? crossAxisAlignment,

    /// {@macro UnaCheckbox.checkboxPadding}
    EdgeInsetsGeometry? checkboxPadding,
  }) : super(
         onChanged: onChanged == null ? null : (v) => onChanged(v ?? false),
         validator: validator == null ? null : (v) => validator(v ?? false),
         decorationBuilder: (context) =>
             (UnaTheme.of(context).checkboxTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _CheckboxFormFieldState;
           return UnaCheckbox(
             value: state.value ?? false,
             onChanged: state.didChange,
             enabled: state.enabled,
             focusNode: state.focusNode,
             size: size,
             icon: icon,
             color: color,
             label: inputLabel,
             description: inputDescription,
             padding: padding,
             controlAffinity: controlAffinity,
             decoration: state.decoration,
             crossAxisAlignment: crossAxisAlignment,
             checkboxPadding: checkboxPadding,
           );
         },
       );

  @override
  UnaFormFieldState<UnaCheckboxFormField, bool> createState() =>
      _CheckboxFormFieldState();
}

/// The state of a [UnaCheckboxFormField].
class _CheckboxFormFieldState
    extends UnaFormFieldState<UnaCheckboxFormField, bool> {}
