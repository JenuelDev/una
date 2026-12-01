# Collapsible

One region that opens and closes under its trigger. `trigger` builds the control from the open state and a toggle. It starts from `initiallyOpen` and reports through `onOpenChanged`; a `UnaCollapsibleController` drives it from elsewhere. For a set where opening one closes the others, use `UnaAccordion`.

## Default

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CollapsibleBasicExample extends StatelessWidget {
  const CollapsibleBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return SizedBox(
      width: 350,
      child: UnaCollapsible(
        trigger: (context, open, toggle) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '@noor starred 3 repositories',
                style: theme.textTheme.small,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            UnaIconButton.ghost(
              icon: PhosphorIcon(
                open
                    ? PhosphorIconsRegular.arrowsInLineVertical
                    : PhosphorIconsRegular.caretUpDown,
              ),
              semanticLabel: open ? 'Collapse' : 'Expand',
              onPressed: toggle,
            ),
          ],
        ),
        child: const UnaPadding.only(
          top: 2,
          child: UnaColumn(
            gap: GapSize.sm,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UnaCard(child: Text('@radix-ui/primitives')),
              UnaCard(child: Text('@radix-ui/colors')),
              UnaCard(child: Text('@stitches/react')),
            ],
          ),
        ),
      ),
    );
  }
}
```
