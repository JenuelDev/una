import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

Widget _app(Widget child) {
  return UnaApp(
    home: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 280, child: child),
          const SizedBox(height: 20),
          // Somewhere else for the focus to go.
          const Focus(child: SizedBox(key: Key('elsewhere'), height: 20)),
        ],
      ),
    ),
  );
}

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

String _text(WidgetTester tester) => _editable(tester).controller.text;

int _caret(WidgetTester tester) =>
    _editable(tester).controller.selection.extentOffset;

/// What the keyboard sends after a key: the whole text and the caret.
Future<void> _edit(WidgetTester tester, String text, int caret) async {
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    ),
  );
  await tester.pump();
}

/// A parent that takes every value it is told.
class _NumberHost extends StatefulWidget {
  const _NumberHost({this.changes});

  final List<String>? changes;

  @override
  State<_NumberHost> createState() => _NumberHostState();
}

class _NumberHostState extends State<_NumberHost> {
  String number = '';

  @override
  Widget build(BuildContext context) {
    return UnaCardNumberField(
      value: number,
      onChanged: (value) {
        widget.changes?.add(value);
        setState(() => number = value);
      },
    );
  }
}

class _ExpiryHost extends StatefulWidget {
  const _ExpiryHost({this.changes});

  final List<UnaCardExpiry?>? changes;

  @override
  State<_ExpiryHost> createState() => _ExpiryHostState();
}

class _ExpiryHostState extends State<_ExpiryHost> {
  UnaCardExpiry? expiry;

  @override
  Widget build(BuildContext context) {
    return UnaCardExpiryField(
      value: expiry,
      onChanged: (value) {
        widget.changes?.add(value);
        setState(() => expiry = value);
      },
    );
  }
}

