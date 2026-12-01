import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonVariantsExample extends StatelessWidget {
  const ButtonVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton(
          onPressed: () {},
          child: const Text('Primary'),
        ),
        UnaButton.secondary(
          onPressed: () {},
          child: const Text('Secondary'),
        ),
        UnaButton.destructive(
          onPressed: () {},
          child: const Text('Destructive'),
        ),
        UnaButton.outline(
          onPressed: () {},
          child: const Text('Outline'),
        ),
        UnaButton.ghost(
          onPressed: () {},
          child: const Text('Ghost'),
        ),
        UnaButton.link(
          onPressed: () {},
          child: const Text('Link'),
        ),
      ],
    );
  }
}
