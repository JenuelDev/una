# Toggle

A two-state button that can be either on or off.

## Default

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToggleBasicExample extends StatefulWidget {
  const ToggleBasicExample({super.key});

  @override
  State<ToggleBasicExample> createState() => _ToggleBasicExampleState();
}

class _ToggleBasicExampleState extends State<ToggleBasicExample> {
  bool bold = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        UnaToggle(
          value: bold,
          semanticLabel: 'Bold',
          onChanged: (value) => setState(() => bold = value),
          child: const PhosphorIcon(PhosphorIconsRegular.textB),
        ),
        UnaToggle(
          value: underline,
          leading: const PhosphorIcon(PhosphorIconsRegular.textUnderline),
          onChanged: (value) => setState(() => underline = value),
          child: const Text('Underline'),
        ),
      ],
    );
  }
}
```

## Outline

A bordered toggle with a subtle shadow.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToggleOutlineExample extends StatefulWidget {
  const ToggleOutlineExample({super.key});

  @override
  State<ToggleOutlineExample> createState() => _ToggleOutlineExampleState();
}

class _ToggleOutlineExampleState extends State<ToggleOutlineExample> {
  bool bold = false;
  bool italic = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        UnaToggle.outline(
          value: bold,
          semanticLabel: 'Bold',
          onChanged: (value) => setState(() => bold = value),
          child: const PhosphorIcon(PhosphorIconsRegular.textB),
        ),
        UnaToggle.outline(
          value: italic,
          semanticLabel: 'Italic',
          onChanged: (value) => setState(() => italic = value),
          child: const PhosphorIcon(PhosphorIconsRegular.textItalic),
        ),
      ],
    );
  }
}
```

## Restyling one toggle

`style` takes a `UnaToggleTheme` that is merged over the variant's theme, so it only says what is different, which here is what the toggle looks like when it is on.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToggleStyleExample extends StatefulWidget {
  const ToggleStyleExample({super.key});

  @override
  State<ToggleStyleExample> createState() => _ToggleStyleExampleState();
}

class _ToggleStyleExampleState extends State<ToggleStyleExample> {
  bool pinned = true;

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return UnaToggle.outline(
      value: pinned,
      // Only what is on changes: off, hovered and focused are the theme's.
      style: UnaToggleTheme(
        selectedBackgroundColor: scheme.primary,
        selectedHoverBackgroundColor: scheme.primary.withValues(alpha: .85),
        selectedForegroundColor: scheme.primaryForeground,
      ),
      onChanged: (value) => setState(() => pinned = value),
      leading: PhosphorIcon(
        pinned ? PhosphorIconsFill.pushPin : PhosphorIconsRegular.pushPin,
      ),
      child: Text(pinned ? 'Pinned' : 'Pin'),
    );
  }
}
```
