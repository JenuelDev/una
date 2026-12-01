# Avatar Group

A row of overlapping avatars, each ringed in the colour of the surface behind it, for the people who reacted or the mutual connections.

## Default

The first child is painted on top. The ring defaults to the card colour.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Mutual connections: the first avatar is painted on top and each one is
/// ringed in the colour of the surface behind it.
class AvatarGroupBasicExample extends StatelessWidget {
  const AvatarGroupBasicExample({super.key});

  static const _photos = [
    'assets/images/avatar_mei_tanaka.jpg',
    'assets/images/avatar_omar_rahimi.jpg',
    'assets/images/avatar_claire_dubois.jpg',
    'assets/images/avatar_julian_reyes.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaCard(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          UnaAvatarGroup(
            size: 28,
            children: [for (final photo in _photos) UnaAvatar(photo)],
          ),
          Flexible(
            child: Text(
              'Mei, Omar and 12 other mutual connections',
              style: theme.textTheme.muted,
            ),
          ),
        ],
      ),
    );
  }
}
```

## Sizes, overlap and other children

Every child is forced to `size` and clipped to a circle. `overlap` defaults to a quarter of `size`. Pass `ringColor` when the group does not sit on a card.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Every child is forced to `size` and clipped to a circle, so anything
/// works: initials, reaction icons, a "+5" for the rest. `overlap` sets how
/// far each one slides under the one before it.
class AvatarGroupMixedExample extends StatelessWidget {
  const AvatarGroupMixedExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;

    Widget reaction(IconData icon, Color color) {
      return Container(
        width: 40,
        height: 40,
        color: color,
        alignment: Alignment.center,
        child: PhosphorIcon(icon, size: 24, color: const Color(0xFFFFFFFF)),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        UnaAvatarGroup(
          size: 22,
          // On the page rather than on a card.
          ringColor: scheme.background,
          children: [
            reaction(PhosphorIconsFill.thumbsUp, scheme.tint),
            reaction(PhosphorIconsFill.heart, scheme.destructive),
            reaction(PhosphorIconsFill.lightbulb, scheme.warning),
          ],
        ),
        UnaAvatarGroup(
          size: 40,
          overlap: 8,
          ringColor: scheme.background,
          children: [
            const UnaAvatar('', fallback: Text('NH')),
            const UnaAvatar('', fallback: Text('OR')),
            const UnaAvatar('', fallback: Text('MT')),
            Container(
              width: 40,
              height: 40,
              color: scheme.muted,
              alignment: Alignment.center,
              child: Text('+5', style: theme.textTheme.small),
            ),
          ],
        ),
      ],
    );
  }
}
```
