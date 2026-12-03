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
