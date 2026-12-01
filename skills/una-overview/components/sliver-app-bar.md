# Sliver App Bar

An app bar that lives in the scroll view. It can carry a large title that collapses into the toolbar, scroll away with the page, or come back when the reader turns round. Make it the first sliver of the `CustomScrollView` in a `UnaScaffold`'s body and give the scaffold no `appBar`. It follows the scroll at paint time — scrolling builds and lays out nothing in it.

## Large title

`UnaSliverAppBar.large` sets the title large under the toolbar, at the page margin. As the page scrolls the large title goes with it and dissolves as it passes under the toolbar, and the same title comes in small, on a timer. Until then the bar is bare, only its buttons over the page; it takes its surface with the small title. That surface is the bar colour, opaque or over the blurred page, and on Liquid Glass frosted glass with a straight edge (see `UnaAppBar` for `liquidGlass` and `translucent`). Only an opaque bar of Liquid Glass with no picture is filled from the start. With bouncing physics, pulling down grows the expanded area and the title a little (`stretch`). The large title's style is `largeTitleStyle`, over `UnaAppBarTheme.largeTitleStyle`.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A large title. Scroll: it slides under the toolbar, the same title fades
/// in small, and the bar takes its surface. Pull down at the top and the
/// title grows a little.
class SliverAppBarLargeExample extends StatelessWidget {
  const SliverAppBarLargeExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      child: UnaScaffold(
        // No `appBar`: the bar is the first sliver of the page.
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            UnaSliverAppBar.large(
              title: const Text('Library'),
              subtitle: const Text('128 albums'),
              actions: [
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.plus),
                  semanticLabel: 'Add',
                  onPressed: () {},
                ),
              ],
            ),
            SliverList.builder(
              itemCount: 30,
              itemBuilder: (context, index) => UnaListTile(
                leading: const UnaIconTile(
                  icon: PhosphorIcon(PhosphorIconsRegular.vinylRecord),
                ),
                title: Text('Album ${index + 1}'),
                subtitle: const Text('12 songs'),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## With a search field

`bottom`, for a search field, a `UnaTabBar` or filter chips, stays when the title has gone. The bar is measured, so it can be any height.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A search field in `bottom`. It stays under the toolbar when the large
/// title has gone, inside the bar's surface.
class SliverAppBarBottomExample extends StatefulWidget {
  const SliverAppBarBottomExample({super.key});

  @override
  State<SliverAppBarBottomExample> createState() =>
      _SliverAppBarBottomExampleState();
}

class _SliverAppBarBottomExampleState extends State<SliverAppBarBottomExample> {
  static const _people = [
    'Aisha Rahman',
    'Claire Dubois',
    'Elena Petrova',
    'Freya Holm',
    'Irina Volkova',
    'Julian Reyes',
    'Mateo Alvarez',
    'Mei Tanaka',
    'Noor Haddad',
    'Omar Rahimi',
    'Rafael Cruz',
    'Sara Lindqvist',
  ];

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final margin = theme.layoutTheme.gap(GapSize.lg);
    final matches = [
      for (final person in _people)
        if (person.toLowerCase().contains(_query.toLowerCase())) person,
    ];
    return PhoneFrame(
      child: UnaScaffold(
        body: CustomScrollView(
          slivers: [
            UnaSliverAppBar.large(
              title: const Text('Contacts'),
              bottom: Padding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  0,
                  margin,
                  theme.layoutTheme.gap(GapSize.md),
                ),
                // Cancel slides in beside the field while it has the
                // focus, as in a search bar on iOS.
                child: UnaSearchField(
                  showCancel: true,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            SliverList.builder(
              itemCount: matches.length,
              itemBuilder: (context, index) => UnaListTile(
                leading: UnaAvatar('', fallback: Text(matches[index][0])),
                title: Text(matches[index]),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## With a picture

`background` fills the expanded area behind the title and the toolbar, and takes any widget. It is shown as it is and scrolls away with the page, under the toolbar; pulled down past the top, it stretches. The bar adds nothing to it, so titles that need a ground on a picture get one from the widget itself, as the shade here. `largeTitleStyle` makes the large title white; the small one in the collapsed bar is the same widget and keeps the bar's colour, and the subtitle, shown once, is styled on its own `Text`. `expandedHeight` gives the picture room.

```dart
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
```

## Una's own or Liquid Glass, over a picture

Over a `background` picture una's own bar puts its buttons on discs, and the glass bar on its capsules. Both are bare at first, the picture behind their buttons; it goes with the page as the bar collapses, under the toolbar. When the title is in the toolbar the bar takes its surface with it. Una's own takes its colour and hairline, the glass bar frosted glass with a straight edge and no hairline (with `translucent: false`, the bar colour, opaque).

```dart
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
```

## Over the page

`overlapsContent` lays the plain bar over the slivers after it rather than above them. It takes no room in the scroll view, and a page that opens with a picture starts at the top of the screen, behind the bar. Here the bar is floating and stands on a surface of the app's own (`surfaceBuilder`), which is nothing over the picture and a gradient once the page has scrolled under it. A translucent bar shows the picture through its blur, and a bar with `UnaAppBarSurfaceBehavior.whenScrolled` is bare over it.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `overlapsContent` lays the plain bar over the page instead of above it:
/// the picture that opens the page starts at the top of the screen, behind
/// the bar. Floating, the bar scrolls away with the picture and comes back
/// over the list. The bar's surface is the app's own (`surfaceBuilder`):
/// nothing over the picture, a gradient of the page colour once the page
/// has scrolled under it.
class SliverAppBarOverlapsExample extends StatelessWidget {
  const SliverAppBarOverlapsExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final page = theme.colorScheme.background;
    return PhoneFrame(
      child: UnaScaffold(
        body: CustomScrollView(
          slivers: [
            UnaSliverAppBar(
              title: const Text('Lofoten'),
              overlapsContent: true,
              pinned: false,
              floating: true,
              surfaceBuilder: (context, state) => Opacity(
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
              leading: UnaBackButton(onPressed: () {}),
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
```

## Floating

The plain constructor looks like a `UnaAppBar`. `pinned`, the default, keeps it at the top. Unpinned it scrolls away, and with `floating` it returns as soon as the page moves the other way, wherever the page is. With no `title` the plain bar is only its buttons while the page is at its top, on Liquid Glass on their capsules and on una's own bar as discs, and takes its surface as the page scrolls under it. That is the soft blur on glass, and the bar colour, translucent or opaque, with its hairline on una's own. `surfaceBehavior: UnaAppBarSurfaceBehavior.always` on the bar keeps the surface at rest.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A plain bar that is not pinned. It scrolls away with the page; with
/// `floating` it comes back the moment the page is scrolled the other way,
/// and settles fully in or out when the scrolling stops.
class SliverAppBarFloatingExample extends StatelessWidget {
  const SliverAppBarFloatingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      child: UnaScaffold(
        body: CustomScrollView(
          slivers: [
            UnaSliverAppBar(
              pinned: false,
              floating: true,
              title: const Text('Feed'),
              actions: [
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.bell),
                  semanticLabel: 'Notifications',
                  onPressed: () {},
                ),
              ],
            ),
            SliverList.builder(
              itemCount: 40,
              itemBuilder: (context, index) => UnaListTile(
                title: Text('Post ${index + 1}'),
                subtitle: const Text('Scroll down, then a little back up'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```
