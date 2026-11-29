import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `AppBarVariant.transparent`: no fill, no hairline and no blur. The page
/// starts under the bar, with a picture, and shows through it under a scrim
/// of the page colour that fades out a little below the bar. It is Liquid
/// Glass's soft scroll edge without the glass.
class AppBarTransparentExample extends StatelessWidget {
  const AppBarTransparentExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return PhoneFrame(
      height: 460,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lofoten'),
          variant: AppBarVariant.transparent,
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
