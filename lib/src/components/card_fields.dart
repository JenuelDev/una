import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/text_field.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/theme/components/decorator.dart';

final _nonDigits = RegExp(r'\D');

String _digitsOf(String text) => text.replaceAll(_nonDigits, '');

/// The network a payment card belongs to, told from the first digits of
/// its number.
///
/// ```dart
/// final brand = UnaCardBrand.of('4242 4242'); // UnaCardBrand.visa
/// ```
///
/// A brand says how long its numbers are, how they are grouped and how
/// long the security code is; [UnaCardNumberField] and [UnaCardCvcField]
/// follow it.
enum UnaCardBrand {
  /// Visa: numbers that start with 4, sixteen digits.
  visa('Visa', [16]),

  /// Mastercard: 51 to 55 and 2221 to 2720, sixteen digits.
  mastercard('Mastercard', [16]),

  /// American Express: 34 and 37, fifteen digits grouped 4, 6, 5 and a
  /// security code of four.
  amex('American Express', [15], cvcLength: 4),

  /// Discover: 6011, 644 to 649 and 65, sixteen digits.
  discover('Discover', [16]),

  /// Diners Club: 300 to 305, 36, 38 and 39; fourteen digits grouped 4, 6,
  /// 4, or sixteen.
  diners('Diners Club', [14, 16]),

  /// JCB: 3528 to 3589, sixteen digits.
  jcb('JCB', [16]),

  /// UnionPay: numbers that start with 62, sixteen to nineteen digits.
  unionPay('UnionPay', [16, 17, 18, 19]);

  const UnaCardBrand(this.label, this.numberLengths, {this.cvcLength = 3});

  /// The brand's name, as it is written: "American Express".
  final String label;

  /// How many digits a whole number of this brand may have, shortest
  /// first.
  final List<int> numberLengths;

  /// How many digits the security code has: 3, and 4 for American Express.
  final int cvcLength;

  /// The most digits a number of this brand has.
  int get maxNumberLength => numberLengths.last;

  static final _amex = RegExp('^3[47]');
  static final _diners = RegExp('^3(0[0-5]|[689])');
  static final _jcb = RegExp('^35(2[89]|[3-8])');
  static final _mastercard = RegExp(
    r'^(5[1-5]|222[1-9]|22[3-9]\d|2[3-6]\d\d|27[01]\d|2720)',
  );
  static final _discover = RegExp('^(6011|64[4-9]|65)');

  /// The brand of the card [number] begins, or null while its digits do
  /// not say. Anything that is not a digit is skipped, so a formatted
  /// number can be given.
  static UnaCardBrand? of(String number) {
    final digits = _digitsOf(number);
    if (digits.isEmpty) return null;
    if (digits.startsWith('4')) return visa;
    if (_amex.hasMatch(digits)) return amex;
    if (_mastercard.hasMatch(digits)) return mastercard;
    if (_discover.hasMatch(digits)) return discover;
    if (_diners.hasMatch(digits)) return diners;
    if (_jcb.hasMatch(digits)) return jcb;
    if (digits.startsWith('62')) return unionPay;
    return null;
  }
}

const _groupsOfFour = [4, 4, 4, 4, 3];

/// How the digits of a number of [brand] that is [length] long are grouped.
List<int> _groupsFor(UnaCardBrand? brand, int length) => switch (brand) {
  UnaCardBrand.amex => const [4, 6, 5],
  UnaCardBrand.diners when length <= 14 => const [4, 6, 4],
  _ => _groupsOfFour,
};

/// [number]'s digits, no more than its brand has and no more than
/// [maxLength].
String _cleanNumber(String number, int maxLength) {
  final digits = _digitsOf(number);
  final max = UnaCardNumberField.lengthFor(
    UnaCardBrand.of(digits),
    maxLength: maxLength,
  );
  return digits.length > max ? digits.substring(0, max) : digits;
}

