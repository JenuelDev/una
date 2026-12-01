# Keyboard Toolbar

A toolbar shown above the software keyboard on iOS and Android, with previous, next and done buttons.

## Default

Pass a builder to `UnaTextField.keyboardToolbarBuilder`; `UnaDefaultKeyboardToolbar` hides any of its three buttons with `showPreviousButton`, `showNextButton` and `showDoneButton`. Run on an iOS or Android device to see it.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class KeyboardToolbarBasicExample extends StatelessWidget {
  const KeyboardToolbarBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: UnaTextField(
        placeholder: const Text('Focus on mobile to show the toolbar'),
        keyboardType: TextInputType.emailAddress,
        keyboardToolbarBuilder: (context) => const UnaDefaultKeyboardToolbar(),
      ),
    );
  }
}
```
