import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The three outlines. With no callback a chip is a static tag, not a
/// control, and is not announced as a button.
class ChipVariantsExample extends StatelessWidget {
  const ChipVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    Widget row(String name, List<Widget> chips) {
      return UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: GapSize.sm,
        children: [
          Text(name, style: theme.textTheme.muted),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: GapSize.lg,
        children: [
          row('Outline', const [
            UnaChip(label: Text('Copenhagen')),
            UnaChip(
              label: Text('Hybrid'),
              leading: PhosphorIcon(PhosphorIconsRegular.buildings),
            ),
          ]),
          // Soft: read-only tags, such as a person's skills.
          row('Soft', const [
            UnaChip(
              label: Text('Design systems'),
              variant: UnaChipVariant.soft,
            ),
            UnaChip(label: Text('Prototyping'), variant: UnaChipVariant.soft),
            UnaChip(label: Text('Research'), variant: UnaChipVariant.soft),
          ]),
          // Dashed: something absent or suggested.
          row('Dashed', [
            UnaChip(
              label: const Text('Add a skill'),
              leading: const PhosphorIcon(PhosphorIconsRegular.plus),
              variant: UnaChipVariant.dashed,
              onPressed: () {},
            ),
            const UnaChip(
              label: Text('Accessibility'),
              variant: UnaChipVariant.dashed,
            ),
          ]),
        ],
      ),
    );
  }
}
