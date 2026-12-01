# Toggle Group

A set of two-state buttons that can be toggled on or off. `UnaToggleGroup` holds one value and `UnaToggleGroup.multiple` a set. The group is controlled. It shows `value` (or `values`) and reports a tap through `onChanged` (or `onValuesChanged`); `initialValue` (or `initialValues`) instead makes a group that keeps its own selection, and with no callback it is disabled. With `gap: 0` the items are joined into one bar, as in a `UnaButtonGroup`, and `UnaToggleGroupFormField` and `UnaToggleGroupMultipleFormField` put a group in a `UnaForm`.

## Single

Selecting one value clears the others; `allowDeselection: false` keeps the last one selected.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToggleGroupBasicExample extends StatefulWidget {
  const ToggleGroupBasicExample({super.key});

  @override
  State<ToggleGroupBasicExample> createState() =>
      _ToggleGroupBasicExampleState();
}

class _ToggleGroupBasicExampleState extends State<ToggleGroupBasicExample> {
  String? alignment = 'left';

  @override
  Widget build(BuildContext context) {
    return UnaToggleGroup<String>(
      value: alignment,
      onChanged: (value) => setState(() => alignment = value),
      items: const [
        UnaToggleGroupItem(
          value: 'left',
          semanticLabel: 'Align left',
          child: PhosphorIcon(PhosphorIconsRegular.textAlignLeft),
        ),
        UnaToggleGroupItem(
          value: 'center',
          semanticLabel: 'Align center',
          child: PhosphorIcon(PhosphorIconsRegular.textAlignCenter),
        ),
        UnaToggleGroupItem(
          value: 'right',
          semanticLabel: 'Align right',
          child: PhosphorIcon(PhosphorIconsRegular.textAlignRight),
        ),
      ],
    );
  }
}
```

## Multiple

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToggleGroupMultipleExample extends StatefulWidget {
  const ToggleGroupMultipleExample({super.key});

  @override
  State<ToggleGroupMultipleExample> createState() =>
      _ToggleGroupMultipleExampleState();
}

class _ToggleGroupMultipleExampleState
    extends State<ToggleGroupMultipleExample> {
  Set<String> formatting = {'bold'};

  @override
  Widget build(BuildContext context) {
    return UnaToggleGroup<String>.multiple(
      values: formatting,
      onValuesChanged: (values) => setState(() => formatting = values),
      items: const [
        UnaToggleGroupItem(
          value: 'bold',
          semanticLabel: 'Bold',
          child: PhosphorIcon(PhosphorIconsRegular.textB),
        ),
        UnaToggleGroupItem(
          value: 'italic',
          semanticLabel: 'Italic',
          child: PhosphorIcon(PhosphorIconsRegular.textItalic),
        ),
        UnaToggleGroupItem(
          value: 'underline',
          semanticLabel: 'Underline',
          child: PhosphorIcon(PhosphorIconsRegular.textUnderline),
        ),
      ],
    );
  }
}
```

## Outline

Every item uses the outline toggle style.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToggleGroupOutlineExample extends StatefulWidget {
  const ToggleGroupOutlineExample({super.key});

  @override
  State<ToggleGroupOutlineExample> createState() =>
      _ToggleGroupOutlineExampleState();
}

class _ToggleGroupOutlineExampleState extends State<ToggleGroupOutlineExample> {
  String? value = 'bold';

  @override
  Widget build(BuildContext context) {
    return UnaToggleGroup<String>(
      value: value,
      variant: UnaToggleVariant.outline,
      onChanged: (next) => setState(() => value = next),
      items: const [
        UnaToggleGroupItem(
          value: 'bold',
          semanticLabel: 'Bold',
          child: PhosphorIcon(PhosphorIconsRegular.textB),
        ),
        UnaToggleGroupItem(
          value: 'italic',
          semanticLabel: 'Italic',
          child: PhosphorIcon(PhosphorIconsRegular.textItalic),
        ),
        UnaToggleGroupItem(
          value: 'underline',
          semanticLabel: 'Underline',
          child: PhosphorIcon(PhosphorIconsRegular.textUnderline),
        ),
      ],
    );
  }
}
```
