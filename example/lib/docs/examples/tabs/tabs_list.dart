import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A `UnaTabs` with no content renders only its list: a segmented control
/// that switches something elsewhere on the page.
class TabsListExample extends StatefulWidget {
  const TabsListExample({super.key});

  @override
  State<TabsListExample> createState() => _TabsListExampleState();
}

class _TabsListExampleState extends State<TabsListExample> {
  var range = 'week';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        UnaTabs<String>(
          value: range,
          onChanged: (value) => setState(() => range = value),
          tabs: const [
            UnaTab(value: 'day', child: Text('Day')),
            UnaTab(value: 'week', child: Text('Week')),
            UnaTab(value: 'month', child: Text('Month')),
          ],
        ),
        Text(
          'Showing one $range',
          style: UnaTheme.of(context).textTheme.muted,
        ),
      ],
    );
  }
}
