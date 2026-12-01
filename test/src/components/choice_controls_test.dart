import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

import '../../una_harness.dart';

void main() {
  group('Checkbox tristate', () {
    testWidgets('null is the mixed state: a filled box with a dash', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpUna(
        tester,
        Center(
          child: UnaCheckbox(
            value: null,
            tristate: true,
            onChanged: (_) {},
            label: const Text('All'),
          ),
        ),
      );
      expect(find.byIcon(PhosphorIconsBold.minus), findsOneWidget);
      expect(
        tester.getSemantics(
          find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.mixed != null,
          ),
        ),
        containsSemantics(isCheckStateMixed: true),
      );
      handle.dispose();
    });

    testWidgets('a tap on a mixed box checks it, then it toggles', (
      tester,
    ) async {
      bool? value;
      final reported = <bool>[];
      await pumpUna(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: UnaCheckbox(
              value: value,
              tristate: true,
              label: const Text('All'),
              onChanged: (v) {
                reported.add(v);
                setState(() => value = v);
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('All'));
      await settle(tester);
      await tester.tap(find.text('All'));
      await settle(tester);
      await tester.tap(find.text('All'));
      await settle(tester);
      expect(reported, [true, false, true]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the keyboard toggles it too', (tester) async {
      bool? value;
      await pumpUna(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: UnaCheckbox(
              value: value,
              tristate: true,
              autofocus: true,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(tester);
      expect(value, isTrue);
    });

    test('a two-state checkbox may not be null', () {
      expect(
        () => UnaCheckbox(value: null, onChanged: (_) {}),
        throwsAssertionError,
      );
    });

    testWidgets('a two-state checkbox has no mixed semantics and no dash', (
      tester,
    ) async {
      await pumpUna(
        tester,
        Center(child: UnaCheckbox(value: true, onChanged: (_) {})),
      );
      expect(find.byIcon(PhosphorIconsBold.minus), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.mixed != null,
        ),
        findsNothing,
      );
    });
  });

  group('control affinity', () {
    for (final direction in TextDirection.values) {
      testWidgets('leading puts the control first, trailing last '
          '(${direction.name})', (tester) async {
        for (final affinity in ControlAffinity.values) {
          await pumpUna(
            tester,
            Center(
              child: Column(
                key: ValueKey(affinity),
                mainAxisSize: MainAxisSize.min,
                children: [
                  UnaCheckbox(
                    value: true,
                    onChanged: (_) {},
                    controlAffinity: affinity,
                    label: const Text('check'),
                    description: const Text('more'),
                  ),
                  UnaSwitch(
                    value: true,
                    onChanged: (_) {},
                    controlAffinity: affinity,
                    label: const Text('switch'),
                    description: const Text('more'),
                  ),
                  UnaRadioGroup<int>(
                    onChanged: (_) {},
                    initialValue: 1,
                    items: [
                      UnaRadio(
                        value: 1,
                        controlAffinity: affinity,
                        label: const Text('radio'),
                        description: const Text('more'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            textDirection: direction,
          );
          final ltr = direction == TextDirection.ltr;
          final controlFirst = affinity == ControlAffinity.leading;
          for (final (type, label) in [
            (UnaCheckbox, 'check'),
            (UnaSwitch, 'switch'),
            (UnaRadio<int>, 'radio'),
          ]) {
            final whole = tester.getRect(find.byType(type));
            final text = tester.getRect(find.text(label));
            // The label hugs the far side from the control, and the gap is
            // on the control's side of it.
            final textAtRight = controlFirst == ltr;
            if (textAtRight) {
              expect(text.right, closeTo(whole.right, .5), reason: '$type');
              expect(text.left - whole.left, greaterThan(16), reason: '$type');
            } else {
              expect(text.left, closeTo(whole.left, .5), reason: '$type');
              expect(
                whole.right - text.right,
                greaterThan(16),
                reason: '$type',
              );
            }
          }
          expect(tester.takeException(), isNull);
        }
      });
    }
  });

  group('label and description', () {
    Widget controls({required bool withLabel}) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          UnaCheckbox(
            value: true,
            onChanged: (_) {},
            label: withLabel ? const Text('check') : null,
            description: const Text('check more'),
          ),
          UnaSwitch(
            value: true,
            onChanged: (_) {},
            label: withLabel ? const Text('switch') : null,
            description: const Text('switch more'),
          ),
          UnaRadioGroup<int>(
            onChanged: (_) {},
            initialValue: 1,
            items: [
              UnaRadio(
                value: 1,
                label: withLabel ? const Text('radio') : null,
                description: const Text('radio more'),
              ),
            ],
          ),
        ],
      ),
    );

    TextStyle styleOf(WidgetTester tester, String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style;

    testWidgets('the checkbox, the switch and the radio style them alike', (
      tester,
    ) async {
      await pumpUna(tester, controls(withLabel: true));
      final theme = UnaTheme.of(tester.element(find.text('check')));
      final label = styleOf(tester, 'check');
      final description = styleOf(tester, 'check more');
      expect(label.color, theme.colorScheme.foreground);
      expect(label.fontWeight, FontWeight.w500);
      expect(
        description.color,
        theme.textTheme.muted.color ?? theme.colorScheme.mutedForeground,
      );
      for (final name in ['switch', 'radio']) {
        expect(styleOf(tester, name), label, reason: name);
        // The radio's description once took the bare muted style.
        expect(styleOf(tester, '$name more'), description, reason: name);
      }
    });

    testWidgets('a description shows without a label on all three', (
      tester,
    ) async {
      await pumpUna(tester, controls(withLabel: false));
      final description = styleOf(tester, 'check more');
      // The switch and the radio used to drop it.
      for (final name in ['switch', 'radio']) {
        expect(find.text('$name more'), findsOneWidget, reason: name);
        expect(styleOf(tester, '$name more'), description, reason: name);
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('UnaRadioGroup value', () {
    Widget group({
      int? value,
      int? initialValue,
      ValueChanged<int>? onChanged,
      bool enabled = true,
    }) => Center(
      child: UnaRadioGroup<int>(
        value: value,
        initialValue: initialValue,
        onChanged: onChanged,
        enabled: enabled,
        items: const [
          UnaRadio(value: 1, label: Text('one')),
          UnaRadio(value: 2, label: Text('two')),
          UnaRadio(value: 3, label: Text('three')),
        ],
      ),
    );

    bool checked(WidgetTester tester, String label) => tester
        .widget<Semantics>(
          find.descendant(
            of: find.ancestor(
              of: find.text(label),
              matching: find.byType(UnaRadio<int>),
            ),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.checked != null,
            ),
          ),
        )
        .properties
        .checked!;

    testWidgets('controlled: shows the value it is given and waits for it', (
      tester,
    ) async {
      final reported = <int>[];
      await pumpUna(tester, group(value: 1, onChanged: reported.add));
      expect(checked(tester, 'one'), isTrue);
      await tester.tap(find.text('two'));
      await settle(tester);
      expect(reported, [2]);
      // The parent did not take it.
      expect(checked(tester, 'one'), isTrue);
      expect(checked(tester, 'two'), isFalse);
      await pumpUna(tester, group(value: 3, onChanged: reported.add));
      expect(checked(tester, 'three'), isTrue);
      expect(reported, [2]);
    });

    testWidgets('uncontrolled: keeps its own value from initialValue', (
      tester,
    ) async {
      final reported = <int>[];
      await pumpUna(
        tester,
        group(initialValue: 1, onChanged: reported.add),
      );
      await tester.tap(find.text('two'));
      await settle(tester);
      expect(checked(tester, 'two'), isTrue);
      expect(checked(tester, 'one'), isFalse);
      expect(reported, [2]);
    });

    testWidgets('a disabled group reports nothing', (tester) async {
      final reported = <int>[];
      await pumpUna(
        tester,
        group(initialValue: 1, onChanged: reported.add, enabled: false),
      );
      await tester.tap(find.text('two'), warnIfMissed: false);
      await settle(tester);
      expect(reported, isEmpty);
    });

    testWidgets('maybeOf lets any widget be an option', (tester) async {
      await pumpUna(
        tester,
        Center(
          child: UnaRadioGroup<String>(
            onChanged: (_) {},
            initialValue: 'a',
            items: [
              for (final option in ['a', 'b'])
                Builder(
                  builder: (context) {
                    final scope = UnaRadioGroup.maybeOf<String>(context)!;
                    return UnaChip(
                      label: Text('option $option'),
                      selected: scope.value == option,
                      onSelected: (_) => scope.select(option),
                    );
                  },
                ),
            ],
          ),
        ),
      );
      UnaChip chip(String option) =>
          tester.widget(find.widgetWithText(UnaChip, 'option $option'));
      expect(chip('a').selected, isTrue);
      await tester.tap(find.text('option b'));
      await settle(tester);
      expect(chip('b').selected, isTrue);
      expect(chip('a').selected, isFalse);
    });

    testWidgets('outside a group maybeOf is null', (tester) async {
      await pumpUna(
        tester,
        Builder(
          builder: (context) {
            expect(UnaRadioGroup.maybeOf<int>(context), isNull);
            return const SizedBox();
          },
        ),
      );
    });
  });

  group('UnaRadioGroupFormField', () {
    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<UnaFormState>();
      await pumpUna(
        tester,
        Center(
          child: UnaForm(
            key: formKey,
            child: UnaRadioGroupFormField<String>(
              id: 'plan',
              validator: (v) => v == null ? 'Pick one' : null,
              items: const [
                UnaRadio(value: 'free', label: Text('Free')),
                UnaRadio(value: 'pro', label: Text('Pro')),
              ],
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Pick one'), findsOneWidget);
      await tester.tap(find.text('Pro'));
      await settle(tester);
      expect(formKey.currentState!.saveAndValidate(), isTrue);
      expect(formKey.currentState!.value['plan'], 'pro');
      formKey.currentState!.reset();
      await settle(tester);
      expect(formKey.currentState!.validate(), isFalse);
    });
  });
}
