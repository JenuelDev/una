import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonGroupBasicExample extends StatelessWidget {
  const ButtonGroupBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaButtonGroup(
      semanticLabel: 'Message actions',
      children: [
        UnaButton.outline(onPressed: () {}, child: const Text('Archive')),
        UnaButton.outline(onPressed: () {}, child: const Text('Report')),
        UnaButton.outline(onPressed: () {}, child: const Text('Snooze')),
        UnaIconButton.outline(
          tooltip: 'More',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
        ),
      ],
    );
  }
}
