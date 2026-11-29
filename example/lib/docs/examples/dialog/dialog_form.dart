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
    final theme = Theme.of(context);
    return Button.outline(
      child: const Text('Edit Profile'),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => Dialog(
            title: const Text('Edit Profile'),
            description: const Text(
              "Make changes to your profile here. Click save when you're "
              'done.',
            ),
            // A dialog has no close button of its own, so its actions are
            // the way out — next to Escape and a tap outside.
            actions: [
              Button.outline(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              Button(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Save changes'),
              ),
            ],
            style: DialogTheme(crossAxisAlignment: CrossAxisAlignment.stretch),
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
                          child: TextField(initialValue: field.value),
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
