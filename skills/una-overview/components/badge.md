# Badge

A small pill that states something, such as a status, a category or a count. A badge is read, not pressed — a pill that does something is a `UnaChip`, and the count on the corner of an icon is a `UnaIndicatorBadge`.

## Variants

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class BadgeVariantsExample extends StatelessWidget {
  const BadgeVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        UnaBadge(child: Text('Primary')),
        UnaBadge.secondary(child: Text('Secondary')),
        UnaBadge.destructive(child: Text('Destructive')),
        UnaBadge.outline(child: Text('Outline')),
      ],
    );
  }
}
```
