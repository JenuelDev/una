import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/components/app_bar_layout.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/liquid_glass/scroll_edge_blur.dart';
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

  // What an app gives a transparent bar to stand on.
  const scrim = DecoratedBox(
    key: Key('scrim'),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xffffffff), Color(0x00ffffff)],
      ),
    ),
  );

  group('AppBar(variant: AppBarVariant.transparent)', () {
    testWidgets('draws nothing behind its title and buttons: no fill, no '
        'hairline, no blur and no scrim. The page shows as it is', (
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
      expect(find.byType(AppBarScrim), findsNothing);
      expect(find.byType(LiquidGlassScrollEdge), findsNothing);
      expect(
        find.descendant(of: bar, matching: find.byType(CustomPaint)),
        findsNothing,
      );

      // Black behind the bar, and black is what shows: every pixel of the
      // bar and below it.
      final light = await column(tester, filled.height + 80);
      expect(light, everyElement(0));
      // Scrolled, too.
      controller.jumpTo(200);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(await column(tester, filled.height + 80), everyElement(0));
      controller.jumpTo(0);
    });

    testWidgets('stands on the scrim the app gives it: any widget, behind '
        "the title, filling the bar's box and taking no touches", (
      tester,
    ) async {
      var taps = 0;
      await pumpHome(
        tester,
        sampler.wrap(
          Scaffold(
            backgroundColor: _page,
            appBar: const AppBar(
              title: SizedBox.shrink(),
              variant: AppBarVariant.transparent,
              scrim: scrim,
            ),
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const ColoredBox(color: _dark, child: SizedBox.expand()),
            ),
          ),
        ),
      );
      final bar = tester.getRect(find.byType(AppBar));
      expect(find.byType(AppBarScrim), findsOneWidget);
      expect(tester.getRect(find.byKey(const Key('scrim'))), bar);
      // The app's gradient, as it is: white at the top of the screen, the
      // black page where the bar ends.
      final light = await column(tester, bar.height + 10);
      expect(light.first, greaterThan(.95));
      expect(light[(bar.height / 2).round()], greaterThan(.1));
      expect(light[(bar.height / 2).round()], lessThan(.4));
      expect(light[bar.height.round() + 2], 0);
      for (var y = 1; y < light.length; y++) {
        expect(light[y], lessThanOrEqualTo(light[y - 1] + .001));
      }
      // A touch on the bar where it has nothing goes to the page.
      await tester.tapAt(bar.center);
      expect(taps, 1);
    });

    testWidgets('whenScrolled: its scrim comes in with the scroll', (
      tester,
    ) async {
      await pumpHome(
        tester,
        screen(
          const AppBar(
            title: SizedBox.shrink(),
            variant: AppBarVariant.transparent,
            surfaceBehavior: AppBarSurfaceBehavior.whenScrolled,
            scrim: scrim,
          ),
        ),
      );
      expect((await column(tester, 10)).first, 0);
      controller.jumpTo(200);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect((await column(tester, 10)).first, greaterThan(.95));
      controller.jumpTo(0);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect((await column(tester, 10)).first, 0);
    });

    testWidgets("is the theme's to set, and the bar's bare buttons take "
        "the theme's foreground", (tester) async {
      const white = Color(0xffffffff);
      await pumpHome(
        tester,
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
        theme: ThemeData(
          appBarTheme: const AppBarTheme(
            variant: AppBarVariant.transparent,
            foregroundColor: white,
          ),
        ),
      );
      final bar = find.byType(AppBar);
      expect(
        find.descendant(of: bar, matching: find.byType(BackdropFilter)),
        findsNothing,
      );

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

    testWidgets("its scrim reaches down under a scaffold's banner, as one", (
      tester,
    ) async {
      await pumpHome(
        tester,
        const Scaffold(
          appBar: AppBar(
            title: Text('Inbox'),
            variant: AppBarVariant.transparent,
            scrim: scrim,
          ),
          banner: SizedBox(key: Key('banner'), height: 72),
          body: SizedBox.expand(),
        ),
      );
      final bar = tester.getRect(find.byType(AppBar));
      final banner = tester.getRect(find.byKey(const Key('banner')));
      final box = tester.getRect(find.byType(AppBarScrim));
      expect(banner.top, bar.bottom);
      expect(box.top, bar.top);
      expect(box.bottom, banner.bottom);
    });

    testWidgets('a filled bar has its own surface and shows no scrim', (
      tester,
    ) async {
      await pumpHome(
        tester,
        screen(const AppBar(title: Text('Filled'), scrim: scrim)),
      );
      expect(find.byType(AppBarScrim), findsNothing);
      expect(find.byKey(const Key('scrim')), findsNothing);
    });

    testWidgets('where the bar is Liquid Glass it is the glass, with its '
        'scroll edge and no scrim', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        await pumpHome(
          tester,
          screen(
            const AppBar(
              title: Text('Glass'),
              variant: AppBarVariant.transparent,
              scrim: scrim,
            ),
          ),
        );
        expect(find.byType(AppBarScrim), findsNothing);
        expect(find.byType(LiquidGlassScrollEdge), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());

        // In a browser a glass bar is solid by default; a transparent one
        // is transparent there too.
        LiquidGlass.debugHasShaderFilters = false;
        await pumpHome(
          tester,
          screen(
            const AppBar(
              title: Text('Web'),
              variant: AppBarVariant.transparent,
              scrim: scrim,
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

  group('AppBar.usesLiquidGlass, and what a bar is where there are no '
      'shader filters', () {
    Future<bool> ask(
      WidgetTester tester, {
      LiquidGlassTheme glass = const LiquidGlassTheme(),
      LiquidGlassMode? bar,
      FormFactor formFactor = FormFactor.mobile,
    }) async {
      late bool answer;
      await tester.pumpWidget(
        UnaApp(
          formFactor: formFactor,
          theme: ThemeData(liquidGlass: glass),
          home: Scaffold(
            appBar: AppBar(title: const Text('Bar'), liquidGlass: bar),
            body: Builder(
              builder: (context) {
                answer = AppBar.usesLiquidGlass(context, liquidGlass: bar);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      // What it says is what the bar is.
      expect(
        find.byType(LiquidGlassScrollEdge).evaluate().isNotEmpty,
        answer,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      return answer;
    }

    const always = LiquidGlassTheme(mode: LiquidGlassMode.always);
    const never = LiquidGlassTheme(mode: LiquidGlassMode.never);

    testWidgets("it follows the app's mode, the platform and the form "
        "factor, under the bar's own mode", (tester) async {
      LiquidGlass.debugHasShaderFilters = true;
      try {
        // Android: only when asked for.
        expect(await ask(tester), isFalse);
        expect(await ask(tester, glass: always), isTrue);
        expect(await ask(tester, bar: LiquidGlassMode.always), isTrue);
        expect(
          await ask(tester, glass: always, bar: LiquidGlassMode.never),
          isFalse,
        );
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        expect(await ask(tester), isTrue);
        expect(await ask(tester, glass: never), isFalse);
        expect(await ask(tester, bar: LiquidGlassMode.never), isFalse);
        // A desktop's top bar is una's own unless the bar asks.
        expect(await ask(tester, formFactor: FormFactor.desktop), isFalse);
        expect(
          await ask(tester, glass: always, formFactor: FormFactor.desktop),
          isFalse,
        );
        expect(
          await ask(
            tester,
            bar: LiquidGlassMode.always,
            formFactor: FormFactor.desktop,
          ),
          isTrue,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('in a browser a bar that would be glass by the platform is '
        'solid, unless the theme draws the edge there; glass asked for '
        'outright, by the bar or by the app, is glass', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = false;
      try {
        expect(await ask(tester), isFalse);
        expect(
          await ask(tester, glass: const LiquidGlassTheme(webScrollEdge: true)),
          isTrue,
        );
        expect(await ask(tester, bar: LiquidGlassMode.always), isTrue);
        // A bar that follows the app follows an app that says always.
        expect(await ask(tester, glass: always), isTrue);
        expect(
          await ask(tester, glass: always, bar: LiquidGlassMode.never),
          isFalse,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });
  });
}
