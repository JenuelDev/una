# Dropdown Menu

A menu that opens from a trigger, below it and aligned to its start, flipping to stay on screen. `builder` builds the trigger with the menu's controller. It takes a `UnaContextMenu`'s items, scrolls when long, and answers the arrow keys and type-ahead.

## Default

A label, a submenu, a `destructive` row and `UnaMenuShortcut`s, written the way the platform writes them (⌘ on Apple platforms, Ctrl elsewhere).

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class DropdownMenuBasicExample extends StatelessWidget {
  const DropdownMenuBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    // ⌘ on Apple's platforms, Ctrl everywhere else. `UnaMenuShortcut` writes
    // either the way the platform does; binding the keys is the app's job.
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    SingleActivator keys(LogicalKeyboardKey key, {bool shift = false}) =>
        SingleActivator(key, meta: apple, control: !apple, shift: shift);

    return UnaDropdownMenu(
      constraints: const BoxConstraints(minWidth: 224),
      items: [
        const UnaMenuLabel(child: Text('My account')),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.user),
          shortcut: UnaMenuShortcut(keys(LogicalKeyboardKey.keyP, shift: true)),
          child: const Text('Profile'),
        ),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.gear),
          shortcut: UnaMenuShortcut(keys(LogicalKeyboardKey.comma)),
          child: const Text('Settings'),
        ),
        const UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.users),
          trailing: PhosphorIcon(PhosphorIconsRegular.caretRight),
          items: [
            UnaMenuItem(child: Text('Email')),
            UnaMenuItem(child: Text('Message')),
            UnaMenuDivider(),
            UnaMenuItem(
              trailing: PhosphorIcon(PhosphorIconsRegular.caretRight),
              items: [
                UnaMenuItem(child: Text('Slack')),
                UnaMenuItem(child: Text('Discord')),
                UnaMenuItem(child: Text('Copy Invite Link')),
              ],
              child: Text('More...'),
            ),
          ],
          child: Text('Invite users'),
        ),
        const UnaMenuDivider(),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.signOut),
          shortcut: UnaMenuShortcut(keys(LogicalKeyboardKey.keyQ, shift: true)),
          destructive: true,
          child: const Text('Log out'),
        ),
      ],
      builder: (context, controller, _) => UnaButton.outline(
        onPressed: controller.toggle,
        child: const Text('Open'),
      ),
    );
  }
}
```

## Checkbox and radio items

Checkable rows are controlled. A click toggles one and closes the menu like any row; Space toggles it and keeps the menu open, so several can be set in one visit. Every row keeps the check column free, so the labels line up.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

enum _PanelSide { top, bottom, end }

class DropdownMenuCheckableExample extends StatefulWidget {
  const DropdownMenuCheckableExample({super.key});

  @override
  State<DropdownMenuCheckableExample> createState() =>
      _DropdownMenuCheckableExampleState();
}

class _DropdownMenuCheckableExampleState
    extends State<DropdownMenuCheckableExample> {
  bool statusBar = true;
  bool minimap = false;
  bool panel = true;
  _PanelSide side = _PanelSide.bottom;

  @override
  Widget build(BuildContext context) {
    return UnaDropdownMenu(
      constraints: const BoxConstraints(minWidth: 224),
      // The rows are controlled: each reports a change, and the rebuild
      // shows it while the menu is still open.
      items: [
        const UnaMenuLabel(child: Text('Appearance')),
        UnaMenuCheckboxItem(
          value: statusBar,
          onChanged: (value) => setState(() => statusBar = value),
          child: const Text('Status bar'),
        ),
        UnaMenuCheckboxItem(
          value: minimap,
          // No callback: the row is shown, and cannot be toggled.
          onChanged: null,
          child: const Text('Minimap'),
        ),
        UnaMenuCheckboxItem(
          value: panel,
          onChanged: (value) => setState(() => panel = value),
          child: const Text('Panel'),
        ),
        const UnaMenuDivider(),
        const UnaMenuLabel(child: Text('Panel position')),
        UnaMenuRadioGroup<_PanelSide>(
          value: side,
          onChanged: (value) => setState(() => side = value),
          children: const [
            UnaMenuRadioItem(value: _PanelSide.top, child: Text('Top')),
            UnaMenuRadioItem(value: _PanelSide.bottom, child: Text('Bottom')),
            UnaMenuRadioItem(value: _PanelSide.end, child: Text('Right')),
          ],
        ),
        const UnaMenuDivider(),
        // A plain row keeps the column of the check marks free, so its
        // label lines up with the ones above.
        UnaMenuItem(
          onPressed: () => setState(() {
            statusBar = true;
            panel = true;
            side = _PanelSide.bottom;
          }),
          child: const Text('Reset layout'),
        ),
      ],
      builder: (context, controller, _) => UnaButton.outline(
        onPressed: controller.toggle,
        leading: const PhosphorIcon(PhosphorIconsRegular.layout),
        child: const Text('View'),
      ),
    );
  }
}
```
