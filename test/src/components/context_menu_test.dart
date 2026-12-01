import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/context_menu.dart';
import 'package:una/src/components/popover.dart';
import 'package:una/src/icons/phosphor_icons.dart';

void main() {
  // Helper method to create a test widget wrapped in UnaApp and Scaffold
  Widget createTestWidget(Widget child) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(body: child),
    );
  }

  group('UnaContextMenuRegion tapEnabled', () {
    Widget buildRegion({
      UnaPopoverController? controller,
      bool? tapEnabled,
    }) {
      return UnaApp(
        builder: (context, child) => UnaMaterial(child: child!),
        home: Scaffold(
          body: UnaContextMenuRegion(
            controller: controller,
            tapEnabled: tapEnabled,
            items: const [UnaMenuItem(child: Text('Item'))],
            child: const SizedBox(width: 200, height: 200, key: Key('target')),
          ),
        ),
      );
    }

    testWidgets(
      'tap opens menu by default on mobile platforms',
      (tester) async {
        final controller = UnaPopoverController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(buildRegion(controller: controller));
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, true);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets(
      'tap does not open menu by default on desktop platforms',
      (tester) async {
        final controller = UnaPopoverController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(buildRegion(controller: controller));
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, false);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }),
    );

    testWidgets(
      'tapEnabled: true opens menu on desktop',
      (tester) async {
        final controller = UnaPopoverController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          buildRegion(controller: controller, tapEnabled: true),
        );
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, true);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }),
    );

    testWidgets(
      'tapEnabled: false prevents tap from opening menu on mobile',
      (tester) async {
        final controller = UnaPopoverController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          buildRegion(controller: controller, tapEnabled: false),
        );
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, false);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets(
      'opening a menu with a disabled item does not assert during build',
      (tester) async {
        final controller = UnaPopoverController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          createTestWidget(
            UnaContextMenuRegion(
              controller: controller,
              items: const [
                UnaMenuItem(child: Text('Enabled')),
                UnaMenuItem(
                  enabled: false,
                  child: Text('Disabled'),
                ),
              ],
              child: const SizedBox(
                width: 200,
                height: 200,
                key: Key('target'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final exceptionBefore = tester.takeException();
        expect(exceptionBefore, isNull);

        await tester.tap(
          find.byKey(const Key('target')),
          buttons: kSecondaryButton,
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Disabled'), findsOneWidget);
      },
    );

    group('UnaContextMenu', () {
      testWidgets('UnaContextMenu matches goldens', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            UnaContextMenuRegion(
              constraints: const BoxConstraints(minWidth: 300),
              items: [
                const UnaMenuItem.inset(
                  child: Text('Back'),
                ),
                const UnaMenuItem.inset(
                  enabled: false,
                  child: Text('Forward'),
                ),
                const UnaMenuItem.inset(
                  child: Text('Reload'),
                ),
                const UnaMenuItem.inset(
                  trailing: Icon(PhosphorIconsRegular.caretRight),
                  items: [
                    UnaMenuItem(
                      child: Text('Save Page As...'),
                    ),
                    UnaMenuItem(
                      child: Text('Create Shortcut...'),
                    ),
                    UnaMenuItem(
                      child: Text('Name Window...'),
                    ),
                    UnaMenuItem(
                      child: Text('Developer Tools'),
                    ),
                  ],
                  child: Text('More Tools'),
                ),
                const UnaMenuItem(
                  leading: Icon(PhosphorIconsRegular.check),
                  child: Text('Show Bookmarks Bar'),
                ),
                const UnaMenuItem.inset(child: Text('Show Full URLs')),
                const Padding(
                  padding: EdgeInsets.fromLTRB(36, 8, 8, 8),
                  child: Text('People'),
                ),
                UnaMenuItem(
                  leading: SizedBox.square(
                    dimension: 16,
                    child: Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Pedro Duarte'),
                ),
                const UnaMenuItem.inset(child: Text('Colm Tuite')),
              ],
              child: Container(
                width: 300,
                height: 200,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Right click here'),
              ),
            ),
          ),
        );

        await expectLater(
          find.byType(UnaContextMenuRegion),
          matchesGoldenFile('goldens/context_menu_region.png'),
        );
      });
    });
  });
}
