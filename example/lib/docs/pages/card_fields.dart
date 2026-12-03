import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/card_fields/card_fields_basic.dart';
import 'package:example/docs/examples/card_fields/card_fields_brand.dart';
import 'package:example/docs/examples/card_fields/card_fields_form.dart';
import 'package:example/docs/examples/card_fields/card_fields_max_length.dart';

final cardFieldsDoc = ComponentDoc(
  slug: 'card_fields',
  title: 'Card Fields',
  description:
      'The three fields of a payment card: `UnaCardNumberField`, '
      '`UnaCardExpiryField` and `UnaCardCvcField`. Each takes digits only, '
      'no more than the card has, and sets them out as they are typed: the '
      'number in groups, the expiry as `MM/YY`. They ask for the number '
      'keyboard and the browser\'s or the system\'s card autofill.',
  examples: [
    ComponentExample(
      id: 'card_fields_basic',
      title: 'Default',
      description:
          'The values are plain: the number\'s digits, a `UnaCardExpiry` '
          '(null until month and year are whole) and the code\'s digits. '
          '`onCompleted` is where a form moves the focus on.',
      builder: (_) => const CardFieldsBasicExample(),
    ),
    ComponentExample(
      id: 'card_fields_brand',
      title: 'Brand and validity',
      description:
          '`UnaCardBrand.of` tells the brand from the first digits, which '
          'sets the length and the grouping of the number and the length of '
          'the security code. No number runs past `maxLength`, 16 by '
          'default; `maxLength: 19` takes the few cards with longer '
          'numbers. `UnaCardNumberField.isValid` checks the length and the '
          'check digit.',
      builder: (_) => const CardFieldsBrandExample(),
    ),
    ComponentExample(
      id: 'card_fields_max_length',
      title: 'Longer numbers',
      description:
          'A card number has sixteen digits at most unless `maxLength` '
          'says otherwise. With 19 the field takes the longest cards; Visa '
          'and the other sixteen-digit brands still stop at sixteen, and '
          'American Express at fifteen.',
      builder: (_) => const CardFieldsMaxLengthExample(),
    ),
    ComponentExample(
      id: 'card_fields_form',
      title: 'In a form',
      description:
          '`UnaCardNumberFormField`, `UnaCardExpiryFormField` and '
          '`UnaCardCvcFormField` add a label, a description and '
          'validation.',
      minPreviewHeight: 340,
      builder: (_) => const CardFieldsFormExample(),
    ),
  ],
);