String _writeNumber(String digits) {
  if (digits.isEmpty) return '';
  final groups = _groupsFor(UnaCardBrand.of(digits), digits.length);
  final buffer = StringBuffer();
  var start = 0;
  for (final group in groups) {
    if (start >= digits.length) break;
    if (start > 0) buffer.write(' ');
    final end = math.min(start + group, digits.length);
    buffer.write(digits.substring(start, end));
    start = end;
  }
  // More digits than the groups hold: a last group of what is left.
  if (start < digits.length) {
    buffer
      ..write(' ')
      ..write(digits.substring(start));
  }
  return buffer.toString();
}

/// Whether [digits] pass the Luhn check, the check digit every card number
/// ends in.
bool _luhn(String digits) {
  var sum = 0;
  var doubled = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var digit = digits.codeUnitAt(i) - 0x30;
    if (doubled) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }
    sum += digit;
    doubled = !doubled;
  }
  return sum % 10 == 0;
}

bool _isWholeNumber(String digits) {
  if (digits.length < 12 || digits.length > 19) return false;
  final brand = UnaCardBrand.of(digits);
  if (brand != null && !brand.numberLengths.contains(digits.length)) {
    return false;
  }
  return _luhn(digits);
}

/// The month and year a payment card is good through.
///
/// ```dart
/// const expiry = UnaCardExpiry(month: 4, year: 2028);
/// expiry.isExpired(); // false until May 2028
/// ```
@immutable
class UnaCardExpiry {
  /// An expiry in [month] (1 to 12) of [year] (all four digits).
  const UnaCardExpiry({required this.month, required this.year})
    : assert(month >= 1 && month <= 12, 'A month is 1 to 12.');

  /// The month, 1 for January to 12 for December.
  final int month;

  /// The year in full: 2028, not 28.
  final int year;

  /// Whether the card is past its last month at [now], which defaults to
  /// the current time. A card is good through the whole of its month.
  bool isExpired({DateTime? now}) {
    final today = now ?? DateTime.now();
    return today.year > year || (today.year == year && today.month > month);
  }

  @override
  bool operator ==(Object other) =>
      other is UnaCardExpiry && other.month == month && other.year == year;

  @override
  int get hashCode => Object.hash(month, year);

  /// The expiry as a card prints it: `04/28`.
  @override
  String toString() =>
      '${month.toString().padLeft(2, '0')}/'
      '${(year % 100).toString().padLeft(2, '0')}';
}

final _wholeExpiry = RegExp(r'^\s*(\d{1,2})\s*[/\-.]\s*(\d{4}|\d{2})\s*$');
final _monthThenSlash = RegExp(r'^\s*(\d)\s*/(.*)$');

/// The digits of an expiry, `MMYY` at most, from what was typed or pasted.
String _expiryDigits(String raw) {
  String digits;
  // A whole date, typed elsewhere: 4/28, 04/2028, 04-28.
  final whole = _wholeExpiry.firstMatch(raw);
  final slashed = _monthThenSlash.firstMatch(raw);
  if (whole != null) {
    final year = whole.group(2)!;
    digits =
        whole.group(1)!.padLeft(2, '0') +
        (year.length == 4 ? year.substring(2) : year);
  } else if (slashed != null) {
    // One digit and a slash is a whole month.
    digits = '0${slashed.group(1)}${_digitsOf(slashed.group(2)!)}';
  } else {
    digits = _digitsOf(raw);
    // MMYYYY with nothing between.
    if (digits.length == 6 && digits.startsWith('20', 2)) {
      digits = digits.substring(0, 2) + digits.substring(4);
    }
  }
  if (digits.isEmpty) return digits;
  // No month starts with 2 to 9, so that digit is the month.
  if (digits.codeUnitAt(0) > 0x31) digits = '0$digits';
  if (digits.length >= 2) {
    final month = int.parse(digits.substring(0, 2));
    if (month == 0) {
      digits = '0${digits.substring(2)}';
    } else if (month > 12) {
      // 13 is January and the first digit of the year.
      digits = '0$digits';
    }
  }
  return digits.length > 4 ? digits.substring(0, 4) : digits;
}

