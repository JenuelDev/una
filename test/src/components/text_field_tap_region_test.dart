import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// The whole field is the text field's tap region, as Material's is, not
/// only its line of text: in a browser a touch outside the region takes
/// the focus away, so a long press on the field's padding (where Safari's
/// Paste callout is asked for) closed the keyboard instead.
void main() {
  testWidgets('a tap on the padding is not a tap outside', (tester) async {
    var outside = 0;
    await tester.pumpWidget(
      UnaApp(
        theme: UnaThemeData(),
        home: UnaScaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: UnaTextField(
                autofocus: true,
                leading: const SizedBox.square(dimension: 16),
                onTapOutside: (_) => outside++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final field = tester.getRect(find.byType(Decorator).first);
    final text = tester.getRect(find.byType(EditableText));
    expect(text.top, greaterThan(field.top + 2));
    expect(text.left, greaterThan(field.left + 2));

    // Above the line, below it, and beside the leading widget.
    for (final point in [
      Offset(text.center.dx, field.top + 2),
      Offset(text.center.dx, field.bottom - 2),
      Offset(field.left + 2, field.center.dy),
    ]) {
      await tester.tapAt(point);
      await tester.pump();
    }
    expect(outside, 0);

    await tester.tapAt(field.bottomCenter + const Offset(0, 40));
    await tester.pump();
    expect(outside, 1);
  });

  // The selection handles are in Flutter's `EditableText` group, as is a
  // field that names no group of its own. With a group of the field's own,
  // a touch on a handle was a tap outside, which in a browser on a phone
  // takes the focus away: the selection could not be dragged.
  testWidgets('a touch on a selection handle is not a tap outside', (
    tester,
  ) async {
    var outside = 0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      UnaApp(
        theme: UnaThemeData(),
        home: UnaScaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: UnaTextField(
                focusNode: focusNode,
                initialValue: 'hello brave new world',
                onTapOutside: (_) => outside++,
              ),
            ),
          ),
        ),
      ),
    );

    final text = tester.getRect(find.byType(EditableText));
    final word = Offset(text.left + 4, text.center.dy);
    await tester.tapAt(word);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(word);
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, isTrue);

    final handles = find.byWidgetPredicate(
      (w) => '${w.runtimeType}' == '_SelectionHandleOverlay',
    );
    expect(handles, findsWidgets);
    final handle = tester.getRect(
      find
          .descendant(
            of: handles.last,
            matching: find.byType(RawGestureDetector),
          )
          .first,
    );
    await tester.tapAt(handle.center);
    await tester.pump();
    expect(outside, 0);
    expect(focusNode.hasFocus, isTrue);
  });
}
