import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class TooltipBasicExample extends StatelessWidget {
  const TooltipBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaTooltip(
      builder: (context) => const Text('Add to library'),
      child: UnaButton.outline(
        onPressed: () {},
        child: const Text('Show Tooltip'),
      ),
    );
  }
}
