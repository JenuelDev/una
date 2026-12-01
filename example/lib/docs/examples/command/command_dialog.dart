import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CommandDialogExample extends StatelessWidget {
  const CommandDialogExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaButton.outline(
      trailing: const UnaKbd.group(['⌘', 'K']),
      child: const Text('Open command palette'),
      onPressed: () {
        showUnaCommandDialog<String>(
          context: context,
          placeholder: const Text('Type a command or search…'),
          groups: [
            UnaCommandGroup(
              heading: 'Suggestions',
              items: [
                UnaCommandItem(
                  label: 'Calendar',
                  value: 'calendar',
                  leading: const PhosphorIcon(
                    PhosphorIconsRegular.calendarBlank,
                  ),
                  onSelected: () {},
                ),
                UnaCommandItem(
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
