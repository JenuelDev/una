import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/components/app_bar_layout.dart';
import 'package:una/src/components/bar_button_scope.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/liquid_glass/scroll_edge_blur.dart';
import 'package:una/una.dart';

import '../../frame_sampler.dart';
import '../../una_harness.dart';

// What a top bar stands on: the three kinds (a title, only buttons, a
// surface of the app's own) against the two settings (Liquid Glass, and
// whether the bar is translucent), on `UnaAppBar` and `UnaSliverAppBar`, at
// rest and scrolled.

const _page = Color(0xffffffff);
const _dark = Color(0xff000000);

/// The fill of a sliver bar's panel: a private widget's colour, hairline
/// and visibility. Null where the bar has no panel.
({Color color, Color? borderColor, Animation<double>? visibility})? _fillOf(
  WidgetTester tester,
) {
  final found = find.byWidgetPredicate(
    (widget) => '${widget.runtimeType}' == '_SliverBarFill',
  );
  if (found.evaluate().isEmpty) return null;
  final dynamic fill = tester.widget(found);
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

/// The animation a large bar's small title comes in by.
Animation<double> _inlineTitleOf(WidgetTester tester) {
  final dynamic title = tester.renderObject(
    find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == '_InlineTitle',
    ),
  );
  // A private render object's field.
  // ignore: avoid_dynamic_calls
  return title.visibility as Animation<double>;
}

