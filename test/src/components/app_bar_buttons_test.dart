import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:una/src/components/bar_button_scope.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart'
    show LiquidGlassBarGroup;
import 'package:una/una.dart';

import '../../una_harness.dart';

/// A bar gives the buttons in it that name no variant the look for what it
/// is drawn on, and lines up the glyph of a bare one at either end with its
/// margin.
void main() {
  /// The variant the icon button found by [finder] was resolved to.
  UnaButtonVariant? variantOf(WidgetTester tester, Finder finder) => tester
      .widget<UnaButton>(
        find.descendant(of: finder, matching: find.byType(UnaButton)).first,
      )
      .variant;

  Future<void> onPlatform(
    TargetPlatform platform,
    Future<void> Function() body, {
    bool shaderFilters = true,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    LiquidGlass.debugHasShaderFilters = shaderFilters;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
      LiquidGlass.debugHasShaderFilters = null;
    }
  }

  const iconKey = Key('icon');
  const explicitKey = Key('explicit');
  Widget bar({EdgeInsetsGeometry? padding, List<Widget>? actions}) => Column(
    children: [
      UnaAppBar(
        padding: padding,
        title: const Text('Title'),
        actions:
            actions ??
            [
              UnaIconButton(
                key: explicitKey,
                variant: UnaButtonVariant.outline,
                icon: const SizedBox.square(dimension: 16),
                onPressed: () {},
              ),
              UnaIconButton(
                key: iconKey,
                icon: const SizedBox.square(dimension: 16),
                onPressed: () {},
              ),
            ],
      ),
    ],
  );

  testWidgets('outside a bar a button with no variant is primary', (
    tester,
  ) async {
    await pumpUna(
      tester,
      UnaIconButton(
        key: iconKey,
        icon: const SizedBox.square(dimension: 16),
        onPressed: () {},
      ),
    );
    expect(variantOf(tester, find.byKey(iconKey)), UnaButtonVariant.primary);
  });

  testWidgets('on its own surface a bar gives its buttons the ghost', (
    tester,
  ) async {
    await pumpUna(tester, bar(), formFactor: FormFactor.mobile);
    expect(variantOf(tester, find.byKey(iconKey)), UnaButtonVariant.ghost);
    // A variant the caller names is kept.
    expect(
      variantOf(tester, find.byKey(explicitKey)),
      UnaButtonVariant.outline,
    );
  });

  testWidgets('over a picture the buttons are outline discs', (tester) async {
    await pumpUna(
      tester,
      SizedBox(
        height: 400,
        child: CustomScrollView(
          slivers: [
            UnaSliverAppBar.large(
              title: const Text('Title'),
              expandedHeight: 120,
              background: const ColoredBox(color: Color(0xFF336699)),
              leading: const UnaBackButton(),
              actions: [
                UnaIconButton(
                  key: iconKey,
                  icon: const SizedBox.square(dimension: 16),
                  onPressed: () {},
                ),
              ],
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 800)),
          ],
        ),
      ),
      formFactor: FormFactor.mobile,
    );
    expect(variantOf(tester, find.byKey(iconKey)), UnaButtonVariant.outline);
    // The bar's own back button too.
    expect(
      variantOf(tester, find.byType(UnaBackButton)),
      UnaButtonVariant.outline,
    );
  });

  testWidgets('the discs are solid: over a picture and on a bar with no '
      'title the outline fill is opaque in every state, in every style, '
      'light and dark, and hover still shows; a button of another variant '
      'is left alone', (tester) async {
    for (final style in StyleTokens.all) {
      for (final brightness in Brightness.values) {
        for (final large in [true, false]) {
          final reason = '${style.name} $brightness large: $large';
          final theme = UnaThemeData(style: style, brightness: brightness);
          await pumpUna(
            tester,
            SizedBox(
              height: 400,
              child: CustomScrollView(
                slivers: [
                  if (large)
                    UnaSliverAppBar.large(
                      title: const Text('Title'),
                      background: const ColoredBox(color: Color(0xFF336699)),
                      actions: [
                        UnaIconButton(
                          key: iconKey,
                          icon: const SizedBox.square(dimension: 16),
                          onPressed: () {},
                        ),
                      ],
                    )
                  else
                    UnaSliverAppBar(
                      actions: [
                        UnaIconButton(
                          key: iconKey,
                          icon: const SizedBox.square(dimension: 16),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 800)),
                ],
              ),
            ),
            theme: theme,
            darkTheme: theme,
            formFactor: FormFactor.mobile,
          );
          final element = tester.element(find.byKey(iconKey));
          expect(
            variantOf(tester, find.byKey(iconKey)),
            UnaButtonVariant.outline,
            reason: reason,
          );
          final outline = UnaTheme.of(element).outlineButtonTheme;
          final disc = BarButtonScope.styleOf(
            element,
            null,
            variant: UnaButtonVariant.outline,
          )!;
          expect(disc.backgroundColor!.a, 1, reason: reason);
          if (outline.hoverBackgroundColor != null) {
            expect(disc.hoverBackgroundColor!.a, 1, reason: reason);
            expect(
              disc.hoverBackgroundColor,
              isNot(disc.backgroundColor),
              reason: reason,
            );
          }
          if (outline.pressedBackgroundColor != null) {
            expect(disc.pressedBackgroundColor!.a, 1, reason: reason);
          }
          // What is painted is that fill.
          final fill = UnaButton.variantTheme(
            UnaTheme.of(element),
            UnaButtonVariant.outline,
          ).merge(disc).backgroundColor;
          expect(fill, disc.backgroundColor, reason: reason);
          // Not a ghost or primary button's.
          for (final other in [
            UnaButtonVariant.ghost,
            UnaButtonVariant.primary,
          ]) {
            expect(
              BarButtonScope.styleOf(
                element,
                null,
                variant: other,
              )?.backgroundColor,
              isNull,
              reason: reason,
            );
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    }
  });

  testWidgets('on Liquid Glass the buttons are round, on an unclipped '
      'capsule', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      await pumpUna(tester, bar(), formFactor: FormFactor.mobile);
      expect(variantOf(tester, find.byKey(iconKey)), UnaButtonVariant.ghost);
      final capsule = find.byType(LiquidGlassBarGroup);
      expect(capsule, findsOneWidget);
      // A badge hangs over the capsule's edge instead of being cut off.
      final glass = tester.widget<lg.GlassContainer>(
        find.descendant(of: capsule, matching: find.byType(lg.GlassContainer)),
      );
      expect(glass.clipBehavior, Clip.none);
      // So every button on it is round, to keep its fills inside the ends.
      final theme = UnaTheme.of(tester.element(capsule));
      for (final key in [iconKey, explicitKey]) {
        final button = tester.widget<UnaButton>(
          find.descendant(
            of: find.byKey(key),
            matching: find.byType(UnaButton),
          ),
        );
        expect(
          button.style?.decoration?.border?.borderRadius,
          theme.radii.full,
          reason: '$key',
        );
      }
    });
  });

  testWidgets('a solid web bar gives its buttons the ghost, no capsule', (
    tester,
  ) async {
    await onPlatform(TargetPlatform.iOS, shaderFilters: false, () async {
      await pumpUna(tester, bar(), formFactor: FormFactor.mobile);
      expect(find.byType(LiquidGlassBarGroup), findsNothing);
      expect(variantOf(tester, find.byKey(iconKey)), UnaButtonVariant.ghost);
    });
  });

  testWidgets("a menu opened from a bar's button keeps its own buttons", (
    tester,
  ) async {
    final controller = UnaPopoverController();
    addTearDown(controller.dispose);
    const inMenu = Key('inMenu');
    await pumpUna(
      tester,
      bar(
        actions: [
          UnaPopover(
            controller: controller,
            builder: (context) => UnaIconButton(
              key: inMenu,
              icon: const SizedBox.square(dimension: 16),
              onPressed: () {},
            ),
            child: UnaIconButton(
              key: iconKey,
              icon: const SizedBox.square(dimension: 16),
              onPressed: controller.toggle,
            ),
          ),
        ],
      ),
      formFactor: FormFactor.mobile,
    );
    controller.open();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(variantOf(tester, find.byKey(iconKey)), UnaButtonVariant.ghost);
    expect(variantOf(tester, find.byKey(inMenu)), UnaButtonVariant.primary);
  });

  group('the glyph of a bare button at an end', () {
    const margin = 16.0;
    const padding = EdgeInsets.symmetric(horizontal: margin);

    /// How far the glyph sits inside a regular icon button.
    double inset(WidgetTester tester) {
      final style = UnaTheme.of(tester.element(find.byType(UnaAppBar))).style;
      return (style.iconButtonSize - style.iconButtonIconSize) / 2;
    }

    testWidgets('stands on the margin, through a badge', (tester) async {
      await pumpUna(
        tester,
        bar(
          padding: padding,
          actions: [
            UnaIndicatorBadge(
              count: 3,
              child: UnaIconButton(
                key: iconKey,
                icon: const SizedBox.square(dimension: 16),
                onPressed: () {},
              ),
            ),
          ],
        ),
        formFactor: FormFactor.mobile,
      );
      final width = tester.view.physicalSize.width;
      final box = tester.getRect(find.byKey(iconKey));
      expect(box.right, width - margin + inset(tester));
    });

    testWidgets('at the start too, in either direction', (tester) async {
      for (final direction in TextDirection.values) {
        await pumpUna(
          tester,
          Column(
            children: [
              UnaAppBar(
                padding: padding,
                leading: UnaIconButton(
                  key: iconKey,
                  icon: const SizedBox.square(dimension: 16),
                  onPressed: () {},
                ),
                title: const Text('Title'),
              ),
            ],
          ),
          formFactor: FormFactor.mobile,
          textDirection: direction,
        );
        final width = tester.view.physicalSize.width;
        final box = tester.getRect(find.byKey(iconKey));
        if (direction == TextDirection.ltr) {
          expect(box.left, margin - inset(tester));
        } else {
          expect(box.right, width - margin + inset(tester));
        }
      }
    });

    testWidgets('but a button with a surface stands its edge there', (
      tester,
    ) async {
      await pumpUna(
        tester,
        bar(
          padding: padding,
          actions: [
            UnaIconButton.outline(
              key: iconKey,
              icon: const SizedBox.square(dimension: 16),
              onPressed: () {},
            ),
          ],
        ),
        formFactor: FormFactor.mobile,
      );
      final width = tester.view.physicalSize.width;
      expect(tester.getRect(find.byKey(iconKey)).right, width - margin);
    });

    testWidgets('and on Liquid Glass the capsule does', (tester) async {
      await onPlatform(TargetPlatform.iOS, () async {
        await pumpUna(
          tester,
          bar(padding: padding),
          formFactor: FormFactor.mobile,
        );
        final width = tester.view.physicalSize.width;
        expect(
          tester.getRect(find.byType(LiquidGlassBarGroup)).right,
          width - margin,
        );
      });
    });
  });
}