String _writeExpiryDigits(String digits) => digits.length < 2
    ? digits
    : '${digits.substring(0, 2)}/${digits.substring(2)}';

UnaCardExpiry? _readExpiry(String text) {
  final digits = _digitsOf(text);
  if (digits.length != 4) return null;
  final month = int.parse(digits.substring(0, 2));
  if (month < 1 || month > 12) return null;
  return UnaCardExpiry(
    month: month,
    year: 2000 + int.parse(digits.substring(2)),
  );
}

/// Rewrites what is typed as digits in groups, with the caret kept after
/// the digit it followed.
///
/// [digitsOf] takes the text as typed to the digits kept; [write] sets
/// them out.
class _DigitGroupFormatter extends TextInputFormatter {
  const _DigitGroupFormatter({required this.digitsOf, required this.write});

  final String Function(String raw) digitsOf;
  final String Function(String digits) write;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, raw.length)
        : raw.length;
    final atEnd = caret == raw.length;
    var digits = digitsOf(raw);
    var before = math.min(
      _digitsOf(raw.substring(0, caret)).length,
      digits.length,
    );

    // A space or a slash was deleted and no digit: the digit beside it is
    // what the key was for, or the separator comes straight back.
    final oldDigits = _digitsOf(oldValue.text);
    if (raw.length < oldValue.text.length &&
        _digitsOf(raw) == oldDigits &&
        oldValue.selection.isValid &&
        oldValue.selection.isCollapsed &&
        oldValue.text == write(digitsOf(oldValue.text))) {
      final backspace = caret < oldValue.selection.extentOffset;
      final index = backspace ? before - 1 : before;
      if (index >= 0 && index < oldDigits.length) {
        digits = digitsOf(
          oldDigits.substring(0, index) + oldDigits.substring(index + 1),
        );
        before = math.min(index, digits.length);
        final text = write(digits);
        return TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(
            offset: _offsetAfter(text, before, end: before == digits.length),
          ),
        );
      }
    }

    final text = write(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: _offsetAfter(
          text,
          before,
          // Typing at the end stays at the end, past a separator the
          // digits brought with them and a zero put before a month.
          end: atEnd || before >= digits.length,
        ),
      ),
    );
  }

  /// Where the caret is in [text] once it has [count] digits before it.
  static int _offsetAfter(String text, int count, {required bool end}) {
    if (end) return text.length;
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (seen == count) return i;
      final unit = text.codeUnitAt(i);
      if (unit >= 0x30 && unit <= 0x39) seen++;
    }
    return text.length;
  }
}

const _expiryFormatter = _DigitGroupFormatter(
  digitsOf: _expiryDigits,
  write: _writeExpiryDigits,
);

String _plain(String digits) => digits;

String _cvcOfThree(String raw) => _cvcDigits(raw, 3);
String _cvcOfFour(String raw) => _cvcDigits(raw, 4);

String _cvcDigits(String raw, int max) {
  final digits = _digitsOf(raw);
  return digits.length > max ? digits.substring(0, max) : digits;
}

const _cvcFormatterOfThree = _DigitGroupFormatter(
  digitsOf: _cvcOfThree,
  write: _plain,
);

const _cvcFormatterOfFour = _DigitGroupFormatter(
  digitsOf: _cvcOfFour,
  write: _plain,
);

