// Runs under `flutter test --platform chrome`; the VM suite skips it.
@TestOn('browser')
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/text_input_hit_area/text_input_hit_area_web.dart';
import 'package:una/una.dart';
import 'package:web/web.dart' as web;

/// Safari on an iPhone shows its Paste callout only for a long press on
/// Flutter's hidden input, which the engine sizes to the text's line. A
/// focused `UnaTextField` grows it over the whole field on iOS, with a
/// transparent border the text does not move for.
///
/// The callout and the paste are Safari's: they were checked in the iOS
/// Simulator. Here the rule is held to be there while a field has the
/// focus, to grow the box by the field's padding and to leave the text
/// where it was.
void main() {
  /// An element as the engine makes one: its class, and its geometry set
  /// inline.
  web.HTMLInputElement editingElement() {
    final input = web.HTMLInputElement()
      ..className = 'flt-text-editing'
      ..style.position = 'absolute'
      ..style.left = '100px'
      ..style.top = '100px'
      ..style.width = '200px'
      ..style.height = '20px'
      ..style.margin = '0px'
      ..style.padding = '0px'
      ..style.border = '0px'
      ..style.transformOrigin = '0 0 0'
      ..style.transform = 'matrix(1, 0, 0, 1, 0, 0)';
    web.document.body!.append(input);
    // An interop member cannot be torn off.
    // ignore: unnecessary_lambdas
    addTearDown(() => input.remove());
    return input;
  }

  web.Element? rule() => web.document.getElementById(textInputHitAreaStyleId);

  final focusNode = FocusNode();
  tearDownAll(focusNode.dispose);

  Future<void> pumpField(WidgetTester tester, {bool shown = true}) =>
      tester.pumpWidget(
        UnaApp(
          theme: UnaThemeData(),
          home: UnaScaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: shown
                    ? UnaTextField(focusNode: focusNode)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );

  Future<void> focus(WidgetTester tester) async {
    focusNode.requestFocus();
    await tester.pump();
    await tester.pump();
  }

  setUp(debugResetTextInputHitArea);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    debugResetTextInputHitArea();
  });

  testWidgets('on iOS a focused field grows the input over the field', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final input = editingElement();
    await pumpField(tester);
    expect(rule(), isNull, reason: 'nothing before the field has the focus');

    await focus(tester);
    expect(rule(), isNotNull);

    // The insets are the field's box around the editable's.
    final editable = tester.renderObject<RenderEditable>(
      find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Editable'),
    );
    final field = tester.getRect(find.byType(Decorator).first);
    final text = MatrixUtils.transformRect(
      editable.getTransformTo(null),
      Offset.zero & editable.size,
    );
    final top = text.top - field.top;
    final left = text.left - field.left;
    expect(top, greaterThan(0));
    expect(left, greaterThan(0));

    final style = web.window.getComputedStyle(input);
    double px(String value) => double.parse(value.replaceAll('px', ''));
    expect(px(style.borderTopWidth), closeTo(top, .5));
    expect(px(style.borderLeftWidth), closeTo(left, .5));
    expect(
      px(style.borderBottomWidth),
      closeTo(field.bottom - text.bottom, .5),
    );
    expect(px(style.borderRightWidth), closeTo(field.right - text.right, .5));
    // Padding would move every touch: the engine counts from its edge.
    expect(style.paddingTop, '0px');

    // The text stays where the engine put it; the box grows around it.
    final box = input.getBoundingClientRect();
    expect(box.left, closeTo(100 - left, .5));
    expect(box.top, closeTo(100 - top, .5));
    expect(box.width, closeTo(200 + left + field.right - text.right, .5));
    expect(input.clientWidth, 200);
    expect(input.clientHeight, 20);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the rule goes when the field loses the focus or goes away', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pumpField(tester);
    await focus(tester);
    expect(rule(), isNotNull);

    focusNode.unfocus();
    await tester.pump();
    await tester.pump();
    expect(rule(), isNull);

    await focus(tester);
    expect(rule(), isNotNull);
    await pumpField(tester, shown: false);
    expect(rule(), isNull);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    testWidgets('on $platform the input keeps its size', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      await pumpField(tester);
      await focus(tester);
      expect(rule(), isNull);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
