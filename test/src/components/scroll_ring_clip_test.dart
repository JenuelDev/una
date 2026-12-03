import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

import '../../frame_sampler.dart';

/// A sheet and a dialog scroll what they hold in a scroll view that is as
/// wide as the content, with their padding around it. A scroll view clips
/// to its box once its content overflows, so a field's focus ring, which is
/// painted outside the field, was cut off at both sides (and over the first
/// field, and under the last). They clip by their own edges instead.
///
/// The pixels are read off the screen: the ring is there or it is not.
void main() {
  /// A field first in content far taller than the screen, so the surface
  /// scrolls, which is when its scroll view clips.
  Widget tallContent() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      UnaTextField(placeholder: Text('Name')),
      SizedBox(height: 2000),
    ],
  );

  /// The colours just outside the field's border box, at the middle of its
  /// start, end and top edges: where the ring is.
  Future<List<Color>> aroundField(WidgetTester tester, FrameSampler sampler) {
    final box = tester.getRect(find.byType(UnaTextField));
    return sampler.pixels(tester, [
      Offset(box.left - 2, box.center.dy),
      Offset(box.right + 1, box.center.dy),
      Offset(box.center.dx, box.top - 2),
    ]);
  }

  Future<void> expectRingAllAround(
    WidgetTester tester,
    FrameSampler sampler,
  ) async {
    final before = await aroundField(tester, sampler);
    await tester.tap(find.byType(UnaTextField));
    // The ring fades in.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final after = await aroundField(tester, sampler);
    for (var i = 0; i < before.length; i++) {
      expect(
        after[i],
        isNot(before[i]),
        reason:
            'the focus ring is not painted at the '
            '${['start', 'end', 'top'][i]} edge of the field',
      );
    }
  }

  testWidgets("a sheet's scrolling content keeps a field's focus ring whole", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sampler = FrameSampler();
    await tester.pumpWidget(
      sampler.wrap(
        UnaApp(
          theme: UnaThemeData(),
          home: Builder(
            builder: (context) => UnaScaffold(
              body: Center(
                child: UnaButton(
                  onPressed: () => showUnaSheet<void>(
                    context: context,
                    builder: (context) => UnaSheet(
                      title: const Text('Create post'),
                      child: tallContent(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await expectRingAllAround(tester, sampler);
  });

  testWidgets("a dialog's scrolling content keeps a field's focus ring whole", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(900, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sampler = FrameSampler();
    await tester.pumpWidget(
      sampler.wrap(
        UnaApp(
          theme: UnaThemeData(),
          home: Builder(
            builder: (context) => UnaScaffold(
              body: Center(
                child: UnaButton(
                  onPressed: () => showUnaDialog<void>(
                    context: context,
                    builder: (context) => UnaDialog(
                      title: const Text('Rename'),
                      child: tallContent(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await expectRingAllAround(tester, sampler);
  });
}