void main() {
  group('UnaCardBrand', () {
    test('is told from the first digits', () {
      expect(UnaCardBrand.of(''), isNull);
      expect(UnaCardBrand.of('4'), UnaCardBrand.visa);
      expect(UnaCardBrand.of('4242 4242'), UnaCardBrand.visa);
      expect(UnaCardBrand.of('51'), UnaCardBrand.mastercard);
      expect(UnaCardBrand.of('55'), UnaCardBrand.mastercard);
      expect(UnaCardBrand.of('2221'), UnaCardBrand.mastercard);
      expect(UnaCardBrand.of('2720'), UnaCardBrand.mastercard);
      expect(UnaCardBrand.of('2220'), isNull);
      expect(UnaCardBrand.of('2721'), isNull);
      expect(UnaCardBrand.of('34'), UnaCardBrand.amex);
      expect(UnaCardBrand.of('37'), UnaCardBrand.amex);
      expect(UnaCardBrand.of('3'), isNull);
      expect(UnaCardBrand.of('6011'), UnaCardBrand.discover);
      expect(UnaCardBrand.of('65'), UnaCardBrand.discover);
      expect(UnaCardBrand.of('644'), UnaCardBrand.discover);
      expect(UnaCardBrand.of('305'), UnaCardBrand.diners);
      expect(UnaCardBrand.of('36'), UnaCardBrand.diners);
      expect(UnaCardBrand.of('3528'), UnaCardBrand.jcb);
      expect(UnaCardBrand.of('3589'), UnaCardBrand.jcb);
      expect(UnaCardBrand.of('62'), UnaCardBrand.unionPay);
      expect(UnaCardBrand.of('9'), isNull);
    });

    test('says how long its numbers and codes are', () {
      expect(UnaCardBrand.visa.maxNumberLength, 16);
      expect(UnaCardBrand.amex.maxNumberLength, 15);
      expect(UnaCardBrand.amex.cvcLength, 4);
      expect(UnaCardBrand.visa.cvcLength, 3);
      expect(UnaCardBrand.unionPay.numberLengths, [16, 17, 18, 19]);
      expect(UnaCardCvcField.lengthFor(null), 4);
      // Sixteen at most by default, and fewer where the brand has fewer.
      expect(UnaCardNumberField.lengthFor(null), 16);
      expect(UnaCardNumberField.lengthFor(UnaCardBrand.amex), 15);
      expect(UnaCardNumberField.lengthFor(UnaCardBrand.unionPay), 16);
      expect(UnaCardNumberField.lengthFor(null, maxLength: 19), 19);
      expect(
        UnaCardNumberField.lengthFor(UnaCardBrand.unionPay, maxLength: 19),
        19,
      );
      expect(
        UnaCardNumberField.lengthFor(UnaCardBrand.visa, maxLength: 19),
        16,
      );
      expect(
        UnaCardNumberField.lengthFor(UnaCardBrand.visa, maxLength: 12),
        12,
      );
      expect(UnaCardCvcField.lengthFor(UnaCardBrand.mastercard), 3);
    });
  });

  group('UnaCardNumberField.format and isValid', () {
    test('groups the digits as the brand does', () {
      expect(UnaCardNumberField.format(''), '');
      expect(
        UnaCardNumberField.format('4242424242424242'),
        '4242 4242 4242 4242',
      );
      expect(UnaCardNumberField.format('4242-4242-42'), '4242 4242 42');
      expect(
        UnaCardNumberField.format('378282246310005'),
        '3782 822463 10005',
      );
      expect(UnaCardNumberField.format('30569309025904'), '3056 930902 5904');
      expect(
        UnaCardNumberField.format('3056930902590412'),
        '3056 9309 0259 0412',
      );
      // No brand: sixteen digits, four by four.
      expect(
        UnaCardNumberField.format('9999999999999999999999'),
        '9999 9999 9999 9999',
      );
      // UnionPay's numbers are the long ones, taken when asked for.
      expect(
        UnaCardNumberField.format('6200000000000000000000'),
        '6200 0000 0000 0000',
      );
      expect(
        UnaCardNumberField.format('6200000000000000000000', maxLength: 19),
        '6200 0000 0000 0000 000',
      );
      expect(
        UnaCardNumberField.format('9999999999999999999999', maxLength: 19),
        '9999 9999 9999 9999 999',
      );
      // No more than the brand has.
      expect(
        UnaCardNumberField.format('42424242424242429'),
        '4242 4242 4242 4242',
      );
    });

    test('checks the length and the check digit', () {
      expect(UnaCardNumberField.isValid('4242 4242 4242 4242'), isTrue);
      expect(UnaCardNumberField.isValid('4242 4242 4242 4241'), isFalse);
      expect(UnaCardNumberField.isValid('4242 4242 4242'), isFalse);
      expect(UnaCardNumberField.isValid('378282246310005'), isTrue);
      expect(UnaCardNumberField.isValid('5555555555554444'), isTrue);
      expect(UnaCardNumberField.isValid('30569309025904'), isTrue);
      expect(UnaCardNumberField.isValid(''), isFalse);
      expect(UnaCardNumberField.isValid('0000'), isFalse);
    });
  });

  group('UnaCardExpiry', () {
    test('is good through the whole of its month', () {
      const expiry = UnaCardExpiry(month: 4, year: 2028);
      expect(expiry.isExpired(now: DateTime(2028, 4, 30, 23, 59)), isFalse);
      expect(expiry.isExpired(now: DateTime(2028, 5)), isTrue);
      expect(expiry.isExpired(now: DateTime(2027, 12)), isFalse);
      expect(expiry.isExpired(now: DateTime(2029)), isTrue);
      expect('$expiry', '04/28');
      expect(expiry, const UnaCardExpiry(month: 4, year: 2028));
      expect(expiry, isNot(const UnaCardExpiry(month: 5, year: 2028)));
    });
  });

  group('UnaCardNumberField', () {
    testWidgets('takes digits only, in groups, no more than the brand has', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(_app(_NumberHost(changes: changes)));

      await tester.enterText(find.byType(EditableText), '42a4-2');
      await tester.pump();
      expect(_text(tester), '4242');
      expect(changes.last, '4242');

      await tester.enterText(find.byType(EditableText), '42424');
      await tester.pump();
      expect(_text(tester), '4242 4');
      expect(_caret(tester), 6);

      await tester.enterText(find.byType(EditableText), '42424242424242429999');
      await tester.pump();
      expect(_text(tester), '4242 4242 4242 4242');
      expect(changes.last, '4242424242424242');

      await tester.enterText(find.byType(EditableText), '3782822463100059');
      await tester.pump();
      expect(_text(tester), '3782 822463 10005');
      expect(changes.last, '378282246310005');

      await tester.enterText(find.byType(EditableText), '');
      await tester.pump();
      expect(changes.last, '');
    });

    testWidgets('takes sixteen digits at most by default', (tester) async {
      await tester.pumpWidget(_app(const _NumberHost()));
      // The placeholder's own digits, which are no brand's, and then some.
      await tester.enterText(find.byType(EditableText), '12341234123412345678');
      await tester.pump();
      expect(_text(tester), '1234 1234 1234 1234');

      // Whatever a number starts with.
      for (var prefix = 0; prefix < 100; prefix++) {
        final start = prefix.toString().padLeft(2, '0');
        final digits = UnaCardNumberField.format(
          '$start${'1' * 20}',
        ).replaceAll(' ', '');
        expect(
          digits.length,
          lessThanOrEqualTo(16),
          reason: 'a number starting $start',
        );
      }
    });

    testWidgets('maxLength takes the longer numbers, and cuts shorter', (
      tester,
    ) async {
      final changes = <String>[];
      Widget field(int maxLength) => _app(
        UnaCardNumberField(maxLength: maxLength, onChanged: changes.add),
      );
      final editable = find.byType(EditableText);

      await tester.pumpWidget(field(19));
      await tester.enterText(editable, '12341234123412345678');
      await tester.pump();
      expect(_text(tester), '1234 1234 1234 1234 567');
      expect(changes.last, '1234123412341234567');
      await tester.enterText(editable, '62001111222233334445678');
      await tester.pump();
      expect(_text(tester), '6200 1111 2222 3333 444');
      // A brand's own length still holds.
      await tester.enterText(editable, '42424242424242429999');
      await tester.pump();
      expect(_text(tester), '4242 4242 4242 4242');
      await tester.enterText(editable, '3782822463100059');
      await tester.pump();
      expect(_text(tester), '3782 822463 10005');

      await tester.pumpWidget(field(12));
      await tester.enterText(editable, '4242424242424242');
      await tester.pump();
      expect(_text(tester), '4242 4242 4242');
      expect(changes.last, '424242424242');
    });

    testWidgets('the form field passes maxLength on', (tester) async {
      await tester.pumpWidget(
        _app(UnaForm(child: UnaCardNumberFormField(id: 'n', maxLength: 19))),
      );
      await tester.enterText(
        find.byType(EditableText),
        '12341234123412345678',
      );
      await tester.pump();
      expect(_text(tester), '1234 1234 1234 1234 567');
    });

    testWidgets('asks for a number keyboard and the card number autofill', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const UnaCardNumberField()));
      final editable = _editable(tester);
      expect(editable.keyboardType, TextInputType.number);
      expect(editable.autofillHints, [AutofillHints.creditCardNumber]);
      expect(find.text('1234 1234 1234 1234'), findsOneWidget);
    });

    testWidgets('a backspace over a space takes the digit before it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _NumberHost()));
      await tester.showKeyboard(find.byType(EditableText));
      await _edit(tester, '42424', 5);
      expect(_text(tester), '4242 4');

      // The caret after the space, then backspace: the space is gone from
      // what the keyboard sends.
      await _edit(tester, '4242 4', 5);
      await _edit(tester, '42424', 4);
      expect(_text(tester), '4244');
      expect(_caret(tester), 3);
    });

    testWidgets('a delete before a space takes the digit after it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _NumberHost()));
      await tester.showKeyboard(find.byType(EditableText));
      await _edit(tester, '424256', 6);
      expect(_text(tester), '4242 56');
      await _edit(tester, '4242 56', 4);
      await _edit(tester, '424256', 4);
      expect(_text(tester), '4242 6');
      expect(_caret(tester), 4);
    });

    testWidgets('a digit typed in the middle keeps the caret after it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _NumberHost()));
      await tester.showKeyboard(find.byType(EditableText));
      await _edit(tester, '42424242', 8);
      expect(_text(tester), '4242 4242');
      await _edit(tester, '42142 4242', 3);
      expect(_text(tester), '4214 2424 2');
      expect(_caret(tester), 3);
    });

    testWidgets('reports a whole number once, and not a mistyped one', (
      tester,
    ) async {
      final completed = <String>[];
      await tester.pumpWidget(
        _app(UnaCardNumberField(onCompleted: completed.add)),
      );
      await tester.enterText(find.byType(EditableText), '4242424242424241');
      await tester.pump();
      expect(completed, isEmpty);
      await tester.enterText(find.byType(EditableText), '4242424242424242');
      await tester.pump();
      expect(completed, ['4242424242424242']);
      await tester.enterText(find.byType(EditableText), '424242424242424');
      await tester.enterText(find.byType(EditableText), '4242424242424242');
      await tester.pump();
      expect(completed, hasLength(2));
    });

    testWidgets('shows the value its parent gives', (tester) async {
      await tester.pumpWidget(
        _app(const UnaCardNumberField(value: '5555 5555')),
      );
      expect(_text(tester), '5555 5555');
      await tester.pumpWidget(
        _app(const UnaCardNumberField(value: '378282246310005')),
      );
      expect(_text(tester), '3782 822463 10005');
      await tester.pumpWidget(_app(const UnaCardNumberField(value: '')));
      expect(_text(tester), '');
    });

    testWidgets('keeps its own text from an initial value', (tester) async {
      await tester.pumpWidget(
        _app(const UnaCardNumberField(initialValue: '4242424242424242')),
      );
      expect(_text(tester), '4242 4242 4242 4242');
      await tester.enterText(find.byType(EditableText), '4111');
      await tester.pump();
      expect(_text(tester), '4111');
    });
  });

  group('UnaCardExpiryField', () {
    testWidgets('writes the slash and fills out the month', (tester) async {
      final changes = <UnaCardExpiry?>[];
      await tester.pumpWidget(_app(_ExpiryHost(changes: changes)));
      final field = find.byType(EditableText);

      Future<String> typed(String text) async {
        await tester.enterText(field, text);
        await tester.pump();
        return _text(tester);
      }

      expect(await typed('4'), '04/');
      expect(await typed('1'), '1');
      expect(await typed('0'), '0');
      expect(await typed('00'), '0');
      expect(await typed('12'), '12/');
      expect(await typed('13'), '01/3');
      expect(await typed('1/'), '01/');
      expect(await typed('ab'), '');
      expect(changes, isEmpty);

      expect(await typed('0428'), '04/28');
      expect(changes.last, const UnaCardExpiry(month: 4, year: 2028));
      expect(await typed('04289'), '04/28');
      expect(await typed('4/2031'), '04/31');
      expect(changes.last, const UnaCardExpiry(month: 4, year: 2031));
      expect(await typed('11-29'), '11/29');
      expect(await typed('112029'), '11/29');
    });

    testWidgets("a half typed date is the field's own", (tester) async {
      final changes = <UnaCardExpiry?>[];
      await tester.pumpWidget(_app(_ExpiryHost(changes: changes)));
      await tester.enterText(find.byType(EditableText), '0428');
      await tester.pump();
      expect(changes, [const UnaCardExpiry(month: 4, year: 2028)]);

      await tester.enterText(find.byType(EditableText), '04/2');
      await tester.pump();
      expect(changes.last, isNull);
      expect(_text(tester), '04/2');
    });

    testWidgets('a backspace over the slash takes the digit before it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _ExpiryHost()));
      await tester.showKeyboard(find.byType(EditableText));
      await _edit(tester, '4', 1);
      expect(_text(tester), '04/');
      expect(_caret(tester), 3);
      await _edit(tester, '04', 2);
      expect(_text(tester), '0');
      await _edit(tester, '', 0);
      expect(_text(tester), '');
    });

    testWidgets('shows the value its parent gives, and clears with it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const UnaCardExpiryField(
            value: UnaCardExpiry(month: 9, year: 2030),
          ),
        ),
      );
      expect(_text(tester), '09/30');
      await tester.pumpWidget(
        _app(
          const UnaCardExpiryField(
            value: UnaCardExpiry(month: 12, year: 2031),
          ),
        ),
      );
      expect(_text(tester), '12/31');
      await tester.pumpWidget(_app(const UnaCardExpiryField()));
      expect(_text(tester), '');
    });

    testWidgets('reports the last digit and asks for the expiry autofill', (
      tester,
    ) async {
      final completed = <UnaCardExpiry>[];
      await tester.pumpWidget(
        _app(UnaCardExpiryField(onCompleted: completed.add)),
      );
      expect(find.text('MM/YY'), findsOneWidget);
      expect(_editable(tester).autofillHints, [
        AutofillHints.creditCardExpirationDate,
      ]);
      await tester.enterText(find.byType(EditableText), '042');
      await tester.pump();
      expect(completed, isEmpty);
      await tester.enterText(find.byType(EditableText), '0428');
      await tester.pump();
      expect(completed, [const UnaCardExpiry(month: 4, year: 2028)]);
    });
  });

  group('UnaCardCvcField', () {
    testWidgets('takes as many digits as the brand has', (tester) async {
      final changes = <String>[];
      final completed = <String>[];
      Widget field(UnaCardBrand? brand) => _app(
        UnaCardCvcField(
          brand: brand,
          onChanged: changes.add,
          onCompleted: completed.add,
        ),
      );

      await tester.pumpWidget(field(UnaCardBrand.visa));
      expect(find.text('CVC'), findsOneWidget);
      expect(_editable(tester).autofillHints, [
        AutofillHints.creditCardSecurityCode,
      ]);
      await tester.enterText(find.byType(EditableText), '1a2');
      await tester.pump();
      expect(_text(tester), '12');
      expect(completed, isEmpty);
      await tester.enterText(find.byType(EditableText), '12345');
      await tester.pump();
      expect(_text(tester), '123');
      expect(changes.last, '123');
      expect(completed, ['123']);

      // Three digits are not the whole code of a card with four.
      await tester.pumpWidget(field(UnaCardBrand.amex));
      await tester.enterText(find.byType(EditableText), '56789');
      await tester.pump();
      expect(_text(tester), '5678');
      expect(completed.last, '5678');

      await tester.pumpWidget(field(null));
      await tester.enterText(find.byType(EditableText), '98765');
      await tester.pump();
      expect(_text(tester), '9876');
    });

    testWidgets('can hide its digits', (tester) async {
      await tester.pumpWidget(_app(const UnaCardCvcField(obscureText: true)));
      expect(_editable(tester).obscureText, isTrue);
    });
  });

  group('The card form fields', () {
    testWidgets('validate, hold their values and reset', (tester) async {
      final formKey = GlobalKey<UnaFormState>();
      await tester.pumpWidget(
        _app(
          UnaForm(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                UnaCardNumberFormField(
                  id: 'number',
                  label: const Text('Card number'),
                  validator: (value) => UnaCardNumberField.isValid(value ?? '')
                      ? null
                      : 'Enter the whole card number',
                ),
                UnaCardExpiryFormField(
                  id: 'expiry',
                  label: const Text('Expires'),
                  validator: (value) =>
                      value == null ? 'Enter the month and year' : null,
                ),
                UnaCardCvcFormField(
                  id: 'cvc',
                  label: const Text('Security code'),
                  brand: UnaCardBrand.visa,
                  validator: (value) => (value ?? '').length < 3
                      ? 'Enter the security code'
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
      final fields = find.byType(EditableText);
      expect(fields, findsNWidgets(3));
      String textOf(int index) =>
          tester.widget<EditableText>(fields.at(index)).controller.text;

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter the whole card number'), findsOneWidget);
      expect(find.text('Enter the month and year'), findsOneWidget);
      expect(find.text('Enter the security code'), findsOneWidget);

      await tester.enterText(fields.at(0), '4242424242424242');
      await tester.enterText(fields.at(1), '0428');
      await tester.enterText(fields.at(2), '123');
      await tester.pump();
      expect(textOf(0), '4242 4242 4242 4242');
      expect(textOf(1), '04/28');
      expect(formKey.currentState!.value, {
        'number': '4242424242424242',
        'expiry': const UnaCardExpiry(month: 4, year: 2028),
        'cvc': '123',
      });
      expect(formKey.currentState!.validate(), isTrue);

      // A half typed date is null to the form, and a reset clears it too.
      await tester.enterText(fields.at(1), '04/2');
      await tester.pump();
      expect(formKey.currentState!.value['expiry'], isNull);
      formKey.currentState!.reset();
      await tester.pump();
      expect(textOf(0), '');
      expect(textOf(1), '');
      expect(textOf(2), '');
    });
  });
}
