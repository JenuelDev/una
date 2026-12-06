import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/utils/platform.dart';
import 'package:una/una.dart';

import '../../una_harness.dart';

/// In a phone's browser the barrier behind a dialog or a sheet is a deeper
/// tint with no blur, and a sheet is solid rather than Liquid Glass; a
/// computer's browser and a native app keep both. Menus and controls keep
/// their glass (nothing here touches them).
void main() {
  /// Runs [body] as if in a browser ([web]) on [platform].
  Future<void> on(
    TargetPlatform platform, {
    required bool web,
    required Future<void> Function() body,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    debugIsWebOverride = web;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
      debugIsWebOverride = null;
    }
  }

  test('a phone is a phone in a browser only', () {
    debugIsWebOverride = true;
    addTearDown(() => debugIsWebOverride = null);
    expect(isMobileBrowser(TargetPlatform.iOS), isTrue);
    expect(isMobileBrowser(TargetPlatform.android), isTrue);
    // An iPad's Safari names its platform "Mac", but Flutter reports a
    // "Mac" with touch points as iOS, so an iPad counts as above. A Mac
    // does not.
    expect(isMobileBrowser(TargetPlatform.macOS), isFalse);
    expect(isMobileBrowser(TargetPlatform.windows), isFalse);
    debugIsWebOverride = false;
    expect(isMobileBrowser(TargetPlatform.iOS), isFalse);
  });

  /// Opens a dialog or a sheet under [theme] and returns its route.
  Future<UnaDialogRoute<void>> open(
    WidgetTester tester, {
    required bool sheet,
    UnaThemeData? theme,
    double? blurSigma,
  }) async {
    late UnaDialogRoute<void> route;
    Widget content(BuildContext context) {
      route = ModalRoute.of(context)! as UnaDialogRoute<void>;
      return sheet
          ? const UnaSheet(child: Text('Sheet'))
          : const UnaDialog(child: Text('Dialog'));
    }

    await pumpUna(
      tester,
      Builder(
        builder: (context) => UnaButton(
          onPressed: () => sheet
              ? showUnaSheet<void>(
                  context: context,
                  barrierBlurSigma: blurSigma,
                  builder: content,
                )
              : showUnaDialog<void>(
                  context: context,
                  barrierBlurSigma: blurSigma,
                  builder: content,
                ),
          child: const Text('Open'),
        ),
      ),
      formFactor: FormFactor.mobile,
      theme: theme,
    );
    await tester.tap(find.text('Open'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return route;
  }

  for (final sheet in [false, true]) {
    final what = sheet ? 'sheet' : 'dialog';

    testWidgets('a $what in a phone browser has a deeper tint, no blur', (
      tester,
    ) async {
      await on(
        TargetPlatform.iOS,
        web: true,
        body: () async {
          final route = await open(tester, sheet: sheet);
          expect(route.barrierBlurSigma, 0);
          expect(route.barrierColor!.a, closeTo(0x1a / 255 * 2.5, .01));
        },
      );
    });

    testWidgets('a $what in a computer browser keeps its blur', (
      tester,
    ) async {
      await on(
        TargetPlatform.macOS,
        web: true,
        body: () async {
          final route = await open(tester, sheet: sheet);
          expect(route.barrierBlurSigma, 2);
          expect(route.barrierColor, const Color(0x1a000000));
        },
      );
    });

    testWidgets('a native $what keeps its blur', (tester) async {
      await on(
        TargetPlatform.android,
        web: false,
        body: () async {
          final route = await open(tester, sheet: sheet);
          expect(route.barrierBlurSigma, 2);
          expect(route.barrierColor, const Color(0x1a000000));
        },
      );
    });

    testWidgets('a theme can keep a $what blurred in a phone browser', (
      tester,
    ) async {
      await on(
        TargetPlatform.android,
        web: true,
        body: () async {
          final route = await open(
            tester,
            sheet: sheet,
            theme: UnaThemeData(
              primaryDialogTheme: const UnaDialogTheme(
                barrierBlurInMobileBrowser: true,
              ),
            ),
          );
          expect(route.barrierBlurSigma, 2);
          expect(route.barrierColor, const Color(0x1a000000));
        },
      );
    });

    testWidgets('a blur asked for by argument is kept for a $what', (
      tester,
    ) async {
      await on(
        TargetPlatform.iOS,
        web: true,
        body: () async {
          final route = await open(tester, sheet: sheet, blurSigma: 4);
          expect(route.barrierBlurSigma, 4);
          expect(route.barrierColor, const Color(0x1a000000));
        },
      );
    });
  }

  group('a sheet on iOS', () {
    Finder glass() => find.descendant(
      of: find.byType(UnaSheet),
      matching: find.byType(LiquidGlassSurface),
    );

    testWidgets('is solid in a browser', (tester) async {
      await on(
        TargetPlatform.iOS,
        web: true,
        body: () async {
          await open(tester, sheet: true);
          expect(find.text('Sheet'), findsOneWidget);
          expect(glass(), findsNothing);
        },
      );
    });

    testWidgets('is glass in a browser when the app asks for it', (
      tester,
    ) async {
      await on(
        TargetPlatform.iOS,
        web: true,
        body: () async {
          await open(
            tester,
            sheet: true,
            theme: UnaThemeData(
              liquidGlass: const LiquidGlassTheme(
                mode: LiquidGlassMode.always,
              ),
            ),
          );
          expect(glass(), findsOneWidget);
        },
      );
    });

    testWidgets('is glass natively', (tester) async {
      await on(
        TargetPlatform.iOS,
        web: false,
        body: () async {
          await open(tester, sheet: true);
          expect(glass(), findsOneWidget);
        },
      );
    });
  });
}