/// A field for a payment card's number.
///
/// Only digits can be typed, no more of them than the card's brand has,
/// and they are set out in the brand's groups as they are typed: four by
/// four, or 4, 6, 5 for American Express. A number pasted with spaces or
/// dashes is read the same way.
///
/// No number runs past [maxLength] digits, which is 16 unless the form
/// says otherwise: a card's own length when its brand has fewer
/// (American Express has fifteen), and sixteen for every other card and
/// for a number whose first digits are no brand's. A form that takes the
/// few cards with longer numbers gives `maxLength: 19`.
///
/// The value is the digits alone. Give [value] to control the field or
/// [initialValue] to seed it:
///
/// ```dart
/// UnaCardNumberField(
///   value: number,
///   onChanged: (value) => setState(() => number = value),
///   onCompleted: (_) => expiryFocus.requestFocus(),
/// )
/// ```
///
/// [UnaCardBrand.of] tells the brand from what has been typed, and
/// [isValid] whether a number is whole. The other two fields of a card
/// form are [UnaCardExpiryField] and [UnaCardCvcField].
class UnaCardNumberField extends StatelessWidget {
  /// Creates a card number field.
  const UnaCardNumberField({
    this.value,
    this.initialValue,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.maxLength = 16,
    this.placeholder,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.textInputAction,
    this.decoration,
    this.semanticLabel,
    this.keyboardToolbarBuilder,
    super.key,
  }) : assert(
         value == null || initialValue == null,
         'Give value to control the field or initialValue to seed it, not '
         'both.',
       ),
       assert(maxLength > 0, 'A card number has at least one digit.');

  /// The number's digits. A non-null value controls the field; null leaves
  /// the text to the field. Spaces and dashes in it are skipped.
  final String? value;

  /// The digits the field starts with when it keeps its own text.
  final String? initialValue;

  /// Called with the digits, and nothing else, as they change.
  final ValueChanged<String>? onChanged;

  /// Called once with the digits when they have become a whole number:
  /// one of a length its brand has that passes the check digit
  /// ([isValid]). It is where a form moves on to the expiry.
  final ValueChanged<String>? onCompleted;

  /// Called with the digits when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The most digits the number may have. Defaults to 16.
  ///
  /// A brand with shorter numbers still stops at its own length (American
  /// Express at fifteen), and one with longer numbers stops here: UnionPay
  /// cards run to nineteen digits, and take them only with
  /// `maxLength: 19`, as a number of no known brand does.
  final int maxLength;

  /// Shown while the field is empty. Defaults to `1234 1234 1234 1234`.
  final Widget? placeholder;

  /// A widget at the start of the field: a card icon, the brand's mark.
  final Widget? leading;

  /// A widget at the end of the field.
  final Widget? trailing;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the number can be read, selected and copied but not changed.
  final bool readOnly;

  /// Whether the field takes the focus when it is first built.
  final bool autofocus;

  /// The focus node of the field. One is created when null.
  final FocusNode? focusNode;

  /// The action key of the software keyboard.
  final TextInputAction? textInputAction;

  /// Merged over the theme's text field decoration.
  final UnaDecoration? decoration;

  /// {@macro UnaTextField.semanticLabel}
  final String? semanticLabel;

  /// {@macro UnaKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  /// The most digits a field with [maxLength] takes for a card of
  /// [brand]: the brand's own ([UnaCardBrand.maxNumberLength]) or
  /// [maxLength], whichever is less, and [maxLength] while the brand is
  /// not known.
  static int lengthFor(UnaCardBrand? brand, {int maxLength = 16}) =>
      math.min(brand?.maxNumberLength ?? maxLength, maxLength);

  /// [number] as a field with [maxLength] writes it: its digits in its
  /// brand's groups, `4242 4242 4242 4242`.
  static String format(String number, {int maxLength = 16}) =>
      _writeNumber(_cleanNumber(number, maxLength));

  /// Whether [number] is a whole card number: 12 to 19 digits, of a length
  /// its brand has when the brand is known, with a check digit that adds
  /// up (the Luhn check). Anything that is not a digit is skipped.
  ///
  /// It says the number is well formed, not that such a card exists.
  static bool isValid(String number) => _isWholeNumber(_digitsOf(number));

