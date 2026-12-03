import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CardFieldsMaxLengthExample extends StatefulWidget {
  const CardFieldsMaxLengthExample({super.key});

  @override
  State<CardFieldsMaxLengthExample> createState() =>
      _CardFieldsMaxLengthExampleState();
}

class _CardFieldsMaxLengthExampleState
    extends State<CardFieldsMaxLengthExample> {
  String number = '';

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: UnaColumn(
        gap: GapSize.sm,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnaCardNumberField(
            value: number,
            // Sixteen digits by default. Nineteen takes the cards with
            // longer numbers, such as UnionPay's (62…); a brand with
            // shorter ones still stops at its own length.
            maxLength: 19,
            placeholder: const Text('1234 1234 1234 1234 123'),
            onChanged: (value) => setState(() => number = value),
          ),
          Text(
            '${number.length} of '
            '${UnaCardNumberField.lengthFor(UnaCardBrand.of(number), maxLength: 19)}'
            ' digits',
            style: theme.textTheme.muted,
          ),
        ],
      ),
    );
  }
}
