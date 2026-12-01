# Kbd

Shows a keyboard key, or with `UnaKbd.group` a chord. It only displays a shortcut; it does not register one.

## Default

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class KbdBasicExample extends StatelessWidget {
  const KbdBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        UnaKbd('K'),
        UnaKbd.group(['⌘', 'K']),
        // A Wrap, so the sentence breaks around the keys on a narrow screen.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 4,
          children: [
            Text('Press '),
            UnaKbd.group(['Ctrl', 'Shift', 'P']),
            Text(' to open the palette'),
          ],
        ),
      ],
    );
  }
}
```
