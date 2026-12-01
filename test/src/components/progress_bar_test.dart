import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/progress_bar.dart';

void main() {
  // Helper method to create a test widget wrapped in UnaApp and Scaffold
  Widget createTestWidget(Widget child) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(body: child),
    );
  }

  group('UnaProgressBar', () {
    testWidgets('UnaProgressBar indeterminate matches goldens', (tester) async {
      await tester.pumpWidget(createTestWidget(const UnaProgressBar()));

      await expectLater(
        find.byType(UnaProgressBar),
        matchesGoldenFile('goldens/progress_indeterminate.png'),
      );
    });

    testWidgets('UnaProgressBar determinate matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const UnaProgressBar(value: 0.5)),
      );

      await expectLater(
        find.byType(UnaProgressBar),
        matchesGoldenFile('goldens/progress_determinate.png'),
      );
    });

    testWidgets('announces a percentage, as a UnaProgressRing does, or the '
        'value it is given', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        createTestWidget(
          const UnaProgressBar(value: .42, semanticLabel: 'Upload'),
        ),
      );
      expect(
        tester.getSemantics(find.byType(UnaProgressBar)),
        matchesSemantics(label: 'Upload', value: '42%'),
      );
      await tester.pumpWidget(
        createTestWidget(
          const UnaProgressBar(
            value: .42,
            semanticLabel: 'Upload',
            semanticValue: 'Almost half',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(UnaProgressBar)),
        matchesSemantics(label: 'Upload', value: 'Almost half'),
      );
      handle.dispose();
    });

    testWidgets('goes indeterminate, determinate and indeterminate again, '
        'and rests while determinate', (tester) async {
      final value = ValueNotifier<double?>(null);
      addTearDown(value.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ValueListenableBuilder<double?>(
            valueListenable: value,
            builder: (context, v, _) => UnaProgressBar(value: v),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      value.value = .5;
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      value.value = null;
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      value.value = .2;
      await tester.pumpAndSettle();
    });
  });
}
