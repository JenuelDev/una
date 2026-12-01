# Glass

A frosted surface, which is a translucent tint over a blurred, saturated backdrop, with a hairline border. Blur, saturation and opacity come from the style, so `UnaGlass` follows the theme and its brightness.

## Regular and strong

`level` picks how much of the backdrop shows through. Use `UnaGlassLevel.strong` for a surface that carries text, and `UnaGlassLevel.bar` for a panel that should match the bottom bar.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The two levels over a photograph. `regular` lets the backdrop through;
/// `strong` is the one for a surface that carries text.
class GlassLevelsExample extends StatelessWidget {
  const GlassLevelsExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    Widget panel(UnaGlassLevel level, String title, String caption) {
      return UnaGlass(
        level: level,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.large),
            Text(caption, style: theme.textTheme.muted),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: theme.radii.xl2,
      child: SizedBox(
        width: 440,
        child: Stack(
          children: [
            // Something busy behind the glass, so the blur has work to do.
            Positioned.fill(
              child: Image.asset(
                'assets/images/photo_alpine_lake.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 96, 16, 16),
              child: UnaColumn(
                gap: GapSize.md,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  panel(
                    UnaGlassLevel.regular,
                    'Regular',
                    'A light tint. The photo stays visible.',
                  ),
                  panel(
                    UnaGlassLevel.strong,
                    'Strong',
                    'A heavy tint, for longer text.',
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
```

## A dark scrim

`color` replaces the tint and is used at its own alpha. A dark scrim keeps white labels readable over a photo in both light and dark themes.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Labels over a photo. `color` replaces the theme's tint with a dark scrim,
/// used at its own alpha, so white text stays readable in light and dark.
class GlassScrimExample extends StatelessWidget {
  const GlassScrimExample({super.key});

  static const _scrim = Color(0x52090909);
  static const _onScrim = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    Widget label({required IconData icon, required String text}) {
      return UnaGlass(
        color: _scrim,
        borderRadius: theme.radii.full,
        // No hairline: the scrim is the whole surface.
        border: const Border.fromBorderSide(BorderSide.none),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            PhosphorIcon(icon, size: 16, color: _onScrim),
            Text(
              text,
              style: theme.textTheme.small.copyWith(color: _onScrim),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: theme.radii.xl2,
      child: SizedBox(
        width: 440,
        height: 260,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/photo_alpine_lake.jpg',
              fit: BoxFit.cover,
            ),
            PositionedDirectional(
              top: 12,
              end: 12,
              child: label(icon: PhosphorIconsFill.images, text: '1 / 4'),
            ),
            PositionedDirectional(
              start: 12,
              bottom: 12,
              child: label(
                icon: PhosphorIconsFill.mapPin,
                text: 'Alpine lake',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Floating chrome

Scroll the list beneath the toolbar. `shadows` are painted outside the surface and never show through it. Each `UnaGlass` is a compositing layer, so a handful on screen is fine and a long list of them is not.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A toolbar floating over a list. The rows blur as they scroll beneath it,
/// and the shadow is painted outside the glass rather than through it.
class GlassToolbarExample extends StatelessWidget {
  const GlassToolbarExample({super.key});

  static const _files = [
    (PhosphorIconsRegular.filePdf, 'Research summary.pdf', '2.4 MB'),
    (PhosphorIconsRegular.image, 'Onboarding map.jpg', '840 KB'),
    (PhosphorIconsRegular.fileText, 'Interview notes.md', '12 KB'),
    (PhosphorIconsRegular.presentationChart, 'Roadmap review.key', '18 MB'),
    (PhosphorIconsRegular.table, 'Survey results.csv', '96 KB'),
    (PhosphorIconsRegular.fileZip, 'Brand assets.zip', '41 MB'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Container(
      width: 360,
      height: 300,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        borderRadius: theme.radii.xl,
      ),
      // Painted over the content, so nothing covers the frame's corners.
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.border),
        borderRadius: theme.radii.xl,
      ),
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
            children: [
              for (final (icon, name, size) in _files)
                UnaListTile(
                  leading: UnaIconTile(icon: PhosphorIcon(icon)),
                  title: Text(name),
                  subtitle: Text(size),
                ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: UnaGlass(
                borderRadius: theme.radii.full,
                shadows: theme.style.floatingShadow,
                padding: const EdgeInsets.all(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    UnaIconButton.ghost(
                      icon: const PhosphorIcon(
                        PhosphorIconsRegular.shareNetwork,
                      ),
                      semanticLabel: 'Share',
                      onPressed: () {},
                    ),
                    UnaIconButton.ghost(
                      icon: const PhosphorIcon(
                        PhosphorIconsRegular.downloadSimple,
                      ),
                      semanticLabel: 'Download',
                      onPressed: () {},
                    ),
                    UnaIconButton.ghost(
                      icon: const PhosphorIcon(PhosphorIconsRegular.trash),
                      semanticLabel: 'Delete',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Card, Surface or Glass

Three widgets draw a rounded panel, and they differ in where the panel sits. Pick by that, not by how translucent you want it, since the style decides the translucency of all three.

| Widget | What it is | Use it for |
| --- | --- | --- |
| `UnaCard` | Content on the page. Translucent in the default style but not blurred (unless the style sets `cardBlur`), so a page of them costs nothing per frame. It has a title, description and footer, and padding from the theme. | A post, a settings group, a stat, a form, or anything else that scrolls with the page. |
| `UnaSurface` | The skin of something that floats, with the popover's or the menu's colours, hairline, shadow and filter, exactly as `UnaPopover` and the menus paint them. | An overlay you place yourself, such as a search panel under a field, a custom menu or a hover preview. `UnaPopover` already wraps its content in one. |
| `UnaGlass` | The raw material, which is a tint over the blurred backdrop, with a hairline. No padding rules, no text style, no meaning. | Floating chrome over content that moves, such as a toolbar, a pill or a label on a photo. Pass `frosted: false` inside scrolling content. |

If you need only the blur, with a tint of your own, that is `Backdrop`; see Building Blocks.
