import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonStyleExample extends StatelessWidget {
  const ButtonStyleExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    // The green is dark in a light theme and pale in a dark one.
    final onSuccess = UnaColorScheme.contrastingForeground(scheme.success);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // New corners: the outline and the focus ring follow them.
        UnaButton.outline(
          style: UnaButtonTheme(
            decoration: theme.buttonDecoration(radius: theme.radii.full),
          ),
          onPressed: () {},
          child: const Text('Follow'),
        ),
        // Colours for each state; the rest is still the primary button.
        UnaButton(
          style: UnaButtonTheme(
            backgroundColor: scheme.success,
            hoverBackgroundColor: scheme.success.withValues(alpha: .85),
            foregroundColor: onSuccess,
            hoverForegroundColor: onSuccess,
          ),
          onPressed: () {},
          leading: const PhosphorIcon(PhosphorIconsRegular.check),
          child: const Text('Approve'),
        ),
        // A fixed width, with the label at the start.
        UnaButton.secondary(
          style: const UnaButtonTheme(
            width: 200,
            mainAxisAlignment: MainAxisAlignment.start,
          ),
          onPressed: () {},
          leading: const PhosphorIcon(PhosphorIconsRegular.folder),
          child: const Text('Documents'),
        ),
      ],
    );
  }
}
