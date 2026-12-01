import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A picture behind the large title. `background` takes any widget and the
/// bar adds nothing to it: here the picture, and over its lower half a
/// shade for the titles to be read on, which are white (`largeTitleStyle`;
/// the small title in the collapsed bar keeps the bar's colour). It
/// scrolls away with the page, under the toolbar, and stretches when the
/// page is pulled down.
class SliverAppBarBackgroundExample extends StatelessWidget {
  const SliverAppBarBackgroundExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return PhoneFrame(
      child: UnaScaffold(
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            UnaSliverAppBar.large(
              title: const Text('Lofoten'),
              subtitle: const Text(
                'Seven days above the Arctic Circle',
                style: TextStyle(color: Color(0xd9ffffff)),
              ),
              largeTitleStyle: const TextStyle(color: Color(0xffffffff)),
              expandedHeight: 220,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/photo_alpine_lake.jpg',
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
                  icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
                  semanticLabel: 'Share',
                  onPressed: () {},
                ),
              ],
            ),
            SliverPadding(
              padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.lg)),
              sliver: SliverList.separated(
                itemCount: 7,
                separatorBuilder: (_, _) => const Gap.md(),
                itemBuilder: (context, index) => UnaCard(
                  title: Text('Day ${index + 1}'),
                  description: const Text('Reine to Hamnøy'),
                  child: Text(
                    'Up before the light for the ridge above the harbour, '
                    'then the long road north along the water.',
                    style: theme.textTheme.small,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
