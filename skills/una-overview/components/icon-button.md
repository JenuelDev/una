# Icon Button

A square button holding a single icon. It is a `UnaButton` in the square sizes, with the name an icon-only control needs.

## Variants

The button variants except the link. Over a photograph, `UnaIconButton.glass` puts the icon on a disc of glass, which is Liquid Glass on iOS and macOS and frosted elsewhere (see Button, Over a picture).

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class IconButtonVariantsExample extends StatelessWidget {
  const IconButtonVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        UnaIconButton(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.secondary(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.destructive(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.outline(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
        UnaIconButton.ghost(
          semanticLabel: 'Launch',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.rocket),
        ),
      ],
    );
  }
}
```

## With a tooltip

An icon alone says little. `tooltip` names the button on hover, on keyboard focus and on a long press, and is what a screen reader calls it unless `semanticLabel` says otherwise. `loading` swaps the icon for a spinner, as on `UnaButton`.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class IconButtonTooltipExample extends StatelessWidget {
  const IconButtonTooltipExample({super.key});

  @override
  Widget build(BuildContext context) {
    // The tooltip names the button: on hover, on focus, on a long press,
    // and to a screen reader.
    return UnaRow(
      gap: GapSize.xs,
      mainAxisSize: MainAxisSize.min,
      children: [
        UnaIconButton.ghost(
          tooltip: 'Reply',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.arrowBendUpLeft),
        ),
        UnaIconButton.ghost(
          tooltip: 'Archive',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.archive),
        ),
        UnaIconButton.ghost(
          tooltip: 'Move to trash',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.trash),
        ),
      ],
    );
  }
}
```

## Sizes and style

`size` takes the three button sizes and reads them as the theme's square ones, which size the glyph on their own. Anything else is the `style`, the same `UnaButtonTheme` a `UnaButton` takes, whose width, height, padding and icon size replace the size's.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class IconButtonSizesExample extends StatelessWidget {
  const IconButtonSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaIconButton.outline(
          size: UnaButtonSize.sm,
          tooltip: 'Add',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        ),
        UnaIconButton.outline(
          tooltip: 'Add',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        ),
        UnaIconButton.outline(
          size: UnaButtonSize.lg,
          tooltip: 'Add',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        ),
        // Anything else is the style: a small, quiet close button.
        UnaIconButton.ghost(
          style: UnaButtonTheme(
            width: 24,
            height: 24,
            iconSize: 14,
            foregroundColor: scheme.mutedForeground,
            hoverForegroundColor: scheme.foreground,
          ),
          tooltip: 'Close',
          onPressed: () {},
          icon: const PhosphorIcon(PhosphorIconsRegular.x),
        ),
      ],
    );
  }
}
```
