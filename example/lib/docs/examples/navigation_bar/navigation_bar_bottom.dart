import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The phone's bar: a floating glass pill with the primary action between
/// the two halves of the destinations, or detached on a disc of its own
/// at the end, as on Liquid Glass.
class NavigationBarBottomExample extends StatefulWidget {
  const NavigationBarBottomExample({super.key});

  @override
  State<NavigationBarBottomExample> createState() =>
      _NavigationBarBottomExampleState();
}

class _NavigationBarBottomExampleState
    extends State<NavigationBarBottomExample> {
  int index = 0;
  int posts = 0;
  var placement = UnaNavigationActionPlacement.between;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        UnaSegmentedControl<UnaNavigationActionPlacement>(
          value: placement,
          onChanged: (value) => setState(() => placement = value),
          segments: const [
            UnaSegment(
              value: UnaNavigationActionPlacement.between,
              label: Text('Between'),
            ),
            UnaSegment(
              value: UnaNavigationActionPlacement.detached,
              label: Text('Detached'),
            ),
          ],
        ),
        Text(
          posts == 0 ? 'Tap + to post' : 'Posts created: $posts',
          style: theme.textTheme.muted,
        ),
        UnaBottomNavigationBar(
          floating: true,
          actionPlacement: placement,
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          action: UnaNavigationAction(
            icon: const PhosphorIcon(PhosphorIconsBold.plus),
            label: 'Create post',
            onPressed: () => setState(() => posts++),
          ),
          destinations: const [
            UnaNavigationDestination(
              icon: PhosphorIcon(PhosphorIconsRegular.house),
              selectedIcon: PhosphorIcon(PhosphorIconsFill.house),
              label: 'Home',
            ),
            UnaNavigationDestination(
              icon: PhosphorIcon(PhosphorIconsRegular.usersThree),
              selectedIcon: PhosphorIcon(PhosphorIconsFill.usersThree),
              label: 'Network',
            ),
            UnaNavigationDestination(
              icon: PhosphorIcon(PhosphorIconsRegular.chatCircleDots),
              selectedIcon: PhosphorIcon(PhosphorIconsFill.chatCircleDots),
              label: 'Messages',
              badgeCount: 3,
            ),
            UnaNavigationDestination(
              icon: PhosphorIcon(PhosphorIconsRegular.briefcase),
              selectedIcon: PhosphorIcon(PhosphorIconsFill.briefcase),
              label: 'Jobs',
            ),
          ],
        ),
      ],
    );
  }
}
