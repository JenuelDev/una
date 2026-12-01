import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/components/picker.dart';
import 'package:una/una.dart';

import '../../una_harness.dart';

class _Host extends StatefulWidget {
  const _Host({
    this.initial,
    this.presentation = PickerPresentation.auto,
    this.mode = UnaDatePickerMode.calendar,
    this.closeOnSelection,
    this.allowDeselection,
    this.min,
    this.max,
    super.key,
  });

  final DateTime? initial;
  final PickerPresentation presentation;
  final UnaDatePickerMode mode;
  final bool? closeOnSelection;
  final bool? allowDeselection;
  final DateTime? min;
  final DateTime? max;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late DateTime? value = widget.initial;
  final changes = <DateTime?>[];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: UnaDatePicker(
        value: value,
        presentation: widget.presentation,
        mode: widget.mode,
        closeOnSelection: widget.closeOnSelection,
        allowDeselection: widget.allowDeselection,
        min: widget.min,
        max: widget.max,
        // One glyph a cell: the test font is an em wide per glyph.
        calendarTheme: const UnaCalendarTheme(
          dayButtonTextStyle: TextStyle(fontSize: 8),
          selectedDayButtonTextStyle: TextStyle(fontSize: 8),
          dayButtonOutsideMonthTextStyle: TextStyle(fontSize: 8),
        ),
        onChanged: (v) {
          changes.add(v);
          setState(() => value = v);
        },
      ),
    );
  }
}

class _RangeHost extends StatefulWidget {
  const _RangeHost({this.initial, this.numberOfMonths = 1});

  final DateTimeRange? initial;
  final int numberOfMonths;

  @override
  State<_RangeHost> createState() => _RangeHostState();
}

class _RangeHostState extends State<_RangeHost> {
  late DateTimeRange? value = widget.initial;
  final changes = <DateTimeRange?>[];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: UnaDateRangePicker(
        value: value,
        numberOfMonths: widget.numberOfMonths,
        calendarTheme: const UnaCalendarTheme(
          dayButtonTextStyle: TextStyle(fontSize: 8),
          selectedDayButtonTextStyle: TextStyle(fontSize: 8),
          insideRangeDayButtonTextStyle: TextStyle(fontSize: 8),
          dayButtonOutsideMonthTextStyle: TextStyle(fontSize: 8),
        ),
        onChanged: (v) {
          changes.add(v);
          setState(() => value = v);
        },
      ),
    );
  }
}

