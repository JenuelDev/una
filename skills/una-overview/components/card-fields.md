# Card Fields

The three fields of a payment card: `UnaCardNumberField`, `UnaCardExpiryField` and `UnaCardCvcField`. Each takes digits only, no more than the card has, and sets them out as they are typed: the number in groups, the expiry as `MM/YY`. They ask for the number keyboard and the browser's or the system's card autofill.

## Default

The values are plain: the number's digits, a `UnaCardExpiry` (null until month and year are whole) and the code's digits. `onCompleted` is where a form moves the focus on.

```dart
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
```

## Brand and validity

`UnaCardBrand.of` tells the brand from the first digits, which sets the length and the grouping of the number and the length of the security code. No number runs past `maxLength`, 16 by default; `maxLength: 19` takes the few cards with longer numbers. `UnaCardNumberField.isValid` checks the length and the check digit.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CardFieldsBrandExample extends StatefulWidget {
  const CardFieldsBrandExample({super.key});

  @override
  State<CardFieldsBrandExample> createState() => _CardFieldsBrandExampleState();
}

class _CardFieldsBrandExampleState extends State<CardFieldsBrandExample> {
  // An American Express test number: fifteen digits, grouped 4, 6, 5.
  String number = '378282246310005';

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    // Told from the first digits; null while they do not say.
    final brand = UnaCardBrand.of(number);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: UnaColumn(
        gap: GapSize.sm,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnaCardNumberField(
            value: number,
            onChanged: (value) => setState(() => number = value),
            trailing: brand == null
                ? null
                : Text(brand.label, style: theme.textTheme.caption),
          ),
          Text(
            UnaCardNumberField.isValid(number)
                ? 'A whole number: the check digit adds up.'
                : 'Not a whole card number yet.',
            style: theme.textTheme.muted,
          ),
        ],
      ),
    );
  }
}
```

## Longer numbers

A card number has sixteen digits at most unless `maxLength` says otherwise. With 19 the field takes the longest cards; Visa and the other sixteen-digit brands still stop at sixteen, and American Express at fifteen.

```dart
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
```

## In a form

`UnaCardNumberFormField`, `UnaCardExpiryFormField` and `UnaCardCvcFormField` add a label, a description and validation.

```dart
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
```
