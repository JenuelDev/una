import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonIconExample extends StatelessWidget {
  const ButtonIconExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton(
          onPressed: () {},
          leading: const PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
          child: const Text('Login with Email'),
        ),
        UnaButton.outline(
          onPressed: () {},
          trailing: const PhosphorIcon(PhosphorIconsRegular.caretRight),
          child: const Text('Next'),
        ),
      ],
    );
  }
}
