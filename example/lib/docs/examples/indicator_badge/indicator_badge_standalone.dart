import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Without a child the badge is laid out on its own: an unread count at the
/// end of a row, or a short label in place of a number.
class IndicatorBadgeStandaloneExample extends StatelessWidget {
  const IndicatorBadgeStandaloneExample({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: UnaCard(
        style: UnaCardTheme(padding: const EdgeInsets.all(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UnaListTile(
              leading: const PhosphorIcon(PhosphorIconsRegular.tray),
              title: const Text('Inbox'),
              trailing: const UnaIndicatorBadge(count: 24),
              onTap: () {},
            ),
            UnaListTile(
              leading: const PhosphorIcon(PhosphorIconsRegular.userPlus),
              title: const Text('Invitations'),
              trailing: UnaIndicatorBadge(
                count: 2,
                color: scheme.tint,
                foregroundColor: scheme.tintForeground,
              ),
              onTap: () {},
            ),
            UnaListTile(
              leading: const PhosphorIcon(PhosphorIconsRegular.calendarBlank),
              title: const Text('Events'),
              trailing: UnaIndicatorBadge(
                label: const Text('New'),
                color: scheme.success,
              ),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