void main() {
  swipeBackOverUnlaidPageTests();

  final sampler = FrameSampler();
  final controller = ScrollController();

  Future<void> pumpHome(
    WidgetTester tester,
    Widget home, {
    UnaThemeData? theme,
    EdgeInsets padding = EdgeInsets.zero,
    FormFactor formFactor = FormFactor.mobile,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = kSurfaceSizes[formFactor]!;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UnaApp(
        formFactor: formFactor,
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

  /// Runs [body] on iOS, with or without Liquid Glass and its shaders.
  Future<void> onIos(
    Future<void> Function() body, {
    bool shaders = true,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    LiquidGlass.debugHasShaderFilters = shaders;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
      LiquidGlass.debugHasShaderFilters = null;
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> scrollTo(WidgetTester tester, double offset) async {
    controller.jumpTo(offset);
    await tester.pump();
  }

  final actions = [
    UnaIconButton(
      icon: const Icon(PhosphorIconsRegular.bell),
      onPressed: () {},
    ),
  ];

  /// A white page whose content, a black slab, starts under the bar.
  Widget screen(UnaAppBar bar) => sampler.wrap(
    UnaScaffold(
      backgroundColor: _page,
      appBar: bar,
      body: ListView(
        controller: controller,
        padding: EdgeInsets.zero,
        children: const [
          ColoredBox(color: _dark, child: SizedBox(height: 3000)),
        ],
      ),
    ),
  );

  Widget sliverScreen(Widget bar) => sampler.wrap(
    UnaScaffold(
      backgroundColor: _page,
      body: CustomScrollView(
        controller: controller,
        slivers: [
          bar,
          const SliverToBoxAdapter(
            child: ColoredBox(
              color: _dark,
              child: SizedBox(key: Key('content'), height: 3000),
            ),
          ),
        ],
      ),
    ),
  );

  UnaThemeData themed({
    required bool glass,
    Brightness brightness = Brightness.light,
    bool? translucent,
  }) => UnaThemeData(
    brightness: brightness,
    liquidGlass: LiquidGlassTheme(
      mode: glass ? LiquidGlassMode.always : LiquidGlassMode.never,
    ),
    appBarTheme: UnaAppBarTheme(translucent: translucent),
  );

  /// What a panel is in each cell: its fill, blur and hairline.
  void expectPanel(
    WidgetTester tester, {
    required Color color,
    required Color? borderColor,
    required bool filtered,
    required bool glass,
    required bool translucent,
    required String reason,
  }) {
    final theme = themeOf(tester, find.byType(UnaScaffold));
    final themeFill = theme.appBarTheme.backgroundColor!;
    if (!translucent) {
      // The bar colour, opaque: not the style's bar opacity.
      expect(color, themeFill.withValues(alpha: 1), reason: reason);
      expect(filtered, isFalse, reason: reason);
    } else if (glass) {
      // Frost: a light tint of the bar colour over the blur.
      expect(
        color,
        themeFill.withValues(
          alpha: theme.brightness == Brightness.dark ? 0x4d / 255 : 0x38 / 255,
        ),
        reason: reason,
      );
      expect(filtered, isTrue, reason: reason);
    } else {
      // una's own glass: the bar colour as the style has it.
      expect(themeFill.a, lessThan(1), reason: reason);
      expect(color, themeFill, reason: reason);
      expect(filtered, isTrue, reason: reason);
    }
    // No line on Liquid Glass; una's hairline otherwise.
    expect(
      borderColor,
      glass ? isNull : theme.colorScheme.border,
      reason: reason,
    );
  }

  group('UnaAppBar', () {
    testWidgets('with or without a title, on Liquid Glass or not, '
        'translucent or not, light and dark: what the bar stands on, at '
        'rest and scrolled', (tester) async {
      await onIos(() async {
        for (final brightness in Brightness.values) {
          for (final glass in [true, false]) {
            for (final translucent in [true, false]) {
              for (final titled in [true, false]) {
                final reason =
                    '$brightness glass: $glass translucent: $translucent '
                    'titled: $titled';
                await pumpHome(
                  tester,
                  screen(
                    UnaAppBar(
                      title: titled ? const Text('Trips') : null,
                      actions: actions,
                      translucent: translucent,
                    ),
                  ),
                  theme: themed(glass: glass, brightness: brightness),
                );
                final bar = find.byType(UnaAppBar);
                Finder inBar(Type type) =>
                    find.descendant(of: bar, matching: find.byType(type));

                // Capsules of glass, or bare buttons.
                expect(
                  inBar(LiquidGlassBarGroup),
                  glass ? findsOneWidget : findsNothing,
                  reason: reason,
                );
                final softEdge = glass && translucent && !titled;
                if (softEdge) {
                  // Only the buttons, and the soft edge, clear at rest.
                  expect(inBar(AppBarPanel), findsNothing, reason: reason);
                  expect(inBar(BackdropFilter), findsNothing, reason: reason);
                  final edge = tester.widget<LiquidGlassScrollEdge>(
                    inBar(LiquidGlassScrollEdge),
                  );
                  expect(edge.visibility!.value, 0, reason: reason);
                  expect(find.byType(ScrollEdgeBlur), findsNothing);
                  // With the scroll, over its first 32 points.
                  await scrollTo(tester, 8);
                  await scrollTo(tester, 16);
                  expect(edge.visibility!.value, moreOrLessEquals(.5));
                  controller.jumpTo(200);
                  await settle(tester);
                  expect(edge.visibility!.value, 1, reason: reason);
                  expect(find.byType(ScrollEdgeBlur), findsOneWidget);
                } else {
                  expect(
                    inBar(LiquidGlassScrollEdge),
                    findsNothing,
                    reason: reason,
                  );
                  final panel = tester.widget<AppBarPanel>(inBar(AppBarPanel));
                  // There from the start, and scrolled.
                  expect(panel.visibility, isNull, reason: reason);
                  expectPanel(
                    tester,
                    color: panel.spec.color,
                    borderColor: panel.spec.borderColor,
                    filtered: inBar(BackdropFilter).evaluate().isNotEmpty,
                    glass: glass,
                    translucent: translucent,
                    reason: reason,
                  );
                  // A panel has a straight edge: it is the bar's box.
                  expect(
                    tester.getRect(inBar(AppBarPanel)),
                    tester.getRect(bar),
                    reason: reason,
                  );
                  if (!translucent) {
                    // Nothing of the black page under it shows through.
                    final height = tester.getSize(bar).height;
                    final expected = panel.spec.color;
                    for (final offset in [0.0, 200.0]) {
                      await scrollTo(tester, offset);
                      expect(
                        await sampler.pixel(tester, Offset(200, height / 4)),
                        expected,
                        reason: '$reason at $offset',
                      );
                    }
                  }
                }
                controller.jumpTo(0);
                await tester.pumpWidget(const SizedBox.shrink());
              }
            }
          }
        }
      });
    });

    testWidgets('with no word from the bar or its theme, glass is '
        "translucent and una's own bar is where the style's bar colour is; "
        "the theme's word is under the bar's", (tester) async {
      Future<AppBarSurfaceSpec> specOf({
        required bool glass,
        bool? theme,
        bool? own,
        StyleTokens? style,
      }) async {
        await pumpHome(
          tester,
          screen(UnaAppBar(title: const Text('Trips'), translucent: own)),
          theme: UnaThemeData(
            style: style,
            liquidGlass: LiquidGlassTheme(
              mode: glass ? LiquidGlassMode.always : LiquidGlassMode.never,
            ),
            appBarTheme: UnaAppBarTheme(translucent: theme),
          ),
        );
        final spec = tester.widget<AppBarPanel>(find.byType(AppBarPanel)).spec;
        await tester.pumpWidget(const SizedBox.shrink());
        return spec;
      }

      await onIos(() async {
        // Glass: frosted unless told otherwise.
        expect((await specOf(glass: true)).blur, 20);
        expect((await specOf(glass: true, theme: false)).isOpaque, isTrue);
        expect(
          (await specOf(glass: true, theme: false, own: true)).blur,
          20,
        );
        expect((await specOf(glass: true, own: false)).isOpaque, isTrue);
        // The default style's bar is glass of una's own; Crisp's is not.
        final fluid = await specOf(glass: false);
        expect(fluid.color.a, lessThan(1));
        expect(fluid.blur, greaterThan(0));
        final crisp = await specOf(glass: false, style: StyleTokens.crisp);
        expect(crisp.isOpaque, isTrue);
        expect(crisp.blur, 0);
        expect((await specOf(glass: false, theme: false)).isOpaque, isTrue);
        expect(
          (await specOf(glass: false, theme: true, own: false)).isOpaque,
          isTrue,
        );
        // Asked to be translucent in a style whose bar is opaque, it is
        // given a glass: most of its colour, over a blur.
        final asked = await specOf(
          glass: false,
          own: true,
          style: StyleTokens.crisp,
        );
        expect(asked.color.a, moreOrLessEquals(.8));
        expect(asked.blur, greaterThan(0));
        expect(asked.borderColor, isNotNull);
      });
    });

    testWidgets('surfaceBehavior: a panel that shows once the page has '
        "scrolled is bare at rest, on glass too, and the theme's answer is "
        "a panel's; a bar's panel is in the way of the page under it", (
      tester,
    ) async {
      await onIos(() async {
        for (final glass in [true, false]) {
          for (final fromTheme in [true, false]) {
            await pumpHome(
              tester,
              screen(
                UnaAppBar(
                  title: const Text('Trips'),
                  surfaceBehavior: fromTheme
                      ? null
                      : UnaAppBarSurfaceBehavior.whenScrolled,
                ),
              ),
              theme: UnaThemeData(
                liquidGlass: LiquidGlassTheme(
                  mode: glass ? LiquidGlassMode.always : LiquidGlassMode.never,
                ),
                appBarTheme: UnaAppBarTheme(
                  surfaceBehavior: fromTheme
                      ? UnaAppBarSurfaceBehavior.whenScrolled
                      : null,
                ),
              ),
            );
            final panel = tester.widget<AppBarPanel>(find.byType(AppBarPanel));
            expect(panel.visibility!.value, 0);
            // Bare: the black page, as it is.
            expect(await sampler.pixel(tester, const Offset(200, 30)), _dark);
            // And not in the way of it.
            final fill = tester.renderObject<RenderBox>(
              find.descendant(
                of: find.byType(AppBarPanel),
                matching: find.byWidgetPredicate(
                  (widget) => '${widget.runtimeType}' == '_FadingFill',
                ),
              ),
            );
            bool hit() {
              final result = BoxHitTestResult();
              return fill.hitTest(result, position: const Offset(10, 10));
            }

            expect(hit(), isFalse);
            await scrollTo(tester, 8);
            expect(panel.visibility!.value, moreOrLessEquals(.25));
            controller.jumpTo(200);
            await settle(tester);
            expect(panel.visibility!.value, 1);
            expect(
              await sampler.pixel(tester, const Offset(200, 30)),
              isNot(_dark),
            );
            expect(hit(), isTrue);
            controller.jumpTo(0);
            await tester.pumpWidget(const SizedBox.shrink());
          }
        }
      });
    });

    testWidgets('a Liquid Glass bar with no title has no edge at rest '
        'whatever its theme says, with a row under its buttons too; the '
        'edge is as tall as the bar and reaches below it', (tester) async {
      await onIos(() async {
        for (final bottom in [false, true]) {
          await pumpHome(
            tester,
            screen(
              UnaAppBar(
                actions: actions,
                bottom: bottom
                    ? const SizedBox(key: Key('row'), height: 48)
                    : null,
              ),
            ),
            // The theme's answer (always) is for a panel.
            theme: UnaThemeData(
              appBarTheme: const UnaAppBarTheme(
                surfaceBehavior: UnaAppBarSurfaceBehavior.always,
              ),
            ),
          );
          final edge = tester.widget<LiquidGlassScrollEdge>(
            find.byType(LiquidGlassScrollEdge),
          );
          final visibility = edge.visibility!;
          expect(visibility.value, 0);
          expect(find.byType(ScrollEdgeBlur), findsNothing);
          controller.jumpTo(120);
          await settle(tester);
          expect(visibility.value, 1);
          final box = tester.getRect(find.byType(UnaAppBar));
          expect(tester.getRect(find.byType(LiquidGlassScrollEdge)), box);
          final blur = tester.getRect(find.byType(ScrollEdgeBlur));
          expect(blur.top, box.top);
          expect(blur.bottom, box.bottom + 20);
          controller.jumpTo(0);
          await tester.pumpWidget(const SizedBox.shrink());
        }
        // Unless the bar says always itself.
        await pumpHome(
          tester,
          screen(
            UnaAppBar(
              actions: actions,
              surfaceBehavior: UnaAppBarSurfaceBehavior.always,
            ),
          ),
        );
        final edge = tester.widget<LiquidGlassScrollEdge>(
          find.byType(LiquidGlassScrollEdge),
        );
        expect(edge.visibility?.value ?? 1, 1);
        expect(find.byType(ScrollEdgeBlur), findsOneWidget);
      });
    });

    testWidgets('a bar of Liquid Glass keeps a small gap under its '
        'capsules, which heightOf counts', (tester) async {
      await onIos(() async {
        late double asked;
        await pumpHome(
          tester,
          // Asked above the scaffold, whose body is told of the bar.
          Builder(
            builder: (context) {
              asked = UnaAppBar.heightOf(context);
              return UnaScaffold(
                appBar: UnaAppBar(title: const Text('Trips'), actions: actions),
                body: const SizedBox.expand(),
              );
            },
          ),
          padding: const EdgeInsets.only(top: 59),
        );
        final theme = themeOf(tester, find.byType(UnaScaffold));
        final gap = theme.layoutTheme.gap(GapSize.sm);
        final bar = tester.getRect(find.byType(UnaAppBar));
        expect(bar.height, 59 + theme.appBarTheme.height! + gap + 1);
        expect(asked, bar.height);
        final capsule = tester.getRect(find.byType(LiquidGlassBarGroup));
        expect(bar.bottom - capsule.bottom, greaterThanOrEqualTo(gap));
      });
    });
  });

  group('UnaAppBar.surfaceBuilder', () {
    testWidgets("replaces the bar's own surface on every material: the "
        "app's widget behind the title and the buttons, filling the bar, "
        'taking no touches, told the bar and the scroll; nothing where it '
        'builds nothing', (tester) async {
      await onIos(() async {
        for (final glass in [true, false]) {
          final states = <UnaAppBarSurfaceState>[];
          var taps = 0;
          Widget home(UnaAppBarSurfaceBuilder builder) => sampler.wrap(
            UnaScaffold(
              backgroundColor: _page,
              appBar: UnaAppBar(
                title: const Text('Trips'),
                actions: actions,
                // Neither says anything about a surface of the app's own.
                translucent: false,
                surfaceBehavior: UnaAppBarSurfaceBehavior.whenScrolled,
                surfaceBuilder: builder,
              ),
              body: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: ListView(
                  controller: controller,
                  padding: EdgeInsets.zero,
                  children: const [
                    ColoredBox(color: _dark, child: SizedBox(height: 3000)),
                  ],
                ),
              ),
            ),
          );

          await pumpHome(
            tester,
            home((context, state) {
              states.add(state);
              return const ColoredBox(
                key: Key('surface'),
                color: Color(0xff00ff00),
              );
            }),
            theme: themed(glass: glass),
            padding: const EdgeInsets.only(top: 40),
          );
          final bar = find.byType(UnaAppBar);
          final box = tester.getRect(bar);
          expect(find.byType(AppBarPanel), findsNothing);
          expect(find.byType(LiquidGlassScrollEdge), findsNothing);
          expect(
            find.descendant(of: bar, matching: find.byType(BackdropFilter)),
            findsNothing,
          );
          expect(
            find.byType(LiquidGlassBarGroup),
            glass ? findsOneWidget : findsNothing,
          );
          expect(tester.getRect(find.byKey(const Key('surface'))), box);
          expect(states.last.size, box.size);
          expect(states.last.topInset, 40);
          expect(states.last.scrollOffset, 0);
          expect(states.last.collapse, 1);
          expect(states.last.inlineTitle, 1);
          // The title is on it.
          expect(
            tester.getRect(find.text('Trips')).top,
            greaterThanOrEqualTo(40),
          );
          expect(
            await sampler.pixel(tester, const Offset(200, 10)),
            const Color(0xff00ff00),
          );
          // A touch on the bar's empty part goes to the page under it.
          await tester.tapAt(Offset(200, box.bottom - 4));
          expect(taps, 1);
          // In the frame the page moves.
          await scrollTo(tester, 16);
          expect(states.last.scrollOffset, 16);
          expect(states.last.scrolledUnder, .5);
          await scrollTo(tester, 640);
          expect(states.last.scrollOffset, 640);
          expect(states.last.scrolledUnder, 1);
          controller.jumpTo(0);
          await tester.pumpWidget(const SizedBox.shrink());

          // Nothing: the page as it is, at rest and scrolled.
          await pumpHome(
            tester,
            home((context, state) => null),
            theme: themed(glass: glass),
          );
          for (final offset in [0.0, 200.0]) {
            await scrollTo(tester, offset);
            await settle(tester);
            expect(
              await sampler.pixel(tester, const Offset(200, 4)),
              _dark,
              reason: 'glass: $glass at $offset',
            );
          }
          controller.jumpTo(0);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    });

    testWidgets("reaches down under a scaffold's banner", (tester) async {
      Size? size;
      await pumpHome(
        tester,
        UnaScaffold(
          appBar: UnaAppBar(
            title: const Text('Trips'),
            surfaceBuilder: (context, state) {
              size = state.size;
              return const SizedBox.expand(key: Key('surface'));
            },
          ),
          banner: const SizedBox(key: Key('banner'), height: 40),
          body: const SizedBox.expand(),
        ),
      );
      final bar = tester.getRect(find.byType(UnaAppBar));
      final banner = tester.getRect(find.byKey(const Key('banner')));
      expect(banner.top, bar.bottom);
      expect(
        tester.getRect(find.byKey(const Key('surface'))).bottom,
        banner.bottom,
      );
      expect(size!.height, banner.bottom);
    });
  });

  group('UnaSliverAppBar', () {
    testWidgets('with or without a title, on Liquid Glass or not, '
        'translucent or not: what the plain bar stands on, as a UnaAppBar', (
      tester,
    ) async {
      await onIos(() async {
        for (final glass in [true, false]) {
          for (final translucent in [true, false]) {
            for (final titled in [true, false]) {
              final reason =
                  'glass: $glass translucent: $translucent titled: $titled';
              await pumpHome(
                tester,
                sliverScreen(
                  UnaSliverAppBar(
                    title: titled ? const Text('Trips') : null,
                    actions: actions,
                    translucent: translucent,
                  ),
                ),
                theme: themed(glass: glass),
              );
              final bar = find.byType(UnaSliverAppBar);
              Finder inBar(Type type) =>
                  find.descendant(of: bar, matching: find.byType(type));
              expect(
                inBar(LiquidGlassBarGroup),
                glass ? findsOneWidget : findsNothing,
                reason: reason,
              );
              final fill = _fillOf(tester);
              if (glass && translucent && !titled) {
                expect(fill, isNull, reason: reason);
                expect(inBar(BackdropFilter), findsNothing, reason: reason);
                final edge = tester.widget<LiquidGlassScrollEdge>(
                  inBar(LiquidGlassScrollEdge),
                );
                expect(edge.visibility!.value, 0, reason: reason);
                await scrollTo(tester, 8);
                await scrollTo(tester, 16);
                expect(edge.visibility!.value, moreOrLessEquals(.5));
                await scrollTo(tester, 200);
                await settle(tester);
                expect(edge.visibility!.value, 1, reason: reason);
              } else {
                expect(
                  inBar(LiquidGlassScrollEdge),
                  findsNothing,
                  reason: reason,
                );
                // una's own bar with no title is only its buttons until
                // the page scrolls under it; every other panel is there
                // from the start.
                final bare = !glass && !titled;
                expect(
                  BarButtonScope.maybeOf(
                    tester.element(inBar(UnaIconButton)),
                  )!.variant,
                  bare ? UnaButtonVariant.outline : UnaButtonVariant.ghost,
                  reason: reason,
                );
                if (bare) {
                  final shown = fill!.visibility!;
                  expect(shown.value, 0, reason: reason);
                  // The page, not a header, behind the buttons.
                  expect(
                    await sampler.pixel(tester, const Offset(200, 12)),
                    _page,
                    reason: reason,
                  );
                  await scrollTo(tester, 8);
                  await scrollTo(tester, 16);
                  expect(shown.value, moreOrLessEquals(.5), reason: reason);
                  await scrollTo(tester, 200);
                  await settle(tester);
                  expect(shown.value, 1, reason: reason);
                  if (!translucent) {
                    expect(
                      await sampler.pixel(tester, const Offset(200, 12)),
                      fill.color,
                      reason: reason,
                    );
                  }
                  // Discs still, on the bar's surface.
                  expect(
                    BarButtonScope.maybeOf(
                      tester.element(inBar(UnaIconButton)),
                    )!.variant,
                    UnaButtonVariant.outline,
                    reason: reason,
                  );
                  await scrollTo(tester, 0);
                  await settle(tester);
                  expect(shown.value, 0, reason: reason);
                } else {
                  expect(fill!.visibility, isNull, reason: reason);
                }
                expectPanel(
                  tester,
                  color: fill.color,
                  borderColor: fill.borderColor,
                  filtered: inBar(bare ? FadingBackdrop : BackdropFilter)
                      .evaluate()
                      .isNotEmpty,
                  glass: glass,
                  translucent: translucent,
                  reason: reason,
                );
                if (!translucent && !bare) {
                  for (final offset in [0.0, 200.0]) {
                    await scrollTo(tester, offset);
                    expect(
                      await sampler.pixel(tester, const Offset(200, 12)),
                      fill.color,
                      reason: '$reason at $offset',
                    );
                  }
                }
              }
              controller.jumpTo(0);
              await tester.pumpWidget(const SizedBox.shrink());
            }
          }
        }
      });
    });

    testWidgets("una's own bar with no title that says always keeps its "
        'surface at rest, with bare buttons on it; the theme is not asked, '
        'and a title is all it takes to be a header again', (tester) async {
      for (final translucent in [true, false]) {
        await pumpHome(
          tester,
          sliverScreen(
            UnaSliverAppBar(
              actions: actions,
              translucent: translucent,
              surfaceBehavior: UnaAppBarSurfaceBehavior.always,
            ),
          ),
        );
        expect(_fillOf(tester)!.visibility, isNull);
        expect(
          BarButtonScope.maybeOf(
            tester.element(
              find.descendant(
                of: find.byType(UnaSliverAppBar),
                matching: find.byType(UnaIconButton),
              ),
            ),
          )!.variant,
          UnaButtonVariant.ghost,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
      // A theme that says always does not put the header back…
      const always = UnaAppBarTheme(
        surfaceBehavior: UnaAppBarSurfaceBehavior.always,
      );
      await pumpHome(
        tester,
        sliverScreen(UnaSliverAppBar(actions: actions)),
        theme: UnaThemeData(appBarTheme: always),
      );
      expect(_fillOf(tester)!.visibility!.value, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      // …and a bar with something in the middle is a bar with a title.
      await pumpHome(
        tester,
        sliverScreen(
          UnaSliverAppBar(middle: const Text('Search'), actions: actions),
        ),
      );
      expect(_fillOf(tester)!.visibility, isNull);
    });

    testWidgets('large: bare until the title is in the toolbar, then its '
        "surface, in and out on the small title's own animation, on every "
        'material; only an opaque bar of Liquid Glass with no picture is '
        'filled from the start', (tester) async {
      const picture = Color(0xff00ff00);
      await onIos(() async {
        for (final glass in [true, false]) {
          for (final translucent in [true, false]) {
            for (final withPicture in [true, false]) {
              final reason =
                  'glass: $glass translucent: $translucent '
                  'picture: $withPicture';
              await pumpHome(
                tester,
                sliverScreen(
                  UnaSliverAppBar.large(
                    title: const Text('Trips'),
                    actions: actions,
                    translucent: translucent,
                    background: withPicture
                        ? const ColoredBox(color: picture)
                        : null,
                    expandedHeight: 200,
                  ),
                ),
                theme: themed(glass: glass),
              );
              final bar = find.byType(UnaSliverAppBar);
              Finder inBar(Type type) =>
                  find.descendant(of: bar, matching: find.byType(type));
              expect(
                inBar(LiquidGlassBarGroup),
                glass ? findsOneWidget : findsNothing,
                reason: reason,
              );
              // Never the soft edge: a large bar has a title.
              expect(
                inBar(LiquidGlassScrollEdge),
                findsNothing,
                reason: reason,
              );
              final fill = _fillOf(tester)!;
              final filtered =
                  inBar(BackdropFilter).evaluate().isNotEmpty ||
                  inBar(FadingBackdrop).evaluate().isNotEmpty;
              expectPanel(
                tester,
                color: fill.color,
                borderColor: fill.borderColor,
                filtered: filtered,
                glass: glass,
                translucent: translucent,
                reason: reason,
              );
              final small = _inlineTitleOf(tester);
              const inToolbar = Offset(200, 12);
              final atRest = await sampler.pixel(tester, inToolbar);
              if (glass && !translucent && !withPicture) {
                // Opaque from the start, the large title on the fill.
                expect(fill.visibility, isNull, reason: reason);
                expect(atRest, fill.color, reason: reason);
                final title = tester.getRect(find.text('Trips').first);
                expect(
                  await sampler.pixel(tester, Offset(380, title.center.dy)),
                  fill.color,
                  reason: reason,
                );
              } else {
                // The bar's surface is the small title's: one animation.
                expect(
                  identical(fill.visibility, small),
                  isTrue,
                  reason: reason,
                );
                expect(small.value, 0, reason: reason);
                // Bare: the picture, or the page, as it is.
                expect(atRest, withPicture ? picture : _page, reason: reason);
                // Most of the way, and no surface yet: not with the
                // scroll.
                await scrollTo(tester, 150);
                expect(small.value, 0, reason: reason);
                expect(
                  await sampler.pixel(tester, inToolbar),
                  withPicture ? picture : _page,
                  reason: reason,
                );
              }
              await scrollTo(tester, 600);
              await settle(tester);
              expect(small.value, 1, reason: reason);
              final collapsed = await sampler.pixel(tester, inToolbar);
              if (!translucent) {
                expect(collapsed, fill.color, reason: reason);
              } else {
                // The black page, through the frost.
                expect(collapsed, isNot(_dark), reason: reason);
                expect(collapsed, isNot(picture), reason: reason);
              }
              // And bare again at the top.
              await scrollTo(tester, 0);
              await settle(tester);
              expect(small.value, 0, reason: reason);
              expect(
                await sampler.pixel(tester, inToolbar),
                atRest,
                reason: reason,
              );
              await tester.pumpWidget(const SizedBox.shrink());
            }
          }
        }
      });
    });

    testWidgets("largeTitleStyle styles the large title over the theme's; "
        "the small one keeps the bar's", (tester) async {
      const white = Color(0xffffffff);
      await pumpHome(
        tester,
        sliverScreen(
          const UnaSliverAppBar.large(
            title: Text('Trips'),
            subtitle: Text('8 coming up', style: TextStyle(color: white)),
            largeTitleStyle: TextStyle(color: white),
            background: ColoredBox(color: Color(0xff204020)),
          ),
        ),
      );
      final theme = themeOf(tester, find.byType(UnaScaffold));
      TextStyle styleOf(Finder text) =>
          DefaultTextStyle.of(tester.element(text)).style;
      final large = styleOf(find.text('Trips').first);
      expect(large.color, white);
      // Everything else of the theme's large title.
      expect(large.fontSize, theme.appBarTheme.largeTitleStyle!.fontSize);
      expect(large.fontWeight, theme.appBarTheme.largeTitleStyle!.fontWeight);
      final small = styleOf(find.text('Trips').last);
      expect(small.color, theme.appBarTheme.foregroundColor);
      expect(small.fontSize, theme.appBarTheme.titleStyle!.fontSize);
      expect(
        tester.widget<Text>(find.text('8 coming up')).style!.color,
        white,
      );
    });

    testWidgets('a picture under a large title stretches when the page is '
        'pulled down past its top, on every material', (tester) async {
      await onIos(() async {
        for (final glass in [true, false]) {
          await pumpHome(
            tester,
            sampler.wrap(
              UnaScaffold(
                backgroundColor: _page,
                body: CustomScrollView(
                  controller: controller,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: const [
                    UnaSliverAppBar.large(
                      title: Text('Trips'),
                      expandedHeight: 200,
                      background: ColoredBox(
                        key: Key('picture'),
                        color: Color(0xff00ff00),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(key: Key('content'), height: 3000),
                    ),
                  ],
                ),
              ),
            ),
            theme: themed(glass: glass),
          );
          final content = find.byKey(const Key('content'));
          final picture = find.byKey(const Key('picture'));
          Rect painted() {
            final box = tester.renderObject<RenderBox>(picture);
            return MatrixUtils.transformRect(
              box.getTransformTo(null),
              Offset.zero & box.size,
            );
          }

          final rest = painted();
          expect(rest.top, 0);
          // The bar's hairline point is between them.
          expect(rest.bottom, tester.getRect(content).top - 1);
          controller.jumpTo(-80);
          await tester.pump();
          // It still starts at the top of the screen and reaches the
          // page, which is 80 further down: no gap above or below it.
          final pulled = painted();
          expect(pulled.top, 0, reason: 'glass: $glass');
          expect(tester.getRect(content).top, rest.bottom + 1 + 80);
          expect(pulled.bottom, moreOrLessEquals(rest.bottom + 80));
          // Grown, not moved: wider than the screen too, about its
          // middle.
          expect(pulled.width, greaterThan(rest.width));
          expect(pulled.center.dx, moreOrLessEquals(rest.center.dx));
          expect(
            await sampler.pixel(tester, Offset(200, rest.bottom + 70)),
            const Color(0xff00ff00),
          );
          controller.jumpTo(0);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    });
  });

  group('UnaAppBar.usesLiquidGlass, and what a bar is where there are no '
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
          theme: UnaThemeData(liquidGlass: glass),
          home: UnaScaffold(
            appBar: UnaAppBar(
              title: const Text('Bar'),
              actions: actions,
              liquidGlass: bar,
            ),
            body: Builder(
              builder: (context) {
                answer = UnaAppBar.usesLiquidGlass(context, liquidGlass: bar);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      // What it says is what the bar is: its buttons on glass, or not.
      expect(find.byType(LiquidGlassBarGroup).evaluate().isNotEmpty, answer);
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
      await onIos(shaders: false, () async {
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
      });
    });

    testWidgets("a solid bar is una's own, opaque, with its hairline, "
        'whatever it is told about being translucent', (tester) async {
      await onIos(shaders: false, () async {
        for (final translucent in [null, true, false]) {
          await pumpHome(
            tester,
            screen(
              UnaAppBar(
                title: const Text('Trips'),
                actions: actions,
                translucent: translucent,
              ),
            ),
          );
          final theme = themeOf(tester, find.byType(UnaScaffold));
          final spec = tester
              .widget<AppBarPanel>(find.byType(AppBarPanel))
              .spec;
          expect(spec.isOpaque, isTrue, reason: '$translucent');
          expect(spec.blur, 0);
          expect(spec.borderColor, theme.colorScheme.border);
          expect(find.byType(LiquidGlassBarGroup), findsNothing);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    });
  });
}

// A page opened under another has never been laid out when the page over
// it is swiped away, and a Liquid Glass bar's toolbar is a `Hero`: a hero
// with no box fails the flight's own assertion.
void swipeBackOverUnlaidPageTests() {
  testWidgets('a Liquid Glass bar in a page that was opened under another '
      'has no hero until it is laid out: swiping the page over it away '
      'throws nothing, with a title, without one and with a builder', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    LiquidGlass.debugHasShaderFilters = true;
    try {
      for (final kind in ['titled', 'untitled', 'custom', 'opaque', 'sliver']) {
        Widget page(String name) => kind == 'sliver'
            ? UnaScaffold(
                body: CustomScrollView(
                  slivers: [
                    UnaSliverAppBar(title: Text(name)),
                    const SliverToBoxAdapter(child: SizedBox(height: 2000)),
                  ],
                ),
              )
            : UnaScaffold(
                appBar: UnaAppBar(
                  title: kind == 'untitled' ? null : Text(name),
                  translucent: kind == 'opaque' ? false : null,
                  surfaceBuilder: kind == 'custom'
                      ? (context, state) => null
                      : null,
                  actions: [
                    UnaIconButton(
                      icon: const Icon(PhosphorIconsRegular.bell),
                      onPressed: () {},
                    ),
                  ],
                ),
                body: const SizedBox.expand(),
              );
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = kSurfaceSizes[FormFactor.mobile]!;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          UnaApp(
            key: ValueKey(kind),
            formFactor: FormFactor.mobile,
            initialRoute: '/list/detail',
            routes: {
              '/': (context) => page('Home'),
              '/list': (context) => page('List'),
              '/list/detail': (context) => page('Detail'),
            },
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        final gesture = await tester.startGesture(const Offset(4, 400));
        for (var i = 0; i < 20; i++) {
          await gesture.moveBy(const Offset(15, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(tester.takeException(), isNull, reason: kind);
        expect(find.text('Detail'), findsNothing, reason: kind);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
      LiquidGlass.debugHasShaderFilters = null;
    }
  });
}
