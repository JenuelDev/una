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
