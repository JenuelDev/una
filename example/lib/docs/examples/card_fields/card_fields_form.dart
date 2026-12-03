import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CardFieldsFormExample extends StatefulWidget {
  const CardFieldsFormExample({super.key});

  @override
  State<CardFieldsFormExample> createState() => _CardFieldsFormExampleState();
}

class _CardFieldsFormExampleState extends State<CardFieldsFormExample> {
  final formKey = GlobalKey<UnaFormState>();
  UnaCardBrand? brand;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: UnaForm(
        key: formKey,
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnaCardNumberFormField(
              id: 'number',
              label: const Text('Card number'),
              onChanged: (value) =>
                  setState(() => brand = UnaCardBrand.of(value ?? '')),
              validator: (value) => UnaCardNumberField.isValid(value ?? '')
                  ? null
                  : 'Enter the whole card number',
            ),
            UnaRow(
              gap: GapSize.md,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: UnaCardExpiryFormField(
                    id: 'expiry',
                    label: const Text('Expires'),
                    // The value is null until month and year are whole.
                    validator: (value) => switch (value) {
                      null => 'Enter the month and year',
                      final expiry when expiry.isExpired() =>
                        'This card has expired',
                      _ => null,
                    },
                  ),
                ),
                Expanded(
                  child: UnaCardCvcFormField(
                    id: 'cvc',
                    label: const Text('Security code'),
                    brand: brand,
                    validator: (value) =>
                        (value ?? '').length < UnaCardCvcField.lengthFor(brand)
                        ? 'Enter the code'
                        : null,
                  ),
                ),
              ],
            ),
            UnaButton(
              onPressed: () => formKey.currentState!.validate(),
              child: const Text('Pay'),
            ),
          ],
        ),
      ),
    );
  }
}
