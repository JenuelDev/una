import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The same bar with `UnaTabBarVariant.segmented`: a filled strip and a raised
/// pill. A tab takes a `leading` and a `trailing` widget, and can be
/// disabled.
class TabBarSegmentedExample extends StatefulWidget {
  const TabBarSegmentedExample({super.key});

  @override
  State<TabBarSegmentedExample> createState() => _TabBarSegmentedExampleState();
}

class _TabBarSegmentedExampleState extends State<TabBarSegmentedExample> {
  String folder = 'inbox';

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.layoutTheme.gap(GapSize.lg),
      children: [
        UnaTabBar<String>(
          variant: UnaTabBarVariant.segmented,
          value: folder,
          onChanged: (value) => setState(() => folder = value),
          tabs: const [
            UnaTab(
              value: 'inbox',
              leading: PhosphorIcon(PhosphorIconsRegular.tray),
              trailing: UnaIndicatorBadge(count: 4),
              child: Text('Inbox'),
            ),
            UnaTab(
              value: 'drafts',
              leading: PhosphorIcon(PhosphorIconsRegular.notePencil),
              child: Text('Drafts'),
            ),
            UnaTab(
              value: 'archive',
              leading: PhosphorIcon(PhosphorIconsRegular.archive),
              enabled: false,
              tooltip: 'Nothing archived yet',
              child: Text('Archive'),
            ),
          ],
        ),
        Text('Showing $folder', style: theme.textTheme.muted),
      ],
    );
  }
}
