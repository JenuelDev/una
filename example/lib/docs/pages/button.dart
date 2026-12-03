import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/button/button_gestures.dart';
import 'package:example/docs/examples/button/button_glass.dart';
import 'package:example/docs/examples/button/button_icon.dart';
import 'package:example/docs/examples/button/button_loading.dart';
import 'package:example/docs/examples/button/button_sizes.dart';
import 'package:example/docs/examples/button/button_style.dart';
import 'package:example/docs/examples/button/button_variants.dart';

final buttonDoc = ComponentDoc(
  slug: 'button',
  title: 'Button',
  description:
      'A label that does something when pressed. Seven variants share one '
      'small API. Pick the one matching the action\'s weight, and say '
      'anything else about its look with one `style` object. A button that '
      'holds only an icon is a `UnaIconButton`.',
  examples: [
    ComponentExample(
      id: 'button_variants',
      title: 'Variants',
      description:
          'Primary for the main action, secondary and outline for the '
          'rest, destructive for irreversible actions, ghost for toolbars '
          'and link for inline navigation. Pass `variant:` or use the named '
          'constructors.',
      builder: (_) => const ButtonVariantsExample(),
    ),
    ComponentExample(
      id: 'button_glass',
      title: 'Over a picture',
      description:
          '`UnaButton.glass` and `UnaIconButton.glass` put a button on a round '
          'piece of the theme\'s glass, for a photograph, a map or a video '
          'that any fill would hide. It is Liquid Glass wherever the app '
          'draws Liquid Glass (iOS and macOS unless the theme says '
          'otherwise) and Serverpod Una\'s frosted glass elsewhere. Disabled, it '
          'dims what is on the glass, not the glass. Each is a backdrop '
          'filter, so use a few over a picture, not one on every row of a '
          'list.',
      builder: (_) => const ButtonGlassExample(),
    ),
    ComponentExample(
      id: 'button_sizes',
      title: 'Sizes',
      description:
          '`size` is `UnaButtonSize.sm`, `regular` (the default) or `lg`. The '
          'theme sets the metrics of each, larger on a phone.',
      builder: (_) => const ButtonSizesExample(),
    ),
    ComponentExample(
      id: 'button_icon',
      title: 'With icon',
      description: '`leading` and `trailing` place icons around the label.',
      builder: (_) => const ButtonIconExample(),
    ),
    ComponentExample(
      id: 'button_loading',
      title: 'Loading',
      description:
          '`loading: true` shows a spinner in the place of the leading '
          'widget, or over the label when there is none, without changing '
          'the size of the button. A loading button ignores presses, keeps '
          'the focus and is announced as busy; it is not dimmed like a '
          'disabled one.',
      builder: (_) => const ButtonLoadingExample(),
    ),
    ComponentExample(
      id: 'button_style',
      title: 'Restyling one button',
      description:
          'A button\'s look is its variant\'s `UnaButtonTheme` in the theme. '
          '`style` takes the same object for one button, merged over the '
          'variant\'s, so it says only what is different, be that colours '
          'for each state, padding, width and height, the decoration, the '
          'text style or the icon size. '
          '`theme.buttonDecoration(radius:)` reshapes a button and its '
          'focus ring together.',
      builder: (_) => const ButtonStyleExample(),
    ),
    ComponentExample(
      id: 'button_gestures',
      title: 'Other gestures',
      description:
          'A button answers a press, a long press and the keyboard. For a '
          'double tap, a secondary tap or anything rarer, put a '
          '`UnaGestureDetector` around it, and the button keeps its press.',
      builder: (_) => const ButtonGesturesExample(),
    ),
  ],
);
