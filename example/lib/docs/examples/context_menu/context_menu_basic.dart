import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ContextMenuBasicExample extends StatefulWidget {
  const ContextMenuBasicExample({super.key});

  @override
  State<ContextMenuBasicExample> createState() =>
      _ContextMenuBasicExampleState();
}

class _ContextMenuBasicExampleState extends State<ContextMenuBasicExample> {
  bool bookmarks = true;
  bool fullUrls = false;
  String person = 'pedro';

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return UnaContextMenuRegion(
      constraints: const BoxConstraints(minWidth: 260),
      items: [
        // With a checkable row in the menu, every row keeps the column of
        // the check marks free: no `UnaMenuItem.inset` is needed.
        UnaMenuItem(
          // Different keys per platform, so the text is given as it is.
          shortcut: UnaMenuShortcut.text(apple ? '⌘[' : 'Alt+←'),
          child: const Text('Back'),
        ),
        UnaMenuItem(
          enabled: false,
          shortcut: UnaMenuShortcut.text(apple ? '⌘]' : 'Alt+→'),
          child: const Text('Forward'),
        ),
        UnaMenuItem(
          // The same key with the platform's own modifier.
          shortcut: UnaMenuShortcut(
            SingleActivator(
              LogicalKeyboardKey.keyR,
              meta: apple,
              control: !apple,
            ),
          ),
          child: const Text('Reload'),
        ),
        const UnaMenuItem(
          trailing: PhosphorIcon(PhosphorIconsRegular.caretRight),
          items: [
            UnaMenuItem(child: Text('Save Page As...')),
            UnaMenuItem(child: Text('Create Shortcut...')),
            UnaMenuDivider(),
            UnaMenuItem(child: Text('Developer Tools')),
          ],
          child: Text('More Tools'),
        ),
        const UnaMenuDivider(),
        UnaMenuCheckboxItem(
          value: bookmarks,
          onChanged: (value) => setState(() => bookmarks = value),
          child: const Text('Show Bookmarks Bar'),
        ),
        UnaMenuCheckboxItem(
          value: fullUrls,
          onChanged: (value) => setState(() => fullUrls = value),
          child: const Text('Show Full URLs'),
        ),
        const UnaMenuDivider(),
        const UnaMenuLabel(child: Text('People')),
        UnaMenuRadioGroup<String>(
          value: person,
          onChanged: (value) => setState(() => person = value),
          children: const [
            UnaMenuRadioItem(value: 'pedro', child: Text('Pedro Duarte')),
            UnaMenuRadioItem(value: 'colm', child: Text('Colm Tuite')),
          ],
        ),
      ],
      child: Container(
        width: 300,
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.md,
        ),
        child: const Text('Right click here'),
      ),
    );
  }
}
