import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/keyboard_toolbar/keyboard_toolbar_basic.dart';

final keyboardToolbarDoc = ComponentDoc(
  slug: 'keyboard_toolbar',
  title: 'Keyboard Toolbar',
  description:
      'A toolbar shown above the software keyboard on iOS and Android, '
      'with previous, next and done buttons.',
  examples: [
    ComponentExample(
      id: 'keyboard_toolbar_basic',
      title: 'Default',
      description:
          'Pass a builder to `UnaTextField.keyboardToolbarBuilder`; '
          '`UnaDefaultKeyboardToolbar` hides any of its three buttons with '
          '`showPreviousButton`, `showNextButton` and `showDoneButton`. '
          'Run on an iOS or Android device to see it.',

      builder: (_) => const KeyboardToolbarBasicExample(),
    ),
  ],
);
