import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/kbd/kbd_basic.dart';

final kbdDoc = ComponentDoc(
  slug: 'kbd',
  title: 'Kbd',
  description:
      'Shows a keyboard key, or with `UnaKbd.group` a chord. It only displays '
      'a shortcut; it does not register one.',

  examples: [
    ComponentExample(
      id: 'kbd_basic',
      title: 'Default',
      builder: (_) => const KbdBasicExample(),
    ),
  ],
);
