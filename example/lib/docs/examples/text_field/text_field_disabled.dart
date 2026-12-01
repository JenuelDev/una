import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class TextFieldDisabledExample extends StatelessWidget {
  const TextFieldDisabledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: const UnaTextField(
        enabled: false,
        placeholder: Text('Email'),
      ),
    );
  }
}
