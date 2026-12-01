# Card

A panel with a `title`, a `description`, content and a `footer`. `leading` and `trailing` sit beside all of it, `action` at the end of the header only. With `onTap` the whole card is a button, and `selected` marks the open one of a set.

## With a form

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

const _frameworks = {
  'next': 'Next.js',
  'react': 'React',
  'astro': 'Astro',
  'nuxt': 'Nuxt.js',
};

class CardProjectExample extends StatelessWidget {
  const CardProjectExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaCard(
      style: UnaCardTheme(width: 350),
      title: const Text('Create project'),
      description: const Text('Deploy your new project in one click.'),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          UnaButton.outline(
            onPressed: () {},
            child: const Text('Cancel'),
          ),
          UnaButton(
            onPressed: () {},
            child: const Text('Deploy'),
          ),
        ],
      ),
      child: UnaColumn(
        gap: GapSize.md,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const InputDecorator(
            label: Text('Name'),
            child: UnaTextField(placeholder: Text('Name of your project')),
          ),
          InputDecorator(
            label: const Text('Framework'),
            child: UnaSelect<String>(
              placeholder: const Text('Select'),
              options: [
                for (final entry in _frameworks.entries)
                  UnaSelectOption(value: entry.key, child: Text(entry.value)),
              ],
              selectedOptionBuilder: (context, value) =>
                  Text(_frameworks[value]!),
              onChanged: (value) {},
            ),
          ),
        ],
      ),
    );
  }
}
```
