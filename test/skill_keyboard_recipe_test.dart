// The test helper of skills/una-overview/guides/keyboard.md, verbatim, and
// the screens that guide shows. Keep them in sync: an agent pastes the
// helper into an app's tests, so it has to compile, pass on a screen built
// as the guide says and fail on one that hides its fields.
import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// Types in every text field on the screen with the keyboard up, and
/// expects each one to end above it and the screen not to overflow.
///
/// With a sheet or a dialog open, pass it as [within]: the page under it is
/// still in the tree, fields and all.
Future<void> expectFieldsClearTheKeyboard(
  WidgetTester tester, {
  Finder? within,
  double keyboard = 336,
}) async {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  final keyboardTop = view.physicalSize.height / ratio - keyboard;
  addTearDown(view.resetViewInsets);

  final fields = within == null
      ? find.byType(EditableText)
      : find.descendant(of: within, matching: find.byType(EditableText));
  final count = fields.evaluate().length;
  expect(count, greaterThan(0), reason: 'no text field on this screen');
  for (var i = 0; i < count; i++) {
    final field = fields.at(i);
    await tester.ensureVisible(field);
    await tester.pump();
    await tester.showKeyboard(field);
    view.viewInsets = FakeViewPadding(bottom: keyboard * ratio);
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.takeException(),
      isNull,
      reason: 'the screen overflowed with field $i focused',
    );
    expect(
      tester.getRect(field).bottom,
      lessThanOrEqualTo(keyboardTop),
      reason: 'field $i is behind the keyboard',
    );
    view.resetViewInsets();
    await tester.pump();
  }
}

void main() {
  void usePhone(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
  }

  List<Widget> fields(int count) => [
    for (var i = 0; i < count; i++)
      UnaTextFormField(
        id: 'field$i',
        label: Text('Field $i'),
        description: Text('About field $i'),
        textInputAction: TextInputAction.next,
      ),
  ];

  testWidgets('a form screen built as the guide says passes', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      UnaApp(
        home: UnaScaffold(
          appBar: const UnaAppBar(title: Text('Edit profile')),
          footer: SafeArea(
            top: false,
            child: UnaPadding.all(
              4,
              child: UnaButton(onPressed: () {}, child: const Text('Save')),
            ),
          ),
          body: UnaPageContainer(
            scrollable: true,
            child: UnaForm(
              child: UnaColumn(
                gap: GapSize.lg,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: fields(9),
              ),
            ),
          ),
        ),
      ),
    );
    await expectFieldsClearTheKeyboard(tester);

    // The last one, with the keyboard up: its description shows over the
    // Save bar, not behind it.
    await tester.showKeyboard(find.byType(EditableText).last);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.getRect(find.text('About field 8')).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('Save')).top),
    );
  });

  testWidgets('a short form with its button at the bottom passes, and '
      'the button is at the bottom while there is room', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      UnaApp(
        home: UnaScaffold(
          body: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: UnaPageContainer(
                  child: UnaColumn(
                    gap: GapSize.lg,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...fields(4),
                      const Spacer(),
                      UnaButton(
                        onPressed: () {},
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getRect(find.byType(UnaButton)).bottom,
      greaterThan(844 - 60),
    );
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('a sheet with a field passes', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      const UnaApp(home: UnaScaffold(body: SizedBox.expand())),
    );
    unawaited(
      showUnaSheet<void>(
        context: tester.element(find.byType(SizedBox).first),
        builder: (context) => UnaSheet(
          title: const Text('New task'),
          actions: [UnaButton(onPressed: () {}, child: const Text('Add'))],
          child: const UnaTextField(placeholder: Text('Title')),
        ),
      ),
    );
    for (var frame = 0; frame < 14; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await expectFieldsClearTheKeyboard(tester, within: find.byType(UnaSheet));
  });

  testWidgets('with a sheet open, only the fields within it are typed in', (
    tester,
  ) async {
    usePhone(tester);
    KeyboardAvoider.debugCheckCoveredFields = false;
    addTearDown(() => KeyboardAvoider.debugCheckCoveredFields = true);
    // The page under the sheet hides its own field behind the keyboard.
    await tester.pumpWidget(
      const UnaApp(
        home: Align(
          alignment: Alignment.bottomCenter,
          child: UnaTextField(placeholder: Text('Under the sheet')),
        ),
      ),
    );
    unawaited(
      showUnaSheet<void>(
        context: tester.element(find.byType(Align).first),
        builder: (context) => const UnaSheet(
          title: Text('New task'),
          child: UnaTextField(
            key: ValueKey('title'),
            placeholder: Text('Title'),
          ),
        ),
      ),
    );
    for (var frame = 0; frame < 14; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await expectFieldsClearTheKeyboard(tester, within: find.byType(UnaSheet));
  });

  testWidgets('a screen that does not scroll fails', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      UnaApp(
        home: UnaScaffold(
          body: UnaPageContainer(child: UnaColumn(children: fields(9))),
        ),
      ),
    );
    await expectLater(
      () => expectFieldsClearTheKeyboard(tester),
      throwsA(isA<TestFailure>()),
    );
    tester.view.resetViewInsets();
    await tester.pump();
    tester.takeException();
  });

  testWidgets('a screen with no room made for the keyboard fails', (
    tester,
  ) async {
    usePhone(tester);
    KeyboardAvoider.debugCheckCoveredFields = false;
    addTearDown(() => KeyboardAvoider.debugCheckCoveredFields = true);
    await tester.pumpWidget(
      const UnaApp(
        home: Align(alignment: Alignment.bottomCenter, child: UnaTextField()),
      ),
    );
    await expectLater(
      () => expectFieldsClearTheKeyboard(tester),
      throwsA(isA<TestFailure>()),
    );
  });

  test('the helper in the keyboard guide matches this file', () {
    String normalise(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
    String helper(String s) {
      final start = s.indexOf('/// Types in every text field');
      final end = s.indexOf('\n}\n', start) + 2;
      expect(start, isNot(-1));
      return normalise(s.substring(start, end));
    }

    final guide = File(
      'skills/una-overview/guides/keyboard.md',
    ).readAsStringSync();
    final here = File('test/skill_keyboard_recipe_test.dart')
        .readAsStringSync();
    expect(helper(guide), helper(here));
  });
}
