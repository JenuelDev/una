import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Inside a button the icon size is a theme token, so call sites pass none.
/// An explicit `size` still wins, and outside a component the IconTheme
/// decides.
class IconsSizingExample extends StatelessWidget {
  const IconsSizingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton(
          size: UnaButtonSize.sm,
          leading: const PhosphorIcon(PhosphorIconsRegular.plus),
          onPressed: () {},
          child: const Text('Small'),
        ),
        UnaButton(
          leading: const PhosphorIcon(PhosphorIconsRegular.plus),
          onPressed: () {},
          child: const Text('Regular'),
        ),
        UnaButton(
          size: UnaButtonSize.lg,
          leading: const PhosphorIcon(PhosphorIconsRegular.plus),
          onPressed: () {},
          child: const Text('Large'),
        ),
        UnaIconButton.outline(
          icon: const PhosphorIcon(PhosphorIconsRegular.gear),
          semanticLabel: 'Settings',
          onPressed: () {},
        ),
        // Opting out of the token for one icon.
        UnaButton.outline(
          leading: const PhosphorIcon(PhosphorIconsRegular.sparkle, size: 22),
          onPressed: () {},
          child: const Text('Explicit size'),
        ),
      ],
    );
  }
}