  static String _read(String text) => _digitsOf(text);

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final onSubmitted = this.onSubmitted;
    final maxLength = this.maxLength;
    return _CardTextField<String>(
      value: value,
      initialValue: initialValue,
      onChanged: onChanged == null ? null : (value) => onChanged(value ?? ''),
      onCompleted: onCompleted,
      onSubmitted: onSubmitted == null
          ? null
          : (value) => onSubmitted(value ?? ''),
      write: (value) => format(value, maxLength: maxLength),
      read: _read,
      isComplete: isValid,
      formatter: _DigitGroupFormatter(
        digitsOf: (raw) => _cleanNumber(raw, maxLength),
        write: _writeNumber,
      ),
      autofillHint: AutofillHints.creditCardNumber,
      placeholder: placeholder ?? const Text('1234 1234 1234 1234'),
      leading: leading,
      trailing: trailing,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      focusNode: focusNode,
      textInputAction: textInputAction,
      decoration: decoration,
      semanticLabel: semanticLabel,
      keyboardToolbarBuilder: keyboardToolbarBuilder,
    );
  }
}

/// A field for the month and year a payment card expires, written
/// `MM/YY`.
///
/// Only digits can be typed, four of them, and the slash writes itself
/// after the month. A month typed as one digit is filled out (4 becomes
/// `04/`, and so does 1 followed by a slash), and a date pasted as
/// `4/2028` is read the same way.
///
/// The value is a [UnaCardExpiry], null until both the month and the year
/// are there:
///
/// ```dart
/// UnaCardExpiryField(
///   value: expiry,
///   onChanged: (value) => setState(() => expiry = value),
/// )
/// ```
///
/// It takes any month of any year: whether the card has expired
/// ([UnaCardExpiry.isExpired]) is for the form to say.
class UnaCardExpiryField extends StatelessWidget {
  /// Creates a card expiry field.
  const UnaCardExpiryField({
    this.value,
    this.initialValue,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.placeholder,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.textInputAction,
    this.decoration,
    this.semanticLabel,
    this.keyboardToolbarBuilder,
    super.key,
  }) : assert(
         value == null || initialValue == null,
         'Give value to control the field or initialValue to seed it, not '
         'both.',
       );

  /// The expiry shown. A non-null value controls the field; null leaves
  /// the text to the field, as it is while a date is half typed.
  final UnaCardExpiry? value;

  /// The expiry the field starts with when it keeps its own text.
  final UnaCardExpiry? initialValue;

  /// Called with the expiry when the month and year are whole, and with
  /// null when they stop being.
  final ValueChanged<UnaCardExpiry?>? onChanged;

  /// Called once with the expiry when its last digit is typed. It is
  /// where a form moves on to the security code.
  final ValueChanged<UnaCardExpiry>? onCompleted;

  /// Called when the keyboard's action key is pressed, with the expiry or
  /// null when it is not whole.
  final ValueChanged<UnaCardExpiry?>? onSubmitted;

  /// Shown while the field is empty. Defaults to `MM/YY`.
  final Widget? placeholder;

  /// A widget at the start of the field.
  final Widget? leading;

  /// A widget at the end of the field.
  final Widget? trailing;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the date can be read, selected and copied but not changed.
  final bool readOnly;

  /// Whether the field takes the focus when it is first built.
  final bool autofocus;

  /// The focus node of the field. One is created when null.
  final FocusNode? focusNode;

  /// The action key of the software keyboard.
  final TextInputAction? textInputAction;

  /// Merged over the theme's text field decoration.
  final UnaDecoration? decoration;

  /// {@macro UnaTextField.semanticLabel}
  final String? semanticLabel;

  /// {@macro UnaKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  static String _write(UnaCardExpiry value) => value.toString();
  static bool _isComplete(String text) => _readExpiry(text) != null;

  @override
  Widget build(BuildContext context) {
    return _CardTextField<UnaCardExpiry>(
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      onCompleted: onCompleted,
      onSubmitted: onSubmitted,
      write: _write,
      read: _readExpiry,
      isComplete: _isComplete,
      formatter: _expiryFormatter,
      autofillHint: AutofillHints.creditCardExpirationDate,
      placeholder:
          placeholder ??
          Text(UnaLocalizations.of(context).cardField.expiryPlaceholder),
      leading: leading,
      trailing: trailing,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      focusNode: focusNode,
      textInputAction: textInputAction,
      decoration: decoration,
      semanticLabel: semanticLabel,
      keyboardToolbarBuilder: keyboardToolbarBuilder,
    );
  }
}

