import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Stacked primary and secondary actions with `UnaColumn` spacing.
/// the footer pattern used in dialogs and forms.
class LayoutFormActionsExample extends StatelessWidget {
  const LayoutFormActionsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: UnaCard(
        title: const Text('Schedule payout'),
        description: const Text('Confirm the transfer details below.'),
        child: UnaColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            const UnaTextField(
              placeholder: Text('Amount'),
            ),
            UnaButton(onPressed: () {}, child: const Text('Schedule')),
            UnaButton.outline(
              onPressed: () {},
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
