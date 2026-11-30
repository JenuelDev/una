import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `AppBarVariant.transparent`: nothing behind the title and the buttons.
/// The page starts under the bar, with a picture, and shows through it as
/// it is. What the title is read on is the app's: here `scrim`, a gradient
/// of the page colour behind the bar.
class AppBarTransparentExample extends StatelessWidget {
  const AppBarTransparentExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    final page = theme.colorScheme.background;
    return PhoneFrame(
      height: 460,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lofoten'),
          variant: AppBarVariant.transparent,
          scrim: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [page.withValues(alpha: .9), page.withValues(alpha: 0)],
              ),
            ),
          ),
          // Not Liquid Glass here, wherever the docs are read.
          liquidGlass: LiquidGlassMode.never,
          actions: [
            IconButton(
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
                    Card(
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
