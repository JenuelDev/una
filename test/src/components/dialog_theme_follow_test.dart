import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// An open dialog or sheet follows the app theme: switching light/dark while
/// it is open restyles it too. It used to keep the theme it was opened with.
void main() {
  testWidgets('an open dialog follows a light/dark switch', (tester) async {
    final mode = ValueNotifier(UnaThemeMode.light);
    addTearDown(mode.dispose);
    Brightness? seen;

    await tester.pumpWidget(
      ValueListenableBuilder(
        valueListenable: mode,
        builder: (context, themeMode, _) => UnaApp(
          themeMode: themeMode,
          theme: UnaThemeData(
            brightness: Brightness.light,
            colorScheme: const IrisColorScheme.light(),
          ),
          darkTheme: UnaThemeData(
            brightness: Brightness.dark,
            colorScheme: const IrisColorScheme.dark(),
          ),
          home: Builder(
            builder: (context) => Center(
              child: UnaButton(
                onPressed: () => showUnaDialog<void>(
                  context: context,
                  builder: (context) => UnaDialog(
                    child: Builder(
                      builder: (context) {
                        seen = UnaTheme.of(context).brightness;
                        return const Text('content');
                      },
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(seen, Brightness.light);

    mode.value = UnaThemeMode.dark;
    await tester.pumpAndSettle();
    expect(find.text('content'), findsOneWidget);
    expect(seen, Brightness.dark);
  });

  testWidgets('a dialog opened from a re-themed subtree keeps that theme', (
    tester,
  ) async {
    Brightness? seen;
    await tester.pumpWidget(
      UnaApp(
        theme: UnaThemeData(
          brightness: Brightness.light,
          colorScheme: const IrisColorScheme.light(),
        ),
        home: UnaThemeScope(
          data: UnaThemeData(
            brightness: Brightness.dark,
            colorScheme: const IrisColorScheme.dark(),
          ),
          child: Builder(
            builder: (context) => Center(
              child: UnaButton(
                onPressed: () => showUnaDialog<void>(
                  context: context,
                  builder: (context) => UnaDialog(
                    child: Builder(
                      builder: (context) {
                        seen = UnaTheme.of(context).brightness;
                        return const Text('content');
                      },
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(seen, Brightness.dark);
  });
}
