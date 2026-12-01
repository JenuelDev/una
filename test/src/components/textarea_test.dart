import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/text_field.dart';
import 'package:una/src/components/textarea.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(body: child),
    );
  }

  group('Textarea', () {
    testWidgets('Textarea matches golden', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const UnaTextarea(
            placeholder: Text('Enter your message'),
          ),
        ),
      );

      await expectLater(
        find.byType(UnaTextarea),
        matchesGoldenFile('goldens/textarea.png'),
      );
    });

    test('a style with no line height counts lines of 20/14 its size', () {
      // 14-point text on a 20-point line: four lines in 80 points, not
      // one (the fallback was once written 20 / 4, a 70-point line).
      expect(textareaLineCount(const TextStyle(fontSize: 14), 80), 4);
      expect(textareaLineCount(const TextStyle(fontSize: 14), 100), 5);
      // 28-point text on a 40-point line.
      expect(textareaLineCount(const TextStyle(fontSize: 28), 120), 3);
      // No size either: the 14-point default.
      expect(textareaLineCount(const TextStyle(), 60), 3);
      // A height of its own is used as it is.
      expect(
        textareaLineCount(const TextStyle(fontSize: 10, height: 2), 100),
        5,
      );
      // Never fewer than one line.
      expect(textareaLineCount(const TextStyle(fontSize: 14), 5), 1);
    });

    testWidgets('its field is given the lines that fit in its height', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const UnaTextarea(
            minHeight: 120,
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
        ),
      );
      final field = tester.widget<UnaTextField>(find.byType(UnaTextField));
      // 120 / (15 * 1.6) = 5.
      expect(field.maxLines, 5);
      expect(field.minLines, 5);
    });
  });
}
