import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/spinner/spinner_basic.dart';
import 'package:example/docs/examples/spinner/spinner_buttons.dart';
import 'package:example/docs/examples/spinner/spinner_theme.dart';
import 'package:example/docs/examples/spinner/spinner_variants.dart';

final spinnerDoc = ComponentDoc(
  slug: 'spinner',
  title: 'Spinner',
  description:
      'A small animated loading indicator for a button or a line of text. '
      'It has two looks, the ring and una.',
  examples: [
    ComponentExample(
      id: 'spinner_basic',
      title: 'Sizes',
      description:
          'The default spinner is the indeterminate progress ring made '
          'small, an arc that turns while it grows and shrinks. `size` is '
          'its diameter (16 by default) and the stroke follows it. It takes '
          'the ambient icon colour.',
      builder: (_) => const SpinnerBasicExample(),
    ),
    ComponentExample(
      id: 'spinner_variants',
      title: 'Variants',
      description:
          '`variant:` picks a look, or use `UnaSpinner.una()`, which is a ring '
          'of dots with a wave running round it, each dot growing and '
          'brightening as it passes, then settling. Both read at 16 points '
          'and hold up at any size. Under reduced motion a spinner holds '
          'still and breathes.',
      minPreviewHeight: 260,
      builder: (_) => const SpinnerVariantsExample(),
    ),
    ComponentExample(
      id: 'spinner_buttons',
      title: 'In buttons and text',
      description:
          'A spinner spins in the colour of what it sits in, which is a '
          'button\'s content colour or the icon colour around a line of '
          'muted text. A button\'s own `loading` puts one over its label.',
      builder: (_) => const SpinnerButtonsExample(),
    ),
    ComponentExample(
      id: 'spinner_theme',
      title: 'One look for the whole app',
      description:
          '`UnaSpinnerTheme(variant: ...)` in `UnaThemeData(spinnerTheme:)` sets '
          'the look of every spinner that does not choose one, a button\'s '
          '`loading` spinner and a loading toast\'s among them. '
          '`UnaSpinnerTheme.duration` sets the pace of one cycle.',
      builder: (_) => const SpinnerThemeExample(),
    ),
  ],
);
