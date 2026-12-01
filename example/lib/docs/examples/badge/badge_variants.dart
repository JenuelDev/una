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