/// A field for a payment card's security code: the CVC, CVV or CID.
///
/// Only digits can be typed, as many as the card's [brand] has: three, or
/// four for American Express. While the brand is not known it takes up to
/// four.
///
/// The value is the digits:
///
/// ```dart
/// UnaCardCvcField(
///   brand: UnaCardBrand.of(number),
///   value: cvc,
///   onChanged: (value) => setState(() => cvc = value),
/// )
/// ```
class UnaCardCvcField extends StatelessWidget {
  /// Creates a card security code field.
  const UnaCardCvcField({
    this.value,
    this.initialValue,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.brand,
    this.obscureText = false,
    this.placeholder,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.textInputAction,
    this.decoration,
    this.semanticLabel,
    this.keyboardToolbarBuilder,
    super.key,
  }) : assert(
         value == null || initialValue == null,
         'Give value to control the field or initialValue to seed it, not '
         'both.',
       );

  /// The code's digits. A non-null value controls the field; null leaves
  /// the text to the field.
  final String? value;

  /// The digits the field starts with when it keeps its own text.
  final String? initialValue;

  /// Called with the digits as they change.
  final ValueChanged<String>? onChanged;

  /// Called once with the digits when the code is as long as it can be
  /// ([lengthFor] the [brand]).
  final ValueChanged<String>? onCompleted;

  /// Called with the digits when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The brand of the card the code belongs to, which says how long the
  /// code is: `UnaCardBrand.of(number)`. Null takes up to four digits.
  final UnaCardBrand? brand;

  /// Whether the digits are hidden as they are typed.
  final bool obscureText;

  /// Shown while the field is empty. Defaults to `CVC`.
  final Widget? placeholder;

  /// A widget at the start of the field.
  final Widget? leading;

  /// A widget at the end of the field.
  final Widget? trailing;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the code can be read, selected and copied but not changed.
  final bool readOnly;

  /// Whether the field takes the focus when it is first built.
  final bool autofocus;

  /// The focus node of the field. One is created when null.
  final FocusNode? focusNode;

  /// The action key of the software keyboard.
  final TextInputAction? textInputAction;

  /// Merged over the theme's text field decoration.
  final UnaDecoration? decoration;

  /// {@macro UnaTextField.semanticLabel}
  final String? semanticLabel;

  /// {@macro UnaKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  /// The most digits the security code of a card of [brand] has: the
  /// brand's own, and 4 while the brand is not known.
  static int lengthFor(UnaCardBrand? brand) => brand?.cvcLength ?? 4;

  static String _write(String value) => _cvcDigits(value, 4);
  static String _read(String text) => _digitsOf(text);
  static bool _isThree(String text) => _digitsOf(text).length == 3;
  static bool _isFour(String text) => _digitsOf(text).length == 4;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final onSubmitted = this.onSubmitted;
    final four = lengthFor(brand) == 4;
    return _CardTextField<String>(
      value: value,
      initialValue: initialValue,
      onChanged: onChanged == null ? null : (value) => onChanged(value ?? ''),
      onCompleted: onCompleted,
      onSubmitted: onSubmitted == null
          ? null
          : (value) => onSubmitted(value ?? ''),
      write: _write,
      read: _read,
      isComplete: four ? _isFour : _isThree,
      formatter: four ? _cvcFormatterOfFour : _cvcFormatterOfThree,
      autofillHint: AutofillHints.creditCardSecurityCode,
      obscureText: obscureText,
      placeholder:
          placeholder ??
          Text(UnaLocalizations.of(context).cardField.cvcPlaceholder),
      leading: leading,
      trailing: trailing,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      focusNode: focusNode,
      textInputAction: textInputAction,
      decoration: decoration,
      semanticLabel: semanticLabel,
      keyboardToolbarBuilder: keyboardToolbarBuilder,
    );
  }
}

