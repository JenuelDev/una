import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Without `onChanged` a rating only shows a value, exactly: 4.3 fills
/// the fifth star by a third. `allowHalf` rates in halves, and the icons,
/// their size, colour and number are the caller's.
class RatingVariantsExample extends StatefulWidget {
  const RatingVariantsExample({super.key});

  @override
  State<RatingVariantsExample> createState() => _RatingVariantsExampleState();
}

class _RatingVariantsExampleState extends State<RatingVariantsExample> {
  double halves = 2.5;
  double hearts = 2;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaColumn(
      mainAxisSize: MainAxisSize.min,
      gap: GapSize.md,
      children: [
        UnaRow(
          mainAxisSize: MainAxisSize.min,
          gap: GapSize.sm,
          children: [
            const UnaRating(value: 4.3, size: 16, semanticLabel: 'Average'),
            Text('4.3 · 1,284 reviews', style: theme.textTheme.muted),
          ],
        ),
        UnaRating(
          semanticLabel: 'In halves',
          value: halves,
          allowHalf: true,
          onChanged: (value) => setState(() => halves = value),
        ),
        UnaRating(
          semanticLabel: 'Hearts',
          value: hearts,
          count: 3,
          size: 28,
          color: theme.colorScheme.destructive,
          icon: const PhosphorIcon(PhosphorIconsRegular.heart),
          selectedIcon: const PhosphorIcon(PhosphorIconsFill.heart),
          onChanged: (value) => setState(() => hearts = value),
        ),
      ],
    );
  }
}
