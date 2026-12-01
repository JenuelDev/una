# Indicator Badge

A small count or dot pinned to the corner of another widget, such as unread messages on an icon or presence on an avatar. For a label that stands in the flow of text, use `UnaBadge`.

## Counts on icons

With a `count` the badge is a pill; above `maxCount` (99) it reads `99+`, and a count of 0 hides it unless `showZero` is set. With no count it is a dot. A ring in the card colour (`ringColor`) keeps it legible over its child.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Counts on icons. Above `maxCount` the badge reads `99+`; with no count at
/// all it is a dot.
class IndicatorBadgeCountExample extends StatelessWidget {
  const IndicatorBadgeCountExample({super.key});

  @override
  Widget build(BuildContext context) {
    // The ring is what separates the badge from the icon under it. It
    // defaults to the card colour; these icons sit on the page instead.
    final ring = UnaTheme.of(context).colorScheme.background;

    return IconTheme.merge(
      data: const IconThemeData(size: 28),
      child: Wrap(
        spacing: 36,
        runSpacing: 24,
        alignment: WrapAlignment.center,
        children: [
          UnaIndicatorBadge(
            count: 3,
            ringColor: ring,
            semanticLabel: '3 unread messages',
            child: const PhosphorIcon(PhosphorIconsRegular.chatCircleDots),
          ),
          UnaIndicatorBadge(
            count: 128,
            ringColor: ring,
            child: const PhosphorIcon(PhosphorIconsRegular.bell),
          ),
          UnaIndicatorBadge(
            count: 12,
            maxCount: 9,
            ringColor: ring,
            child: const PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
          ),
          UnaIndicatorBadge(
            ringColor: ring,
            child: const PhosphorIcon(PhosphorIconsRegular.usersThree),
          ),
          // A count of zero hides the badge unless `showZero` is set.
          UnaIndicatorBadge(
            count: 0,
            ringColor: ring,
            child: const PhosphorIcon(PhosphorIconsRegular.briefcase),
          ),
        ],
      ),
    );
  }
}
```

## A dot on an avatar

`alignment` picks the corner. `overhang` is how far the badge hangs outside it, as a fraction of its own size. The default suits a count on an icon, and 0 keeps a presence dot on the edge of a round avatar.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Presence dots on avatars. `alignment` picks the corner; an `overhang` of
/// zero keeps the dot inside the avatar's bounds, on the edge of the circle.
class IndicatorBadgePresenceExample extends StatelessWidget {
  const IndicatorBadgePresenceExample({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;

    Widget person(String photo, String initial, {required Color color}) {
      return UnaIndicatorBadge(
        alignment: AlignmentDirectional.bottomEnd,
        overhang: 0,
        size: 12,
        color: color,
        ringColor: scheme.background,
        child: UnaAvatar(
          photo,
          size: const Size.square(48),
          fallback: Text(initial),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        person(
          'assets/images/avatar_mei_tanaka.jpg',
          'M',
          color: scheme.success,
        ),
        person(
          'assets/images/avatar_julian_reyes.jpg',
          'J',
          color: scheme.warning,
        ),
        person(
          'assets/images/avatar_freya_holm.jpg',
          'F',
          color: scheme.mutedForeground,
        ),
      ],
    );
  }
}
```

## Standalone

Leave `child` out to lay the badge out on its own. `label` shows any widget in place of the number.

```dart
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
```
