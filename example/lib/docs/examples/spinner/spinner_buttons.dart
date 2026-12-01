import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A spinner takes the colour of what it sits in: a button's content, a
/// line of muted text.
class SpinnerButtonsExample extends StatelessWidget {
  const SpinnerButtonsExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            UnaButton(
              loading: true,
              onPressed: () {},
              child: const Text('Save changes'),
            ),
            UnaButton.secondary(
              onPressed: () {},
              leading: const UnaSpinner.una(),
              child: const Text('Syncing'),
            ),
          ],
        ),
        IconTheme(
          data: IconThemeData(color: theme.colorScheme.mutedForeground),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const UnaSpinner.una(),
              Text('Uploading 3 photos…', style: theme.textTheme.muted),
            ],
          ),
        ),
        // A status pill in the page's ink, the spinner in the colour of
        // its text.
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.foreground,
            borderRadius: theme.radii.full,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 18, 10),
            child: IconTheme(
              data: IconThemeData(color: theme.colorScheme.background),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  const UnaSpinner.una(size: 24),
                  Text(
                    'Working',
                    style: theme.textTheme.small.copyWith(
                      color: theme.colorScheme.background,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
