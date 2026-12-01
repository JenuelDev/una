import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

const _items = [
  (title: 'First section', content: 'Multiple sections can be open at once.'),
  (
    title: 'Second section',
    content: 'Opening this one does not close the first.',
  ),
];

class AccordionMultipleExample extends StatelessWidget {
  const AccordionMultipleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: UnaAccordion<({String content, String title})>.multiple(
        children: [
          for (final item in _items)
            UnaAccordionItem(
              value: item,
              title: Text(item.title),
              child: Text(item.content),
            ),
        ],
      ),
    );
  }
}
