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
/// size: 15 in the default phone style. A `UnaTextField` installs a style
/// rule that floors it, on iOS only.
///
/// The zoom itself is Safari's: it was checked in the iOS Simulator. Here
/// the rule is held to be there and to outrank the engine's inline font.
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

  Future<void> pumpField(WidgetTester tester) => tester.pumpWidget(
    UnaApp(
      theme: UnaThemeData(),
      home: const UnaScaffold(body: UnaTextField()),
    ),
  );

  setUp(debugResetTextInputZoom);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    debugResetTextInputZoom();
  });

  testWidgets('on iOS a text field floors the editing element at 16 pixels', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final small = editingElement(13);
    final large = editingElement(28);
    expect(fontSizeOf(small), '13px');

    await pumpField(tester);

    expect(web.document.getElementById(textInputZoomStyleId), isNotNull);
    expect(fontSizeOf(small), '16px');
    // Sixteen and up never zooms, and the element is transparent.
    expect(fontSizeOf(large), '16px');
    // Only the engine's editing element: an app's own input is its own.
    final other = web.HTMLInputElement()..style.font = 'normal 13px serif';
    web.document.body!.append(other);
    // ignore: unnecessary_lambdas
    addTearDown(() => other.remove());
    expect(fontSizeOf(other), '13px');

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the rule is installed once, however many fields there are', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(
      UnaApp(
        theme: UnaThemeData(),
        home: const UnaScaffold(
          body: Column(children: [UnaTextField(), UnaTextField()]),
        ),
      ),
    );
    expect(
      web.document.querySelectorAll('#$textInputZoomStyleId').length,
      1,
    );
    debugDefaultTargetPlatformOverride = null;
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
      final small = editingElement(13);

      await pumpField(tester);

      expect(web.document.getElementById(textInputZoomStyleId), isNull);
      expect(fontSizeOf(small), '13px');
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
