# Accordion

A vertically stacked set of interactive headings that each reveal a section of content.

## Single

Opening a section closes the previous one.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

const _items = [
  (
    title: 'Is it accessible?',
    content:
        'Yes. Each heading is a button that tells a screen reader '
        'whether its section is open.',
  ),
  (
    title: 'Is it styled?',
    content:
        'Yes. It comes with default styles that match the other '
        "components' aesthetic.",
  ),
  (
    title: 'Is it animated?',
    content:
        'Yes. Sections open on a spring, and at once when the system '
        'asks for reduced motion.',
  ),
];

class AccordionSingleExample extends StatelessWidget {
  const AccordionSingleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: UnaAccordion<({String content, String title})>(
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
```

## Multiple

Sections open and close independently.

```dart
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
```
