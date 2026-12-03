import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CardFieldsBasicExample extends StatefulWidget {
  const CardFieldsBasicExample({super.key});

  @override
  State<CardFieldsBasicExample> createState() => _CardFieldsBasicExampleState();
}

class _CardFieldsBasicExampleState extends State<CardFieldsBasicExample> {
  String number = '';
  UnaCardExpiry? expiry;
  String cvc = '';

  final expiryFocus = FocusNode();
  final cvcFocus = FocusNode();

  @override
  void dispose() {
    expiryFocus.dispose();
    cvcFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: UnaColumn(
        gap: GapSize.md,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Digits only, grouped as they are typed. The value is the
          // digits, with no spaces.
          UnaCardNumberField(
            value: number,
            leading: const PhosphorIcon(PhosphorIconsRegular.creditCard),
            onChanged: (value) => setState(() => number = value),
            // A whole number moves on to the next field.
            onCompleted: (_) => expiryFocus.requestFocus(),
          ),
          UnaRow(
            gap: GapSize.md,
            children: [
              Expanded(
                // The slash writes itself; 4 becomes 04/.
                child: UnaCardExpiryField(
                  value: expiry,
                  focusNode: expiryFocus,
                  onChanged: (value) => setState(() => expiry = value),
                  onCompleted: (_) => cvcFocus.requestFocus(),
                ),
              ),
              Expanded(
                child: UnaCardCvcField(
                  value: cvc,
                  focusNode: cvcFocus,
                  // Three digits, or four for American Express.
                  brand: UnaCardBrand.of(number),
                  onChanged: (value) => setState(() => cvc = value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
