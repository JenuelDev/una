import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/dialog/dialog_alert.dart';
import 'package:example/docs/examples/dialog/dialog_form.dart';

final dialogDoc = ComponentDoc(
  slug: 'dialog',
  title: 'Dialog',
  description:
      'A modal window over the page, which is inert beneath it. '
      '`showUnaDialog` pushes it and completes with the value it was popped '
      'with.',
  examples: [
    ComponentExample(
      id: 'dialog_form',
      title: 'With a form',
      description:
          'A dialog has no close button of its own. Its actions close it, '
          'as do Escape and a tap outside. `showCloseButton: true` '
          'is for a dialog shown with `barrierDismissible: false` that has no '
          'action to leave by.',
      builder: (_) => const DialogFormExample(),
    ),
    ComponentExample(
      id: 'dialog_alert',
      title: 'Alert dialog',
      description:
          '`UnaDialog.alert` asks a question that needs an answer, with an '
          'action for each.',
      builder: (_) => const DialogAlertExample(),
    ),
  ],
);
