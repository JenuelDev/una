import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// Every context menu used to share one tap-region group, so a tap on another
/// menu's trigger counted as "inside" and the open menu never closed.
void main() {
  Future<void> pumpMenus(
    WidgetTester tester,
    UnaPopoverController a,
    UnaPopoverController b,
  ) async {
    await tester.pumpWidget(
      UnaApp(
        home: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            UnaContextMenu(
              controller: a,
              items: const [UnaMenuItem(child: Text('a item'))],
              child: const SizedBox(width: 80, height: 40, child: Text('A')),
            ),
            UnaContextMenu(
              controller: b,
              items: const [UnaMenuItem(child: Text('b item'))],
              child: const SizedBox(width: 80, height: 40, child: Text('B')),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets("a tap on another menu's trigger closes the open menu", (
    tester,
  ) async {
    final a = UnaPopoverController();
    final b = UnaPopoverController();
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    await pumpMenus(tester, a, b);

    a.open();
    await tester.pumpAndSettle();
    expect(find.text('a item'), findsOneWidget);

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(a.isOpen, isFalse);
  });
}
