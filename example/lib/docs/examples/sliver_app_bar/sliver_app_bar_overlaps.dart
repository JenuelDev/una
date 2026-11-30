import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `overlapsContent` lays the plain bar over the page instead of above it:
/// the picture that opens the page starts at the top of the screen, behind
/// the bar. Floating, the bar scrolls away with the picture and comes back
/// over the list. The bar is transparent, which draws nothing by itself:
/// `scrim` is the app's own gradient for the title to be read on.
class SliverAppBarOverlapsExample extends StatelessWidget {
  const SliverAppBarOverlapsExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final page = theme.colorScheme.background;
    return PhoneFrame(
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('Lofoten'),
              overlapsContent: true,
              pinned: false,
              floating: true,
              variant: AppBarVariant.transparent,
              scrim: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      page.withValues(alpha: .9),
                      page.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              leading: BackButton(onPressed: () {}),
            ),
            SliverToBoxAdapter(
              child: Image.asset(
                'assets/images/photo_alpine_lake.jpg',
                height: 260,
                fit: BoxFit.cover,
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.lg)),
              sliver: SliverList.separated(
                itemCount: 7,
                separatorBuilder: (_, _) => const Gap.md(),
                itemBuilder: (context, index) => Card(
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
