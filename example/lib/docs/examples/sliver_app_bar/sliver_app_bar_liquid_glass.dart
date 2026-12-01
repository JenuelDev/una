import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A large bar over a photograph, una's own and on Liquid Glass. Both are
/// bare at first: only their buttons, over the picture, which goes with the
/// page. When the title is in the toolbar the bar takes its surface: una's
/// own its colour and hairline, the glass bar frosted glass with a
/// straight edge.
class SliverAppBarLiquidGlassExample extends StatelessWidget {
  const SliverAppBarLiquidGlassExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: WrapAlignment.center,
      children: [
        _Screen(label: 'Una\'s own', liquidGlass: LiquidGlassMode.never),
        _Screen(label: 'Liquid Glass', liquidGlass: LiquidGlassMode.always),
      ],
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({required this.label, required this.liquidGlass});

  final String label;
  final LiquidGlassMode liquidGlass;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(label, style: theme.textTheme.small),
        PhoneFrame(
          height: 520,
          child: UnaScaffold(
            body: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                UnaSliverAppBar.large(
                  liquidGlass: liquidGlass,
                  title: const Text('Summit Stage'),
                  subtitle: const Text(
                    'Three nights in the mountains',
                    style: TextStyle(color: Color(0xd9ffffff)),
                  ),
                  largeTitleStyle: const TextStyle(color: Color(0xffffffff)),
                  expandedHeight: 200,
                  // The picture, and the app's own shade for the white titles.
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/photo_summit_stage.jpg',
                        fit: BoxFit.cover,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0x99000000)],
                            stops: [.45, 1],
                          ),
                        ),
                      ),
                    ],
                  ),
                  leading: UnaBackButton(onPressed: () {}),
                  actions: [
                    UnaIconButton.ghost(
                      icon: const PhosphorIcon(
                        PhosphorIconsRegular.shareNetwork,
                      ),
                      semanticLabel: 'Share',
                      onPressed: () {},
                    ),
                  ],
                ),
                SliverPadding(
                  padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.lg)),
                  sliver: SliverList.separated(
                    itemCount: 6,
                    separatorBuilder: (_, _) => const Gap.md(),
                    itemBuilder: (context, index) => UnaCard(
                      title: Text('Night ${index + 1}'),
                      description: const Text('Main stage, 21:00'),
                      child: Text(
                        'Doors at 20:00, the first act as the light goes, '
                        'and the headliner under the stars.',
                        style: theme.textTheme.small,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
