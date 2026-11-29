import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The text of one numeric segment of a composite field (a date's day,
/// month or year, a time's hour, minute or second): digits only, at most
/// [digits] of them, held at or under [max]. A two-digit segment holding
/// one digit shows it with a leading zero.
@internal
class DigitSegmentController extends TextEditingController {
  DigitSegmentController({required this.digits, required this.max});

  /// How many digits the segment holds.
  final int digits;

  /// The largest number the segment takes.
  int max;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (int.tryParse(value.text) == null) return const TextSpan();
    return TextSpan(
      style: style,
      children: [
        if (digits == 2 && value.text.length == 1) const TextSpan(text: '0'),
        TextSpan(text: text),
      ],
    );
  }

  @override
  set text(String newText) {
    value = value.copyWith(
      text: _adjust(newText),
      selection: const TextSelection.collapsed(offset: -1),
      composing: TextRange.empty,
    );
  }

  @override
  set value(TextEditingValue newValue) {
    final text = _adjust(newValue.text);
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// A digit typed into a full segment starts a new number (what came
  /// after the first [digits] is kept); anything that is not a number
  /// empties the segment; a number over [max] is [max].
  String _adjust(String text) {
    var adjusted = text;
    if (adjusted.length > digits) adjusted = adjusted.substring(digits);
    final number = int.tryParse(adjusted);
    if (number == null) return '';
    if (number > max) return max.toString();
    return adjusted;
  }
}
