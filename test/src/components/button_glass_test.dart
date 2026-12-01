import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart' show LiquidGlassSurface;
import 'package:una/una.dart';

import '../../una_harness.dart';

/// `UnaButtonVariant.glass`: a button on the theme's glass, Liquid Glass where
/// the app draws it and frosted elsewhere, for a button over a picture.
void main() {
  Future<void> onIOS(Future<void> Function() body) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    LiquidGlass.debugHasShaderFilters = true;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
      LiquidGlass.debugHasShaderFilters = null;
    }
  }

  Finder glassOf(Finder button) =>
      find.descendant(of: button, matching: find.byType(UnaGlass));
  Finder liquidOf(Finder button) =>
      find.descendant(of: button, matching: find.byType(LiquidGlassSurface));

  testWidgets('is frosted glass off Apple platforms, a round piece of it', (
    tester,
  ) async {
    await pumpUna(
      tester,
      Center(
        child: UnaButton.glass(onPressed: () {}, child: const Text('Save')),
      ),
    );
    final button = find.byType(UnaButton);
    expect(glassOf(button), findsOneWidget);
    expect(liquidOf(button), findsNothing);
    final glass = tester.widget<UnaGlass>(glassOf(button));
    // Glass to see through, not a panel's tint: a third of the glass
    // colour over the blurred picture.
    expect(glass.color!.a, lessThan(.4));
    expect(glass.blur, UnaTheme.of(tester.element(button)).glassTheme.blur);
    expect(glass.borderRadius, UnaTheme.of(tester.element(button)).radii.full);
    // Behind the button, as large as it is.
    expect(tester.getRect(glassOf(button)), tester.getRect(button));
  });

  testWidgets('a disc larger than its icon keeps the icon in its middle', (
    tester,
  ) async {
    for (final ios in [false, true]) {
      if (ios) {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        LiquidGlass.debugHasShaderFilters = ios;
      }
      try {
        await pumpUna(
          tester,
          Center(
            child: UnaIconButton.glass(
              icon: const SizedBox.square(key: Key('icon'), dimension: 16),
              semanticLabel: 'Like',
              onPressed: () {},
              style: const UnaButtonTheme(width: 64, height: 64),
            ),
          ),
        );
        expect(tester.getSize(find.byType(UnaIconButton)), const Size(64, 64));
        expect(
          tester.getCenter(find.byKey(const Key('icon'))),
          tester.getCenter(find.byType(UnaIconButton)),
          reason: ios ? 'Liquid Glass' : 'frosted',
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    }
  });

  testWidgets("Liquid Glass is the package's own glass, with nothing of "
      "una's laid on it", (tester) async {
    for (final shaders in [true, false]) {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      LiquidGlass.debugHasShaderFilters = shaders;
      try {
        await pumpUna(
          tester,
          Center(
            child: UnaIconButton.glass(
              icon: const SizedBox.square(dimension: 16),
              semanticLabel: 'Like',
              onPressed: () {},
            ),
          ),
        );
        final surface = tester.widget<LiquidGlassSurface>(
          liquidOf(find.byType(UnaIconButton)),
        );
        expect(surface.tint, isNull);
        expect(surface.blur, isNull);
        expect(surface.saturation, isNull);
      } finally {
        debugDefaultTargetPlatformOverride = null;
        LiquidGlass.debugHasShaderFilters = null;
      }
    }
  });

  testWidgets('is Liquid Glass on iOS, and frosted again when the theme '
      'says never', (tester) async {
    await onIOS(() async {
      final button = UnaIconButton.glass(
        icon: const SizedBox.square(dimension: 16),
        semanticLabel: 'Close',
        onPressed: () {},
      );
      await pumpUna(tester, Center(child: button));
      expect(liquidOf(find.byType(UnaIconButton)), findsOneWidget);
      expect(glassOf(find.byType(UnaIconButton)), findsNothing);
      expect(
        tester
            .widget<LiquidGlassSurface>(liquidOf(find.byType(UnaIconButton)))
            .capsule,
        isTrue,
      );

      await pumpUna(
        tester,
        Center(child: button),
        theme: UnaThemeData(
          liquidGlass: const LiquidGlassTheme(mode: LiquidGlassMode.never),
        ),
      );
      expect(liquidOf(find.byType(UnaIconButton)), findsNothing);
      expect(glassOf(find.byType(UnaIconButton)), findsOneWidget);
    });
  });

  testWidgets('an icon button on glass is a disc, whatever the style rounds '
      'icon buttons to', (tester) async {
    await pumpUna(
      tester,
      Center(
        child: UnaIconButton.glass(
          icon: const SizedBox.square(dimension: 16),
          semanticLabel: 'Close',
          onPressed: () {},
        ),
      ),
      theme: UnaThemeData(style: StyleTokens.sharp),
    );
    final button = find.byType(UnaIconButton);
    final size = tester.getSize(button);
    expect(size.width, size.height);
    expect(
      tester.widget<UnaGlass>(glassOf(button)).borderRadius,
      UnaTheme.of(tester.element(button)).radii.full,
    );
  });

  testWidgets('disabled, it dims what is on the glass and not the glass: an '
      'opacity around a backdrop filter takes its blur away', (tester) async {
    await pumpUna(
      tester,
      const Center(child: UnaButton.glass(child: Text('Save'))),
    );
    final glass = glassOf(find.byType(UnaButton));
    final dimmedAbove = find.ancestor(
      of: glass,
      matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity < 1),
    );
    expect(dimmedAbove, findsNothing);
    final dimmedContent = find.descendant(
      of: find.byType(UnaButton),
      matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity < 1),
    );
    expect(dimmedContent, findsWidgets);
  });

  testWidgets('its look is a theme like any variant, and a style is merged '
      'over it', (tester) async {
    const ink = Color(0xFFE5484D);
    await pumpUna(
      tester,
      Center(
        child: UnaButton.glass(
          onPressed: () {},
          style: const UnaButtonTheme(foregroundColor: ink),
          child: const Text('Pass'),
        ),
      ),
    );
    final theme = UnaTheme.of(tester.element(find.byType(UnaButton)));
    expect(
      UnaButton.themeOf(
        tester.element(find.byType(UnaButton)),
        UnaButtonVariant.glass,
      ),
      theme.glassButtonTheme,
    );
    expect(theme.glassButtonTheme.backgroundColor, isNull);
    final text = tester.widget<RichText>(
      find.descendant(
        of: find.byType(UnaButton),
        matching: find.byType(RichText),
      ),
    );
    expect(text.text.style!.color, ink);
  });

  testWidgets('every other variant has no glass and no stack of its own', (
    tester,
  ) async {
    await pumpUna(
      tester,
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final variant in UnaButtonVariant.values)
              if (variant != UnaButtonVariant.glass)
                UnaButton(
                  variant: variant,
                  onPressed: () {},
                  child: Text(variant.name),
                ),
          ],
        ),
      ),
    );
    expect(find.byType(UnaGlass), findsNothing);
    expect(
      find.descendant(of: find.byType(UnaButton), matching: find.byType(Stack)),
      findsNothing,
    );
  });
}
