import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A summary strip of `UnaStatTile`s: side by side where there is room, stacked
/// where there is not. One has a trailing trend and one is tappable.
class IconTileStatsExample extends StatelessWidget {
  const IconTileStatsExample({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;

    final tiles = [
      const UnaStatTile(
        icon: PhosphorIcon(PhosphorIconsRegular.bookmarkSimple),
        value: Text('6'),
        label: Text('Saved jobs'),
      ),
      UnaStatTile(
        icon: const PhosphorIcon(PhosphorIconsRegular.eye),
        value: const Text('248'),
        label: const Text('Profile views'),
        trailing: UnaBadge.secondary(
          backgroundColor: scheme.successMuted,
          foregroundColor: scheme.success,
          child: const Text('+12%'),
        ),
      ),
      UnaStatTile(
        icon: const PhosphorIcon(PhosphorIconsRegular.paperPlaneTilt),
        value: const Text('3'),
        label: const Text('Applications'),
        trailing: const PhosphorIcon(PhosphorIconsRegular.caretRight, size: 16),
        onTap: () {},
      ),
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return UnaColumn(
              gap: GapSize.md,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: tiles,
            );
          }
          return UnaRow(
            gap: GapSize.md,
            children: [for (final tile in tiles) Expanded(child: tile)],
          );
        },
      ),
    );
  }
}
