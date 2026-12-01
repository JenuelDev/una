import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/breadcrumb.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/theme/components/breadcrumb.dart';
import 'package:una/src/theme/data.dart';

void main() {
  // Helper method to create a test widget wrapped in UnaApp and Scaffold
  Widget createTestWidget(Widget child) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(
        body: child,
      ),
    );
  }

  group('Breadcrumb', () {
    testWidgets('renders basic breadcrumb correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: const UnaBreadcrumb(
              children: [
                Text('Home'),
                Text('Library'),
                Text('Data'),
              ],
            ),
          ),
        ),
      );

      // Check if all breadcrumb items render
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('Data'), findsOneWidget);

      // Check basic layout (Wrap should contain the children and separators)
      final wrapFinder = find.byType(Wrap);
      expect(wrapFinder, findsOneWidget);

      // Should have 2 separators between 3 items (chevron icons)
      final iconFinder = find.byIcon(PhosphorIconsRegular.caretRight);
      expect(iconFinder, findsNWidgets(2));
    });

    testWidgets('renders with custom separator', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: const UnaBreadcrumb(
              separator: Icon(Icons.arrow_forward_ios),
              children: [
                Text('Home'),
                Text('Library'),
              ],
            ),
          ),
        ),
      );

      // Check if custom separator is used
      expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('renders breadcrumb links correctly', (
      WidgetTester tester,
    ) async {
      var homeTapped = false;
      var libraryTapped = false;

      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: UnaBreadcrumb(
              children: [
                UnaBreadcrumbLink(
                  onPressed: () => homeTapped = true,
                  child: const Text('Home'),
                ),
                UnaBreadcrumbLink(
                  onPressed: () => libraryTapped = true,
                  child: const Text('Library'),
                ),
                const Text('Current'),
              ],
            ),
          ),
        ),
      );

      // Test tapping links
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(homeTapped, true);

      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(libraryTapped, true);
    });

    testWidgets('renders ellipsis correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: const UnaBreadcrumb(
              children: [
                Text('Home'),
                UnaBreadcrumbEllipsis(),
                Text('Library'),
                Text('Current'),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(UnaBreadcrumbEllipsis), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.dotsThree), findsOneWidget);
    });

    testWidgets('follows the ambient text direction', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: UnaBreadcrumb(
                children: [
                  Text('Home'),
                  Text('Library'),
                ],
              ),
            ),
          ),
        ),
      );

      // The trail starts at the right in RTL.
      expect(
        tester.getCenter(find.text('Home')).dx,
        greaterThan(tester.getCenter(find.text('Library')).dx),
      );
    });
  });

  group('UnaBreadcrumbLink', () {
    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      var wasTapped = false;

      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: UnaBreadcrumbLink(
              onPressed: () => wasTapped = true,
              child: const Text('Clickable'),
            ),
          ),
        ),
      );

      expect(find.text('Clickable'), findsOneWidget);

      await tester.tap(find.text('Clickable'));
      await tester.pump();

      expect(wasTapped, true);
    });

    testWidgets('handles hover correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            home: UnaBreadcrumbLink(
              onPressed: () {},
              child: const Text('Hoverable'),
            ),
          ),
        ),
      );

      expect(find.text('Hoverable'), findsOneWidget);
      final button = find.widgetWithText(UnaButton, 'Hoverable');
      expect(
        find.descendant(of: button, matching: find.byType(MouseRegion)),
        findsWidgets,
      );
    });
  });

  group('UnaBreadcrumbSeparator', () {
    testWidgets('renders default separator correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const UnaBreadcrumbSeparator(),
        ),
      );

      expect(find.byType(UnaBreadcrumbSeparator), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.caretRight), findsOneWidget);
    });
  });

  group('UnaBreadcrumbEllipsis', () {
    testWidgets('renders default ellipsis correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const UnaBreadcrumbEllipsis(),
        ),
      );

      expect(find.byType(UnaBreadcrumbEllipsis), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.dotsThree), findsOneWidget);
    });
  });

  group('UnaBreadcrumbDropdown', () {
    testWidgets('renders child widget', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Item 1')),
              ],
              child: Text('Dropdown'),
            ),
          ),
        ),
      );

      expect(find.text('Dropdown'), findsOneWidget);
    });

    testWidgets('displays chevron down icon', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Item 1')),
              ],
              child: Text('Dropdown'),
            ),
          ),
        ),
      );

      expect(find.byIcon(PhosphorIconsRegular.caretDown), findsOneWidget);
    });

    testWidgets('shows popover when clicked', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Item 1')),
                UnaBreadcrumbDropMenuItem(child: Text('Item 2')),
              ],
              child: Text('Dropdown'),
            ),
          ),
        ),
      );

      // Initially, dropdown items should not be visible
      expect(find.text('Item 1'), findsNothing);
      expect(find.text('Item 2'), findsNothing);

      // Tap to open dropdown
      await tester.tap(find.text('Dropdown'));
      await tester.pumpAndSettle();

      // Dropdown items should now be visible
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
    });

    testWidgets('hides popover when clicked again', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Item 1')),
              ],
              child: Text('Dropdown'),
            ),
          ),
        ),
      );

      // Open dropdown
      await tester.tap(find.text('Dropdown'));
      await tester.pumpAndSettle();
      expect(find.text('Item 1'), findsOneWidget);

      // Close dropdown
      await tester.tap(find.text('Dropdown'));
      await tester.pumpAndSettle();
      expect(find.text('Item 1'), findsNothing);
    });

    testWidgets('displays multiple dropdown items', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Components')),
                UnaBreadcrumbDropMenuItem(child: Text('Documentation')),
                UnaBreadcrumbDropMenuItem(child: Text('Themes')),
              ],
              child: Text('More'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('Components'), findsOneWidget);
      expect(find.text('Documentation'), findsOneWidget);
      expect(find.text('Themes'), findsOneWidget);
    });

    testWidgets('respects theme spacing', (tester) async {
      const testSpacing = 10.0;

      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          theme: UnaThemeData(
            brightness: Brightness.light,
            breadcrumbTheme: const UnaBreadcrumbTheme(
              spacing: testSpacing,
            ),
          ),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Item 1')),
              ],
              child: Text('Dropdown'),
            ),
          ),
        ),
      );

      // Verify the widget builds without error
      expect(find.text('Dropdown'), findsOneWidget);
    });

    testWidgets('controller is disposed properly', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(child: Text('Item 1')),
              ],
              child: Text('Dropdown'),
            ),
          ),
        ),
      );

      // Remove the widget
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));

      // If we get here without errors, disposal worked correctly
      expect(find.byType(UnaBreadcrumbDropdown), findsNothing);
    });
  });

  group('UnaBreadcrumbDropMenuItem', () {
    testWidgets('renders child widget', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              child: Text('Menu Item'),
            ),
          ),
        ),
      );

      expect(find.text('Menu Item'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var wasPressed = false;

      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              onPressed: () => wasPressed = true,
              child: const Text('Clickable Item'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Clickable Item'));
      await tester.pumpAndSettle();

      expect(wasPressed, isTrue);
    });

    testWidgets('does not call onPressed when null', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              child: Text('Non-clickable Item'),
            ),
          ),
        ),
      );

      // Should not throw error when tapped with null onPressed
      await tester.tap(find.text('Non-clickable Item'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Non-clickable Item'), findsOneWidget);
    });

    testWidgets('applies default padding', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              child: Text('Item'),
            ),
          ),
        ),
      );

      final button = tester.widget<UnaButton>(find.byType(UnaButton));
      expect(
        button.style?.padding,
        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );
    });

    testWidgets('applies custom padding', (tester) async {
      const customPadding = EdgeInsets.all(12);

      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              itemPadding: customPadding,
              child: Text('Item'),
            ),
          ),
        ),
      );

      final button = tester.widget<UnaButton>(find.byType(UnaButton));
      expect(button.style?.padding, customPadding);
    });

    testWidgets('uses ghost button variant', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              child: Text('Item'),
            ),
          ),
        ),
      );

      final button = tester.widget<UnaButton>(find.byType(UnaButton));
      expect(button.variant, UnaButtonVariant.ghost);
    });

    testWidgets('renders complex child widget', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropMenuItem(
              child: Row(
                children: [
                  Icon(Icons.home),
                  SizedBox(width: 8),
                  Text('Home'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    });
  });

  group('UnaBreadcrumbDropdown integration', () {
    testWidgets('dropdown items respond to tap', (tester) async {
      var selectedItem = '';

      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [
                UnaBreadcrumbDropMenuItem(
                  onPressed: () => selectedItem = 'Item 1',
                  child: const Text('Item 1'),
                ),
                UnaBreadcrumbDropMenuItem(
                  onPressed: () => selectedItem = 'Item 2',
                  child: const Text('Item 2'),
                ),
              ],
              child: const Text('Select'),
            ),
          ),
        ),
      );

      // Open dropdown
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      // Tap an item
      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();

      expect(selectedItem, 'Item 2');
    });

    testWidgets('works with empty children list', (tester) async {
      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: const Scaffold(
            body: UnaBreadcrumbDropdown(
              items: [],
              child: Text('Empty'),
            ),
          ),
        ),
      );

      expect(find.text('Empty'), findsOneWidget);

      // Should be able to toggle even with no items
      await tester.tap(find.text('Empty'));
      await tester.pumpAndSettle();
    });
  });
}
