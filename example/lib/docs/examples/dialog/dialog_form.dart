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
