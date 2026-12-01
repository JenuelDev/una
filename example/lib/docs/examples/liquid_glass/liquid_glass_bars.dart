import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The bars of a phone screen on Liquid Glass. The app bar has no fill and
/// no edge: what scrolls under it is blurred and faded into the page, more
/// the nearer the top, and its buttons sit on glass capsules. The bottom
/// bar is a capsule whose selection is a lens that slides between the
/// tabs, with its action on a capsule of its own beside them: iOS 26's
/// split bar.
class LiquidGlassBarsExample extends StatefulWidget {
  const LiquidGlassBarsExample({super.key});

  @override
  State<LiquidGlassBarsExample> createState() => _LiquidGlassBarsExampleState();
}

final _themes = Expando<UnaThemeData>();

/// The ambient theme with Liquid Glass on everywhere, at the phone form
/// factor — a desktop's top bar stays solid — derived once.
UnaThemeData _liquid(UnaThemeData ambient) => _themes[ambient] ??= ambient
    .copyWith(
      liquidGlass: ambient.liquidGlass.copyWith(mode: LiquidGlassMode.always),
    )
    .withFormFactor(FormFactor.mobile);

class _LiquidGlassBarsExampleState extends State<LiquidGlassBarsExample> {
  var selected = 0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaTheme(
      data: _liquid(theme),
      child: ClipRRect(
        borderRadius: theme.radii.xl2,
        child: SizedBox(
          width: 390,
          height: 520,
          child: UnaScaffold(
            appBar: UnaAppBar(
              title: const Text('Inbox'),
              surfaceBehavior: UnaAppBarSurfaceBehavior.whenScrolled,
              actions: [
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.funnel),
                  semanticLabel: 'Filter',
                  onPressed: () {},
                ),
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
                  semanticLabel: 'More',
                  onPressed: () {},
                ),
              ],
            ),
            bottomNavigationBar: UnaBottomNavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (index) =>
                  setState(() => selected = index),
              action: UnaNavigationAction(
                icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
                label: 'Search',
                onPressed: () {},
              ),
              destinations: const [
                UnaNavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.tray),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.tray),
                  label: 'Inbox',
                ),
                UnaNavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.paperPlaneTilt),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.paperPlaneTilt),
                  label: 'Sent',
                ),
                UnaNavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.archive),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.archive),
                  label: 'Archive',
                ),
              ],
            ),
            body: ListView.builder(
              itemCount: 30,
              itemBuilder: (context, index) => UnaListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: HSLColor.fromAHSL(
                      1,
                      index * 37 % 360,
                      .6,
                      .55,
                    ).toColor(),
                  ),
                ),
                title: Text('Message ${index + 1}'),
                subtitle: const Text('Scroll me under the bars'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
