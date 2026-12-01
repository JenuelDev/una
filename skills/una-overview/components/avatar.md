# Avatar

A person's picture, from a URL or an asset path, with a fallback such as their initials.

## Default

`fallback` shows while the image loads, when it fails, or when the source is empty. Without a `semanticLabel` the avatar is decorative, as it is beside the name it belongs to.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class AvatarDefaultExample extends StatelessWidget {
  const AvatarDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        UnaAvatar(
          'https://avatars.githubusercontent.com/u/124599?v=4',
          fallback: Text('CN'),
        ),
        // The fallback shows while loading, or if the image fails.
        UnaAvatar('', fallback: Text('AB')),
      ],
    );
  }
}
```
