# Alert

Displays a callout for user attention.

## Default

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class AlertDefaultExample extends StatelessWidget {
  const AlertDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 576),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          UnaAlert(
            icon: PhosphorIcon(PhosphorIconsRegular.checkCircle),
            title: Text('Success! Your changes have been saved'),
            description: Text(
              'This is an alert with icon, title and description.',
            ),
          ),
          UnaAlert(
            icon: PhosphorIcon(PhosphorIconsRegular.popcorn),
            title: Text(
              'This Alert has a title and an icon. No description.',
            ),
          ),
          UnaAlert.destructive(
            icon: PhosphorIcon(PhosphorIconsRegular.warningCircle),
            title: Text('Unable to process your payment.'),
            description: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text('Please verify your billing information and try again.'),
                Text('• Check your card details'),
                Text('• Ensure sufficient funds'),
                Text('• Verify billing address'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## Destructive

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class AlertDestructiveExample extends StatelessWidget {
  const AlertDestructiveExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 576),
      child: const UnaAlert.destructive(
        icon: PhosphorIcon(PhosphorIconsRegular.warningCircle),
        title: Text('Error'),
        description: Text('Your session has expired. Please log in again.'),
      ),
    );
  }
}
```

## Success, warning and info

`UnaAlertVariant.success`, `.warning` and `.info` are tinted with the scheme's `success`, `warning` and `tint` colours and bring an icon of their own; `icon` replaces it. The default and destructive alerts show an icon only when given one.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class AlertVariantsExample extends StatelessWidget {
  const AlertVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: const UnaColumn(
        gap: GapSize.md,
        mainAxisSize: MainAxisSize.min,
        children: [
          UnaAlert(
            variant: UnaAlertVariant.success,
            title: Text('Payment received'),
            description: Text('A receipt is on its way to your inbox.'),
          ),
          UnaAlert(
            variant: UnaAlertVariant.warning,
            title: Text('Your trial ends in 3 days'),
            description: Text('Add a payment method to keep your projects.'),
          ),
          UnaAlert(
            variant: UnaAlertVariant.info,
            title: Text('A new version is available'),
            description: Text('Reload the page to get the latest changes.'),
          ),
        ],
      ),
    );
  }
}
```

## Dismissible

With `onDismissed` the alert has a close button. Pressing it folds the alert away and then calls `onDismissed`, where the parent must stop building it.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class AlertDismissibleExample extends StatefulWidget {
  const AlertDismissibleExample({super.key});

  @override
  State<AlertDismissibleExample> createState() =>
      _AlertDismissibleExampleState();
}

class _AlertDismissibleExampleState extends State<AlertDismissibleExample> {
  var _shown = true;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: UnaColumn(
        gap: GapSize.md,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_shown)
            UnaAlert(
              variant: UnaAlertVariant.info,
              title: const Text('Scheduled maintenance'),
              description: const Text(
                'Una Social will be read-only on Saturday from 02:00 to 03:00.',
              ),
              // Called once the alert has folded away.
              onDismissed: () => setState(() => _shown = false),
            )
          else
            UnaButton.outline(
              onPressed: () => setState(() => _shown = true),
              child: const Text('Show it again'),
            ),
        ],
      ),
    );
  }
}
```
