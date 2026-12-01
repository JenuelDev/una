import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/date_picker/date_picker_range.dart';
import 'package:example/docs/examples/date_picker/date_picker_sheet.dart';
import 'package:example/docs/examples/date_picker/date_picker_single.dart';
import 'package:example/docs/examples/date_picker/date_picker_trigger.dart';
import 'package:example/docs/examples/date_picker/date_picker_wheels.dart';

final datePickerDoc = ComponentDoc(
  slug: 'date_picker',
  title: 'Date Picker',
  description:
      'A field that shows a date and opens a way to change it, which is a '
      'calendar in a popover on a desktop and a calendar or wheels in a '
      'bottom sheet on a phone. `presentation` forces either one and '
      '`mode` chooses calendar or wheels. `UnaDateRangePicker` picks a '
      'first and a last day, `UnaDateWheelPicker` is the wheels on their '
      'own, and `UnaDatePickerFormField` and `UnaDateRangePickerFormField` put '
      'the pickers in a form.',
  examples: [
    ComponentExample(
      id: 'date_picker_single',
      title: 'A date',
      description:
          'Controlled, with `value` and `onChanged`. `min` and `max` bound the '
          'choice; tapping the selected day clears it unless '
          '`allowDeselection` is false.',
      builder: (_) => const DatePickerSingleExample(),
    ),
    ComponentExample(
      id: 'date_picker_range',
      title: 'A range',
      description:
          '`UnaDateRangePicker` holds a `DateTimeRange`; `minDays` and '
          '`maxDays` bound its length. The popover stays open until the '
          'range has both its days.',
      builder: (_) => const DatePickerRangeExample(),
    ),
    ComponentExample(
      id: 'date_picker_sheet',
      title: 'Calendar and wheels in a sheet',
      description:
          '`PickerPresentation.sheet` shows on any screen what a phone '
          'gets. On the calendar a tap is the choice; with '
          '`UnaDatePickerMode.wheel` the wheels turn a draft that Done reports '
          'and Cancel drops.',
      builder: (_) => const DatePickerSheetExample(),
    ),
    ComponentExample(
      id: 'date_picker_wheels',
      title: 'Wheels in the page',
      description:
          '`UnaDateWheelPicker` orders day, month and year the way the '
          'locale writes a date. `UnaDateWheelMode.dateAndTime` adds a time, '
          'and `monthYear` drops the day.',
      minPreviewHeight: 340,
      builder: (_) => const DatePickerWheelsExample(),
    ),
    ComponentExample(
      id: 'date_picker_trigger',
      title: 'Another trigger',
      description:
          'The trigger is a field by default, to sit among the fields of a '
          'form; `variant` makes it a button, and `triggerBuilder` any '
          'other control. The calendar inside is set on the picker too, '
          'with `captionLayout`, `numberOfMonths`, `weekStartsOn`, '
          '`showWeekNumbers`, `selectableDayPredicate` and '
          '`calendarTheme`.',
      builder: (_) => const DatePickerTriggerExample(),
    ),
  ],
);
