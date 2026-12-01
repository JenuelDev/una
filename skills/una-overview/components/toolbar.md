# Toolbar

A bar of actions along the bottom of a screen, for what can be done with what is showing. It has the surface of a `UnaBottomNavigationBar` and follows the same theme, so in a style whose bottom bar floats it is a glass pill, and otherwise it spans the bottom edge.

## In a Scaffold

Give it to a `UnaScaffold` as its `bottomNavigationBar`, and the page scrolls beneath it and is told how far to keep clear. `children` are the actions, usually `UnaIconButton.ghost`s, and `trailing` the one that stands apart. The arrow keys move the focus along the bar.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A toolbar under a message, as a `UnaScaffold`'s bottom bar: icon actions,
/// and the one labelled button at the end.
class ToolbarBasicExample extends StatefulWidget {
  const ToolbarBasicExample({super.key});

  @override
  State<ToolbarBasicExample> createState() => _ToolbarBasicExampleState();
}

class _ToolbarBasicExampleState extends State<ToolbarBasicExample> {
  String last = 'Nothing yet';
  bool flagged = false;

  void _did(String what) => setState(() => last = what);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaTheme(
      data: theme.withFormFactor(FormFactor.mobile),
      child: Container(
        width: 340,
        height: 420,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: theme.radii.xl2),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.xl2,
        ),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: UnaScaffold(
            appBar: const UnaAppBar(title: Text('Release notes')),
            bottomNavigationBar: UnaToolbar(
              trailing: UnaButton(
                onPressed: () => _did('Replied'),
                child: const Text('Reply'),
              ),
              children: [
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.archive),
                  semanticLabel: 'Archive',
                  onPressed: () => _did('Archived'),
                ),
                UnaIconButton.ghost(
                  icon: PhosphorIcon(
                    flagged
                        ? PhosphorIconsFill.flag
                        : PhosphorIconsRegular.flag,
                  ),
                  semanticLabel: flagged ? 'Remove the flag' : 'Flag',
                  onPressed: () => setState(() {
                    flagged = !flagged;
                    last = flagged ? 'Flagged' : 'Flag removed';
                  }),
                ),
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.trash),
                  semanticLabel: 'Delete',
                  onPressed: () => _did('Deleted'),
                ),
              ],
            ),
            body: UnaPageContainer(
              scrollable: true,
              child: UnaColumn(
                gap: GapSize.md,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(last, style: theme.textTheme.muted),
                  for (var i = 1; i <= 5; i++)
                    UnaCard(
                      title: Text('Note $i'),
                      description: const Text(
                        'The page scrolls beneath the toolbar.',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## Docked

`floating: false` docks the bar under a hairline. `leading` stands at the start, and `alignment` places the actions in the width that is left. Plain text and icons take the colour and size of the bar.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `floating: false` docks the bar along the bottom edge, whatever the
/// style says. `leading` stands apart at the start, and `alignment` places
/// the actions in the width that is left.
class ToolbarDockedExample extends StatefulWidget {
  const ToolbarDockedExample({super.key});

  @override
  State<ToolbarDockedExample> createState() => _ToolbarDockedExampleState();
}

class _ToolbarDockedExampleState extends State<ToolbarDockedExample> {
  final formats = <String>{'bold'};

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Container(
      width: 380,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        borderRadius: theme.radii.xl2,
        border: Border.all(color: theme.colorScheme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.lg)),
            child: Text(
              'Select some text to format it.',
              style: theme.textTheme.muted,
            ),
          ),
          // No screen under the bar here, so no safe area to keep clear
          // of.
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: UnaToolbar(
              floating: false,
              alignment: MainAxisAlignment.end,
              leading: Text('${formats.length} on'),
              children: [
                for (final (name, icon) in const [
                  ('bold', PhosphorIconsRegular.textB),
                  ('italic', PhosphorIconsRegular.textItalic),
                  ('underline', PhosphorIconsRegular.textUnderline),
                  ('link', PhosphorIconsRegular.link),
                ])
                  UnaToggle(
                    value: formats.contains(name),
                    onChanged: (on) => setState(
                      () => on ? formats.add(name) : formats.remove(name),
                    ),
                    child: PhosphorIcon(icon, semanticLabel: name),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```
