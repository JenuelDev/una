import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/sheet.dart';
import 'package:una/src/components/sidebar.dart';
import 'package:una/src/theme/theme.dart';

import '../../decoration_finders.dart';

void main() {
  // Wider than the md breakpoint, so the sidebar renders inline.
  const desktopSize = Size(1200, 800);

  Widget createTestWidget({
    UnaSidebarController? controller,
    UnaSidebarCollapsible collapsible = UnaSidebarCollapsible.offcanvas,
    UnaSidebarVariant variant = UnaSidebarVariant.sidebar,
    List<Widget> children = const [],
    Widget? header,
    Widget? footer,
    Widget child = const Text('content'),
  }) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(
        body: UnaSidebarScaffold(
          controller: controller,
          sidebar: UnaSidebar(
            collapsible: collapsible,
            variant: variant,
            header: header,
            footer: footer,
            children: children,
          ),
          body: child,
        ),
      ),
    );
  }

  Future<void> pumpDesktop(WidgetTester tester, Widget widget) async {
    tester.view.physicalSize = desktopSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(widget);
  }

  group('Sidebar', () {
    testWidgets('renders header, groups and footer', (tester) async {
      await pumpDesktop(
        tester,
        createTestWidget(
          header: const Text('Acme'),
          footer: const Text('Account'),
          children: [
            UnaSidebarGroup(
              label: const Text('Platform'),
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      onPressed: () {},
                      child: const Text('Home'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      expect(find.text('Acme'), findsOneWidget);
      expect(find.text('Platform'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
    });

    testWidgets('lays out at the theme width', (tester) async {
      await pumpDesktop(tester, createTestWidget());
      final theme = UnaTheme.of(
        tester.element(find.byType(UnaSidebarScaffold)),
      );
      expect(
        tester.getSize(find.byType(UnaSidebar)).width,
        theme.sidebarTheme.width,
      );
    });

    testWidgets('offcanvas collapse animates the width to zero', (
      tester,
    ) async {
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(tester, createTestWidget(controller: controller));

      controller.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.getSize(find.byType(UnaSidebar)).width, 0);
    });

    testWidgets('icon collapse stops at the collapsed width', (tester) async {
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        createTestWidget(
          controller: controller,
          collapsible: UnaSidebarCollapsible.icon,
        ),
      );

      controller.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final theme = UnaTheme.of(
        tester.element(find.byType(UnaSidebarScaffold)),
      );
      expect(
        tester.getSize(find.byType(UnaSidebar)).width,
        theme.sidebarTheme.collapsedWidth,
      );
    });

    testWidgets('the trigger toggles the controller', (tester) async {
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        createTestWidget(
          controller: controller,
          child: const UnaSidebarTrigger(),
        ),
      );

      expect(controller.isOpen, isTrue);
      await tester.tap(find.byType(UnaSidebarTrigger));
      await tester.pump();
      expect(controller.isOpen, isFalse);
    });

    testWidgets('menu button onPressed fires and isActive highlights', (
      tester,
    ) async {
      var pressed = false;
      await pumpDesktop(
        tester,
        createTestWidget(
          children: [
            UnaSidebarGroup(
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      selected: true,
                      onPressed: () => pressed = true,
                      child: const Text('Home'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      await tester.tap(find.text('Home'));
      expect(pressed, isTrue);

      // The active row keeps the sidebar accent as its fill.
      final theme = UnaTheme.of(
        tester.element(find.byType(UnaSidebarScaffold)),
      );
      final containers = tester.widgetList<AnimatedContainer>(
        find.descendant(
          of: find.byType(UnaSidebarMenuButton),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final hasAccentFill = containers.any((c) {
        final decoration = boxDecorationOf(c.decoration);
        return decoration?.color == theme.colorScheme.sidebarAccent;
      });
      expect(hasAccentFill, isTrue);
    });

    testWidgets('sub-menus hide in the icon rail', (tester) async {
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        createTestWidget(
          controller: controller,
          collapsible: UnaSidebarCollapsible.icon,
          children: [
            UnaSidebarGroup(
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      onPressed: () {},
                      child: const Text('Docs'),
                    ),
                    UnaSidebarMenuSub(
                      children: [
                        UnaSidebarMenuSubButton(
                          onPressed: () {},
                          child: const Text('Installation'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      expect(find.text('Installation'), findsOneWidget);

      controller.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Installation'), findsNothing);
    });

    testWidgets('below the breakpoint the sidebar is not inline', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(
          children: [
            UnaSidebarGroup(
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      onPressed: () {},
                      child: const Text('Home'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      expect(find.text('Home'), findsNothing);
      expect(find.text('content'), findsOneWidget);
    });

    testWidgets('the trigger opens the mobile sheet as a drawer', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        createTestWidget(
          controller: controller,
          collapsible: UnaSidebarCollapsible.icon,
          children: [
            UnaSidebarGroup(
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      leading: const Icon(Icons.home),
                      onPressed: () {},
                      child: const Text('Home'),
                    ),
                  ],
                ),
              ],
            ),
          ],
          child: const Row(children: [UnaSidebarTrigger()]),
        ),
      );
      await tester.pump();

      // A real mouse, so the trigger's MouseRegion and the sheet's route
      // interact the way they do on desktop — this used to cascade into a
      // mouse_tracker assertion when the sheet gave the sidebar's Expanded
      // column unbounded height.
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(UnaSidebarTrigger)));
      await tester.pump();
      await gesture.down(tester.getCenter(find.byType(UnaSidebarTrigger)));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(tester.takeException(), isNull);
      expect(controller.isMobileOpen, isTrue);
      expect(find.byType(UnaSheet), findsOneWidget);
      // The sheet shows the full sidebar, never the icon rail.
      expect(find.text('Home'), findsOneWidget);

      // Closing through the controller pops the sheet again.
      controller.closeMobile();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the icon rail truncates content that cannot shrink', (
      tester,
    ) async {
      // A plain Row header (logo + gap + label) and a skeleton row know
      // nothing about collapsing. In CSS they would just be clipped by
      // overflow-hidden; the sidebar reproduces that by laying content out at
      // the expanded width, so neither may throw a RenderFlex overflow.
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        createTestWidget(
          controller: controller,
          collapsible: UnaSidebarCollapsible.icon,
          header: Row(
            children: [
              Container(width: 32, height: 32, color: const Color(0xFF000000)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Acme Inc', maxLines: 1, softWrap: false),
              ),
            ],
          ),
          children: [
            UnaSidebarGroup(
              label: const Text('Platform'),
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      leading: const Icon(Icons.home),
                      trailing: const Icon(Icons.chevron_right),
                      onPressed: () {},
                      child: const Text('Home'),
                    ),
                    const UnaSidebarMenuSkeleton(showIcon: true),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      controller.close();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);

      // ...and back out again, which used to overflow while the trailing
      // chevron reappeared before the width had grown to fit it.
      controller.open();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('collapsed menu buttons are squares at the start edge', (
      tester,
    ) async {
      final controller = UnaSidebarController(isOpen: false);
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        createTestWidget(
          controller: controller,
          collapsible: UnaSidebarCollapsible.icon,
          children: [
            UnaSidebarGroup(
              children: [
                UnaSidebarMenu(
                  children: [
                    UnaSidebarMenuButton(
                      leading: const Icon(Icons.home),
                      onPressed: () {},
                      child: const Text('Home'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // `size-8! p-2!`: rail 48 minus the group's p-2 → a 32px square.
      final theme = UnaTheme.of(
        tester.element(find.byType(UnaSidebarScaffold)),
      );
      final collapsedWidth = theme.sidebarTheme.collapsedWidth ?? 48;
      final button = find.descendant(
        of: find.byType(UnaSidebarMenuButton),
        matching: find.byType(AnimatedContainer),
      );
      expect(
        tester.getSize(button.first),
        Size.square(collapsedWidth - 16),
      );
      // Flush with the rail's padding, not centered in the expanded width.
      expect(
        tester.getTopLeft(button.first).dx,
        tester.getTopLeft(find.byType(UnaSidebar)).dx + 8,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the mobile sheet follows a sidebar that changes while it '
        'is open', (tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      final label = ValueNotifier('First');
      addTearDown(label.dispose);
      await tester.pumpWidget(
        ValueListenableBuilder<String>(
          valueListenable: label,
          builder: (context, text, _) => createTestWidget(
            controller: controller,
            children: [Text(text)],
          ),
        ),
      );
      controller.openMobile();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsOneWidget);
      expect(find.text('First'), findsOneWidget);

      // The scaffold is rebuilt with another sidebar: the sheet, a route of
      // its own, shows it once the frame is done.
      label.value = 'Second';
      await tester.pump();
      await tester.pump();
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('First'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping the barrier closes the mobile drawer', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(createTestWidget(controller: controller));
      await tester.pump();

      controller.openMobile();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsOneWidget);

      // Well clear of the 288px drawer.
      await tester.tapAt(const Offset(450, 400));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsNothing);
      // ...and the controller learned about it, so the trigger reopens.
      expect(controller.isMobileOpen, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the mobile drawer is dragged shut by a finger and by a '
        'mouse, and a click in it is still a click', (tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var taps = 0;
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        createTestWidget(
          controller: controller,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(height: 300, width: 200),
            ),
          ],
        ),
      );
      await tester.pump();

      Future<void> settle() async {
        for (var i = 0; i < 16; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        controller.openMobile();
        await settle();
        expect(find.byType(UnaSheet), findsOneWidget);

        // A click with a hand that is not quite still.
        final click = await tester.startGesture(
          const Offset(100, 150),
          kind: kind,
        );
        await click.moveBy(const Offset(-4, 0));
        await click.up();
        await settle();
        expect(controller.isMobileOpen, isTrue);

        final drag = await tester.startGesture(
          const Offset(250, 500),
          kind: kind,
        );
        await drag.moveBy(const Offset(-30, 0));
        await drag.moveBy(const Offset(-200, 0));
        await tester.pump(const Duration(milliseconds: 300));
        await drag.up();
        await settle();
        expect(find.byType(UnaSheet), findsNothing, reason: '$kind');
        expect(controller.isMobileOpen, isFalse);
      }
      expect(taps, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an open drawer survives nothing: unmounting the scaffold '
        'removes it without touching the dead state', (tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      final show = ValueNotifier<bool>(true);
      addTearDown(show.dispose);

      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (context, value, _) => value
                ? UnaSidebarScaffold(
                    controller: controller,
                    sidebar: const UnaSidebar(children: [Text('menu')]),
                    body: const Text('content'),
                  )
                : const Text('gone'),
          ),
        ),
      );
      await tester.pump();

      controller.openMobile();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsOneWidget);

      // Swap the scaffold out from under its open drawer, then change the
      // window metrics: the route's builder re-runs on MediaQuery changes
      // and used to reach into the unmounted State's context.
      show.value = false;
      await tester.pump();
      tester.view.physicalSize = const Size(400, 700);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(tester.takeException(), isNull);
      // The drawer went down with its scaffold, as unmounting the provider
      // does in the reference.
      expect(find.byType(UnaSheet), findsNothing);
    });

    testWidgets('growing past the breakpoint closes the mobile sheet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(createTestWidget(controller: controller));
      await tester.pump();

      controller.openMobile();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsOneWidget);

      // Resize to desktop: the drawer belongs to the mobile layout and goes
      // with it, as unmounting does in the reference.
      tester.view.physicalSize = desktopSize;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(UnaSheet), findsNothing);
      expect(controller.isMobileOpen, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('borderRadius clips the embedded scaffold', (tester) async {
      await pumpDesktop(
        tester,
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: Center(
            child: SizedBox(
              width: 700,
              height: 400,
              child: UnaSidebarScaffold(
                borderRadius: BorderRadius.circular(12),
                sidebar: const UnaSidebar(),
                body: const Text('content'),
              ),
            ),
          ),
        ),
      );

      final clip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(UnaSidebarScaffold),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(12));
    });
  });

  group('UnaSidebar.rail', () {
    Widget railWidget(
      UnaSidebarController controller, {
      UnaSidebarCollapsible collapsible = UnaSidebarCollapsible.icon,
    }) {
      return UnaApp(
        builder: (context, child) => UnaMaterial(child: child!),
        home: Scaffold(
          body: UnaSidebarScaffold(
            controller: controller,
            sidebar: UnaSidebar(
              rail: true,
              collapsible: collapsible,
              children: [
                UnaSidebarGroup(
                  label: const Text('Group'),
                  children: [
                    UnaSidebarMenu(
                      children: [
                        UnaSidebarMenuButton(
                          onPressed: () {},
                          child: const Text('Home'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            body: const Text('page'),
          ),
        ),
      );
    }

    Finder railFinder() => find.byWidgetPredicate(
      (widget) =>
          widget is MouseRegion &&
          (widget.cursor == SystemMouseCursors.resizeLeft ||
              widget.cursor == SystemMouseCursors.resizeRight),
    );

    MouseCursor railCursor(WidgetTester tester) =>
        tester.widget<MouseRegion>(railFinder()).cursor;

    testWidgets('clicking the edge toggles the sidebar, and the cursor '
        'points where the edge will go', (tester) async {
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(tester, railWidget(controller));

      // Expanded, on the left: the edge collapses leftwards.
      expect(controller.isOpen, isTrue);
      expect(railCursor(tester), SystemMouseCursors.resizeLeft);

      // A click anywhere on the strip toggles — not just on the 2px line.
      await tester.tapAt(tester.getCenter(railFinder()) + const Offset(5, 0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.isOpen, isFalse);
      expect(railCursor(tester), SystemMouseCursors.resizeRight);

      await tester.tapAt(tester.getCenter(railFinder()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.isOpen, isTrue);
    });

    testWidgets('only accompanies the icon collapse mode', (tester) async {
      final controller = UnaSidebarController();
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        railWidget(controller, collapsible: UnaSidebarCollapsible.offcanvas),
      );

      expect(railFinder(), findsNothing);
    });
  });

  group('icon rail tooltips', () {
    testWidgets('pop up on the inner side of the rail, arrow pointing back', (
      tester,
    ) async {
      final controller = UnaSidebarController(isOpen: false);
      addTearDown(controller.dispose);
      await pumpDesktop(
        tester,
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: Scaffold(
            body: UnaSidebarScaffold(
              controller: controller,
              sidebar: UnaSidebar(
                collapsible: UnaSidebarCollapsible.icon,
                children: [
                  UnaSidebarGroup(
                    children: [
                      UnaSidebarMenu(
                        children: [
                          UnaSidebarMenuButton(
                            onPressed: () {},
                            tooltip: 'Home',
                            leading: const Icon(IconData(0x2302)),
                            child: const Text('Home'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              body: const Text('page'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // The button's layout box keeps the expanded width inside the rail's
      // clip, so aim at the visible square on the left.
      final button = find.byType(UnaSidebarMenuButton);
      final buttonRect = tester.getRect(button);
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(
        Offset(buttonRect.left + 16, buttonRect.center.dy),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // The row label plus the tooltip.
      expect(find.text('Home'), findsNWidgets(2));
      // The tooltip sits to the right of the collapsed rail (48px), not
      // over the page's left edge.
      final tooltip = find.text('Home').last;
      expect(tester.getTopLeft(tooltip).dx, greaterThan(48));
    });
  });

  group('UnaSidebar.scrollController', () {
    testWidgets('drives the content area between header and footer', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await pumpDesktop(
        tester,
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          home: Scaffold(
            body: UnaSidebarScaffold(
              sidebar: UnaSidebar(
                scrollController: controller,
                header: const Text('Header'),
                children: [
                  for (var group = 0; group < 20; group++)
                    UnaSidebarGroup(
                      label: Text('Group $group'),
                      children: [
                        UnaSidebarMenu(
                          children: [
                            for (var item = 0; item < 4; item++)
                              UnaSidebarMenuButton(
                                onPressed: () {},
                                child: Text('Item $group.$item'),
                              ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
              body: const Text('content'),
            ),
          ),
        ),
      );

      expect(controller.hasClients, isTrue);
      expect(controller.offset, 0);

      controller.jumpTo(200);
      await tester.pump();
      expect(controller.offset, 200);

      // The header is pinned outside the scrolled region.
      expect(tester.getTopLeft(find.text('Header')).dy, lessThan(50));
      // And ensureVisible reaches the content through the same scrollable.
      await Scrollable.ensureVisible(
        tester.element(find.text('Group 19', skipOffstage: false)),
      );
      await tester.pump();
      expect(controller.offset, greaterThan(200));
    });
  });
}
