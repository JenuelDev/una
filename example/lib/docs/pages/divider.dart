import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/divider/divider_basic.dart';

final dividerDoc = ComponentDoc(
  slug: 'divider',
  title: 'Divider',
  description:
      'A hairline between pieces of content, with `Divider` across a '
      'column and `Divider.vertical` between the items of a row. `margin` '
      'overrides the space the theme puts around it.',
  examples: [
    ComponentExample(
      id: 'divider_basic',
      title: 'Default',
      builder: (_) => const DividerBasicExample(),
    ),
  ],
);
