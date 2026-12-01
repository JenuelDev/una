import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/empty/empty_basic.dart';
import 'package:example/docs/examples/empty/empty_states.dart';

final emptyDoc = ComponentDoc(
  slug: 'empty',
  title: 'Empty',
  description:
      'What a page shows in place of content it does not have, made of an '
      '`icon`, a `title`, a `description` and `actions`.',
  examples: [
    ComponentExample(
      id: 'empty_basic',
      title: 'Default',
      builder: (_) => const EmptyBasicExample(),
    ),
    ComponentExample(
      id: 'empty_states',
      title: 'Loading, failed and empty',
      description:
          'Each of the three is a `UnaEmpty`, with a `UnaSpinner` as the icon '
          'while the content loads, a way to try again when it failed, and '
          'a way forward when there is nothing yet.',
      builder: (_) => const EmptyStatesExample(),
    ),
  ],
);
