import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/components/app_bar_layout.dart' show FadingBackdrop;
import 'package:una/src/components/bar_button_scope.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart'
    show LiquidGlassBarGroup, LiquidGlassScrollEdge;
import 'package:una/src/liquid_glass/scroll_edge_blur.dart';
import 'package:una/una.dart';

import '../../frame_sampler.dart';
import '../../una_harness.dart';

const _fill = Color(0xffe04040);
const _page = Color(0xff204080);
const _row = Key('row-0');
const _bottom = Key('bottom');

void main() {
  final controller = ScrollController();
  final sampler = FrameSampler();

  Widget page(
    Widget bar, {
    ScrollPhysics? physics,
    int rows = 40,
    Color? background = _page,
  }) => sampler.wrap(
    UnaScaffold(
      backgroundColor: background,
      body: CustomScrollView(
        controller: controller,
        physics: physics,
        slivers: [
          bar,
          SliverList.builder(
            itemCount: rows,
            itemBuilder: (context, index) => SizedBox(
              key: index == 0 ? _row : null,
              height: 60,
              child: Text('Row $index'),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    FormFactor formFactor = FormFactor.mobile,
    TextDirection direction = TextDirection.ltr,
    EdgeInsets padding = EdgeInsets.zero,
    double textScale = 1,
    bool reduce = false,
    UnaThemeData? theme,
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = kSurfaceSizes[formFactor]!;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UnaApp(
        navigatorKey: navigatorKey,
        formFactor: formFactor,
        theme: theme,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: padding,
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduce,
          ),
          child: Directionality(textDirection: direction, child: app!),
        ),
        home: child,
      ),
    );
    await tester.pump();
  }

  Future<void> scrollTo(WidgetTester tester, double offset) async {
    controller.jumpTo(offset);
    await tester.pump();
  }

  Finder bar() => find.byType(UnaSliverAppBar);
  Finder inBar(Finder finder) => find.descendant(of: bar(), matching: finder);

  /// The large title is the first 'Library' in the bar: the toolbar, and
  /// the small one in it, is built after the expanded area.
  Finder largeTitle(String text) => inBar(find.text(text)).first;
  Finder smallTitle(String text) => inBar(find.text(text)).last;

  // The small title follows an animation of its own at paint time.
  double smallTitleOpacity(WidgetTester tester) {
    final dynamic title = tester.renderObject(
      inBar(
        find.byWidgetPredicate(
          (widget) => '${widget.runtimeType}' == '_InlineTitle',
        ),
      ),
    );
    // A private render object's field.
    // ignore: avoid_dynamic_calls
    return (title.visibility as Animation<double>).value;
  }

  /// Lets the small title finish coming in or going.
  Future<void> settleTitle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  // A filled bar keeps no margin above its toolbar where there is no
  // status bar, as in these tests: its toolbar has room of its own.
  double topInset(WidgetTester tester) => 0;

  // The filled toolbar's height: the theme's, at least an icon button with
  // the small gap above and below.
  double barHeight(WidgetTester tester) {
    final theme = themeOf(tester, bar());
    return math.max(
      theme.appBarTheme.height!,
      theme.style.iconButtonSize + 2 * theme.layoutTheme.gap(GapSize.sm),
    );
  }

  // How far down the toolbar reaches: its margin and its height.
  double toolbarHeight(WidgetTester tester) =>
      topInset(tester) + barHeight(tester);

  // Where the middle of the toolbar's row is.
  double toolbarCenter(WidgetTester tester) =>
      topInset(tester) + barHeight(tester) / 2;

  group('UnaSliverAppBar.large', () {
    Widget large({
      Widget? bottom,
      Widget? background,
      double? expandedHeight,
      bool pinned = true,
      bool stretch = true,
      Widget? subtitle,
      List<Widget> actions = const [],
    }) => UnaSliverAppBar.large(
      title: const Text('Library'),
      subtitle: subtitle,
      backgroundColor: _fill,
      bottom: bottom,
      background: background,
      expandedHeight: expandedHeight,
      pinned: pinned,
      stretch: stretch,
      actions: actions,
    );

    testWidgets('builds in every layout', (tester) async {
      await expectBuildsInEveryLayout(
        tester,
        (layout) => page(
          large(
            subtitle: const Text('128 albums'),
            bottom: const SizedBox(height: 40),
          ),
        ),
      );
    });

    testWidgets('at the top the title is large under the toolbar, at the '
        'page margin, on the bare page; the list starts under it', (
      tester,
    ) async {
      await pump(tester, page(large()));
      final theme = themeOf(tester, bar());
      final toolbar = toolbarHeight(tester);
      final title = tester.getRect(largeTitle('Library'));
      final margin = theme.layoutTheme.pagePadding!.horizontal / 2;
      expect(title.left, margin);
      expect(title.top, toolbar + theme.layoutTheme.gapMd!);
      final style = DefaultTextStyle.of(
        tester.element(largeTitle('Library')),
      ).style;
      expect(style.fontSize, theme.appBarTheme.largeTitleStyle!.fontSize);
      expect(
        style.fontSize,
        greaterThan(theme.appBarTheme.titleStyle!.fontSize!),
      );
      // The small one is there but not shown.
      expect(smallTitleOpacity(tester), 0);
      // No surface: the page colour, in the toolbar and under the title.
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
      expect(await sampler.pixel(tester, Offset(300, toolbar + 20)), _page);
      // The first row is right under the expanded area and its hairline.
      // More room under the title than over it.
      final expanded =
          title.height + theme.layoutTheme.gapMd! + theme.layoutTheme.gapXl!;
      expect(theme.layoutTheme.gapXl, greaterThan(theme.layoutTheme.gapMd!));
      expect(tester.getRect(find.byKey(_row)).top, toolbar + expanded + 1);
    });

    testWidgets('scrolled, the large title goes with the page and under the '
        'toolbar, and the bar takes its surface, tied to the scroll, one '
        'way; the small title comes in on a timer once the large one is '
        'most of the way under', (tester) async {
      await pump(tester, page(large()));
      final toolbar = toolbarHeight(tester);
      final start = tester.getRect(largeTitle('Library')).top;
      final expanded = tester.getRect(find.byKey(_row)).top - toolbar - 1;

      final title = tester.getRect(largeTitle('Library'));
      // 33 points of a 41-point line under the toolbar, as on iOS.
      final takeover = title.top - toolbar + title.height * 33 / 41;
      final reds = <double>[];
      for (var offset = 0.0; offset <= expanded + 20; offset += 4) {
        await scrollTo(tester, offset);
        final shift = offset < expanded ? offset : expanded;
        // Point for point with the page while it collapses.
        expect(tester.getRect(largeTitle('Library')).top, start - shift);
        // The toolbar and the small title do not move.
        expect(
          tester.getRect(smallTitle('Library')).center.dy,
          toolbarCenter(tester),
        );
        // The small title waits for the large one, then comes in by
        // itself: it is not there yet in the frame the scroll crosses.
        if (offset < takeover) expect(smallTitleOpacity(tester), 0);
        reds.add((await sampler.pixel(tester, const Offset(300, 20))).r);
      }
      for (var i = 1; i < reds.length; i++) {
        expect(reds[i], greaterThanOrEqualTo(reds[i - 1] - .005));
      }
      // On its way in over 180 ms, easing out.
      await tester.pump(const Duration(milliseconds: 60));
      expect(smallTitleOpacity(tester), inExclusiveRange(.4, 1));
      await settleTitle(tester);
      expect(smallTitleOpacity(tester), 1);
      // Collapsed: the fill, and the bar is the toolbar and its hairline.
      expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
      await scrollTo(tester, 400);
      expect(await sampler.pixel(tester, Offset(300, toolbar + 20)), _page);

      // And back again.
      await scrollTo(tester, 0);
      await settleTitle(tester);
      expect(smallTitleOpacity(tester), 0);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
      expect(tester.getRect(largeTitle('Library')).top, start);
    });

    testWidgets('the large title goes under a bare toolbar, and the bar '
        'takes its surface over it with the small title, on its timer, '
        'not with the scroll', (tester) async {
      await pump(tester, page(large(subtitle: const Text('128 albums'))));
      final toolbar = toolbarHeight(tester);
      final title = tester.getRect(largeTitle('Library'));
      // The title's top line six points under the toolbar.
      final under = title.top - toolbar + 6;
      await scrollTo(tester, under);
      final inBand = await sampler.pixel(
        tester,
        Offset(title.left + 4, toolbar - 3),
      );
      // Not the bare page there, nor the bar's surface: the title, in a
      // toolbar that is still bare.
      expect(inBand, isNot(_page));
      expect(inBand, isNot(_fill));
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
      // The small title is not in yet: the large one has only begun.
      expect(smallTitleOpacity(tester), 0);
      // Below the toolbar the titles still stand on the bare page.
      expect(await sampler.pixel(tester, Offset(300, toolbar + 4)), _page);

      // Once the title line is under, the small title is coming in, and
      // the bar's surface with it.
      await scrollTo(tester, under - 6 + title.height + 2);
      await tester.pump(const Duration(milliseconds: 60));
      final coming = smallTitleOpacity(tester);
      expect(coming, inExclusiveRange(0, 1));
      final band = await sampler.pixel(tester, const Offset(300, 20));
      expect(band.r, greaterThan(_page.r));
      expect(band, isNot(_fill));
      // There, however far the page has or has not gone since.
      await settleTitle(tester);
      expect(smallTitleOpacity(tester), 1);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
      // All of the bar that shows, down to the hairline: nothing of the
      // titles through it.
      expect(await sampler.pixel(tester, Offset(300, toolbar - 3)), _fill);
      await scrollTo(tester, 400);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
      expect(barHeight(tester) + topInset(tester), toolbar);

      // And out again with the small title, on the way back.
      await scrollTo(tester, 0);
      await tester.pump(const Duration(milliseconds: 60));
      expect(smallTitleOpacity(tester), inExclusiveRange(0, 1));
      await settleTitle(tester);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
    });

    testWidgets('the large title dissolves where it is as it goes under '
        'the toolbar: whole until a quarter of its line is under, thinner '
        'and out of focus from there, gone when the line is', (tester) async {
      List<T> layers<T extends Layer>() {
        final found = <T>[];
        void visit(Layer? first) {
          for (var layer = first; layer != null; layer = layer.nextSibling) {
            if (layer is T) found.add(layer);
            if (layer is ContainerLayer) visit(layer.firstChild);
          }
        }

        visit(tester.binding.renderViews.first.debugLayer);
        return found;
      }

      await pump(tester, page(large(expandedHeight: 200)));
      final toolbar = toolbarHeight(tester);
      final title = tester.getRect(largeTitle('Library'));
      // Whatever else on the screen fades: at rest, nothing of the bar's.
      final others = layers<OpacityLayer>().toSet();
      List<OpacityLayer> fades() => [
        for (final layer in layers<OpacityLayer>())
          if (!others.contains(layer)) layer,
      ];
      expect(layers<ImageFilterLayer>(), isEmpty);
      // Where the scroll puts this share of the title line under the
      // toolbar.
      double under(double share) => title.top - toolbar + title.height * share;

      // iOS's figures: 11 points of a 41-point line before it starts.
      for (final share in [0.0, .1, 11 / 41]) {
        await scrollTo(tester, under(share));
        expect(fades(), isEmpty, reason: 'at $share');
        expect(layers<ImageFilterLayer>(), isEmpty, reason: 'at $share');
      }
      var last = 255;
      for (final share in [.4, .6, .8, .95]) {
        await scrollTo(tester, under(share));
        final alpha = fades().single.alpha!;
        expect(alpha, lessThan(last), reason: 'at $share');
        expect(layers<ImageFilterLayer>(), hasLength(1), reason: 'at $share');
        last = alpha;
        // Linear over the rest of the line.
        final expected = 1 - (share - 11 / 41) / (1 - 11 / 41);
        expect(alpha / 255, moreOrLessEquals(expected, epsilon: .01));
      }
      // Gone, and nothing is composited for it.
      await scrollTo(tester, under(1));
      await settleTitle(tester);
      expect(fades(), isEmpty);
      expect(layers<ImageFilterLayer>(), isEmpty);
      await scrollTo(tester, 0);
    });

    testWidgets('the small title comes in rising from below and out of '
        'focus, and with reduced motion only fades', (tester) async {
      for (final reduce in [false, true]) {
        await pump(tester, page(large()), reduce: reduce);
        final dynamic title = tester.renderObject(
          inBar(
            find.byWidgetPredicate(
              (widget) => '${widget.runtimeType}' == '_InlineTitle',
            ),
          ),
        );
        // A private render object's field.
        // ignore: avoid_dynamic_calls
        expect(title.rises, !reduce);
        // Read all along, shown or not.
        expect(
          tester.getSemantics(smallTitle('Library')).label,
          contains('Library'),
        );
        await scrollTo(tester, 400);
        await tester.pump(const Duration(milliseconds: 60));
        expect(smallTitleOpacity(tester), inExclusiveRange(0, 1));
        await settleTitle(tester);
        expect(smallTitleOpacity(tester), 1);
        await scrollTo(tester, 0);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('over a picture the titles go under the toolbar like any '
        'other, and nothing is blurred, on Liquid Glass either', (
      tester,
    ) async {
      const picture = Color(0xff00ff00);
      bool blurred() {
        var found = false;
        void visit(Layer? first) {
          for (var layer = first; layer != null; layer = layer.nextSibling) {
            if (layer is ImageFilterLayer) found = true;
            if (layer is ContainerLayer) visit(layer.firstChild);
          }
        }

        visit(tester.binding.renderViews.first.debugLayer);
        return found;
      }

      await pump(
        tester,
        page(
          large(
            expandedHeight: 200,
            background: const ColoredBox(color: picture),
          ),
        ),
      );
      await scrollTo(tester, 400);
      await settleTitle(tester);
      expect(blurred(), isFalse);
      // Collapsed, the bar is its own surface: the picture has gone.
      expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        await pump(
          tester,
          page(
            large(
              expandedHeight: 200,
              background: const ColoredBox(color: picture),
            ),
          ),
        );
        await scrollTo(tester, 400);
        await settleTitle(tester);
        // The picture is not kept behind the toolbar: what is there is the
        // page, under the frosted bar.
        final sample = await sampler.pixel(tester, const Offset(300, 20));
        expect(sample.g, lessThan(.9));
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('it does not rest half collapsed: let go part way, it goes '
        'back or the rest of the way', (tester) async {
      await pump(tester, page(large(expandedHeight: 200)));
      final scrollable = find.byType(Scrollable).first;
      double pixels() =>
          tester.state<ScrollableState>(scrollable).position.pixels;
      Future<void> settle() async {
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      // A little: back to expanded.
      await tester.timedDrag(
        scrollable,
        const Offset(0, -40),
        const Duration(seconds: 1),
      );
      await settle();
      expect(pixels(), 0);
      // Most of the way: collapsed.
      await tester.timedDrag(
        scrollable,
        const Offset(0, -150),
        const Duration(seconds: 1),
      );
      await settle();
      final bar = tester.state(find.byType(UnaSliverAppBar));
      expect(pixels(), greaterThan(0));
      expect(bar.mounted, isTrue);
      final title = tester.getRect(largeTitle('Library'));
      // The large title is wholly under the toolbar.
      expect(title.bottom, lessThanOrEqualTo(toolbarHeight(tester) + 1));
    });

    testWidgets('scrolling builds nothing in the bar', (tester) async {
      var builds = 0;
      await pump(
        tester,
        page(
          UnaSliverAppBar.large(
            title: Builder(
              builder: (context) {
                builds++;
                return const Text('Library');
              },
            ),
            bottom: Builder(
              builder: (context) {
                builds++;
                return const SizedBox(height: 40);
              },
            ),
            actions: [
              Builder(
                builder: (context) {
                  builds++;
                  return const SizedBox(width: 20, height: 20);
                },
              ),
            ],
          ),
        ),
      );
      final before = builds;
      for (final offset in [5.0, 30.0, 60.0, 200.0, 900.0, 40.0, 0.0]) {
        await scrollTo(tester, offset);
      }
      expect(builds, before);
    });

    testWidgets('collapsed and pinned, a scroll paints nothing of the bar; '
        'while it collapses, the bar is painted', (tester) async {
      var paints = 0;
      await pump(
        tester,
        page(
          UnaSliverAppBar.large(
            title: const Text('Library'),
            actions: [
              CustomPaint(
                size: const Size(20, 20),
                painter: _CountingPainter(() => paints++),
              ),
            ],
          ),
        ),
      );
      // Under way: the bar is painted as it collapses.
      var before = paints;
      for (final offset in [10.0, 20.0, 30.0]) {
        await scrollTo(tester, offset);
      }
      expect(paints, greaterThan(before));
      // Collapsed: the page goes on under a bar that stays as it is, once
      // its small title has come in.
      await scrollTo(tester, 400);
      await settleTitle(tester);
      before = paints;
      for (final offset in [450.0, 600.0, 900.0, 700.0]) {
        await scrollTo(tester, offset);
      }
      expect(paints, before);
    });

    testWidgets('bottom stays under the toolbar when the title has gone, '
        'inside the surface, and still takes taps', (tester) async {
      var taps = 0;
      await pump(
        tester,
        page(
          large(
            bottom: GestureDetector(
              key: _bottom,
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(height: 44),
            ),
          ),
        ),
      );
      final toolbar = toolbarHeight(tester);
      final expanded = tester.getRect(find.byKey(_bottom)).top - toolbar;
      expect(expanded, greaterThan(30));
      await tester.tap(find.byKey(_bottom));
      expect(taps, 1);

      await scrollTo(tester, 500);
      final bottom = tester.getRect(find.byKey(_bottom));
      expect(bottom.top, toolbar);
      expect(bottom.height, 44);
      await tester.tap(find.byKey(_bottom));
      expect(taps, 2);
      await settleTitle(tester);
      // The surface reaches down behind it; the page is below.
      expect(await sampler.pixel(tester, Offset(300, toolbar + 20)), _fill);
      expect(await sampler.pixel(tester, Offset(300, toolbar + 60)), _page);
    });

    testWidgets('what has gone under the toolbar is not shown and cannot be '
        "touched; the toolbar's buttons always can", (tester) async {
      var taps = 0;
      var titleTaps = 0;
      await pump(
        tester,
        page(
          UnaSliverAppBar.large(
            title: GestureDetector(
              onTap: () => titleTaps++,
              child: const Text('Library'),
            ),
            actions: [
              GestureDetector(
                key: const Key('action'),
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 44, height: 44),
              ),
            ],
          ),
        ),
      );
      await scrollTo(tester, 30);
      await tester.tap(find.byKey(const Key('action')));
      expect(taps, 1);
      await scrollTo(tester, 600);
      await tester.tap(find.byKey(const Key('action')));
      expect(taps, 2);
      // The row that scrolled up behind the bar is not reachable through
      // it.
      await tester.tapAt(const Offset(60, 30));
      expect(tester.takeException(), isNull);
    });

    testWidgets('unpinned, the whole bar scrolls away once it has collapsed', (
      tester,
    ) async {
      await pump(tester, page(large(pinned: false)));
      final toolbar = toolbarHeight(tester);
      final full = tester.getRect(find.byKey(_row)).top;
      await scrollTo(tester, full - 10);
      // The expanded area went first; ten points of the toolbar are left.
      expect(
        tester.getRect(smallTitle('Library')).center.dy,
        toolbarCenter(tester) - (toolbar + 1 - 10),
      );
      await scrollTo(tester, full + 100);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
    });

    testWidgets('pulled down past the top with bouncing physics, the '
        'expanded area grows and the title a little with it', (tester) async {
      await pump(
        tester,
        page(
          large(),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
        ),
      );
      final rest = tester.getRect(largeTitle('Library'));
      final row = tester.getRect(find.byKey(_row)).top;

      final gesture = await tester.startGesture(const Offset(200, 500));
      await gesture.moveBy(const Offset(0, 30));
      await gesture.moveBy(const Offset(0, 200));
      await tester.pump();
      final pulled = -controller.offset;
      expect(pulled, greaterThan(40));
      // The toolbar stays; the list goes down with the pull, and the bar
      // fills the gap.
      expect(
        tester.getRect(smallTitle('Library')).center.dy,
        toolbarCenter(tester),
      );
      expect(tester.getRect(find.byKey(_row)).top, closeTo(row + pulled, .5));
      final stretched = tester.getRect(largeTitle('Library'));
      // (Grown about the bottom of its area, a gap below the text.)
      expect(stretched.bottom, closeTo(rest.bottom + pulled, 1.5));
      // Grown from its start corner, and no more than a tenth.
      expect(stretched.left, rest.left);
      expect(stretched.width, greaterThan(rest.width));
      expect(stretched.width, lessThanOrEqualTo(rest.width * 1.1 + .01));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(largeTitle('Library')), rest);
    });

    testWidgets('with reduced motion, or stretch: false, the title keeps '
        'its size', (tester) async {
      for (final (reduce, stretch) in [(true, true), (false, false)]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pump(
          tester,
          page(
            large(stretch: stretch),
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
          ),
          reduce: reduce,
        );
        final rest = tester.getRect(largeTitle('Library'));
        final gesture = await tester.startGesture(const Offset(200, 500));
        await gesture.moveBy(const Offset(0, 30));
        await gesture.moveBy(const Offset(0, 200));
        await tester.pump();
        expect(controller.offset, lessThan(-40));
        expect(tester.getRect(largeTitle('Library')).width, rest.width);
        await gesture.up();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a background fills the expanded area and the toolbar, is '
        'shown as it is, and scrolls away with the page: under the toolbar '
        'and on, with no parallax and no fade', (tester) async {
      const picture = Color(0xff00ff00);
      await pump(
        tester,
        page(
          large(
            expandedHeight: 200,
            background: const ColoredBox(
              key: Key('picture'),
              color: picture,
            ),
          ),
        ),
      );
      final toolbar = toolbarHeight(tester);
      Rect rect() => tester.getRect(find.byKey(const Key('picture')));
      expect(rect(), Rect.fromLTWH(0, 0, 390, toolbar + 200));
      // The picture as it is, from the top of the screen to its end:
      // nothing of the bar's over it, behind the toolbar or the titles.
      final title = tester.getRect(largeTitle('Library'));
      for (final y in [
        2.0,
        toolbar - 2,
        toolbar + 60,
        title.top - 2,
        title.bottom + 2,
        toolbar + 198,
      ]) {
        expect(
          await sampler.pixel(tester, Offset(388, y)),
          picture,
          reason: 'at $y',
        );
      }
      // Then the page.
      expect(await sampler.pixel(tester, Offset(388, toolbar + 204)), _page);

      // With the page, point for point, and all of it there.
      for (final offset in [40.0, 100.0, 160.0]) {
        await scrollTo(tester, offset);
        expect(rect().top, -offset);
        expect(rect().bottom, tester.getRect(find.byKey(_row)).top - 1);
        expect(
          await sampler.pixel(tester, Offset(388, toolbar + 198 - offset)),
          picture,
          reason: 'at $offset',
        );
      }

      // The bar has collapsed and stays; the picture goes on with the
      // page, under the toolbar, until it has gone.
      await scrollTo(tester, 200 + toolbar / 2);
      expect(rect().bottom, moreOrLessEquals(toolbar / 2));
      await scrollTo(tester, 400);
      expect(rect().bottom, lessThanOrEqualTo(0));
      await settleTitle(tester);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
    });

    testWidgets('a solid bar over a picture is a large bar like any other: '
        'bare at rest, the picture behind its toolbar, its buttons on discs', (
      tester,
    ) async {
      // Liquid Glass without shader filters, as in a browser.
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = false;
      try {
        const picture = Color(0xff00ff00);
        await pump(
          tester,
          page(
            large(
              expandedHeight: 200,
              background: const ColoredBox(
                key: Key('picture'),
                color: picture,
              ),
              actions: [
                UnaIconButton(
                  icon: const Icon(PhosphorIconsRegular.bell),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        );
        final toolbar = toolbarHeight(tester);
        final rect = tester.getRect(find.byKey(const Key('picture')));
        expect(rect.top, 0);
        expect(rect.bottom, toolbar + 200);
        expect(await sampler.pixel(tester, const Offset(200, 10)), picture);
        final button = tester.widget<UnaButton>(
          find.descendant(of: bar(), matching: find.byType(UnaButton)).first,
        );
        expect(
          BarButtonScope.variantOf(
            tester.element(find.byWidget(button)),
            button.variant,
          ),
          UnaButtonVariant.outline,
        );

        // Collapsed, the bar is its colour, opaque.
        await scrollTo(tester, 400);
        await settleTitle(tester);
        expect(await sampler.pixel(tester, const Offset(200, 10)), _fill);
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('on Liquid Glass a large bar is bare, its buttons on their '
        'capsules, until the title is in the toolbar; then it is frosted '
        'glass with a straight edge and no hairline, in and out with the '
        'small title, and never the soft scroll edge', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        for (final subtitle in [false, true]) {
          await pump(
            tester,
            page(
              UnaSliverAppBar.large(
                title: const Text('Library'),
                subtitle: subtitle ? const Text('128 albums') : null,
                actions: [
                  UnaIconButton(
                    icon: const Icon(PhosphorIconsRegular.bell),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          );
          expect(find.byType(LiquidGlassScrollEdge), findsNothing);
          expect(find.byType(ScrollEdgeBlur), findsNothing);
          expect(inBar(find.byType(LiquidGlassBarGroup)), findsOneWidget);
          // One filter, the frost, shown by the small title's own
          // animation: at rest, nothing.
          final frost = tester.widget<FadingBackdrop>(
            inBar(find.byType(FadingBackdrop)),
          );
          final fill = _fillOf(tester);
          expect(identical(frost.visibility, fill.visibility), isTrue);
          expect(frost.visibility.value, 0);
          expect(smallTitleOpacity(tester), 0);
          // A tint of the bar colour, and no hairline on glass.
          expect(fill.color.a, inExclusiveRange(.1, .5));
          expect(fill.borderColor, isNull);
          final backdrop = tester.renderObject<RenderBackdropFilter>(
            inBar(find.byType(FadingBackdrop)),
          );
          expect(backdrop.enabled, isFalse);

          final theme = themeOf(tester, bar());
          final collapsed =
              2 * theme.layoutTheme.gap(GapSize.sm) +
              theme.appBarTheme.height! +
              1;
          final expanded = tester.getRect(find.byKey(_row)).top - collapsed;
          expect(expanded, greaterThan(30));
          // The scroll alone brings nothing in: only the small title's
          // flip does, and the frost is as far along as the title is.
          for (var offset = 2.0; offset <= expanded + 40; offset += 2) {
            await scrollTo(tester, offset);
            expect(
              frost.visibility.value,
              smallTitleOpacity(tester),
              reason: 'at $offset of $expanded',
            );
          }
          await settleTitle(tester);
          expect(frost.visibility.value, 1);
          expect(smallTitleOpacity(tester), 1);
          expect(backdrop.enabled, isTrue);
          // Its edge is the bar's: cut straight where the bar ends, with
          // nothing reaching below it.
          final clip = tester.renderObject<RenderClipRect>(
            find
                .ancestor(
                  of: find.byType(FadingBackdrop),
                  matching: find.byType(ClipRect),
                )
                .first,
          );
          expect(clip.clipper!.getClip(clip.size).bottom, collapsed);

          // And back out, with the title.
          await scrollTo(tester, 0);
          await settleTitle(tester);
          expect(frost.visibility.value, 0);
          expect(backdrop.enabled, isFalse);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('expandedHeight is a floor from the widget or the theme; '
        'the titles sit at its bottom', (tester) async {
      await pump(tester, page(large(expandedHeight: 180)));
      final toolbar = toolbarHeight(tester);
      expect(tester.getRect(find.byKey(_row)).top, toolbar + 180 + 1);
      final gap = themeOf(tester, bar()).layoutTheme.gapXl!;
      expect(tester.getRect(largeTitle('Library')).bottom, toolbar + 180 - gap);

      await pump(
        tester,
        page(large()),
        theme: UnaThemeData(
          appBarTheme: const UnaAppBarTheme(
            expandedHeight: 140,
            largeTitleStyle: TextStyle(fontSize: 40, height: 1),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getRect(find.byKey(_row)).top, toolbar + 140 + 1);
      expect(tester.getSize(largeTitle('Library')).height, 40);
    });

    testWidgets('a subtitle sits under the large title in the muted style', (
      tester,
    ) async {
      await pump(tester, page(large(subtitle: const Text('128 albums'))));
      final theme = themeOf(tester, bar());
      final title = tester.getRect(largeTitle('Library'));
      final subtitle = tester.getRect(find.text('128 albums'));
      expect(subtitle.top, greaterThan(title.bottom));
      expect(subtitle.left, title.left);
      expect(
        DefaultTextStyle.of(
          tester.element(find.text('128 albums')),
        ).style.color,
        theme.textTheme.muted.color,
      );
    });

    testWidgets('mirrors in a right-to-left language', (tester) async {
      await pump(tester, page(large()), direction: TextDirection.rtl);
      final margin = themeOf(tester, bar()).layoutTheme.pagePadding!.horizontal;
      expect(tester.getRect(largeTitle('Library')).right, 390 - margin / 2);
    });

    testWidgets('a primary bar covers the status bar and styles it', (
      tester,
    ) async {
      await pump(
        tester,
        page(large(), background: null),
        padding: const EdgeInsets.only(top: 44),
        theme: UnaThemeData(brightness: Brightness.dark),
      );
      expect(
        tester.getRect(smallTitle('Library')).center.dy,
        44 + barHeight(tester) / 2,
      );
      final style = tester.binding.renderViews.first.debugLayer!
          .find<SystemUiOverlayStyle>(const Offset(195, 10))!;
      expect(style.statusBarIconBrightness, Brightness.light);
    });

    testWidgets('grows with the text scale instead of clipping', (
      tester,
    ) async {
      await pump(tester, page(large(subtitle: const Text('128 albums'))));
      final normal = tester.getRect(find.byKey(_row)).top;
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(
        tester,
        page(large(subtitle: const Text('128 albums'))),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final scaled = tester.getRect(find.byKey(_row)).top;
      expect(scaled, greaterThan(normal + 30));
      expect(
        tester.getRect(find.text('128 albums')).bottom,
        lessThan(scaled),
      );
    });

    testWidgets('is read as one heading, with its subtitle', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, page(large(subtitle: const Text('128 albums'))));
      expect(find.bySemanticsLabel('Library'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Library'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      expect(find.bySemanticsLabel('128 albums'), findsOneWidget);
      // The same after it has collapsed.
      await scrollTo(tester, 500);
      expect(find.bySemanticsLabel('Library'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('shows the back button a pushed page calls for', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await pump(
        tester,
        const Center(child: Text('Home')),
        navigatorKey: navigator,
      );
      navigator.currentState!.push(
        UnaPageRoute<void>(builder: (_) => page(large())),
      );
      await tester.pumpAndSettle();
      expect(inBar(find.byType(UnaBackButton)), findsOneWidget);
      await scrollTo(tester, 300);
      await tester.tap(find.byType(UnaBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    });
  });

  testWidgets('the bar puts nothing between a picture and its titles: no '
      'ground of the page colour, no gradient', (tester) async {
    const picture = Color(0xff000000);
    await pump(
      tester,
      page(
        const UnaSliverAppBar.large(
          title: Text('A name long enough to wrap onto a second line'),
          subtitle: Text('A headline that also runs onto two lines here'),
          expandedHeight: 120,
          background: ColoredBox(color: picture),
        ),
      ),
    );
    final rows = tester.getRect(find.byKey(_row));
    // Beside the titles and around them, to the end of the bar: the
    // picture, wherever no glyph is.
    final title = tester.getRect(
      find.text('A name long enough to wrap onto a second line').first,
    );
    for (final y in [
      2.0,
      title.top - 20,
      title.top - 2,
      title.top + 4,
      title.bottom - 2,
      rows.top - 4,
    ]) {
      expect(
        await sampler.pixel(tester, Offset(rows.right - 2, y)),
        picture,
        reason: 'at $y',
      );
    }
  });

  group('UnaSliverAppBar', () {
    Widget plain({
      bool pinned = true,
      bool floating = false,
      UnaAppBarSurfaceBehavior? behavior,
      Widget? bottom,
      bool? centerTitle,
    }) => UnaSliverAppBar(
      title: const Text('Feed'),
      backgroundColor: _fill,
      pinned: pinned,
      floating: floating,
      surfaceBehavior: behavior,
      bottom: bottom,
      centerTitle: centerTitle,
    );

    testWidgets('builds in every layout', (tester) async {
      await expectBuildsInEveryLayout(
        tester,
        (layout) => page(plain(bottom: const SizedBox(height: 40))),
      );
    });

    testWidgets(
      'pinned, it looks and measures like a UnaAppBar and stays put',
      (
        tester,
      ) async {
        await pump(tester, page(plain()));
        final toolbar = toolbarHeight(tester);
        expect(tester.getRect(find.byKey(_row)).top, toolbar + 1);
        expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
        await scrollTo(tester, 700);
        expect(
          tester.getRect(find.text('Feed')).center.dy,
          toolbarCenter(tester),
        );
        expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
        expect(await sampler.pixel(tester, Offset(300, toolbar + 30)), _page);
      },
    );

    testWidgets('whenScrolled: bare at the top, its surface once the page '
        'moves', (tester) async {
      await pump(
        tester,
        page(plain(behavior: UnaAppBarSurfaceBehavior.whenScrolled)),
      );
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
      // The surface comes with the scroll, over its first 32 points; a
      // jump is eased: see below.
      await scrollTo(tester, 40);
      await tester.pump(const Duration(milliseconds: 300));
      expect(await sampler.pixel(tester, const Offset(300, 20)), _fill);
      await scrollTo(tester, 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
    });

    testWidgets('whenScrolled: the surface fades in and out, as a UnaAppBar '
        'does', (tester) async {
      await pump(
        tester,
        page(plain(behavior: UnaAppBarSurfaceBehavior.whenScrolled)),
      );
      const inToolbar = Offset(300, 20);
      await scrollTo(tester, 40);
      final frames = await sampler.record(tester, inToolbar, frames: 16);
      expectMonotone(frames, reason: 'appearing');
      expect(frames.first, isNot(_fill), reason: 'snapped in');
      expect(frames.last, _fill);
      // Scrolling on changes nothing more.
      await scrollTo(tester, 300);
      expect(await sampler.pixel(tester, inToolbar), _fill);
      await scrollTo(tester, 0);
      final back = await sampler.record(tester, inToolbar, frames: 16);
      expectMonotone(back, reason: 'leaving');
      expect(back.first, isNot(_page), reason: 'snapped out');
      expect(back.last, _page);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('overlapsContent: the page starts under the bar, which '
        'takes no room in the scroll view', (tester) async {
      for (final (pinned, floating) in [(true, false), (false, false)]) {
        await pump(
          tester,
          page(
            UnaSliverAppBar(
              title: const Text('Feed'),
              pinned: pinned,
              floating: floating,
              overlapsContent: true,
            ),
          ),
        );
        // The first row is at the top of the screen, behind the bar.
        expect(tester.getRect(find.byKey(_row)).top, 0);
        expect(controller.position.maxScrollExtent, 40 * 60 - 844);
        final title = tester.getRect(find.text('Feed'));
        expect(title.center.dy, toolbarCenter(tester));
        await scrollTo(tester, 30);
        expect(tester.getRect(find.byKey(_row)).top, -30);
        expect(
          tester.getRect(find.text('Feed')).center.dy,
          toolbarCenter(tester) - (pinned ? 0 : 30),
        );
        await scrollTo(tester, 700);
        expect(
          find.text('Feed').hitTestable(),
          pinned ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
        await scrollTo(tester, 0);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('overlapsContent: floating, it still comes back over the '
        'page', (tester) async {
      await pump(
        tester,
        page(
          const UnaSliverAppBar(
            title: Text('Feed'),
            pinned: false,
            floating: true,
            overlapsContent: true,
          ),
        ),
      );
      final full = toolbarHeight(tester) + 1;
      await scrollTo(tester, 600);
      expect(find.text('Feed').hitTestable(), findsNothing);
      await scrollTo(tester, 600 - full);
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        moreOrLessEquals(toolbarCenter(tester), epsilon: .5),
      );
      // And what is under it can be tapped through its gaps: the bar is
      // over the rows, not in their place.
      expect(tester.takeException(), isNull);
      await scrollTo(tester, 0);
    });

    testWidgets('on Liquid Glass a bar with no title has only its soft '
        'edge, which comes in with the scroll and is gone at rest: one the '
        'page starts under and one with a row under its toolbar too', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        for (final (overlaps, behavior, bottom) in [
          (false, null, false),
          // A picture the page starts with, under the bar, is shown as it
          // is while the page is at rest.
          (true, null, false),
          (true, UnaAppBarSurfaceBehavior.whenScrolled, false),
          (false, null, true),
        ]) {
          await pump(
            tester,
            page(
              UnaSliverAppBar(
                overlapsContent: overlaps,
                surfaceBehavior: behavior,
                bottom: bottom ? const SizedBox(height: 40) : null,
              ),
            ),
          );
          final edge = tester.widget<LiquidGlassScrollEdge>(
            find.byType(LiquidGlassScrollEdge),
          );
          final reason = '$overlaps $behavior $bottom';
          final visibility = edge.visibility!;
          expect(visibility.value, 0, reason: reason);
          // Nothing is blurred at rest.
          expect(find.byType(ScrollEdgeBlur), findsNothing, reason: reason);
          // With the scroll, point for point over its first 32, not on a
          // timer: no frame is pumped between the scroll and the reading.
          var last = 0.0;
          for (var offset = 4.0; offset <= 40; offset += 4) {
            await scrollTo(tester, offset);
            final now = visibility.value;
            expect(
              now,
              moreOrLessEquals((offset / 32).clamp(0, 1)),
              reason: '$reason at $offset',
            );
            expect(now - last, lessThanOrEqualTo(.126), reason: reason);
            last = now;
          }
          expect(visibility.value, 1, reason: reason);
          await tester.pump();
          expect(find.byType(ScrollEdgeBlur), findsOneWidget, reason: reason);
          await scrollTo(tester, 0);
          await tester.pump(const Duration(milliseconds: 400));
          expect(visibility.value, 0, reason: reason);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('on Liquid Glass a bar with no title that says always '
        'itself keeps its edge at rest, laid over the page or not; the '
        "theme's always is not asked", (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = true;
      try {
        for (final (overlaps, bottom) in [
          (false, false),
          (true, false),
          (false, true),
        ]) {
          await pump(
            tester,
            page(
              UnaSliverAppBar(
                overlapsContent: overlaps,
                surfaceBehavior: UnaAppBarSurfaceBehavior.always,
                bottom: bottom ? const SizedBox(height: 40) : null,
              ),
            ),
          );
          final reason = '$overlaps $bottom';
          final edge = tester.widget<LiquidGlassScrollEdge>(
            find.byType(LiquidGlassScrollEdge),
          );
          // All of it, at rest.
          expect(edge.visibility?.value ?? 1, 1, reason: reason);
          expect(find.byType(ScrollEdgeBlur), findsOneWidget, reason: reason);
          await tester.pumpWidget(const SizedBox.shrink());
        }
        // The theme's always is for a bar's panel.
        await pump(
          tester,
          page(const UnaSliverAppBar()),
          theme: UnaThemeData(
            appBarTheme: const UnaAppBarTheme(
              surfaceBehavior: UnaAppBarSurfaceBehavior.always,
            ),
          ),
        );
        expect(find.byType(ScrollEdgeBlur), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    });

    testWidgets('surfaceBuilder: no fill, no hairline and no blur of the '
        "bar's own; a builder with nothing to show leaves the page as it "
        "is, and what it builds is the collapsed bar's size, told how far "
        'the page has scrolled in the frame it is drawn', (tester) async {
      await pump(tester, page(plain()));
      final filledRow = tester.getRect(find.byKey(_row)).top;
      await tester.pumpWidget(const SizedBox.shrink());

      final states = <UnaAppBarSurfaceState>[];
      Widget dark({
        required UnaAppBarSurfaceBuilder builder,
        bool large = false,
      }) => sampler.wrap(
        UnaScaffold(
          backgroundColor: const Color(0xff000000),
          body: CustomScrollView(
            controller: controller,
            slivers: [
              if (large)
                UnaSliverAppBar.large(
                  title: const SizedBox(width: 10, height: 30),
                  surfaceBuilder: builder,
                )
              else
                UnaSliverAppBar(
                  title: const SizedBox.shrink(),
                  surfaceBuilder: builder,
                ),
              const SliverToBoxAdapter(
                child: SizedBox(key: _row, height: 3000),
              ),
            ],
          ),
        ),
      );

      await pump(tester, dark(builder: (context, state) => null));
      expect(tester.getRect(find.byKey(_row)).top, filledRow);
      expect(inBar(find.byType(BackdropFilter)), findsNothing);
      // At rest and scrolled, the page shows as it is, everywhere.
      final bottom = toolbarHeight(tester) + 1;
      for (final offset in [0.0, 400.0]) {
        await scrollTo(tester, offset);
        final column = await sampler.pixels(tester, [
          for (var y = 0.0; y < bottom + 40; y++) Offset(200, y),
        ]);
        expect(column, everyElement(const Color(0xff000000)));
      }
      await scrollTo(tester, 0);
      await tester.pumpWidget(const SizedBox.shrink());

      // The app's own surface: any widget, the collapsed bar's size.
      const white = ColoredBox(key: Key('surface'), color: Color(0xffffffff));
      await pump(
        tester,
        dark(
          builder: (context, state) {
            states.add(state);
            return white;
          },
        ),
      );
      expect(
        tester.getRect(find.byKey(const Key('surface'))),
        Rect.fromLTWH(0, 0, 390, bottom),
      );
      expect(states.last.size, Size(390, bottom));
      expect(states.last.scrollOffset, 0);
      expect(states.last.scrolledUnder, 0);
      expect(states.last.collapse, 1);
      expect(states.last.inlineTitle, 1);
      expect(
        await sampler.pixel(tester, const Offset(200, 10)),
        const Color(0xffffffff),
      );
      expect(
        await sampler.pixel(tester, Offset(200, bottom + 2)),
        const Color(0xff000000),
      );
      // One frame: the builder has run for where the page is now, and goes
      // on being told, far past the bar.
      controller.jumpTo(16);
      await tester.pump();
      expect(states.last.scrollOffset, 16);
      expect(states.last.scrolledUnder, .5);
      controller.jumpTo(700);
      await tester.pump();
      expect(states.last.scrollOffset, 700);
      expect(states.last.scrolledUnder, 1);
      await scrollTo(tester, 0);
      await tester.pumpWidget(const SizedBox.shrink());

      // Under a large title it is the collapsed bar's size, not the
      // expanded one's, and is told how far the bar has collapsed and how
      // much of the small title shows.
      states.clear();
      await pump(
        tester,
        dark(
          large: true,
          builder: (context, state) {
            states.add(state);
            return state.inlineTitle > 0
                ? Opacity(opacity: state.inlineTitle, child: white)
                : null;
          },
        ),
      );
      expect(states.last.collapse, 0);
      expect(states.last.inlineTitle, 0);
      expect(
        await sampler.pixel(tester, const Offset(200, 10)),
        const Color(0xff000000),
      );
      await scrollTo(tester, 400);
      expect(states.last.collapse, 1);
      await settleTitle(tester);
      expect(states.last.inlineTitle, 1);
      expect(tester.getSize(find.byKey(const Key('surface'))).height, bottom);
      expect(
        await sampler.pixel(tester, const Offset(200, 10)),
        const Color(0xffffffff),
      );
      await scrollTo(tester, 0);
    });

    testWidgets('unpinned, it scrolls away with the page and only comes '
        'back at the top', (tester) async {
      await pump(tester, page(plain(pinned: false)));
      await scrollTo(tester, 30);
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        toolbarCenter(tester) - 30,
      );
      await scrollTo(tester, 600);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
      await scrollTo(tester, 500);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
      await scrollTo(tester, 0);
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        toolbarCenter(tester),
      );
    });

    testWidgets('floating, it comes back as soon as the page turns round, '
        'point for point', (tester) async {
      await pump(tester, page(plain(pinned: false, floating: true)));
      final toolbar = toolbarHeight(tester);
      final full = toolbar + 1;
      await scrollTo(tester, 600);
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);

      await scrollTo(tester, 580);
      // Twenty points back: twenty points of bar.
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        toolbarCenter(tester) - (full - 20),
      );
      await scrollTo(tester, 600 - full);
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        toolbarCenter(tester),
      );
      // On down again and it goes out again.
      await scrollTo(tester, 600 - full + 25);
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        toolbarCenter(tester) - 25,
      );
      // The rows are where the page has them throughout.
      expect(
        tester.getRect(find.text('Row 20')).top,
        full + 20 * 60 - controller.offset,
      );
    });

    testWidgets('left half shown when the scrolling stops, a floating bar '
        'settles fully in or out', (tester) async {
      await pump(tester, page(plain(pinned: false, floating: true)));
      final toolbar = toolbarHeight(tester);
      controller.jumpTo(600);
      await tester.pump();

      // A drag back that shows most of it, then let go.
      var gesture = await tester.startGesture(const Offset(200, 400));
      await gesture.moveBy(const Offset(0, 20));
      await gesture.moveBy(Offset(0, toolbar * .4));
      await tester.pump();
      expect(
        tester.getRect(find.text('Feed')).center.dy,
        inExclusiveRange(0, toolbarCenter(tester)),
      );
      await gesture.up();
      final positions = <double>[];
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        positions.add(tester.getRect(find.text('Feed')).center.dy);
      }
      for (var i = 1; i < positions.length; i++) {
        expect(positions[i], greaterThanOrEqualTo(positions[i - 1] - .01));
      }
      expect(positions.last, toolbarCenter(tester));
      await tester.pumpAndSettle();

      // A drag on that hides most of it: it goes out.
      gesture = await tester.startGesture(const Offset(200, 400));
      await gesture.moveBy(const Offset(0, -20));
      await gesture.moveBy(Offset(0, -toolbar * .4));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(await sampler.pixel(tester, const Offset(300, 20)), _page);
    });

    testWidgets('bottom is part of the bar, under the toolbar', (tester) async {
      await pump(
        tester,
        page(plain(bottom: const SizedBox(key: _bottom, height: 40))),
      );
      final toolbar = toolbarHeight(tester);
      expect(tester.getRect(find.byKey(_bottom)).top, toolbar);
      expect(tester.getRect(find.byKey(_row)).top, toolbar + 40 + 1);
      await scrollTo(tester, 500);
      expect(tester.getRect(find.byKey(_bottom)).top, toolbar);
    });

    testWidgets('centerTitle centres the title', (tester) async {
      await pump(tester, page(plain(centerTitle: true)));
      expect(tester.getCenter(find.text('Feed')).dx, 195);
    });

    testWidgets('a glass bar blurs what scrolls under it; an opaque one '
        'builds no filter', (tester) async {
      await pump(
        tester,
        page(const UnaSliverAppBar(title: Text('Feed'))),
      );
      expect(inBar(find.byType(BackdropFilter)), findsOneWidget);
      await pump(
        tester,
        page(const UnaSliverAppBar(title: Text('Feed'))),
        theme: UnaThemeData(style: StyleTokens.crisp),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(inBar(find.byType(BackdropFilter)), findsNothing);
    });
  });
}

/// Counts how often it is painted.
class _CountingPainter extends CustomPainter {
  _CountingPainter(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}

/// The fill of a sliver bar's panel: a private widget's colour, hairline
/// and visibility.
({Color color, Color? borderColor, Animation<double>? visibility}) _fillOf(
  WidgetTester tester,
) {
  final dynamic fill = tester.widget(
    find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == '_SliverBarFill',
    ),
  );
  final (color, border, visibility) = (
    // ignore: avoid_dynamic_calls
    fill.color as Color,
    // ignore: avoid_dynamic_calls
    fill.borderColor as Color?,
    // ignore: avoid_dynamic_calls
    fill.visibility as Animation<double>?,
  );
  return (color: color, borderColor: border, visibility: visibility);
}
