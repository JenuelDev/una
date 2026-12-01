import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// A parent that holds the open state of an overlay itself: `open:` and
/// `onOpenChanged`. A dismissal is reported, and a dismissed overlay stays
/// closed through the parent's other rebuilds until `open` changes.
class _Parent extends StatefulWidget {
  const _Parent({required this.build});

  final Widget Function(bool open, int rebuilds) build;

  @override
  State<_Parent> createState() => _ParentState();
}

class _ParentState extends State<_Parent> {
  bool open = true;
  int rebuilds = 0;

  /// The parent ignores what it is told: the popover must stay closed on
  /// its own.
  void rebuild() => setState(() => rebuilds++);

  void setOpen(bool value) => setState(() => open = value);

  @override
  Widget build(BuildContext context) => widget.build(open, rebuilds);
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<_ParentState> pumpParent(
    WidgetTester tester,
    Widget Function(bool open, int rebuilds) build,
  ) async {
    await tester.pumpWidget(
      UnaApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: _Parent(build: build),
        ),
      ),
    );
    await settle(tester);
    return tester.state<_ParentState>(find.byType(_Parent));
  }

  Future<void> checkControlled(
    WidgetTester tester, {
    required Widget Function(
      bool open,
      int rebuilds,
      ValueChanged<bool> onOpenChanged,
    )
    build,
    required String content,
    required Future<void> Function() dismiss,
  }) async {
    final reports = <bool>[];
    final parent = await pumpParent(
      tester,
      (open, rebuilds) => build(open, rebuilds, reports.add),
    );
    expect(find.text(content), findsOneWidget);
    expect(reports, isEmpty);

    await dismiss();
    await settle(tester);
    expect(find.text(content), findsNothing);
    expect(reports, [false]);

    // The parent rebuilds for some other reason, still saying open: the
    // overlay stays closed.
    parent.rebuild();
    await settle(tester);
    expect(find.text(content), findsNothing);
    expect(reports, [false]);

    // The parent's own changes move it, and are not reported back.
    parent.setOpen(false);
    await settle(tester);
    parent.setOpen(true);
    await settle(tester);
    expect(find.text(content), findsOneWidget);
    expect(reports, [false]);

    parent.setOpen(false);
    await settle(tester);
    expect(find.text(content), findsNothing);
    expect(reports, [false]);
  }

  testWidgets('a controlled popover reports a tap outside and stays closed', (
    tester,
  ) async {
    await checkControlled(
      tester,
      build: (open, rebuilds, onOpenChanged) => UnaPopover(
        open: open,
        onOpenChanged: onOpenChanged,
        builder: (_) => const Text('panel'),
        child: const SizedBox(width: 40, height: 40),
      ),
      content: 'panel',
      dismiss: () => tester.tapAt(const Offset(700, 500)),
    );
  });

  testWidgets('a controlled popover reports Escape and stays closed', (
    tester,
  ) async {
    await checkControlled(
      tester,
      build: (open, rebuilds, onOpenChanged) => UnaPopover(
        open: open,
        onOpenChanged: onOpenChanged,
        builder: (_) => const Text('panel'),
        child: const SizedBox(width: 40, height: 40),
      ),
      content: 'panel',
      dismiss: () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    );
  });

  testWidgets('a popover reports what its controller does', (tester) async {
    final controller = UnaPopoverController();
    addTearDown(controller.dispose);
    final reports = <bool>[];
    await tester.pumpWidget(
      UnaApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: UnaPopover(
            controller: controller,
            onOpenChanged: reports.add,
            builder: (_) => const Text('panel'),
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );
    controller.open();
    await settle(tester);
    controller.close();
    await settle(tester);
    expect(reports, [true, false]);
  });

  testWidgets('a controlled context menu reports a tap outside and stays '
      'closed', (tester) async {
    await checkControlled(
      tester,
      build: (open, rebuilds, onOpenChanged) => UnaContextMenu(
        open: open,
        onOpenChanged: onOpenChanged,
        items: const [UnaMenuItem(child: Text('Copy'))],
        child: const SizedBox(width: 40, height: 40),
      ),
      content: 'Copy',
      dismiss: () => tester.tapAt(const Offset(700, 500)),
    );
  });

  testWidgets('a controlled context menu reports Escape and stays closed', (
    tester,
  ) async {
    await checkControlled(
      tester,
      build: (open, rebuilds, onOpenChanged) => UnaContextMenu(
        open: open,
        onOpenChanged: onOpenChanged,
        items: const [UnaMenuItem(child: Text('Copy'))],
        child: const SizedBox(width: 40, height: 40),
      ),
      content: 'Copy',
      dismiss: () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    );
  });

  testWidgets('a controlled context menu region reports a tap outside and '
      'stays closed', (tester) async {
    await checkControlled(
      tester,
      build: (open, rebuilds, onOpenChanged) => UnaContextMenuRegion(
        open: open,
        onOpenChanged: onOpenChanged,
        items: const [UnaMenuItem(child: Text('Copy'))],
        child: const SizedBox(width: 40, height: 40),
      ),
      content: 'Copy',
      dismiss: () => tester.tapAt(const Offset(700, 500)),
    );
  });

  group('a controlled collapsible', () {
    testWidgets('asks the parent from its trigger and follows open', (
      tester,
    ) async {
      final reports = <bool>[];
      var open = false;
      late StateSetter setOuter;
      await tester.pumpWidget(
        UnaApp(
          home: Center(
            child: StatefulBuilder(
              builder: (context, setState) {
                setOuter = setState;
                return UnaCollapsible(
                  open: open,
                  onOpenChanged: reports.add,
                  trigger: (context, open, toggle) => GestureDetector(
                    onTap: toggle,
                    child: Text(open ? 'Hide' : 'Show'),
                  ),
                  child: const Text('Content'),
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('Content'), findsNothing);

      // The trigger asks; the parent has not answered, so nothing moves.
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(reports, [true]);
      expect(find.text('Content'), findsNothing);

      setOuter(() => open = true);
      await tester.pumpAndSettle();
      expect(find.text('Content'), findsOneWidget);
      expect(find.text('Hide'), findsOneWidget);
      // The parent's own change is not reported back.
      expect(reports, [true]);

      await tester.tap(find.text('Hide'));
      await tester.pumpAndSettle();
      expect(reports, [true, false]);
      expect(find.text('Content'), findsOneWidget);

      setOuter(() => open = false);
      await tester.pumpAndSettle();
      expect(find.text('Content'), findsNothing);
      expect(reports, [true, false]);
    });
  });
}
