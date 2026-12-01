import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class IconButtonVariantsExample extends StatelessWidget {
  const IconButtonVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        UnaIconButton(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.secondary(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.destructive(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.outline(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.ghost(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
      ],
    );
  }
}
