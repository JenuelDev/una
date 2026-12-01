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
