import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/card/card_project.dart';

final cardDoc = ComponentDoc(
  slug: 'card',
  title: 'Card',
  description:
      'A panel with a `title`, a `description`, content and a `footer`. '
      '`leading` and `trailing` sit beside all of it, `action` at the end '
      'of the header only. With `onTap` the whole card is a button, and '
      '`selected` marks the open one of a set.',
  examples: [
    ComponentExample(
      id: 'card_project',
      title: 'With a form',
      builder: (_) => const CardProjectExample(),
    ),
  ],
);
