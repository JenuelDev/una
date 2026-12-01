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
