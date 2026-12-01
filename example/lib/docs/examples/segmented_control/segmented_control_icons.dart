import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Segments with an icon, on its own or before a label. An icon on its own
/// is named by `semanticLabel` for a screen reader and by `tooltip` for a
/// pointer.
class SegmentedControlIconsExample extends StatefulWidget {
  const SegmentedControlIconsExample({super.key});

  @override
  State<SegmentedControlIconsExample> createState() =>
      _SegmentedControlIconsExampleState();
}

class _SegmentedControlIconsExampleState
    extends State<SegmentedControlIconsExample> {
  String layout = 'list';
  UnaThemeMode mode = UnaThemeMode.light;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.layoutTheme.gap(GapSize.lg),
      children: [
        Semantics(
          label: 'Layout',
          container: true,
          child: UnaSegmentedControl<String>(
            value: layout,
            onChanged: (value) => setState(() => layout = value),
            segments: const [
              UnaSegment(
                value: 'list',
                icon: PhosphorIcon(PhosphorIconsRegular.listBullets),
                semanticLabel: 'List',
                tooltip: 'List',
              ),
              UnaSegment(
                value: 'grid',
                icon: PhosphorIcon(PhosphorIconsRegular.squaresFour),
                semanticLabel: 'Grid',
                tooltip: 'Grid',
              ),
              UnaSegment(
                value: 'board',
                icon: PhosphorIcon(PhosphorIconsRegular.kanban),
                semanticLabel: 'Board',
                tooltip: 'Board',
              ),
            ],
          ),
        ),
        Semantics(
          label: 'Appearance',
          container: true,
          child: UnaSegmentedControl<UnaThemeMode>(
            value: mode,
            onChanged: (value) => setState(() => mode = value),
            segments: const [
              UnaSegment(
                value: UnaThemeMode.light,
                icon: PhosphorIcon(PhosphorIconsRegular.sun),
                label: Text('Light'),
              ),
              UnaSegment(
                value: UnaThemeMode.dark,
                icon: PhosphorIcon(PhosphorIconsRegular.moon),
                label: Text('Dark'),
              ),
              UnaSegment(
                value: UnaThemeMode.system,
                icon: PhosphorIcon(PhosphorIconsRegular.desktop),
                label: Text('System'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
