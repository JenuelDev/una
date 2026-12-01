import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/checkbox/checkbox_basic.dart';
import 'package:example/docs/examples/checkbox/checkbox_disabled.dart';
import 'package:example/docs/examples/checkbox/checkbox_tristate.dart';

final checkboxDoc = ComponentDoc(
  slug: 'checkbox',
  title: 'Checkbox',
  description:
      'A box the user checks and unchecks, with an optional `label` and '
      '`description` beside it.',
  examples: [
    ComponentExample(
      id: 'checkbox_basic',
      title: 'With label',
      builder: (_) => const CheckboxBasicExample(),
    ),
    ComponentExample(
      id: 'checkbox_disabled',
      title: 'Disabled',
      description:
          '`enabled: false`, or a null `onChanged`, dims the box and takes '
          'it out of the Tab order.',
      builder: (_) => const CheckboxDisabledExample(),
    ),
    ComponentExample(
      id: 'checkbox_tristate',
      title: 'Mixed',
      description:
          '`tristate` allows a null value, the mixed state, drawn as a '
          'dash and announced as "mixed". `onChanged` still reports a '
          'bool, and a tap on a mixed box checks it.',
      builder: (_) => const CheckboxTristateExample(),
    ),
  ],
);
