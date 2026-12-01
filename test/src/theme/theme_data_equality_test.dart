import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// Locks the value-equality chain behind [UnaThemeData].
///
/// [UnaApp] wraps its child in a [UnaAnimatedTheme], an
/// [ImplicitlyAnimatedWidget] that starts a 200ms transition whenever the new
/// theme is not `==` the old one. Every field of [UnaThemeData] therefore has
/// to be a proper value type, or an app that constructs its theme inline
/// re-lerps all 54 component themes on every single rebuild.
void main() {
  UnaThemeData buildTheme() => UnaThemeData(
    colorScheme: const GraphiteColorScheme.light(),
    brightness: Brightness.light,
  );

  group('UnaThemeData equality', () {
    test('two identically-constructed themes are equal', () {
      final a = buildTheme();
      final b = buildTheme();

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('decoration is a value type (UnaBorder ==)', () {
      // Regression: UnaBorder had no operator==, so UnaDecoration.==
      // fell back to identity and every UnaThemeData was unequal.
      expect(buildTheme().decoration, equals(buildTheme().decoration));
    });

    test('breakpoints is a value type (Breakpoints ==)', () {
      // Regression: Breakpoints had no operator== and the factory
      // allocates a fresh instance per UnaThemeData.
      expect(buildTheme().breakpoints, equals(buildTheme().breakpoints));
      expect(Breakpoints(), equals(Breakpoints()));
      expect(Breakpoints().hashCode, equals(Breakpoints().hashCode));
    });

    test('breakpoints of different sizes are not equal', () {
      expect(Breakpoints(), isNot(equals(Breakpoints(md: 900))));
    });

    test('copyWith with no arguments returns an equal theme', () {
      final theme = buildTheme();
      expect(theme.copyWith(), equals(theme));
    });

    test('copyWith preserves a custom variant', () {
      // Regression: `variant` was constructor-only and never stored, so
      // copyWith silently reset it to DefaultThemeVariant. Dialog,
      // Tooltip and the board all call copyWith in build().
      final variant = DefaultThemeNoSecondaryBorderVariant(
        colorScheme: const GraphiteColorScheme.light(),
        radius: const BorderRadius.all(Radius.circular(6)),
        effectiveTextTheme: DefaultThemeVariant.defaultTextTheme,
      );
      final theme = UnaThemeData(
        colorScheme: const GraphiteColorScheme.light(),
        brightness: Brightness.light,
        variant: variant,
      );

      expect(theme.variant, same(variant));
      expect(theme.copyWith().variant, same(variant));
      expect(theme.copyWith(disabledOpacity: .3).variant, same(variant));
    });

    test('a genuine difference still compares unequal', () {
      final a = buildTheme();
      final b = UnaThemeData(
        colorScheme: const GraphiteColorScheme.dark(),
        brightness: Brightness.dark,
      );
      expect(a, isNot(equals(b)));
    });
  });

  group('UnaBorder / UnaBorderSide equality', () {
    test('identical border sides are equal and hash alike', () {
      // Regression: `==` and `hashCode` referenced the `merge` METHOD tear-off
      // instead of the `canMerge` field, so every instance hashed uniquely.
      const a = UnaBorderSide(color: Color(0xFF00FF00), width: 2);
      const b = UnaBorderSide(color: Color(0xFF00FF00), width: 2);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('border sides differing only in canMerge are not equal', () {
      const a = UnaBorderSide(color: Color(0xFF00FF00), canMerge: false);
      const b = UnaBorderSide(color: Color(0xFF00FF00));
      expect(a, isNot(equals(b)));
    });

    test('identical borders are equal and hash alike', () {
      final a = UnaBorder.all(color: const Color(0xFF0000FF), width: 1);
      final b = UnaBorder.all(color: const Color(0xFF0000FF), width: 1);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('borders differing in a single field are not equal', () {
      expect(
        UnaBorder.all(width: 1),
        isNot(equals(UnaBorder.all(width: 2))),
      );
    });

    test('copyWith preserves canMerge', () {
      expect(UnaBorder.none.copyWith(offset: 2).canMerge, isFalse);
    });

    test('== is symmetric against the superellipse subclass', () {
      const base = UnaBorder(offset: 2);
      const sub = UnaRoundedSuperellipseBorder(canMerge: false);

      expect(base == sub, isFalse);
      expect(sub == base, isFalse);
    });

    test('superellipse borders compare all fields', () {
      const a = UnaRoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      );
      const b = UnaRoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      );
      const c = UnaRoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      // Regression: hashCode was `side.hashCode`, ignoring radius.
      expect(a, isNot(equals(c)));
      expect(a.hashCode, isNot(equals(c.hashCode)));
    });
  });

  group('UnaColorScheme', () {
    test('swapping two colors changes the hash', () {
      // Regression: hashCode was a chain of `^`, which is commutative.
      const a = GraphiteColorScheme.light();
      final swapped = a.copyWith(primary: a.secondary, secondary: a.primary);

      expect(a, isNot(equals(swapped)));
      expect(a.hashCode, isNot(equals(swapped.hashCode)));
    });

    test('copyWith preserves canMerge', () {
      // Regression: copyWith dropped canMerge, and merge() is built on
      // copyWith, so the "replace, don't merge" opt-out was unrecoverable.
      final scheme = const GraphiteColorScheme.light().copyWith(
        canMerge: false,
      );
      expect(scheme.copyWith(primary: const Color(0xFFFF0000)).canMerge, false);
    });

    test('equal custom maps hash alike', () {
      // Regression: hashed MapEntry objects, which hash by identity, while
      // `==` used mapEquals.
      final a = const GraphiteColorScheme.light().copyWith(
        custom: {'brand': const Color(0xFF123456)},
      );
      final b = const GraphiteColorScheme.light().copyWith(
        custom: {'brand': const Color(0xFF123456)},
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });

  group('UnaTextTheme', () {
    // copyWith has no canMerge parameter, so rebuild through .custom.
    UnaTextTheme withCanMerge(UnaTextTheme base, {required bool canMerge}) =>
        UnaTextTheme.custom(
          canMerge: canMerge,
          h1Large: base.h1Large,
          h1: base.h1,
          h2: base.h2,
          h3: base.h3,
          h4: base.h4,
          p: base.p,
          blockquote: base.blockquote,
          table: base.table,
          list: base.list,
          lead: base.lead,
          large: base.large,
          small: base.small,
          muted: base.muted,
          caption: base.caption,
          family: base.family,
          googleFontBuilder: base.googleFontBuilder,
          custom: base.custom,
        );

    test('themes differing only in canMerge are equal and hash alike', () {
      // Regression: canMerge was in hashCode but not in ==, so two themes
      // could be equal while hashing differently.
      final a = UnaTextTheme(family: 'Geist');
      final b = withCanMerge(a, canMerge: false);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('lerp preserves canMerge', () {
      final a = withCanMerge(UnaTextTheme(family: 'Geist'), canMerge: false);
      final b = withCanMerge(UnaTextTheme(family: 'Geist'), canMerge: false);

      expect(UnaTextTheme.lerp(a, b, 0)!.canMerge, isFalse);
      expect(UnaTextTheme.lerp(a, b, 1)!.canMerge, isFalse);
    });

    test('lerp of two nulls returns null instead of throwing', () {
      expect(UnaTextTheme.lerp(null, null, .5), isNull);
    });
  });

  testWidgets('an inline theme does not re-animate on every rebuild', (
    tester,
  ) async {
    // The end-to-end symptom: UnaApp rebuilding with an equal-but-new
    // UnaThemeData used to restart a 200ms lerp across all component themes,
    // republishing a new theme every frame.
    final rebuild = ValueNotifier(0);
    addTearDown(rebuild.dispose);
    final seen = <UnaThemeData>[];

    await tester.pumpWidget(
      ValueListenableBuilder<int>(
        valueListenable: rebuild,
        builder: (context, value, _) {
          return UnaApp(
            theme: UnaThemeData(
              colorScheme: const GraphiteColorScheme.light(),
              brightness: Brightness.light,
            ),
            home: Builder(
              builder: (context) {
                seen.add(UnaTheme.of(context));
                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final settled = seen.last;
    seen.clear();

    rebuild.value = 1;
    await tester.pump();
    // Advance past where a 200ms theme transition would have run.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      seen.every((theme) => theme == settled),
      isTrue,
      reason: 'the theme should not be animated when it did not change',
    );
  });

  group('list fields compare by value', () {
    // A theme built inline allocates fresh lists on every build; the
    // generated `==` alone compared them by identity.
    List<BoxShadow> shadows() => [
      const BoxShadow(blurRadius: 3, color: Color(0x11000000)),
    ];

    test('component themes with equal, non-identical lists are equal', () {
      final a = UnaPopoverTheme(shadows: shadows());
      final b = UnaPopoverTheme(shadows: shadows());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        UnaCardTheme(shadows: shadows()),
        UnaCardTheme(shadows: shadows()),
      );
      expect(
        UnaBottomNavigationBarTheme(shadows: shadows()),
        UnaBottomNavigationBarTheme(shadows: shadows()),
      );
      expect(
        UnaToastTheme(shadows: shadows()),
        UnaToastTheme(shadows: shadows()),
      );
      expect(
        UnaToastTheme(shadows: shadows()).hashCode,
        UnaToastTheme(shadows: shadows()).hashCode,
      );
      expect(
        UnaToastTheme(shadows: shadows()),
        isNot(const UnaToastTheme(shadows: [])),
      );
      expect(
        UnaBottomNavigationBarTheme(shadows: shadows()).hashCode,
        UnaBottomNavigationBarTheme(shadows: shadows()).hashCode,
      );
      expect(
        UnaBottomNavigationBarTheme(shadows: shadows()),
        isNot(const UnaBottomNavigationBarTheme(shadows: [])),
      );
      expect(
        UnaFloatingActionButtonTheme(shadows: shadows()),
        UnaFloatingActionButtonTheme(shadows: shadows()),
      );
      expect(
        UnaFloatingActionButtonTheme(shadows: shadows()).hashCode,
        UnaFloatingActionButtonTheme(shadows: shadows()).hashCode,
      );
      expect(
        UnaFloatingActionButtonTheme(shadows: shadows()),
        isNot(const UnaFloatingActionButtonTheme(shadows: [])),
      );
      // Deliberately non-const: const lists would be identical anyway.
      expect(
        UnaSheetTheme(shadows: shadows()),
        UnaSheetTheme(shadows: shadows()),
      );
      expect(
        UnaSheetTheme(shadows: shadows()).hashCode,
        UnaSheetTheme(shadows: shadows()).hashCode,
      );
    });

    test('different lists still differ', () {
      expect(
        UnaPopoverTheme(shadows: shadows()),
        isNot(const UnaPopoverTheme(shadows: [])),
      );
    });

    test('a theme with an inline override equals its rebuild', () {
      UnaThemeData build() => UnaThemeData(
        colorScheme: const GraphiteColorScheme.light(),
        brightness: Brightness.light,
        cardTheme: UnaCardTheme(shadows: shadows()),
      );
      expect(build(), build());
    });
  });

  group('the default theme and the una component themes', () {
    // The eleven themes the fork added, read off a theme.
    List<Object?> unaThemes(UnaThemeData t) => [
      t.glassTheme,
      t.appBarTheme,
      t.floatingActionButtonTheme,
      t.navigationBarTheme,
      t.navigationMenuTheme,
      t.navigationRailTheme,
      t.bottomNavigationBarTheme,
      t.chipTheme,
      t.carouselTheme,
      t.listSectionTheme,
      t.listTileTheme,
      t.refreshIndicatorTheme,
      t.chatBubbleTheme,
      t.indicatorBadgeTheme,
      t.iconTileTheme,
      t.timelineTheme,
      t.chartTheme,
      t.layoutTheme,
      t.stepperTheme,
      t.toastTheme,
    ];

    test('two separately built default themes are equal', () {
      // What `UnaApp()` with no theme, or `theme: UnaThemeData()` written
      // inline, hands `UnaAnimatedTheme` on every build.
      final a = UnaThemeData();
      final b = UnaThemeData();
      expect(identical(a, b), isFalse);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.variant, equals(b.variant));
      expect(a.variant.hashCode, equals(b.variant.hashCode));
    });

    test('in both brightnesses, form factors and variants', () {
      for (final brightness in Brightness.values) {
        for (final formFactor in FormFactor.values) {
          for (final disableSecondaryBorder in [false, true]) {
            UnaThemeData build() => UnaThemeData(
              brightness: brightness,
              formFactor: formFactor,
              disableSecondaryBorder: disableSecondaryBorder,
            );
            final reason = '$brightness $formFactor $disableSecondaryBorder';
            expect(build(), equals(build()), reason: reason);
            expect(build().hashCode, build().hashCode, reason: reason);
          }
        }
      }
    });

    test('for every shipped style', () {
      for (final style in StyleTokens.all) {
        for (final formFactor in FormFactor.values) {
          UnaThemeData build() =>
              UnaThemeData(style: style, formFactor: formFactor);
          expect(build(), equals(build()), reason: style.name);
          expect(build().hashCode, build().hashCode, reason: style.name);
        }
      }
    });

    test('each new component theme is a value type', () {
      for (final brightness in Brightness.values) {
        final a = unaThemes(UnaThemeData(brightness: brightness));
        final b = unaThemes(UnaThemeData(brightness: brightness));
        for (var i = 0; i < a.length; i++) {
          expect(a[i], equals(b[i]), reason: '${a[i].runtimeType}');
          expect(
            a[i].hashCode,
            b[i].hashCode,
            reason: '${a[i].runtimeType}',
          );
        }
      }
    });

    test('each new component theme tells a real difference apart', () {
      final light = unaThemes(UnaThemeData());
      final dark = unaThemes(UnaThemeData(brightness: Brightness.dark));
      for (var i = 0; i < light.length; i++) {
        // The layout theme is all metrics, so brightness does not move it.
        if (light[i] is LayoutTheme) {
          expect(light[i], equals(dark[i]));
        } else {
          expect(
            light[i],
            isNot(equals(dark[i])),
            reason: '${light[i].runtimeType}',
          );
        }
      }
      expect(
        UnaThemeData().layoutTheme,
        isNot(UnaThemeData(formFactor: FormFactor.mobile).layoutTheme),
      );
      // The toaster theme is all metrics too: where the stack sits and how
      // wide a toast is follow the form factor.
      expect(UnaThemeData().toasterTheme, UnaThemeData().toasterTheme);
      expect(
        UnaThemeData().toasterTheme,
        isNot(UnaThemeData(formFactor: FormFactor.mobile).toasterTheme),
      );
    });

    test('a form factor, a style or a scheme makes a different theme', () {
      final base = UnaThemeData();
      expect(base, isNot(UnaThemeData(formFactor: FormFactor.mobile)));
      expect(base, isNot(UnaThemeData(style: StyleTokens.crisp)));
      expect(
        base,
        isNot(UnaThemeData(colorScheme: const GraphiteColorScheme.light())),
      );
      expect(base, isNot(UnaThemeData(brightness: Brightness.dark)));
      // And saying the defaults out loud does not.
      expect(
        base,
        UnaThemeData(
          style: StyleTokens.fluid,
          colorScheme: const SlateColorScheme.light(),
          formFactor: FormFactor.desktop,
          brightness: Brightness.light,
          radius: const BorderRadius.all(Radius.circular(10)),
        ),
      );
    });

    test('an override of a new component theme survives and compares', () {
      UnaThemeData build() => UnaThemeData(
        chipTheme: const UnaChipTheme(height: 28),
        layoutTheme: const LayoutTheme(gapLg: 20),
        glassTheme: const UnaGlassTheme(blur: 8),
      );
      final theme = build();
      expect(theme.chipTheme.height, 28);
      // Merged over the derived theme, not replacing it.
      expect(
        theme.chipTheme.borderRadius,
        UnaThemeData().chipTheme.borderRadius,
      );
      expect(theme.layoutTheme.gap(GapSize.lg), 20);
      expect(theme.layoutTheme.gap(GapSize.md), 12);
      expect(theme.glassTheme.blur, 8);
      expect(theme.glassTheme.saturation, UnaThemeData().glassTheme.saturation);
      expect(theme, equals(build()));
      expect(theme, isNot(UnaThemeData()));
      // And it outlives a form-factor switch.
      final mobile = theme.withFormFactor(FormFactor.mobile);
      expect(mobile.chipTheme.height, 28);
      expect(mobile.layoutTheme.gap(GapSize.lg), 20);
    });

    test('StyleTokens compare by value, mobile counterpart included', () {
      expect(StyleTokens.fluid.copyWith(), StyleTokens.fluid);
      expect(
        StyleTokens.fluid.copyWith().hashCode,
        StyleTokens.fluid.hashCode,
      );
      expect(StyleTokens.fluid, isNot(StyleTokens.fluidMobile));
      // Two derived mobile styles are separate instances and equal.
      final a = StyleTokens.crisp.forFormFactor(FormFactor.mobile);
      final b = StyleTokens.crisp.forFormFactor(FormFactor.mobile);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      // A style that differs only in its mobile counterpart is different.
      expect(
        StyleTokens.crisp.copyWith(mobile: StyleTokens.fluidMobile),
        isNot(StyleTokens.crisp),
      );
    });

    testWidgets('a default UnaApp does not re-animate on a rebuild', (
      tester,
    ) async {
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      final seen = <UnaThemeData>[];

      await tester.pumpWidget(
        ValueListenableBuilder<int>(
          valueListenable: rebuild,
          builder: (context, value, _) {
            return UnaApp(
              // No theme: the app builds its default one on every build.
              home: Builder(
                builder: (context) {
                  seen.add(UnaTheme.of(context));
                  return const SizedBox.shrink();
                },
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      final settled = seen.last;
      seen.clear();

      rebuild.value = 1;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(seen.every((theme) => theme == settled), isTrue);
    });
  });
}
