# Command

A command palette, which is a search field over grouped `CommandItem`s, filtered as you type and walked with the keyboard.

## Inline

The arrow keys move the highlight, Home and End jump to the ends, Enter chooses; the focus stays in the search field. `keywords` let an item match terms its label does not contain.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CommandInlineExample extends StatelessWidget {
  const CommandInlineExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 450),
      child: Command(
        autofocus: false,
        decoration: const UnaDecoration(shadows: Shadows.md),
        placeholder: const Text('Type a command or search…'),
        groups: [
          CommandGroup(
            heading: 'Suggestions',
            items: [
              CommandItem(
                label: 'Calendar',
                value: 'calendar',
                leading: const PhosphorIcon(PhosphorIconsRegular.calendarBlank),
                onSelected: () {},
              ),
              CommandItem(
                label: 'Search Emoji',
                value: 'emoji',
                keywords: const ['smiley', 'face'],
                leading: const PhosphorIcon(PhosphorIconsRegular.smiley),
                onSelected: () {},
              ),
            ],
          ),
          CommandGroup(
            heading: 'Settings',
            items: [
              CommandItem(
                label: 'Profile',
                value: 'profile',
                leading: const PhosphorIcon(PhosphorIconsRegular.user),
                trailing: const Kbd.group(['⌘', 'P']),
                onSelected: () {},
              ),
              CommandItem(
                label: 'Billing',
                value: 'billing',
                leading: const PhosphorIcon(PhosphorIconsRegular.creditCard),
                trailing: const Kbd.group(['⌘', 'B']),
                onSelected: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

## Dialog

`showCommandDialog` opens the palette over the page, the ⌘K pattern. Its future completes with the chosen item's `value`, or null when dismissed. Binding the shortcut is up to the app.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CommandDialogExample extends StatelessWidget {
  const CommandDialogExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Button.outline(
      trailing: const Kbd.group(['⌘', 'K']),
      child: const Text('Open command palette'),
      onPressed: () {
        showCommandDialog<String>(
          context: context,
          placeholder: const Text('Type a command or search…'),
          groups: [
            CommandGroup(
              heading: 'Suggestions',
              items: [
                CommandItem(
                  label: 'Calendar',
                  value: 'calendar',
                  leading: const PhosphorIcon(
                    PhosphorIconsRegular.calendarBlank,
                  ),
                  onSelected: () {},
                ),
                CommandItem(
                  label: 'Sign out',
                  value: 'signout',
                  keywords: const ['logout', 'exit'],
                  leading: const PhosphorIcon(PhosphorIconsRegular.signOut),
                  onSelected: () {},
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
```
