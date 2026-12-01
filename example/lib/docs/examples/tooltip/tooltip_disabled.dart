import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class TooltipDisabledExample extends StatelessWidget {
  const TooltipDisabledExample({super.key});

  @override
  Widget build(BuildContext context) {
    // A disabled button absorbs pointer events, so a wrapper reports the
    // hover on its behalf.
    return UnaTooltip(
      builder: (context) => const Text('This feature is currently unavailable'),
      child: UnaGestureDetector(
        child: UnaButton.outline(
          enabled: false,
          onPressed: () {},
          child: const Text('Disabled'),
        ),
      ),
    );
  }
}
