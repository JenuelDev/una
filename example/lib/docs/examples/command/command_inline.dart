import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class CommandInlineExample extends StatelessWidget {
  const CommandInlineExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 450),
      child: UnaCommand(
        autofocus: false,
        decoration: const UnaDecoration(shadows: Shadows.md),
        placeholder: const Text('Type a command or search…'),
        groups: [
          UnaCommandGroup(
            heading: 'Suggestions',
            items: [
              UnaCommandItem(
                label: 'Calendar',
                value: 'calendar',
                leading: const PhosphorIcon(PhosphorIconsRegular.calendarBlank),
                onSelected: () {},
              ),
              UnaCommandItem(
                label: 'Search Emoji',
                value: 'emoji',
                keywords: const ['smiley', 'face'],
                leading: const PhosphorIcon(PhosphorIconsRegular.smiley),
                onSelected: () {},
              ),
            ],
          ),
          UnaCommandGroup(
            heading: 'Settings',
            items: [
              UnaCommandItem(
                label: 'Profile',
                value: 'profile',
                leading: const PhosphorIcon(PhosphorIconsRegular.user),
                trailing: const UnaKbd.group(['⌘', 'P']),
                onSelected: () {},
              ),
              UnaCommandItem(
                label: 'Billing',
                value: 'billing',
                leading: const PhosphorIcon(PhosphorIconsRegular.creditCard),
                trailing: const UnaKbd.group(['⌘', 'B']),
                onSelected: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
