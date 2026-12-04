// Runs under `flutter test --platform chrome`; the VM suite skips it.
@TestOn('browser')
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/text_input_zoom/text_input_zoom_web.dart';
import 'package:una/una.dart';
import 'package:web/web.dart' as web;

/// Safari on an iPhone zooms the page in for a focused input whose font is
/// under 16 CSS pixels, and Flutter's hidden input has the field's font
/// size. A phone's fields are 16, so only a smaller `UnaTextField` installs a
/// style rule that floors it, while it has the focus, on iOS only: Safari
/// lays out its own selection in that input, which in another size no
/// longer lines up with Flutter's.
///
/// The zoom itself is Safari's: it was checked in the iOS Simulator. Here
/// the rule is held to be there when it should and to outrank the engine's
/// inline font.
void main() {
  /// An element as the engine makes one: its class, and its font set inline
  /// from the field's.
  web.HTMLInputElement editingElement(double fontSize) {
    final input = web.HTMLInputElement()
      ..className = 'flt-text-editing'
      ..style.font = 'normal ${fontSize}px sans-serif';
    web.document.body!.append(input);
    // An interop member cannot be torn off.
    // ignore: unnecessary_lambdas
    addTearDown(() => input.remove());
    return input;
  }

  String fontSizeOf(web.Element element) =>
      web.window.getComputedStyle(element).fontSize;

  bool ruleInstalled() =>
      web.document.getElementById(textInputZoomStyleId) != null;

  Future<void> pumpFields(
    WidgetTester tester, {
    required FocusNode small,
    required FocusNode large,
  }) => tester.pumpWidget(
    UnaApp(
      theme: UnaThemeData(),
      home: UnaScaffold(
        body: Column(
          children: [
            UnaTextField(
              focusNode: small,
              style: const TextStyle(fontSize: 13),
            ),
            UnaTextField(
              focusNode: large,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    ),
  );

  setUp(debugResetTextInputZoom);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    debugResetTextInputZoom();
  });

  testWidgets('on iOS a field under 16 floors the editing element while it '
      'has the focus', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final small = FocusNode();
    final large = FocusNode();
    addTearDown(small.dispose);
    addTearDown(large.dispose);
    final element = editingElement(13);

    await pumpFields(tester, small: small, large: large);
    expect(ruleInstalled(), isFalse);

    small.requestFocus();
    await tester.pump();
    expect(ruleInstalled(), isTrue);
    expect(fontSizeOf(element), '16px');
    // Only the engine's editing element: an app's own input is its own.
    final other = web.HTMLInputElement()..style.font = 'normal 13px serif';
    web.document.body!.append(other);
    // ignore: unnecessary_lambdas
    addTearDown(() => other.remove());
    expect(fontSizeOf(other), '13px');

    // A field of 16, as a phone's is: the engine's input keeps its size, so
    // Safari's selection lies where Flutter draws the text.
    large.requestFocus();
    await tester.pump();
    expect(ruleInstalled(), isFalse);

    small.requestFocus();
    await tester.pump();
    expect(ruleInstalled(), isTrue);
    small.unfocus();
    await tester.pump();
    expect(ruleInstalled(), isFalse);

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a phone field is 16 in every style', (tester) async {
    for (final style in StyleTokens.all) {
      expect(
        style.forFormFactor(FormFactor.mobile).field.fontSize,
        greaterThanOrEqualTo(textInputZoomFontSize),
        reason: style.name,
      );
    }
  });

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    testWidgets('on $platform the editing element keeps its font', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      final element = editingElement(13);
      final small = FocusNode();
      final large = FocusNode();
      addTearDown(small.dispose);
      addTearDown(large.dispose);

      await pumpFields(tester, small: small, large: large);
      small.requestFocus();
      await tester.pump();

      expect(ruleInstalled(), isFalse);
      expect(fontSizeOf(element), '13px');
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
