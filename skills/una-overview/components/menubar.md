# Menubar

A visually persistent menu, common in desktop applications.

## Default

Each menu takes the rows of any other menu, here shortcuts, checkbox rows under View and a radio group under Profiles.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class MenubarBasicExample extends StatefulWidget {
  const MenubarBasicExample({super.key});

  @override
  State<MenubarBasicExample> createState() => _MenubarBasicExampleState();
}

class _MenubarBasicExampleState extends State<MenubarBasicExample> {
  bool bookmarksBar = false;
  bool fullUrls = true;
  String profile = 'benoit';

  @override
  Widget build(BuildContext context) {
    // ⌘ on Apple's platforms, Ctrl everywhere else.
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    UnaMenuShortcut keys(LogicalKeyboardKey key, {bool shift = false}) =>
        UnaMenuShortcut(
          SingleActivator(key, meta: apple, control: !apple, shift: shift),
        );
    const more = PhosphorIcon(PhosphorIconsRegular.caretRight);

    return UnaMenubar(
      items: [
        UnaMenubarItem(
          items: [
            UnaMenuItem(
              shortcut: keys(LogicalKeyboardKey.keyT),
              child: const Text('New Tab'),
            ),
            UnaMenuItem(
              shortcut: keys(LogicalKeyboardKey.keyN),
              child: const Text('New Window'),
            ),
            const UnaMenuItem(
              enabled: false,
              child: Text('New Incognito Window'),
            ),
            const UnaMenuDivider(),
            const UnaMenuItem(
              trailing: more,
              items: [
                UnaMenuItem(child: Text('Email Link')),
                UnaMenuItem(child: Text('Messages')),
                UnaMenuItem(child: Text('Notes')),
              ],
              child: Text('Share'),
            ),
            const UnaMenuDivider(),
            UnaMenuItem(
              shortcut: keys(LogicalKeyboardKey.keyP),
              child: const Text('Print...'),
            ),
          ],
          child: const Text('File'),
        ),
        UnaMenubarItem(
          items: [
            UnaMenuItem(
              shortcut: keys(LogicalKeyboardKey.keyZ),
              child: const Text('Undo'),
            ),
            UnaMenuItem(
              shortcut: keys(LogicalKeyboardKey.keyZ, shift: true),
              child: const Text('Redo'),
            ),
            const UnaMenuDivider(),
            const UnaMenuItem(
              trailing: more,
              items: [
                UnaMenuItem(child: Text('Search the Web')),
                UnaMenuDivider(),
                UnaMenuItem(child: Text('Find...')),
                UnaMenuItem(child: Text('Find Next')),
                UnaMenuItem(child: Text('Find Previous')),
              ],
              child: Text('Find'),
            ),
            const UnaMenuDivider(),
            const UnaMenuItem(child: Text('Cut')),
            const UnaMenuItem(child: Text('Copy')),
            const UnaMenuItem(child: Text('Paste')),
          ],
          child: const Text('Edit'),
        ),
        UnaMenubarItem(
          items: [
            UnaMenuCheckboxItem(
              value: bookmarksBar,
              onChanged: (value) => setState(() => bookmarksBar = value),
              child: const Text('Always Show Bookmarks Bar'),
            ),
            UnaMenuCheckboxItem(
              value: fullUrls,
              onChanged: (value) => setState(() => fullUrls = value),
              child: const Text('Always Show Full URLs'),
            ),
            const UnaMenuDivider(),
            // Lined up with the rows above without `UnaMenuItem.inset`.
            UnaMenuItem(
              shortcut: keys(LogicalKeyboardKey.keyR),
              child: const Text('Reload'),
            ),
            const UnaMenuItem(child: Text('Toggle Full Screen')),
          ],
          child: const Text('View'),
        ),
        UnaMenubarItem(
          items: [
            UnaMenuRadioGroup<String>(
              value: profile,
              onChanged: (value) => setState(() => profile = value),
              children: const [
                UnaMenuRadioItem(value: 'andy', child: Text('Andy')),
                UnaMenuRadioItem(value: 'benoit', child: Text('Benoit')),
                UnaMenuRadioItem(value: 'luis', child: Text('Luis')),
              ],
            ),
            const UnaMenuDivider(),
            const UnaMenuItem(child: Text('Edit...')),
            const UnaMenuItem(child: Text('Add Profile...')),
          ],
          child: const Text('Profiles'),
        ),
      ],
    );
  }
}
```
