# Dialog

A modal window over the page, which is inert beneath it. `showUnaDialog` pushes it and completes with the value it was popped with.

## With a form

A dialog has no close button of its own. Its actions close it, as do Escape and a tap outside. `showCloseButton: true` is for a dialog shown with `barrierDismissible: false` that has no action to leave by.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

const _profile = [
  (title: 'Name', value: 'Alexandru'),
  (title: 'Username', value: 'nank1ro'),
];

class DialogFormExample extends StatelessWidget {
  const DialogFormExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaButton.outline(
      child: const Text('Edit Profile'),
      onPressed: () {
        showUnaDialog<void>(
          context: context,
          builder: (context) => UnaDialog(
            title: const Text('Edit Profile'),
            description: const Text(
              "Make changes to your profile here. Click save when you're "
              'done.',
            ),
            // A dialog has no close button of its own, so its actions are
            // the way out — next to Escape and a tap outside.
            actions: [
              UnaButton.outline(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              UnaButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Save changes'),
              ),
            ],
            style: UnaDialogTheme(
              crossAxisAlignment: CrossAxisAlignment.stretch,
            ),
            child: SizedBox(
              width: 375,
              child: UnaColumn(
                mainAxisSize: MainAxisSize.min,
                gap: GapSize.lg,
                children: [
                  for (final field in _profile)
                    UnaRow(
                      gap: GapSize.lg,
                      children: [
                        Expanded(
                          child: Text(
                            field.title,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.small,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: UnaTextField(initialValue: field.value),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Alert dialog

`UnaDialog.alert` asks a question that needs an answer, with an action for each.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class DialogAlertExample extends StatelessWidget {
  const DialogAlertExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaButton.outline(
      child: const Text('Delete account'),
      onPressed: () {
        showUnaDialog<bool>(
          context: context,
          builder: (context) => UnaDialog.alert(
            title: const Text('Are you absolutely sure?'),
            description: const Text(
              'This action cannot be undone. This will permanently delete '
              'your account and remove your data from our servers.',
            ),
            actions: [
              UnaButton.outline(
                child: const Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              UnaButton(
                child: const Text('Continue'),
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        );
      },
    );
  }
}
```
