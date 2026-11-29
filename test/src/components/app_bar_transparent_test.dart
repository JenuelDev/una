import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/components/app_bar_layout.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/liquid_glass/scroll_edge_blur.dart';
import 'package:una/src/utils/scroll_edge_profile.dart';
import 'package:una/una.dart';

import '../../frame_sampler.dart';
import '../../una_harness.dart';

const _page = Color(0xffffffff);
const _dark = Color(0xff000000);

void main() {
  final sampler = FrameSampler();
  final controller = ScrollController();

  Future<void> pumpHome(
    WidgetTester tester,
    Widget home, {
    ThemeData? theme,
    EdgeInsets padding = EdgeInsets.zero,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = kSurfaceSizes[FormFactor.mobile]!;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UnaApp(
        formFactor: FormFactor.mobile,
        theme: theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(padding: padding),
          child: child!,
        ),
        home: home,
      ),
    );
    await tester.pump();
  }

  /// A white page whose content, a black slab, starts under the bar.
  Widget screen(AppBar bar, {bool under = true}) => sampler.wrap(
    Scaffold(
      backgroundColor: _page,
      appBar: bar,
      body: ListView(
        controller: controller,
        padding: under ? EdgeInsets.zero : null,
        children: const [
          ColoredBox(color: _dark, child: SizedBox(height: 3000)),
        ],
      ),
    ),
  );

  Future<List<double>> column(WidgetTester tester, double height) async {
    final pixels = await sampler.pixels(tester, [
      for (var y = 0.0; y < height; y++) Offset(200, y),
    ]);
    return [for (final pixel in pixels) pixel.computeLuminance()];
  }

  group('AppBar(variant: AppBarVariant.transparent)', () {
    testWidgets('has no fill, no hairline and no blur — only a scrim of the '
        'page colour over what is behind it, eased out below the bar', (
      tester,
    ) async {
      await pumpHome(tester, screen(const AppBar(title: Text('Filled'))));
      final filled = tester.getSize(find.byType(AppBar));
      // The default look is glass: its bar blurs.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
      );

      await pumpHome(
        tester,
        screen(
          const AppBar(
            title: SizedBox.shrink(),
            variant: AppBarVariant.transparent,
          ),
        ),
      );
      final bar = find.byType(AppBar);
      // The same bar, to lay a page out against.
      expect(tester.getSize(bar), filled);
      expect(
        find.descendant(of: bar, matching: find.byType(BackdropFilter)),
        findsNothing,
      );
      expect(find.byType(AppBarScrim), findsOneWidget);
      expect(find.byType(LiquidGlassScrollEdge), findsNothing);

      final height = filled.height;
      final light = await column(tester, height + 80);
      // Black behind the bar: the scrim is densest at the top of the
      // screen, still there behind the toolbar, and gone below the bar,
      // with no line anywhere on the way.
      expect(light.first, greaterThan(.8));
      expect(light[(height / 2).round()], greaterThan(.4));
      expect(light[(height + 40).round()], 0);
      for (var y = 1; y < light.length; y++) {
        expect(light[y], lessThanOrEqualTo(light[y - 1] + .001));
        expect(light[y - 1] - light[y], lessThan(.08), reason: 'a line at $y');
      }
      // And it reaches below the bar's own box.
      expect(light[height.round() + 4], greaterThan(0));
    });

    testWidgets('whenScrolled: the scrim comes in with the scroll', (
      tester,
    ) async {
      await pumpHome(
        tester,
        screen(
          const AppBar(
            title: SizedBox.shrink(),
            variant: AppBarVariant.transparent,
            surfaceBehavior: AppBarSurfaceBehavior.whenScrolled,
          ),
        ),
      );
      expect((await column(tester, 10)).first, 0);
      controller.jumpTo(200);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect((await column(tester, 10)).first, greaterThan(.8));
      controller.jumpTo(0);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect((await column(tester, 10)).first, 0);
    });

    testWidgets("is the theme's to set, with a scrim and a reach of its "
        "own, and the bar's bare buttons take its foreground", (
      tester,
    ) async {
      const white = Color(0xffffffff);
      await pumpHome(
        tester,
        sampler.wrap(
          Scaffold(
            backgroundColor: const Color(0xff808080),
            appBar: AppBar(
              title: const Text('Title'),
              actions: [
                IconButton(
                  icon: const Icon(PhosphorIconsRegular.bell),
                  onPressed: () {},
                ),
                Button.outline(onPressed: () {}, child: const Text('Edit')),
              ],
            ),
            body: const SizedBox.expand(),
          ),
        ),
        theme: ThemeData(
          appBarTheme: const AppBarTheme(
            variant: AppBarVariant.transparent,
            foregroundColor: white,
            scrimExtent: 60,
            // To nothing at the far end: a gradient shown at less than all
            // of itself keeps its own stops' opacity.
            scrim: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xff000000), Color(0x00000000)],
            ),
          ),
        ),
      );
      final bar = find.byType(AppBar);
      final height = tester.getSize(bar).height;
      expect(find.byType(AppBarScrim), findsOneWidget);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(AppBarScrim),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as ScrollEdgeVeilPainter;
      expect(painter.gradient, isA<LinearGradient>());
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(AppBarScrim),
                matching: find.byType(CustomPaint),
              ),
            )
            .height,
        height + 60,
      );
      // The caller's gradient, as it is: black at the top, the grey page
      // at the end of its reach, half way between in the middle.
      final light = await column(tester, height + 70);
      const grey = 0.2158605;
      expect(light.first, lessThan(.01));
      expect(light.last, moreOrLessEquals(grey, epsilon: .01));
      final middle = light[((height + 60) / 2).round()];
      expect(middle, greaterThan(.02));
      expect(middle, lessThan(grey - .05));

      // The glyph of a bare button is the bar's white, as its title is;
      // a button with a surface of its own keeps its colours.
      Color inkOf(Finder button) => IconTheme.of(
        tester.element(
          find.descendant(of: button, matching: find.byType(Icon)).first,
        ),
      ).color!;
      expect(inkOf(find.byType(IconButton)), white);
      final title = tester.widget<RichText>(
        find.descendant(
          of: find.text('Title'),
          matching: find.byType(RichText),
        ),
      );
      expect(title.text.style!.color, white);
      final edit = tester.widget<RichText>(
        find.descendant(of: find.text('Edit'), matching: find.byType(RichText)),
      );
      expect(edit.text.style!.color, isNot(white));
    });

    testWidgets("reaches down under a scaffold's banner, as one scrim", (
      tester,
    ) async {
      await pumpHome(
        tester,
        const Scaffold(
          appBar: AppBar(
            title: Text('Inbox'),
            variant: AppBarVariant.transparent,
          ),
          banner: SizedBox(key: Key('banner'), height: 72),
          body: SizedBox.expand(),
        ),
      );
      final bar = tester.getRect(find.byType(AppBar));
      final banner = tester.getRect(find.byKey(const Key('banner')));
      final scrim = tester.getRect(find.byType(AppBarScrim));
      expect(banner.top, bar.bottom);
      expect(scrim.top, bar.top);
      expect(scrim.bottom, banner.bottom);
    });

    testWidgets('where the bar is Liquid Glass it is the glass: its scroll '
        'edge is that scrim over a blur', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        await pumpHome(
          tester,
          screen(
            const AppBar(
              title: Text('Glass'),
              variant: AppBarVariant.transparent,
            ),
          ),
        );
        expect(find.byType(AppBarScrim), findsNothing);
        expect(find.byType(LiquidGlassScrollEdge), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());

        // In a browser a glass bar is solid by default; a transparent one
        // is transparent there too, which needs no blur.
        LiquidGlass.debugHasShaderFilters = false;
        await pumpHome(
          tester,
          screen(
            const AppBar(
              title: Text('Web'),
              variant: AppBarVariant.transparent,
            ),
          ),
        );
        expect(find.byType(AppBarScrim), findsOneWidget);
        expect(find.byType(LiquidGlassScrollEdge), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('builds in every layout, with a row under its toolbar', (
      tester,
    ) async {
      await expectBuildsInEveryLayout(
        tester,
        (layout) => Scaffold(
          appBar: AppBar(
            title: const Text('Library'),
            variant: AppBarVariant.transparent,
            actions: [
              IconButton(
                icon: const Icon(PhosphorIconsRegular.bell),
                onPressed: () {},
              ),
            ],
            bottom: const SizedBox(height: 44, child: Text('Tabs')),
          ),
          body: const SizedBox.expand(),
        ),
      );
    });
  });

  group('a Liquid Glass AppBar has no edge at rest', () {
    Future<LiquidGlassScrollEdge> edgeOf(
      WidgetTester tester,
      AppBar bar,
    ) async {
      await pumpHome(tester, screen(bar));
      return tester.widget<LiquidGlassScrollEdge>(
        find.byType(LiquidGlassScrollEdge),
      );
    }

    testWidgets('whatever its theme says, and with a row under its '
        'toolbar: the edge comes with the scroll, so a picture the page '
        'starts with is shown as it is', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        for (final bar in const [
          // The theme's answer (always) is for a filled bar.
          AppBar(title: Text('Plain')),
          AppBar(
            title: Text('Tabs'),
            bottom: SizedBox(key: Key('row'), height: 48),
          ),
        ]) {
          final edge = await edgeOf(tester, bar);
          final visibility = edge.visibility!;
          expect(visibility.value, 0);
          // Nothing is blurred while the page is at its top.
          expect(find.byType(ScrollEdgeBlur), findsNothing);
          // It rises with the scroll, over its first 32 points.
          controller.jumpTo(8);
          await tester.pump();
          expect(visibility.value, moreOrLessEquals(.25));
          controller.jumpTo(16);
          await tester.pump();
          expect(visibility.value, moreOrLessEquals(.5));
          await tester.pump();
          expect(find.byType(ScrollEdgeBlur), findsOneWidget);
          controller.jumpTo(120);
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          expect(visibility.value, 1);
          // The edge is as tall as the bar, with any row under its
          // toolbar, and reaches its overhang below it.
          final box = tester.getRect(find.byType(AppBar));
          expect(tester.getRect(find.byType(LiquidGlassScrollEdge)), box);
          final blur = tester.getRect(find.byType(ScrollEdgeBlur));
          expect(blur.top, box.top);
          expect(blur.bottom, box.bottom + 20);
          controller.jumpTo(0);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('unless the bar says always itself: the page knows it put a '
        'picture under its title', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        for (final bar in const [
          AppBar(
            title: Text('Over a picture'),
            surfaceBehavior: AppBarSurfaceBehavior.always,
          ),
          AppBar(
            title: Text('Tabs over a picture'),
            surfaceBehavior: AppBarSurfaceBehavior.always,
            bottom: SizedBox(key: Key('row'), height: 48),
          ),
        ]) {
          final edge = await edgeOf(tester, bar);
          // All of it, while the page is at its top.
          expect(edge.visibility?.value ?? 1, 1);
          expect(find.byType(ScrollEdgeBlur), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });
  });
}
