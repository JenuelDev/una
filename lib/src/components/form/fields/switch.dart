import 'package:flutter/widgets.dart';
import 'package:una/src/components/control_affinity.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/switch.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/theme.dart';

/// A [UnaSwitch] that takes part in a `UnaForm`, with a label, a
/// description and validation.
class UnaSwitchFormField extends UnaFormField<bool> {
  /// Creates a switch form field.
  UnaSwitchFormField({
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

    /// Whether the switch starts on.
    required bool initialValue,

    /// {@macro UnaSwitch.decoration}
    UnaDecoration? decoration,
    super.focusNode,

    /// Returns an error message for the value, or null when it is valid.
    String? Function(bool)? validator,

    /// {@macro UnaSwitch.thumbColor}
    Color? thumbColor,

    /// {@macro UnaSwitch.uncheckedTrackColor}
    Color? uncheckedTrackColor,

    /// {@macro UnaSwitch.checkedTrackColor}
    Color? checkedTrackColor,

    /// {@macro UnaSwitch.width}
    double? width,

    /// {@macro UnaSwitch.margin}
    double? margin,

    /// {@macro UnaSwitch.label}
    Widget? inputLabel,

    /// {@macro UnaSwitch.description}
    Widget? inputDescription,

    /// {@macro UnaSwitch.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro UnaSwitch.controlAffinity}
    ControlAffinity controlAffinity = ControlAffinity.leading,
  }) : super(
         initialValue: initialValue,
         onChanged: (!enabled || onChanged == null)
             ? null
             : (v) => onChanged(v ?? false),
         validator: validator == null
             ? null
             : (v) {
                 return validator(v ?? false);
               },
         decorationBuilder: (context) =>
             (UnaTheme.of(context).switchTheme.decoration ??
                     const UnaDecoration())
                 .merge(decoration),
         builder: (state) {
           state as _SwitchFormFieldState;

           return UnaSwitch(
             value: state.value!,
             onChanged: state.didChange,
             enabled: state.enabled,
             focusNode: state.focusNode,
             decoration: state.decoration,
             label: inputLabel,
             description: inputDescription,
             padding: padding,
             controlAffinity: controlAffinity,
             width: width,
             margin: margin,
             thumbColor: thumbColor,
             uncheckedTrackColor: uncheckedTrackColor,
             checkedTrackColor: checkedTrackColor,
           );
         },
       );

  @override
  UnaFormFieldState<UnaSwitchFormField, bool> createState() =>
      _SwitchFormFieldState();
}

/// The state of a [UnaSwitchFormField].
class _SwitchFormFieldState
    extends UnaFormFieldState<UnaSwitchFormField, bool> {}
