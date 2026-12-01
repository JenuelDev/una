import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/command/command_dialog.dart';
import 'package:example/docs/examples/command/command_inline.dart';

final commandDoc = ComponentDoc(
  slug: 'command',
  title: 'Command',
  description:
      'A command palette, which is a search field over grouped '
      '`UnaCommandItem`s, filtered as you type and walked with the keyboard.',
  examples: [
    ComponentExample(
      id: 'command_inline',
      title: 'Inline',
      description:
          'The arrow keys move the highlight, Home and End jump to the '
          'ends, Enter chooses; the focus stays in the search field. '
          '`keywords` let an item match terms its label does not '
          'contain.',
      builder: (_) => const CommandInlineExample(),
    ),
    ComponentExample(
      id: 'command_dialog',
      title: 'Dialog',
      description:
          '`showUnaCommandDialog` opens the palette over the page, the ⌘K '
          'pattern. Its future completes with the chosen item\'s `value`, '
          'or null when dismissed. Binding the shortcut is up to the app.',
      builder: (_) => const CommandDialogExample(),
    ),
  ],
);
