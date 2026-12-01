# Breadcrumb

The path to the current page as a row of links. The last child, usually plain text, is the page itself.

## Default

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class BreadcrumbBasicExample extends StatelessWidget {
  const BreadcrumbBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaBreadcrumb(
      children: [
        UnaBreadcrumbLink(
          onPressed: () {},
          child: const Text('Home'),
        ),
        UnaBreadcrumbLink(
          onPressed: () {},
          child: const Text('Components'),
        ),
        const Text('Breadcrumb'),
      ],
    );
  }
}
```

## Collapsed

An ellipsis stands in for the middle of a deep hierarchy.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class BreadcrumbEllipsisExample extends StatelessWidget {
  const BreadcrumbEllipsisExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaBreadcrumb(
      children: [
        UnaBreadcrumbLink(
          onPressed: () {},
          child: const Text('Home'),
        ),
        // Collapses the middle of a deep hierarchy.
        const UnaBreadcrumbEllipsis(),
        UnaBreadcrumbLink(
          onPressed: () {},
          child: const Text('Components'),
        ),
        const Text('Breadcrumb'),
      ],
    );
  }
}
```