void main() {
  _HostState host(WidgetTester tester) => tester.state(find.byType(_Host));
  _RangeHostState rangeHost(WidgetTester tester) =>
      tester.state(find.byType(_RangeHost));

  Future<void> rest(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(PickerTrigger).first);
    await rest(tester);
  }

  /// The button of day [day] of the month shown.
  Finder dayOf(int day) => find.descendant(
    of: find.byType(UnaCalendar),
    matching: find.widgetWithText(UnaButton, '$day'),
  );

  final may = DateTime(2024, 5, 15);

  group('UnaDatePickerTheme', () {
    test('a field that closes on a choice', () {
      final picker = UnaThemeData().datePickerTheme;
      expect(picker.buttonVariant, isNull);
      expect(picker.width, 276);
      expect(picker.closeOnSelection, isTrue);
      expect(picker.allowDeselection, isTrue);
    });
  });

  group('the trigger', () {
    Widget form({UnaButtonVariant? variant, DateTime? value}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnaTextField(controller: TextEditingController(text: 'Typed')),
        UnaDatePicker(
          value: value,
          onChanged: (_) {},
          variant: variant,
          expands: true,
        ),
      ],
    );

    for (final (name, style) in [
      ('una', StyleTokens.fluid),
      ('nova', StyleTokens.crisp),
      ('maia', StyleTokens.pebble),
      ('lyra', StyleTokens.sharp),
    ]) {
      testWidgets('$name: is a field among fields, a value as a field '
          'value and a placeholder as a field placeholder', (tester) async {
        for (final formFactor in FormFactor.values) {
          final theme = UnaThemeData(style: style);
          await pumpUna(
            tester,
            Center(
              child: SizedBox(width: 320, child: form(value: may)),
            ),
            theme: theme,
            formFactor: formFactor,
          );
          final resolved = themeOf(tester, find.byType(UnaDatePicker));
          final field = tester.getSize(find.byType(UnaTextField));
          final trigger = tester.getSize(find.byType(PickerTrigger));
          expect(trigger.height, field.height, reason: '$formFactor');
          expect(trigger.height, resolved.style.inputHeight);
          expect(trigger.width, field.width);
          expect(find.byType(UnaButton), findsNothing);
          final typed = tester
              .widget<EditableText>(find.byType(EditableText))
              .style;
          final value = tester
              .renderObject<RenderParagraph>(find.text('May 15th, 2024'))
              .text
              .style!;
          expect(value.fontSize, typed.fontSize);
          expect(value.color, resolved.colorScheme.foreground);

          await tester.pumpWidget(const SizedBox.shrink());
          await pumpUna(
            tester,
            Center(child: SizedBox(width: 320, child: form())),
            theme: theme,
            formFactor: formFactor,
          );
          final placeholder = tester
              .renderObject<RenderParagraph>(find.text('Select date'))
              .text
              .style!;
          expect(placeholder.fontSize, typed.fontSize);
          expect(placeholder.color, resolved.colorScheme.mutedForeground);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }

    testWidgets('a variant makes it that button', (tester) async {
      await pumpUna(
        tester,
        Center(child: form(variant: UnaButtonVariant.outline)),
      );
      final button = tester.widget<UnaButton>(
        find.descendant(
          of: find.byType(PickerTrigger),
          matching: find.byType(UnaButton),
        ),
      );
      expect(button.variant, UnaButtonVariant.outline);
      await open(tester);
      expect(find.byType(UnaCalendar), findsOneWidget);
    });

    testWidgets('the field is one button node, named by what it shows, '
        'and opens from the keyboard', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpUna(tester, Center(child: form(value: may)));
      final node = find.bySemanticsLabel(RegExp('May 15th, 2024'));
      expect(node, findsOneWidget);
      final data = tester.getSemantics(node).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      handle.dispose();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await rest(tester);
      expect(find.byType(UnaCalendar), findsOneWidget);
    });

    testWidgets('disabled, it does not open', (tester) async {
      await pumpUna(
        tester,
        const Center(child: UnaDatePicker(value: null, onChanged: null)),
      );
      await tester.tap(find.byType(PickerTrigger), warnIfMissed: false);
      await rest(tester);
      expect(find.byType(UnaCalendar), findsNothing);
    });
  });

  group('UnaDatePicker', () {
    testWidgets('shows the placeholder, then the date', (tester) async {
      await pumpUna(tester, const _Host());
      expect(find.text('Select date'), findsOneWidget);
      await pumpUna(tester, _Host(key: const ValueKey(1), initial: may));
      expect(find.text('May 15th, 2024'), findsOneWidget);
    });

    testWidgets('on a desktop a tap on a day reports it and closes the '
        'popover', (tester) async {
      await pumpUna(tester, _Host(initial: may));
      await open(tester);
      expect(find.byType(UnaCalendar), findsOneWidget);
      expect(find.byType(UnaSheet), findsNothing);
      await tester.tap(dayOf(20).first);
      await rest(tester);
      expect(host(tester).changes, [DateTime(2024, 5, 20)]);
      expect(find.byType(UnaCalendar), findsNothing);
      expect(find.text('May 20th, 2024'), findsOneWidget);
    });

    testWidgets('closeOnSelection false keeps the popover open', (
      tester,
    ) async {
      await pumpUna(tester, _Host(initial: may, closeOnSelection: false));
      await open(tester);
      await tester.tap(dayOf(20).first);
      await rest(tester);
      expect(host(tester).value, DateTime(2024, 5, 20));
      expect(find.byType(UnaCalendar), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await rest(tester);
      expect(find.byType(UnaCalendar), findsNothing);
    });

    testWidgets('tapping the selected day clears it, unless told not to', (
      tester,
    ) async {
      await pumpUna(tester, _Host(initial: may));
      await open(tester);
      await tester.tap(dayOf(15).first);
      await rest(tester);
      expect(host(tester).changes, [null]);

      await pumpUna(
        tester,
        _Host(key: const ValueKey(2), initial: may, allowDeselection: false),
      );
      await open(tester);
      await tester.tap(dayOf(15).first);
      await rest(tester);
      expect(host(tester).value, may);
    });

    testWidgets('days outside the bounds cannot be chosen', (tester) async {
      await pumpUna(
        tester,
        _Host(
          initial: may,
          min: DateTime(2024, 5, 10),
          max: DateTime(2024, 5, 20),
        ),
      );
      await open(tester);
      expect(tester.widget<UnaButton>(dayOf(9).first).enabled, isFalse);
      expect(tester.widget<UnaButton>(dayOf(10).first).enabled, isTrue);
      expect(tester.widget<UnaButton>(dayOf(20).first).enabled, isTrue);
      expect(tester.widget<UnaButton>(dayOf(21).first).enabled, isFalse);
      // Nor can the calendar leave their months.
      for (final button in tester.widgetList<UnaIconButton>(
        find.descendant(
          of: find.byType(UnaCalendar),
          matching: find.byType(UnaIconButton),
        ),
      )) {
        expect(button.enabled, isFalse);
      }
    });

    testWidgets('on a phone the calendar fills a sheet and a tap chooses', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _Host(initial: may),
        formFactor: FormFactor.mobile,
      );
      await open(tester);
      expect(find.byType(UnaSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(UnaSheet),
          matching: find.text('Select date'),
        ),
        findsOneWidget,
      );
      // Seven cells across the sheet's content: larger than the theme's,
      // and touch targets.
      final theme = themeOf(tester, find.byType(UnaCalendar));
      final cell = tester.getSize(dayOf(20).first);
      expect(cell.width, cell.height);
      expect(cell.width, greaterThan(theme.calendarTheme.dayButtonSize!));
      expect(cell.width, greaterThanOrEqualTo(44));
      expect(tester.getSize(find.byType(UnaCalendar)).width, cell.width * 7);
      // A tap is the choice: there is no Done.
      expect(find.widgetWithText(UnaButton, 'Done'), findsNothing);
      await tester.tap(dayOf(20).first);
      await rest(tester);
      expect(host(tester).changes, [DateTime(2024, 5, 20)]);
      expect(find.byType(UnaSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the sheet has Cancel and Clear', (tester) async {
      await pumpUna(
        tester,
        _Host(initial: may),
        formFactor: FormFactor.mobile,
      );
      await open(tester);
      await tester.tap(find.widgetWithText(UnaButton, 'Cancel'));
      await rest(tester);
      expect(find.byType(UnaSheet), findsNothing);
      expect(host(tester).changes, isEmpty);
      await open(tester);
      await tester.tap(find.widgetWithText(UnaButton, 'Clear'));
      await rest(tester);
      expect(host(tester).changes, [null]);
      // Nothing to clear now.
      await open(tester);
      expect(find.widgetWithText(UnaButton, 'Clear'), findsNothing);
    });

    testWidgets('closeOnSelection false makes the sheet a draft with Done', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _Host(initial: may, closeOnSelection: false),
        formFactor: FormFactor.mobile,
      );
      await open(tester);
      await tester.tap(dayOf(20).first);
      await rest(tester);
      expect(host(tester).changes, isEmpty);
      expect(find.byType(UnaSheet), findsOneWidget);
      await tester.tap(find.widgetWithText(UnaButton, 'Done'));
      await rest(tester);
      expect(host(tester).changes, [DateTime(2024, 5, 20)]);
    });

    testWidgets('wheel mode: a sheet of wheels that Done reports', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _Host(initial: may, mode: UnaDatePickerMode.wheel),
        formFactor: FormFactor.mobile,
      );
      await open(tester);
      expect(find.byType(UnaDateWheelPicker), findsOneWidget);
      expect(find.byType(UnaCalendar), findsNothing);
      final wheel = find.byWidgetPredicate(
        (w) => w is UnaWheelPicker && w.semanticLabel == 'Day',
      );
      final extent = themeOf(tester, wheel).wheelPickerTheme.itemExtent!;
      final gesture = await tester.startGesture(tester.getCenter(wheel));
      await gesture.moveBy(const Offset(0, -20));
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(Offset(0, -extent * 3 / 12));
        await tester.pump(const Duration(milliseconds: 8));
      }
      await gesture.up();
      await rest(tester);
      expect(host(tester).changes, isEmpty);
      await tester.tap(find.widgetWithText(UnaButton, 'Done'));
      await rest(tester);
      expect(host(tester).changes, [DateTime(2024, 5, 18)]);
    });

    testWidgets('wheel mode in a popover takes the date as the wheels turn', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _Host(initial: may, mode: UnaDatePickerMode.wheel),
      );
      await open(tester);
      expect(find.byType(UnaDateWheelPicker), findsOneWidget);
      expect(find.byType(UnaSheet), findsNothing);
      final wheel = find.byWidgetPredicate(
        (w) => w is UnaWheelPicker && w.semanticLabel == 'Day',
      );
      await tester.tap(wheel, kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await rest(tester);
      expect(host(tester).value, DateTime(2024, 5, 16));
    });

    testWidgets('presentation forces either one', (tester) async {
      await pumpUna(
        tester,
        _Host(initial: may, presentation: PickerPresentation.sheet),
      );
      await open(tester);
      expect(find.byType(UnaSheet), findsOneWidget);
      // On a wide screen the sheet's content is held to a readable width.
      expect(
        tester.getSize(find.byType(UnaCalendar)).width,
        lessThanOrEqualTo(420),
      );
      await tester.tap(find.widgetWithText(UnaButton, 'Cancel'));
      await rest(tester);

      await pumpUna(
        tester,
        _Host(
          key: const ValueKey(2),
          initial: may,
          presentation: PickerPresentation.popover,
        ),
        formFactor: FormFactor.mobile,
      );
      await open(tester);
      expect(find.byType(UnaSheet), findsNothing);
      expect(find.byType(UnaCalendar), findsOneWidget);
    });

    testWidgets('builds in every layout, open and closed', (tester) async {
      await expectBuildsInEveryLayout(
        tester,
        (_) => _Host(initial: may),
        check: (layout) async {
          await open(tester);
          expect(tester.takeException(), isNull);
          if (layout.formFactor == FormFactor.mobile) {
            await tester.tap(find.widgetWithText(UnaButton, 'Cancel'));
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          }
          await rest(tester);
        },
      );
    });

    testWidgets('matches goldens', (tester) async {
      await pumpUna(
        tester,
        Center(child: UnaDatePicker(value: null, onChanged: (_) {})),
      );
      await expectLater(
        find.byType(UnaDatePicker),
        matchesGoldenFile('goldens/date_picker.png'),
      );
    });
  });

  group('UnaDateRangePicker', () {
    testWidgets('shows the placeholder, then the range', (tester) async {
      await pumpUna(tester, const _RangeHost());
      expect(find.text('Select dates'), findsOneWidget);
      await pumpUna(
        tester,
        KeyedSubtree(
          key: const ValueKey(1),
          child: _RangeHost(
            initial: DateTimeRange(
              start: DateTime(2024, 5, 10),
              end: DateTime(2024, 5, 16),
            ),
          ),
        ),
      );
      expect(find.text('May 10, 2024 - May 16, 2024'), findsOneWidget);
    });

    testWidgets('in a popover each tap is reported and the second closes it', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _RangeHost(initial: DateTimeRange(start: may)),
      );
      await open(tester);
      await tester.tap(dayOf(22).first);
      await rest(tester);
      expect(
        rangeHost(tester).changes.single,
        DateTimeRange(start: may, end: DateTime(2024, 5, 22)),
      );
      expect(find.byType(UnaCalendar), findsNothing);
    });

    testWidgets('with a range chosen, the popover stays open for a new one', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _RangeHost(
          initial: DateTimeRange(
            start: DateTime(2024, 5, 10),
            end: DateTime(2024, 5, 16),
          ),
        ),
      );
      await open(tester);
      // A tap after the range's last day used to move that day and close
      // the popover on one tap; it starts a new range instead.
      await tester.tap(dayOf(20).first);
      await rest(tester);
      expect(find.byType(UnaCalendar), findsOneWidget);
      await tester.tap(dayOf(24).first);
      await rest(tester);
      expect(rangeHost(tester).changes, [
        DateTimeRange(start: DateTime(2024, 5, 20)),
        DateTimeRange(start: DateTime(2024, 5, 20), end: DateTime(2024, 5, 24)),
      ]);
      expect(find.byType(UnaCalendar), findsNothing);
    });

    testWidgets('a first day in the second month does not move the months', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpUna(
        tester,
        const _RangeHost(numberOfMonths: 2),
      );
      await open(tester);
      final months = find.descendant(
        of: find.byType(UnaCalendar),
        matching: find.textContaining(RegExp(r'\d{4}$')),
      );
      String captions() =>
          tester.widgetList<Text>(months).map((t) => t.data).join(' ');
      final before = captions();
      // The last cell with a 20 is in the second month.
      final day = dayOf(20).last;
      final at = tester.getCenter(day);
      await tester.tap(day);
      await rest(tester);
      expect(captions(), before);
      expect(tester.getCenter(dayOf(20).last), at);
    });

    testWidgets('in a sheet the range is a draft that Done reports', (
      tester,
    ) async {
      await pumpUna(
        tester,
        _RangeHost(initial: DateTimeRange(start: may)),
        formFactor: FormFactor.mobile,
      );
      await open(tester);
      expect(find.byType(UnaSheet), findsOneWidget);
      await tester.tap(dayOf(22).first);
      await rest(tester);
      expect(rangeHost(tester).changes, isEmpty);
      expect(find.byType(UnaSheet), findsOneWidget);
      await tester.tap(find.widgetWithText(UnaButton, 'Done'));
      await rest(tester);
      expect(
        rangeHost(tester).changes.single,
        DateTimeRange(start: may, end: DateTime(2024, 5, 22)),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('focus and semantics', () {
    /// The day whose button has the primary focus.
    DateTime? focusedDay() {
      final label = FocusManager.instance.primaryFocus?.debugLabel;
      const prefix = 'Calendar day ';
      if (label == null || !label.startsWith(prefix)) return null;
      return DateTime.parse(label.substring(prefix.length));
    }

    testWidgets('the selected day takes the focus when the popover opens, '
        'and the arrows move it at once', (tester) async {
      await pumpUna(tester, _Host(initial: may));
      await open(tester);
      expect(focusedDay(), may);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focusedDay(), DateTime(2024, 5, 16));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await rest(tester);
      expect(host(tester).changes, [DateTime(2024, 5, 16)]);
    });

    testWidgets('with no date, today takes it, moved inside the bounds', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await pumpUna(tester, const _Host());
      await open(tester);
      expect(focusedDay(), today);

      final min = today.add(const Duration(days: 40));
      await pumpUna(
        tester,
        _Host(key: const ValueKey('min'), min: min),
      );
      await open(tester);
      expect(focusedDay(), DateTime(min.year, min.month, min.day));
    });

    testWidgets("a range picker's first day takes it", (tester) async {
      await pumpUna(
        tester,
        _RangeHost(
          initial: DateTimeRange(
            start: DateTime(2024, 5, 10),
            end: DateTime(2024, 5, 16),
          ),
        ),
      );
      await open(tester);
      expect(focusedDay(), DateTime(2024, 5, 10));
    });

    testWidgets('the trigger says what it is for and whether it is open', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpUna(tester, _Host(initial: may));
      SemanticsData trigger(String label) =>
          tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();
      var data = trigger('May 15th, 2024');
      expect(data.hint, 'Select date');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isExpanded, Tristate.isFalse);
      await open(tester);
      data = trigger('May 15th, 2024');
      expect(data.flagsCollection.isExpanded, Tristate.isTrue);

      // The default placeholder says it already.
      await pumpUna(tester, const _Host(key: ValueKey('empty')));
      expect(trigger('Select date').hint, '');

      await pumpUna(
        tester,
        Center(
          child: UnaDateRangePicker(
            value: DateTimeRange(
              start: DateTime(2024, 5, 10),
              end: DateTime(2024, 5, 16),
            ),
            onChanged: (_) {},
            variant: UnaButtonVariant.outline,
          ),
        ),
      );
      data = trigger('May 10, 2024 - May 16, 2024');
      expect(data.hint, 'Select dates');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isExpanded, Tristate.isFalse);
      handle.dispose();
    });
  });

  group('form fields', () {
    testWidgets('UnaDatePickerFormField validates and saves', (tester) async {
      final formKey = GlobalKey<UnaFormState>();
      await pumpUna(
        tester,
        Center(
          child: UnaForm(
            key: formKey,
            child: UnaDatePickerFormField(
              id: 'due',
              validator: (v) => v == null ? 'Pick a date' : null,
              calendarTheme: const UnaCalendarTheme(
                dayButtonTextStyle: TextStyle(fontSize: 8),
                dayButtonOutsideMonthTextStyle: TextStyle(fontSize: 8),
              ),
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Pick a date'), findsOneWidget);
      // The failed validation put the focus on the button.
      final focus = FocusManager.instance.primaryFocus!;
      expect(focus.context, isNotNull);
      await open(tester);
      await tester.tap(dayOf(12).first);
      await rest(tester);
      expect(formKey.currentState!.saveAndValidate(), isTrue);
      expect((formKey.currentState!.value['due'] as DateTime).day, 12);
    });

    testWidgets('UnaDateRangePickerFormField holds a range', (tester) async {
      final formKey = GlobalKey<UnaFormState>();
      await pumpUna(
        tester,
        Center(
          child: UnaForm(
            key: formKey,
            child: UnaDateRangePickerFormField(
              id: 'stay',
              initialValue: DateTimeRange(
                start: DateTime(2024, 5, 10),
                end: DateTime(2024, 5, 16),
              ),
            ),
          ),
        ),
      );
      expect(find.text('May 10, 2024 - May 16, 2024'), findsOneWidget);
      expect(formKey.currentState!.saveAndValidate(), isTrue);
      expect(
        formKey.currentState!.value['stay'],
        DateTimeRange(
          start: DateTime(2024, 5, 10),
          end: DateTime(2024, 5, 16),
        ),
      );
    });
  });
}
