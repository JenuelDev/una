import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/intl_locale.dart';
import 'package:una/una.dart';

import '../../una_harness.dart';

/// [child] in [locale], whatever the app's is.
Widget inLocale(Locale locale, Widget child) => Builder(
  builder: (context) =>
      Localizations.override(context: context, locale: locale, child: child),
);

void main() {
  // This file never loads date symbols: every date locale but American
  // English is unloaded here, and asking intl about one throws.
  group('resolveIntlLocale', () {
    bool knows(String name) => const {'de_CH', 'de', 'en_US'}.contains(name);

    test('a locale intl knows is used as it is', () {
      expect(
        resolveIntlLocale(const Locale('de', 'CH'), exists: knows),
        'de_CH',
      );
      expect(intlNumberLocale(const Locale('de', 'AT')), 'de_AT');
    });

    test('a known language in an unknown region falls back to the '
        'language', () {
      expect(
        resolveIntlLocale(const Locale('de', 'XX'), exists: knows),
        'de',
      );
      expect(intlNumberLocale(const Locale('fr', 'XX')), 'fr');
    });

    test('an unknown locale falls back to American English', () {
      expect(
        resolveIntlLocale(const Locale('xx', 'YY'), exists: knows),
        'en_US',
      );
      expect(resolveIntlLocale(null, exists: knows), 'en_US');
      expect(intlNumberLocale(const Locale('xx')), 'en_US');
      expect(NumberFormat.decimalPattern(intlNumberLocale(null)), isNotNull);
    });

    test('a lookup that throws counts as unknown', () {
      bool throws(String name) => throw StateError('no symbols');
      expect(resolveIntlLocale(const Locale('de'), exists: throws), 'en_US');
      // Date symbols are not loaded in this file.
      expect(intlDateLocale(const Locale('de', 'DE')), 'en_US');
      expect(intlDateLocale(const Locale('en', 'US')), 'en_US');
    });
  });

  group('widgets under a locale intl cannot format in', () {
    for (final locale in const [Locale('de', 'DE'), Locale('xx', 'YY')]) {
      testWidgets('build without throwing in $locale', (tester) async {
        await pumpUna(
          tester,
          inLocale(
            locale,
            SingleChildScrollView(
              child: Column(
                children: [
                  UnaCalendar(initialMonth: DateTime(2025, 9)),
                  UnaDatePicker(value: DateTime(2025, 9, 3), onChanged: (_) {}),
                  const UnaPagination(page: 3, pageCount: 1200),
                  UnaDateField(initialValue: DateTime(2025, 9, 3)),
                ],
              ),
            ),
          ),
          surfaceSize: const Size(1200, 1600),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(UnaCalendar), findsOneWidget);
        expect(find.byType(UnaPagination), findsOneWidget);
      });
    }
  });
}
