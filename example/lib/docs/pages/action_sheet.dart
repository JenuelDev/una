import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/action_sheet/action_sheet_basic.dart';
import 'package:example/docs/examples/action_sheet/action_sheet_confirm.dart';
import 'package:example/docs/examples/action_sheet/action_sheet_inline.dart';

final actionSheetDoc = ComponentDoc(
  slug: 'action_sheet',
  title: 'Action Sheet',
  description:
      'A short list of choices about the thing just touched. '
      '`showUnaActionSheet` presents it as the form factor expects, which '
      'is a sheet from the bottom on a phone and a menu or a small dialog '
      'on a desktop.',
  examples: [
    ComponentExample(
      id: 'action_sheet_basic',
      title: 'From a button',
      description:
          'Pass the global rectangle of the control that opened it as '
          '`anchorRect` and a desktop shows a menu there; without it, a '
          'dialog. A phone ignores it and shows a sheet with a Cancel row; '
          'a drag down, a tap outside and the back button cancel too. The '
          'future completes with the chosen action\'s `value`, or null.',
      builder: (_) => const ActionSheetBasicExample(),
    ),
    ComponentExample(
      id: 'action_sheet_confirm',
      title: 'A decision',
      description:
          '`isDefault` makes one action heavier, `destructive` paints one '
          'in the destructive colour, and `cancelLabel` renames the way out.',
      builder: (_) => const ActionSheetConfirmExample(),
    ),
    ComponentExample(
      id: 'action_sheet_inline',
      title: 'The list on its own',
      description:
          '`UnaActionSheet` is the list without the presentation, for a card, '
          'a popover or a route of your own; `onSelected` decides what a '
          'choice does.',
      builder: (_) => const ActionSheetInlineExample(),
      minPreviewHeight: 300,
    ),
  ],
);
