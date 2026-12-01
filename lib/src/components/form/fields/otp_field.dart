import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/otp_field.dart';

/// A [UnaOtpField] that takes part in a `UnaForm`, with a label, a
/// description and validation.
///
/// The form field holds the value: it starts from `initialValue`, and
/// `reset()` or `didChange` on its state changes what the slots show.
class UnaOtpFormField extends UnaFormField<String> {
  /// Creates a one-time password form field with [maxLength] characters.
  UnaOtpFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,

    /// Returns an error message for the value, or null when it is valid.
    /// The value has all `maxLength` characters, a space for an empty slot.
    String? Function(String)? validator,

    /// {@macro UnaOtpField.initialValue}
    super.initialValue,

    /// {@macro UnaOtpField.enabled}
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.label,
    super.error,
    super.description,

    /// {@macro UnaOtpField.onChanged}
    void Function(String)? onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.readOnly,

    /// {@macro UnaOtpField.maxLength}
    required int maxLength,

    /// {@macro UnaOtpField.gap}
    double? gap,

    /// {@macro UnaOtpField.children}
    required List<Widget> children,

    /// {@macro UnaOtpField.jumpToNextWhenFilled}
    bool jumpToNextWhenFilled = true,

    /// {@macro UnaOtpField.inputFormatters}
    List<TextInputFormatter>? inputFormatters,

    /// {@macro UnaOtpField.keyboardType}
    TextInputType? keyboardType,

    /// {@macro UnaOtpField.autofillHints}
    Iterable<String> autofillHints = const [AutofillHints.oneTimeCode],

    /// {@macro UnaOtpField.obscureText}
    bool obscureText = false,

    /// {@macro UnaOtpField.onCompleted}
    ValueChanged<String>? onCompleted,
  }) : super(
         validator: validator == null
             ? null
             : (v) => validator((v ?? '').padRight(maxLength)),
         onChanged: onChanged == null
             ? null
             : (v) => onChanged((v ?? '').padRight(maxLength)),
         builder: (state) {
           state as _OtpFormFieldState;
           return UnaOtpField(
             enabled: state.enabled,
             keyboardType: keyboardType,
             inputFormatters: inputFormatters,
             gap: gap,
             maxLength: maxLength,
             jumpToNextWhenFilled: jumpToNextWhenFilled,
             autofillHints: autofillHints,
             obscureText: obscureText,
             onChanged: state.didChange,
             onCompleted: onCompleted,
             // The form field's state holds the value, so that a reset or
             // a value set through the form reaches the slots.
             value: state.value ?? '',
             children: children,
           );
         },
       );

  @override
  UnaFormFieldState<UnaOtpFormField, String> createState() =>
      _OtpFormFieldState();
}

/// The state of a [UnaOtpFormField].
class _OtpFormFieldState extends UnaFormFieldState<UnaOtpFormField, String> {}
