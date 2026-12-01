# App Bar

The bar across the top of a screen, with a logo or back button, a title, and actions. It comes in three kinds, one with a title, one with only its buttons, and one with a background of your own (`surfaceBuilder`). What the first two stand on follows two settings, whether the bar is Liquid Glass and whether it is translucent. Its height follows the form factor. Put it in a `UnaScaffold` so the page scrolls beneath it. For a bar that scrolls with the page or carries a large title, see `UnaSliverAppBar`.

## Leading, title and actions

Without a `middle`, the title fills the space between `leading` and `actions`, truncates when it runs out, and is the page's heading for a screen reader. A `UnaButton` or `UnaIconButton` in the bar that names no variant takes the bar's. On the bar's surface that is a bare glyph, aligned to the margin by its glyph rather than its box. On a capsule of Liquid Glass it is a plain icon, and over a `UnaSliverAppBar.background` picture an outline disc. Name a variant only to override that.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A back button, a title and two actions. Without a `middle`, the title
/// takes the space between the leading widget and the actions. The buttons
/// name no variant: the bar gives them the look for what it is drawn on.
class AppBarBasicExample extends StatelessWidget {
  const AppBarBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Container(
      width: 520,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          UnaAppBar(
            // Not at the top of the screen here, so no status bar inset.
            primary: false,
            leading: UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.arrowLeft),
              semanticLabel: 'Back',
              onPressed: () {},
            ),
            title: const Text('Messages'),
            actions: [
              UnaIconButton(
                icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
                semanticLabel: 'Search',
                onPressed: () {},
              ),
              UnaIconButton(
                icon: const PhosphorIcon(PhosphorIconsRegular.notePencil),
                semanticLabel: 'New message',
                onPressed: () {},
              ),
            ],
          ),
          SizedBox(
            height: 120,
            child: Center(
              child: Text('Page content', style: theme.textTheme.muted),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Una's own bar or Liquid Glass

Una's own bar has bare buttons and a hairline under it. On Liquid Glass the buttons stand on capsules of glass and the bar has no hairline. With a title it is frosted glass with a straight lower edge, there from the start. With no title it is only its buttons, and once the page scrolls under them the page is blurred more the nearer it is to the top, with nothing laid over the blur. `liquidGlass` chooses per bar, `UnaAppBarTheme.liquidGlass` for the app; `auto`, the default, is Liquid Glass on iOS and macOS at the mobile form factor. A browser cannot draw the soft edge, so there a glass bar is una's own, opaque, unless the bar or the app says `LiquidGlassMode.always`, or the theme turns on `LiquidGlassTheme.webScrollEdge`, which blurs a snapshot of the page every frame the edge shows. `UnaAppBar.usesLiquidGlass(context)` says which a page has.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The same screen three times: una's own bar, with its bare buttons and
/// its hairline; the bar on Liquid Glass, frosted, with a straight edge,
/// its buttons on capsules of glass; and the glass bar with no title, which
/// is only its buttons, the page under them blurred, and no more than
/// blurred, once it has scrolled there. The photo starts under the bar;
/// scroll a list to bring the rows under it.
class AppBarLiquidGlassExample extends StatelessWidget {
  const AppBarLiquidGlassExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: WrapAlignment.center,
      children: [
        _Screen(label: 'Una\'s own', liquidGlass: LiquidGlassMode.never),
        // `always` asks for the glass on every platform.
        _Screen(label: 'Liquid Glass', liquidGlass: LiquidGlassMode.always),
        // In a browser this bar's soft edge is drawn from a snapshot of the
        // page.
        _Screen(
          label: 'Liquid Glass, no title',
          liquidGlass: LiquidGlassMode.always,
          titled: false,
        ),
      ],
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({
    required this.label,
    required this.liquidGlass,
    this.titled = true,
  });

  final String label;
  final LiquidGlassMode liquidGlass;
  final bool titled;

  static const _places = [
    ('Reine', 'A fishing village under the peaks'),
    ('Hamnøy', 'Red cabins on the water'),
    ('Sakrisøy', 'A yellow harbour and its bridges'),
    ('Nusfjord', 'One of the oldest fishing villages'),
    ('Henningsvær', 'A football pitch on the rocks'),
    ('Kvalvika', 'A beach behind the ridge'),
    ('Ryten', 'The view down onto Kvalvika'),
    ('Haukland', 'White sand and turquoise water'),
    ('Uttakleiv', 'Round stones and the midnight sun'),
    ('Eggum', 'An old radar station by the sea'),
    ('Unstad', 'Surf under the mountains'),
    ('Å', 'The road ends at the last letter'),
    ('Moskenes', 'The ferry to Bodø'),
    ('Fredvang', 'Two bridges to the beaches'),
  ];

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
            appBar: UnaAppBar(
              liquidGlass: liquidGlass,
              title: titled ? const Text('Lofoten') : null,
              leading: UnaBackButton(onPressed: () {}),
              actions: [
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.heart),
                  semanticLabel: 'Save',
                  onPressed: () {},
                ),
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
                  semanticLabel: 'Share',
                  onPressed: () {},
                ),
              ],
            ),
            // No padding of its own: the photo starts under the bar, and
            // the rows scroll up under it.
            body: ListView(
              padding: EdgeInsets.zero,
              children: [
                Image.asset(
                  'assets/images/photo_alpine_lake.jpg',
                  height: 260,
                  fit: BoxFit.cover,
                ),
                for (final (name, line) in _places)
                  UnaListTile(
                    title: Text(name),
                    subtitle: Text(line),
                    showChevron: true,
                    onTap: () {},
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

## Translucent or opaque

`translucent` says whether the page shows through the bar. True is the page blurred and tinted with the bar colour, and false is the bar colour at full opacity. On una's own bar both keep the hairline; on Liquid Glass neither has one, and a translucent bar with no title is only its buttons. It is the top bar's setting, `UnaAppBarTheme.translucent` for the app and the bar's own over it. With neither, a glass bar is translucent and una's own is where the style's bar colour is (its `barOpacity`).

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `translucent`, on and off, on una's own bar and on Liquid Glass. On: the
/// page under the bar blurred and tinted with the bar colour. Off: the bar
/// colour, opaque. The photo starts under the bar; scroll a list to bring
/// the rows under it.
class AppBarTranslucentExample extends StatelessWidget {
  const AppBarTranslucentExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: WrapAlignment.center,
      children: [
        _Screen(label: 'Translucent', translucent: true),
        _Screen(label: 'Opaque', translucent: false),
        _Screen(
          label: 'Liquid Glass, translucent',
          translucent: true,
          glass: true,
        ),
        _Screen(label: 'Liquid Glass, opaque', translucent: false, glass: true),
      ],
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({
    required this.label,
    required this.translucent,
    this.glass = false,
  });

  final String label;
  final bool translucent;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(label, style: theme.textTheme.small),
        PhoneFrame(
          height: 420,
          child: UnaScaffold(
            appBar: UnaAppBar(
              translucent: translucent,
              liquidGlass: glass
                  ? LiquidGlassMode.always
                  : LiquidGlassMode.never,
              title: const Text('Lofoten'),
              actions: [
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.heart),
                  semanticLabel: 'Save',
                  onPressed: () {},
                ),
              ],
            ),
            // No padding of its own: the photo starts under the bar.
            body: ListView(
              padding: EdgeInsets.zero,
              children: [
                Image.asset(
                  'assets/images/photo_alpine_lake.jpg',
                  height: 240,
                  fit: BoxFit.cover,
                ),
                for (final name in const [
                  'Reine',
                  'Hamnøy',
                  'Sakrisøy',
                  'Nusfjord',
                  'Henningsvær',
                  'Kvalvika',
                  'Ryten',
                  'Haukland',
                ])
                  UnaListTile(
                    title: Text(name),
                    showChevron: true,
                    onTap: () {},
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

## The leading button it shows by itself

A bar with no `leading` shows the button its place calls for. That is a `UnaCloseButton` on a full-screen dialog, a `UnaBackButton` on a page that can be popped, a menu button over a `UnaScaffold` with a drawer, and nothing on the first page. `automaticallyImplyLeading: false` turns it off. Likewise a bar with no `actions` over a scaffold with an end drawer shows the button that opens it (`automaticallyImplyActions`).

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// None of these bars is given a `leading`. The first page has nothing to
/// go back to; the pushed one gets a back button; the full-screen dialog
/// gets a close button.
class AppBarLeadingExample extends StatelessWidget {
  const AppBarLeadingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhoneFrame(height: 420, child: _Page(depth: 0));
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.depth, this.dialog = false});

  final int depth;
  final bool dialog;

  @override
  Widget build(BuildContext context) {
    return UnaScaffold(
      appBar: UnaAppBar(
        title: Text(
          dialog
              ? 'New message'
              : depth == 0
              ? 'Inbox'
              : 'Thread $depth',
        ),
      ),
      body: Center(
        child: UnaColumn(
          mainAxisSize: MainAxisSize.min,
          gap: GapSize.md,
          children: [
            UnaButton.outline(
              onPressed: () => Navigator.of(context).push(
                UnaPageRoute<void>(builder: (_) => _Page(depth: depth + 1)),
              ),
              child: const Text('Push a page'),
            ),
            UnaButton.outline(
              onPressed: () => Navigator.of(context).push(
                UnaPageRoute<void>(
                  fullscreenDialog: true,
                  builder: (_) => _Page(depth: depth, dialog: true),
                ),
              ),
              child: const Text('Open a full-screen dialog'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Centred title

`centerTitle` centres the title whatever sits on either side, and truncates it rather than running it under the buttons. `UnaAppBarTheme.centerTitle` sets it for the whole app.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `centerTitle` puts the title in the centre of the bar — not of the space
/// the buttons leave — the way a pushed page is titled on iOS.
class AppBarCenterTitleExample extends StatelessWidget {
  const AppBarCenterTitleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      height: 260,
      child: UnaScaffold(
        appBar: UnaAppBar(
          centerTitle: true,
          leading: UnaBackButton(onPressed: () {}),
          title: const Text('Notifications'),
          actions: [
            UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.gear),
              semanticLabel: 'Settings',
              onPressed: () {},
            ),
            UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.checks),
              semanticLabel: 'Mark all as read',
              onPressed: () {},
            ),
          ],
        ),
        body: Center(
          child: Text(
            'You are all caught up',
            style: UnaTheme.of(context).textTheme.muted,
          ),
        ),
      ),
    );
  }
}
```

## A row under the toolbar

`bottom` is a second row inside the bar's surface and above its hairline — a `UnaTabBar`, a search field, filter chips. It adds its own height, and the scaffold insets the page for all of it.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A tab bar in `bottom`: a second row inside the bar's surface, above its
/// hairline. The page is inset for the whole bar.
class AppBarBottomExample extends StatefulWidget {
  const AppBarBottomExample({super.key});

  @override
  State<AppBarBottomExample> createState() => _AppBarBottomExampleState();
}

class _AppBarBottomExampleState extends State<AppBarBottomExample> {
  static const _tabs = ['Albums', 'Artists', 'Songs'];

  String _tab = _tabs.first;

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      height: 420,
      child: UnaScaffold(
        appBar: UnaAppBar(
          title: const Text('Library'),
          actions: [
            UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
          ],
          bottom: UnaTabBar(
            // The bar draws the hairline under both rows.
            showBorder: false,
            tabs: [
              for (final tab in _tabs) UnaTab(value: tab, child: Text(tab)),
            ],
            value: _tab,
            onChanged: (tab) => setState(() => _tab = tab),
          ),
        ),
        body: ListView(
          children: [
            for (var i = 1; i <= 12; i++) UnaListTile(title: Text('$_tab $i')),
          ],
        ),
      ),
    );
  }
}
```

## Tabs and their pages

A `UnaTabBar` in `bottom` and a `UnaTabBarView` as the body share one `UnaTabsController`, so tap a tab or swipe the page and the other follows.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A `UnaTabBar` in the bar's `bottom` and a `UnaTabBarView` as the body, on one
/// `UnaTabsController`: tap a tab or swipe the page, and the other follows.
class AppBarTabsExample extends StatefulWidget {
  const AppBarTabsExample({super.key});

  @override
  State<AppBarTabsExample> createState() => _AppBarTabsExampleState();
}

class _AppBarTabsExampleState extends State<AppBarTabsExample> {
  static const _sections = {
    'Albums': ['Slow Tide', 'Paper Lanterns', 'Northbound', 'Glass Hours'],
    'Artists': ['Nora Vale', 'The Low Suns', 'Harbour', 'Iris Mae'],
    'Songs': ['Afterglow', 'Second Wind', 'Harbour Lights', 'Low Sun'],
  };

  final _tabs = UnaTabsController<String>(value: 'Albums');

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      height: 460,
      child: UnaScaffold(
        appBar: UnaAppBar(
          title: const Text('Library'),
          bottom: UnaTabBar<String>(
            controller: _tabs,
            // The bar draws the hairline under both rows.
            showBorder: false,
            tabs: [
              for (final name in _sections.keys)
                UnaTab(value: name, child: Text(name)),
            ],
          ),
        ),
        body: UnaTabBarView<String>(
          controller: _tabs,
          pages: {
            for (final MapEntry(key: name, value: rows) in _sections.entries)
              name: (context) => ListView(
                children: [
                  for (final row in rows)
                    UnaListTile(title: Text(row), subtitle: Text(name)),
                ],
              ),
          },
        ),
      ),
    );
  }
}
```

## A surface only when scrolled

With `surfaceBehavior: UnaAppBarSurfaceBehavior.whenScrolled` the bar's panel (the fill, the hairline and the blur) is absent while the page is at its top and comes in once content scrolls under the bar. It needs a `UnaScaffold` above it to learn that the page has moved. The soft edge of a Liquid Glass bar with no title always works this way, unless the bar itself says `UnaAppBarSurfaceBehavior.always`.

```dart
import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// With `UnaAppBarSurfaceBehavior.whenScrolled` the bar is bare while the page
/// is at its top. Scroll: its fill, hairline and blur fade in as content
/// goes under it.
class AppBarScrolledExample extends StatelessWidget {
  const AppBarScrolledExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return PhoneFrame(
      height: 420,
      child: UnaScaffold(
        appBar: const UnaAppBar(
          title: Text('Journal'),
          surfaceBehavior: UnaAppBarSurfaceBehavior.whenScrolled,
        ),
        body: UnaPageContainer(
          scrollable: true,
          child: UnaColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: GapSize.md,
            children: [
              for (final day in const ['Monday', 'Tuesday', 'Wednesday'])
                UnaCard(
                  title: Text(day),
                  description: const Text('Three entries'),
                  child: Text(
                    'Walked the long way round the harbour before work. '
                    'The light was low and everything was quiet.',
                    style: theme.textTheme.small,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## A background of your own

`surfaceBuilder` builds what the bar stands on, and the bar draws nothing of its own, neither fill, hairline, blur nor scroll edge. The title and the buttons are laid out over it as always, on glass capsules where the bar is Liquid Glass. The widget fills the bar's box, status bar included, takes no touches, and is built again as its `UnaAppBarSurfaceState` changes. The state holds `scrollOffset` and `scrolledUnder` (how far the page has scrolled under the bar), `size`, `topInset` and, on a `UnaSliverAppBar`, `overscroll`, `collapse` and `inlineTitle`. Here a gradient of the page colour comes in with the scroll. A builder that returns null leaves the bar with nothing behind it, and the page shows through as it is. A dark background goes with a light `UnaAppBarTheme.foregroundColor`.

```dart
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
```

## With a middle

A `middle` is centred in the bar whatever sits on either side, which is where a `UnaNavigationBar` goes on a wide screen. `UnaNavigationScaffold` builds this bar for you.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The three-zone bar of a wide screen: a logo and a search field at the
/// start, the destinations centred, the actions at the end.
class AppBarMiddleExample extends StatefulWidget {
  const AppBarMiddleExample({super.key});

  @override
  State<AppBarMiddleExample> createState() => _AppBarMiddleExampleState();
}

class _AppBarMiddleExampleState extends State<AppBarMiddleExample> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    // A desktop arrangement: it needs the width, so on a narrow screen the
    // frame scrolls sideways rather than squeezing the three zones together.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        width: 800,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UnaAppBar(
              primary: false,
              leading: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: theme.radii.md,
                ),
                child: PhosphorIcon(
                  PhosphorIconsBold.waves,
                  size: 18,
                  color: theme.colorScheme.primaryForeground,
                ),
              ),
              title: const UnaTextField(
                placeholder: Text('Search'),
                leading: PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
              ),
              middle: UnaNavigationBar(
                selectedIndex: index,
                onDestinationSelected: (i) => setState(() => index = i),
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
                    icon: PhosphorIcon(PhosphorIconsRegular.briefcase),
                    selectedIcon: PhosphorIcon(PhosphorIconsFill.briefcase),
                    label: 'Jobs',
                  ),
                ],
              ),
              actions: [
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.bell),
                  semanticLabel: 'Notifications',
                  onPressed: () {},
                ),
                const UnaAvatar('', fallback: Text('NH')),
              ],
            ),
            SizedBox(
              height: 120,
              child: Center(
                child: Text('Page content', style: theme.textTheme.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```
