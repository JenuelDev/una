import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `surfaceBuilder`: the app builds what is behind the title and the
/// buttons, and the bar draws nothing of its own. The page starts under
/// the bar, with a picture, which shows as it is while the page is at its
/// top; as the page scrolls under the bar, a gradient of the page colour
/// comes in, by how far the builder is told the page has scrolled.
class AppBarSurfaceBuilderExample extends StatelessWidget {
  const AppBarSurfaceBuilderExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    final page = theme.colorScheme.background;
    return PhoneFrame(
      height: 460,
      child: UnaScaffold(
        appBar: UnaAppBar(
          title: const Text('Lofoten'),
          surfaceBuilder: (context, state) => Opacity(
            // From 0, at the top of the page, to 1, 32 points on.
            opacity: state.scrolledUnder,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [page, page, page.withValues(alpha: 0)],
                  stops: const [0, .7, 1],
                ),
              ),
            ),
          ),
          actions: [
            UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
              semanticLabel: 'Share',
              onPressed: () {},
            ),
          ],
        ),
        // No padding of its own, so the picture runs up under the bar.
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Image.asset(
              'assets/images/photo_alpine_lake.jpg',
              height: 240,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: EdgeInsets.all(gap(GapSize.lg)),
              child: UnaColumn(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                gap: GapSize.md,
                children: [
                  for (final day in const ['Reine', 'Hamnøy', 'Henningsvær'])
                    UnaCard(
                      title: Text(day),
                      description: const Text('One night'),
                      child: Text(
                        'Up before the light for the ridge above the '
                        'harbour, then the long road north along the water.',
                        style: theme.textTheme.small,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
