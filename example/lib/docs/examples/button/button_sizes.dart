import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonSizesExample extends StatelessWidget {
  const ButtonSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton.outline(
          size: UnaButtonSize.sm,
          onPressed: () {},
          child: const Text('Small'),
        ),
        UnaButton.outline(
          onPressed: () {},
          child: const Text('Regular'),
        ),
        UnaButton.outline(
          size: UnaButtonSize.lg,
          onPressed: () {},
          child: const Text('Large'),
        ),
      ],
    );
  }
}
