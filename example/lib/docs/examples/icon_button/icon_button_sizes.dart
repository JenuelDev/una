import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class IconButtonSizesExample extends StatelessWidget {
  const IconButtonSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaIconButton.outline(
          size: UnaButtonSize.sm,
          tooltip: 'Add',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        ),
        UnaIconButton.outline(
          tooltip: 'Add',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        ),
        UnaIconButton.outline(
          size: UnaButtonSize.lg,
          tooltip: 'Add',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        ),
        // Anything else is the style: a small, quiet close button.
        UnaIconButton.ghost(
          style: UnaButtonTheme(
            width: 24,
            height: 24,
            iconSize: 14,
            foregroundColor: scheme.mutedForeground,
            hoverForegroundColor: scheme.foreground,
          ),
          tooltip: 'Close',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.x),
        ),
      ],
    );
  }
}
