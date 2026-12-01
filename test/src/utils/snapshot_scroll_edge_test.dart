import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/utils/snapshot_scroll_edge.dart';
import 'package:una/una.dart';

import '../../una_harness.dart';

void main() {
  // Where there are no shader filters, as in every browser and in tests.
  setUp(() => LiquidGlass.debugHasShaderFilters = false);
  tearDown(() => LiquidGlass.debugHasShaderFilters = null);

  Widget screen({LiquidGlassMode? mode, Widget? body, Widget? banner}) =>
      UnaScaffold(
        banner: banner,
        // No title: on Liquid Glass, only the buttons and the soft edge.
        appBar: UnaAppBar(
          liquidGlass: mode,
          actions: [
            UnaIconButton.ghost(
              icon: const PhosphorIcon(PhosphorIconsRegular.bell),
              semanticLabel: 'Alerts',
              onPressed: () {},
            ),
          ],
        ),
        body:
            body ??
            ListView(
              children: [
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 48, child: Text('Row $i')),
              ],
            ),
      );

  group('a Liquid Glass bar without shader filters', () {
    testWidgets('reaches its edge down under the banner, as one edge', (
      tester,
    ) async {
      await pumpUna(
        tester,
        screen(
          mode: LiquidGlassMode.always,
          banner: const SizedBox(key: Key('banner'), height: 72),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final bar = tester.getRect(find.byType(UnaAppBar));
      final banner = tester.getRect(find.byKey(const Key('banner')));
      expect(banner.top, bar.bottom);
      final edge = tester.getRect(find.byType(LiquidGlassScrollEdge));
      expect(edge.top, bar.top);
      expect(edge.bottom, banner.bottom);
    });

    testWidgets('at rest it has no edge, with a row under its toolbar '
        'either: nothing is snapshot until the page scrolls', (tester) async {
      await pumpUna(
        tester,
        const UnaScaffold(
          appBar: UnaAppBar(
            liquidGlass: LiquidGlassMode.always,
            bottom: SizedBox(height: 44, child: Text('Tabs')),
          ),
          body: SizedBox.expand(),
        ),
      );
      expect(find.byType(LiquidGlassScrollEdge), findsOneWidget);
      expect(find.byType(SnapshotScrollEdge), findsNothing);
    });

    testWidgets('its edge rises with the scroll rather than popping in', (
      tester,
    ) async {
      await pumpUna(tester, screen(mode: LiquidGlassMode.always));
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable),
      );
      double strength() => tester
          .widget<SnapshotScrollEdge>(find.byType(SnapshotScrollEdge))
          .strength;
      scrollable.position.jumpTo(8);
      await tester.pump();
      await tester.pump();
      final early = strength();
      expect(early, greaterThan(0));
      expect(early, lessThan(.5));
      scrollable.position.jumpTo(16);
      await tester.pump();
      expect(strength(), greaterThan(early));
      scrollable.position.jumpTo(200);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(strength(), 1);
    });

    testWidgets('is solid unless it asks for the glass', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await pumpUna(tester, screen(), formFactor: FormFactor.mobile);
        expect(find.byType(LiquidGlassBarGroup), findsNothing);
        expect(find.byType(SnapshotScrollEdge), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('asked with LiquidGlassMode.always, it has capsules and '
        "una's scroll edge once the page is under it", (tester) async {
      await pumpUna(
        tester,
        screen(mode: LiquidGlassMode.always),
      );
      expect(find.byType(LiquidGlassBarGroup), findsOneWidget);
      // At the top, nothing is under the bar to blur.
      expect(find.byType(SnapshotScrollEdge), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(SnapshotScrollEdge), findsOneWidget);
    });

    testWidgets('the theme can turn the edge on for every bar', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await pumpUna(
          tester,
          screen(),
          formFactor: FormFactor.mobile,
          theme: UnaThemeData(
            liquidGlass: const LiquidGlassTheme(webScrollEdge: true),
          ),
        );
        expect(find.byType(LiquidGlassBarGroup), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  testWidgets('the edge lays no page colour over what is under it: with no '
      'page to blur it draws nothing', (tester) async {
    const under = Color(0xFFCC2200);
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: const SizedBox(
              width: 40,
              height: 80,
              child: ColoredBox(
                color: under,
                child: SnapshotScrollEdge(
                  color: Color(0xFFFFFFFF),
                  maxSigma: 18,
                  strength: 1,
                  fromBottom: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    // Every pixel is what was under the edge, at its top too, where the
    // veil of the page colour was opaque.
    for (var y = 0; y < 80; y += 4) {
      final at = (y * 40 + 20) * 4;
      expect(
        [bytes!.getUint8(at), bytes.getUint8(at + 1), bytes.getUint8(at + 2)],
        [0xCC, 0x22, 0x00],
        reason: 'row $y',
      );
    }
  });

  testWidgets('a scaffold marks its body as the page the edge is taken from', (
    tester,
  ) async {
    await pumpUna(tester, screen());
    expect(find.byType(ScrollEdgeSource), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ScrollEdgeSource),
        matching: find.byType(ListView),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ScrollEdgeSource),
        matching: find.byType(UnaAppBar),
      ),
      findsNothing,
    );
  });
}
