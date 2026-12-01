import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/collapsible/collapsible_basic.dart';

final collapsibleDoc = ComponentDoc(
  slug: 'collapsible',
  title: 'Collapsible',
  description:
      'One region that opens and closes under its trigger. `trigger` '
      'builds the control from the open state and a toggle. It starts '
      'from `initiallyOpen` and reports through `onOpenChanged`; a '
      '`UnaCollapsibleController` drives it from elsewhere. For a set where '
      'opening one closes the others, use `UnaAccordion`.',
  examples: [
    ComponentExample(
      id: 'collapsible_basic',
      title: 'Default',
      builder: (_) => const CollapsibleBasicExample(),
    ),
  ],
);
