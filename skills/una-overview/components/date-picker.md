# Date Picker

A field that shows a date and opens a way to change it, which is a calendar in a popover on a desktop and a calendar or wheels in a bottom sheet on a phone. `presentation` forces either one and `mode` chooses calendar or wheels. `UnaDateRangePicker` picks a first and a last day, `UnaDateWheelPicker` is the wheels on their own, and `UnaDatePickerFormField` and `UnaDateRangePickerFormField` put the pickers in a form.

## A date

Controlled, with `value` and `onChanged`. `min` and `max` bound the choice; tapping the selected day clears it unless `allowDeselection` is false.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A button that shows a date. On a desktop it opens a calendar in a
/// popover; on a phone, in a bottom sheet. A tap on a day chooses it.
class DatePickerSingleExample extends StatefulWidget {
  const DatePickerSingleExample({super.key});

  @override
  State<DatePickerSingleExample> createState() =>
      _DatePickerSingleExampleState();
}

class _DatePickerSingleExampleState extends State<DatePickerSingleExample> {
  DateTime? due;

  @override
  Widget build(BuildContext context) {
    return UnaDatePicker(
      value: due,
      onChanged: (value) => setState(() => due = value),
      min: DateTime.now(),
      placeholder: const Text('Due date'),
    );
  }
}
```

## A range

`UnaDateRangePicker` holds a `DateTimeRange`; `minDays` and `maxDays` bound its length. The popover stays open until the range has both its days.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `UnaDateRangePicker` picks a first and a last day. The popover stays open
/// until the range has both, and closes then; a sheet waits for Done.
class DatePickerRangeExample extends StatefulWidget {
  const DatePickerRangeExample({super.key});

  @override
  State<DatePickerRangeExample> createState() => _DatePickerRangeExampleState();
}

class _DatePickerRangeExampleState extends State<DatePickerRangeExample> {
  DateTimeRange? stay;

  @override
  Widget build(BuildContext context) {
    return UnaDateRangePicker(
      value: stay,
      onChanged: (value) => setState(() => stay = value),
      min: DateTime.now(),
      maxDays: 14,
      placeholder: const Text('Check in - check out'),
    );
  }
}
```

## Calendar and wheels in a sheet

`PickerPresentation.sheet` shows on any screen what a phone gets. On the calendar a tap is the choice; with `UnaDatePickerMode.wheel` the wheels turn a draft that Done reports and Cancel drops.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The phone presentations, forced so they show on any screen: a calendar
/// as wide as the sheet, and wheels for a date far from today.
class DatePickerSheetExample extends StatefulWidget {
  const DatePickerSheetExample({super.key});

  @override
  State<DatePickerSheetExample> createState() => _DatePickerSheetExampleState();
}

class _DatePickerSheetExampleState extends State<DatePickerSheetExample> {
  DateTime? appointment;
  DateTime? birthday = DateTime(1990, 6, 15);

  @override
  Widget build(BuildContext context) {
    return UnaColumn(
      mainAxisSize: MainAxisSize.min,
      gap: GapSize.md,
      children: [
        UnaDatePicker(
          value: appointment,
          onChanged: (value) => setState(() => appointment = value),
          presentation: PickerPresentation.sheet,
          placeholder: const Text('Appointment'),
          title: const Text('Choose a day'),
        ),
        UnaDatePicker(
          value: birthday,
          onChanged: (value) => setState(() => birthday = value),
          presentation: PickerPresentation.sheet,
          mode: UnaDatePickerMode.wheel,
          max: DateTime.now(),
          placeholder: const Text('Date of birth'),
          leading: const PhosphorIcon(PhosphorIconsRegular.cake),
        ),
      ],
    );
  }
}
```

## Wheels in the page

`UnaDateWheelPicker` orders day, month and year the way the locale writes a date. `UnaDateWheelMode.dateAndTime` adds a time, and `monthYear` drops the day.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The wheels on their own, in the page: `UnaDateWheelPicker`, here choosing a
/// day and a time in the next month.
class DatePickerWheelsExample extends StatefulWidget {
  const DatePickerWheelsExample({super.key});

  @override
  State<DatePickerWheelsExample> createState() =>
      _DatePickerWheelsExampleState();
}

class _DatePickerWheelsExampleState extends State<DatePickerWheelsExample> {
  static DateTime _nextHour() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  final DateTime earliest = _nextHour();
  late DateTime pickup = earliest;

  @override
  Widget build(BuildContext context) {
    return UnaDateWheelPicker(
      value: pickup,
      mode: UnaDateWheelMode.dateAndTime,
      minuteInterval: 15,
      min: earliest,
      max: earliest.add(const Duration(days: 30)),
      onChanged: (value) => setState(() => pickup = value),
    );
  }
}
```

## Another trigger

The trigger is a field by default, to sit among the fields of a form; `variant` makes it a button, and `triggerBuilder` any other control. The calendar inside is set on the picker too, with `captionLayout`, `numberOfMonths`, `weekStartsOn`, `showWeekNumbers`, `selectableDayPredicate` and `calendarTheme`.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The trigger restyled, and replaced: `variant` makes the default field a
/// button and `formatDate` writes the date; `triggerBuilder` builds any
/// other control.
class DatePickerTriggerExample extends StatefulWidget {
  const DatePickerTriggerExample({super.key});

  @override
  State<DatePickerTriggerExample> createState() =>
      _DatePickerTriggerExampleState();
}

class _DatePickerTriggerExampleState extends State<DatePickerTriggerExample> {
  DateTime? date = DateTime.now();

  static String _short(DateTime date) =>
      '${date.day}.${date.month}.${date.year}';

  @override
  Widget build(BuildContext context) {
    return UnaRow(
      mainAxisSize: MainAxisSize.min,
      gap: GapSize.md,
      children: [
        UnaDatePicker(
          value: date,
          onChanged: (value) => setState(() => date = value),
          variant: UnaButtonVariant.secondary,
          width: 160,
          formatDate: _short,
          captionLayout: UnaCalendarCaptionLayout.dropdown,
        ),
        UnaDatePicker(
          value: date,
          onChanged: (value) => setState(() => date = value),
          triggerBuilder: (context, value, toggle) => UnaChip(
            leading: const PhosphorIcon(PhosphorIconsRegular.calendarDots),
            label: Text(value == null ? 'Any day' : _short(value)),
            selected: value != null,
            onPressed: toggle,
          ),
        ),
      ],
    );
  }
}
```
