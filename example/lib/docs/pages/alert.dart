import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/alert/alert_default.dart';
import 'package:example/docs/examples/alert/alert_destructive.dart';
import 'package:example/docs/examples/alert/alert_dismissible.dart';
import 'package:example/docs/examples/alert/alert_variants.dart';

final alertDoc = ComponentDoc(
  slug: 'alert',
  title: 'Alert',
  description: 'Displays a callout for user attention.',
  examples: [
    ComponentExample(
      id: 'alert_default',
      title: 'Default',
      builder: (_) => const AlertDefaultExample(),
    ),
    ComponentExample(
      id: 'alert_destructive',
      title: 'Destructive',
      builder: (_) => const AlertDestructiveExample(),
    ),
    ComponentExample(
      id: 'alert_variants',
      title: 'Success, warning and info',
      description:
          '`UnaAlertVariant.success`, `.warning` and `.info` are tinted with '
          'the scheme\'s `success`, `warning` and `tint` colours and bring '
          'an icon of their own; `icon` replaces it. The default and '
          'destructive alerts show an icon only when given one.',
      minPreviewHeight: 300,
      builder: (_) => const AlertVariantsExample(),
    ),
    ComponentExample(
      id: 'alert_dismissible',
      title: 'Dismissible',
      description:
          'With `onDismissed` the alert has a close button. Pressing it '
          'folds the alert away and then calls `onDismissed`, where the '
          'parent must stop building it.',
      builder: (_) => const AlertDismissibleExample(),
    ),
  ],
);
