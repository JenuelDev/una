import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/card_fields.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/theme.dart';

UnaDecoration _decorationOf(BuildContext context, UnaDecoration? decoration) =>
    (UnaTheme.of(context).textFieldTheme.decoration ?? const UnaDecoration())
        .merge(decoration);

/// A [UnaCardNumberField] that takes part in a `UnaForm`, with a label, a
/// description and validation. Its value is the number's digits.
///
/// ```dart
/// UnaCardNumberFormField(
///   id: 'number',
///   label: const Text('Card number'),
///   validator: (value) => UnaCardNumberField.isValid(value ?? '')
///       ? null
///       : 'Enter the whole card number',
/// )
/// ```
class UnaCardNumberFormField extends UnaFormField<String> {
  /// Creates a card number form field.
  UnaCardNumberFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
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

    /// Called once with the digits when they have become a whole number.
    ValueChanged<String>? onCompleted,

    /// Called with the digits when the keyboard's action key is pressed.
    ValueChanged<String>? onSubmitted,

    /// The most digits the number may have; 19 takes the longest cards.
    int maxLength = 16,

    /// Shown while the field is empty.
    Widget? placeholder,

    /// A widget at the start of the field.
    Widget? leading,

    /// A widget at the end of the field.
    Widget? trailing,

    /// Whether the number can be read but not changed.
    bool readOnly = false,

    /// The action key of the software keyboard.
    TextInputAction? textInputAction,

    /// Merged over the theme's text field decoration.
    UnaDecoration? decoration,

    /// What assistive technology calls the field, when it is not its
    /// label.
    String? semanticLabel,
  }) : super(
         decorationBuilder: (context) => _decorationOf(context, decoration),
         builder: (state) {
           state as _CardNumberFormFieldState;
           return UnaCardNumberField(
             value: state.value ?? '',
             onChanged: state.didChange,
             onCompleted: onCompleted,
             onSubmitted: onSubmitted,
             maxLength: maxLength,
             placeholder: placeholder,
             leading: leading,
             trailing: trailing,
             readOnly: readOnly,
             enabled: state.enabled,
             focusNode: state.focusNode,
             textInputAction: textInputAction,
             decoration: state.decoration,
             semanticLabel: semanticLabel,
           );
         },
       );

  @override
  UnaFormFieldState<UnaCardNumberFormField, String> createState() =>
      _CardNumberFormFieldState();
}

class _CardNumberFormFieldState
    extends UnaFormFieldState<UnaCardNumberFormField, String> {}

/// A [UnaCardExpiryField] that takes part in a `UnaForm`, with a label, a
/// description and validation. Its value is a [UnaCardExpiry], null until
/// the month and the year are whole.
///
/// ```dart
/// UnaCardExpiryFormField(
///   id: 'expiry',
///   label: const Text('Expires'),
///   validator: (value) => switch (value) {
///     null => 'Enter the month and year',
///     final expiry when expiry.isExpired() => 'This card has expired',
///     _ => null,
///   },
/// )
/// ```
class UnaCardExpiryFormField extends UnaFormField<UnaCardExpiry> {
  /// Creates a card expiry form field.
  UnaCardExpiryFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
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

    /// Called once with the expiry when its last digit is typed.
    ValueChanged<UnaCardExpiry>? onCompleted,

    /// Called when the keyboard's action key is pressed.
    ValueChanged<UnaCardExpiry?>? onSubmitted,

    /// Shown while the field is empty.
    Widget? placeholder,

    /// A widget at the start of the field.
    Widget? leading,

    /// A widget at the end of the field.
    Widget? trailing,

    /// Whether the date can be read but not changed.
    bool readOnly = false,

    /// The action key of the software keyboard.
    TextInputAction? textInputAction,

    /// Merged over the theme's text field decoration.
    UnaDecoration? decoration,

    /// What assistive technology calls the field, when it is not its
    /// label.
    String? semanticLabel,
  }) : super(
         decorationBuilder: (context) => _decorationOf(context, decoration),
         builder: (state) {
           state as _CardExpiryFormFieldState;
           return UnaCardExpiryField(
             // A reset writes the initial value back, even over a half
             // typed date the form holds as null.
             key: ValueKey(state._generation),
             value: state.value,
             onChanged: state.didChange,
             onCompleted: onCompleted,
             onSubmitted: onSubmitted,
             placeholder: placeholder,
             leading: leading,
             trailing: trailing,
             readOnly: readOnly,
             enabled: state.enabled,
             focusNode: state.focusNode,
             textInputAction: textInputAction,
             decoration: state.decoration,
             semanticLabel: semanticLabel,
           );
         },
       );

  @override
  UnaFormFieldState<UnaCardExpiryFormField, UnaCardExpiry> createState() =>
      _CardExpiryFormFieldState();
}

class _CardExpiryFormFieldState
    extends UnaFormFieldState<UnaCardExpiryFormField, UnaCardExpiry> {
  int _generation = 0;

  @override
  void reset() {
    _generation++;
    super.reset();
  }
}

/// A [UnaCardCvcField] that takes part in a `UnaForm`, with a label, a
/// description and validation. Its value is the code's digits.
///
/// ```dart
/// UnaCardCvcFormField(
///   id: 'cvc',
///   label: const Text('Security code'),
///   brand: UnaCardBrand.of(number),
///   validator: (value) =>
///       (value ?? '').length < 3 ? 'Enter the security code' : null,
/// )
/// ```
class UnaCardCvcFormField extends UnaFormField<String> {
  /// Creates a card security code form field.
  UnaCardCvcFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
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

    /// The brand of the card, which says how long the code is.
    UnaCardBrand? brand,

    /// Whether the digits are hidden as they are typed.
    bool obscureText = false,

    /// Called once with the digits when the code is as long as it can be.
    ValueChanged<String>? onCompleted,

    /// Called with the digits when the keyboard's action key is pressed.
    ValueChanged<String>? onSubmitted,

    /// Shown while the field is empty.
    Widget? placeholder,

    /// A widget at the start of the field.
    Widget? leading,

    /// A widget at the end of the field.
    Widget? trailing,

    /// Whether the code can be read but not changed.
    bool readOnly = false,

    /// The action key of the software keyboard.
    TextInputAction? textInputAction,

    /// Merged over the theme's text field decoration.
    UnaDecoration? decoration,

    /// What assistive technology calls the field, when it is not its
    /// label.
    String? semanticLabel,
  }) : super(
         decorationBuilder: (context) => _decorationOf(context, decoration),
         builder: (state) {
           state as _CardCvcFormFieldState;
           return UnaCardCvcField(
             value: state.value ?? '',
             onChanged: state.didChange,
             onCompleted: onCompleted,
             onSubmitted: onSubmitted,
             brand: brand,
             obscureText: obscureText,
             placeholder: placeholder,
             leading: leading,
             trailing: trailing,
             readOnly: readOnly,
             enabled: state.enabled,
             focusNode: state.focusNode,
             textInputAction: textInputAction,
             decoration: state.decoration,
             semanticLabel: semanticLabel,
           );
         },
       );

  @override
  UnaFormFieldState<UnaCardCvcFormField, String> createState() =>
      _CardCvcFormFieldState();
}

class _CardCvcFormFieldState
    extends UnaFormFieldState<UnaCardCvcFormField, String> {}