/// The text field the three card fields are: digits through a formatter,
/// with a value of [T] read from the text and written back to it.
class _CardTextField<T extends Object> extends StatefulWidget {
  const _CardTextField({
    required this.value,
    required this.initialValue,
    required this.onChanged,
    required this.onCompleted,
    required this.onSubmitted,
    required this.write,
    required this.read,
    required this.isComplete,
    required this.formatter,
    required this.autofillHint,
    required this.placeholder,
    required this.leading,
    required this.trailing,
    required this.enabled,
    required this.readOnly,
    required this.autofocus,
    required this.focusNode,
    required this.textInputAction,
    required this.decoration,
    required this.semanticLabel,
    required this.keyboardToolbarBuilder,
    this.obscureText = false,
  });

  final T? value;
  final T? initialValue;
  final ValueChanged<T?>? onChanged;
  final ValueChanged<T>? onCompleted;
  final ValueChanged<T?>? onSubmitted;

  /// The text of a value.
  final String Function(T value) write;

  /// The value of a text, or null when it has none yet.
  final T? Function(String text) read;

  /// Whether a text is all the field asks for.
  final bool Function(String text) isComplete;

  final TextInputFormatter formatter;
  final String autofillHint;
  final bool obscureText;
  final Widget placeholder;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final UnaDecoration? decoration;
  final String? semanticLabel;
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<_CardTextField<T>> createState() => _CardTextFieldState<T>();
}

class _CardTextFieldState<T extends Object> extends State<_CardTextField<T>> {
  late final TextEditingController _controller;

  /// The value the parent last gave or was last told: nothing is reported
  /// twice in a row.
  T? _known;

  /// Whether the text was whole when it last changed: completion is
  /// reported as it is reached, not on every key after.
  bool _complete = false;

  @override
  void initState() {
    super.initState();
    final seed = widget.value ?? widget.initialValue;
    _controller = TextEditingController(
      text: seed == null ? '' : widget.write(seed),
    );
    _known = widget.read(_controller.text);
    _complete = widget.isComplete(_controller.text);
  }

  @override
  void didUpdateWidget(_CardTextField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    if (value != null) {
      // The parent's value wins. It is compared as text, so one that only
      // echoes what was typed leaves the caret where it is.
      final text = widget.write(value);
      if (text != _controller.text) _setText(text);
      _known = widget.read(text);
    } else if (oldWidget.value != null &&
        widget.read(_controller.text) == oldWidget.value) {
      // The parent took its value away while the field still showed it: a
      // form that was cleared. A value that went null because the text
      // stopped being whole is the field's own, and stays.
      _setText('');
    }
    // What is whole may have changed with the widget: a security code of
    // three digits is not, once the card is one with four.
    _complete = widget.isComplete(_controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setText(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _known = widget.read(text);
    _complete = widget.isComplete(text);
  }

  void _onTyped(String text) {
    final value = widget.read(text);
    final wasComplete = _complete;
    _complete = value != null && widget.isComplete(text);
    if (value != _known) {
      _known = value;
      widget.onChanged?.call(value);
    }
    if (value != null && _complete && !wasComplete) {
      widget.onCompleted?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onSubmitted = widget.onSubmitted;
    return UnaTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      decoration: widget.decoration,
      placeholder: widget.placeholder,
      leading: widget.leading,
      trailing: widget.trailing,
      semanticLabel: widget.semanticLabel,
      keyboardType: TextInputType.number,
      textInputAction: widget.textInputAction,
      inputFormatters: [widget.formatter],
      autofillHints: [widget.autofillHint],
      autocorrect: false,
      enableSuggestions: false,
      obscureText: widget.obscureText,
      keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
      onChanged: _onTyped,
      onSubmitted: onSubmitted == null
          ? null
          : (text) => onSubmitted(widget.read(text)),
      // Digits of one width: the groups do not jiggle as they fill.
      style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
    );
  }
}
