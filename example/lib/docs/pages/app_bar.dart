import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/app_bar/app_bar_basic.dart';
import 'package:example/docs/examples/app_bar/app_bar_bottom.dart';
import 'package:example/docs/examples/app_bar/app_bar_center_title.dart';
import 'package:example/docs/examples/app_bar/app_bar_leading.dart';
import 'package:example/docs/examples/app_bar/app_bar_liquid_glass.dart';
import 'package:example/docs/examples/app_bar/app_bar_middle.dart';
import 'package:example/docs/examples/app_bar/app_bar_scrolled.dart';
import 'package:example/docs/examples/app_bar/app_bar_tabs.dart';
import 'package:example/docs/examples/app_bar/app_bar_transparent.dart';
import 'package:flutter/widgets.dart';

final appBarDoc = ComponentDoc(
  slug: 'app_bar',
  title: 'App Bar',
  description:
      'The bar across the top of a screen: a logo or back button, a title, '
      'and actions. Its height follows the form factor and its fill the '
      'bar opacity of the style. Put it in a `Scaffold` so the page scrolls '
      'beneath it. For a bar that scrolls with the page or carries a large '
      'title, see `SliverAppBar`.',
  examples: [
    ComponentExample(
      id: 'app_bar_basic',
      title: 'Leading, title and actions',
      description:
          'Without a `middle`, the title fills the space between '
          '`leading` and `actions`, truncates when it runs out, and is the '
          'page\'s heading for a screen reader. A `Button` or `IconButton` '
          'in the bar that names no variant takes the bar\'s: a bare glyph '
          'on the bar\'s surface, aligned to the margin by its glyph rather '
          'than its box; a plain icon on a capsule of Liquid Glass; an '
          'outline disc over a `SliverAppBar.background` picture. Name a '
          'variant only to override that.',
      minPreviewHeight: 260,
      builder: (_) => const AppBarBasicExample(),
    ),
    ComponentExample(
      id: 'app_bar_liquid_glass',
      title: 'Filled or Liquid Glass',
      description:
          'On Liquid Glass the bar has no fill and no hairline: its '
          'buttons stand on capsules of glass, and once the page scrolls '
          'under it the page is blurred more the nearer it is to the top '
          'and faded into the page colour. `liquidGlass` chooses per bar, '
          '`AppBarTheme.liquidGlass` for the app; `auto`, the default, is '
          'Liquid Glass on iOS and macOS at the mobile form factor. A '
          'browser cannot draw that soft edge, so there a glass bar is '
          'solid unless the bar or the app says `LiquidGlassMode.always`, '
          'or the theme turns on `LiquidGlassTheme.webScrollEdge`, which '
          'blurs a snapshot of the page every frame the edge shows.',
      minPreviewHeight: 600,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarLiquidGlassExample(),
    ),
    ComponentExample(
      id: 'app_bar_leading',
      title: 'The leading button it shows by itself',
      description:
          'A bar with no `leading` shows the button its place calls for: '
          'a `CloseButton` on a full-screen dialog, a `BackButton` on a '
          'page that can be popped, a menu button over a `Scaffold` with '
          'a drawer, and nothing on the first page. '
          '`automaticallyImplyLeading: false` turns it off. Likewise a bar '
          'with no `actions` over a scaffold with an end drawer shows the '
          'button that opens it (`automaticallyImplyActions`).',
      minPreviewHeight: 480,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarLeadingExample(),
    ),
    ComponentExample(
      id: 'app_bar_center_title',
      title: 'Centred title',
      description:
          '`centerTitle` centres the title whatever sits on either side, '
          'and truncates it rather than running it under the buttons. '
          '`AppBarTheme.centerTitle` sets it for the whole app.',
      minPreviewHeight: 320,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarCenterTitleExample(),
    ),
    ComponentExample(
      id: 'app_bar_bottom',
      title: 'A row under the toolbar',
      description:
          '`bottom` is a second row inside the bar\'s surface and above '
          'its hairline — a `TabBar`, a search field, filter chips. It '
          'adds its own height, and the scaffold insets the page for all '
          'of it.',
      minPreviewHeight: 480,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarBottomExample(),
    ),
    ComponentExample(
      id: 'app_bar_tabs',
      title: 'Tabs and their pages',
      description:
          'A `TabBar` in `bottom` and a `TabBarView` as the body share one '
          '`TabsController`: tap a tab or swipe the page, and the other '
          'follows.',
      minPreviewHeight: 520,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarTabsExample(),
    ),
    ComponentExample(
      id: 'app_bar_scrolled',
      title: 'A surface only when scrolled',
      description:
          'With `surfaceBehavior: AppBarSurfaceBehavior.whenScrolled` the '
          'fill, the hairline and the blur are absent while the page is at '
          'its top and fade in once content scrolls under the bar. It '
          'needs a `Scaffold` above it to learn that the page has moved.',
      minPreviewHeight: 480,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarScrolledExample(),
    ),
    ComponentExample(
      id: 'app_bar_transparent',
      title: 'Transparent, over a picture',
      description:
          '`variant: AppBarVariant.transparent` is a bar with nothing '
          'behind its title and buttons: no fill, no hairline, no blur and '
          'no scrim. The page shows through it as it is, and the bar is '
          'laid out as the filled one is. What the title is read on is '
          'yours to give: `scrim` takes any widget and lays it behind the '
          'bar, filling its box. Here it is a gradient of the page colour; '
          'a dark one goes with a light `AppBarTheme.foregroundColor`. With '
          '`AppBarSurfaceBehavior.whenScrolled` the scrim fades in once the '
          'page has scrolled under the bar. `AppBarTheme.variant` makes '
          'every bar transparent. Where the bar is Liquid Glass, the glass '
          'wins and the scrim is not shown; as its edge shows only once '
          'the page has scrolled, a page that starts under the bar, as '
          'this one does, wants `surfaceBehavior: '
          'AppBarSurfaceBehavior.always` so the title can be read at rest. '
          '`AppBar.usesLiquidGlass(context)` says which a page has: under a '
          'filled bar a picture belongs below the bar, not behind it.',
      minPreviewHeight: 520,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarTransparentExample(),
    ),
    ComponentExample(
      id: 'app_bar_middle',
      title: 'With a middle',
      description:
          'A `middle` is centred in the bar whatever sits on either side, '
          'which is where a `NavigationBar` goes on a wide screen. '
          '`NavigationScaffold` builds this bar for you.',
      minPreviewHeight: 260,
      // The three zones need the width.
      padding: const EdgeInsets.all(16),
      builder: (_) => const AppBarMiddleExample(),
    ),
  ],
);
