import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/app_bar/app_bar_basic.dart';
import 'package:example/docs/examples/app_bar/app_bar_bottom.dart';
import 'package:example/docs/examples/app_bar/app_bar_center_title.dart';
import 'package:example/docs/examples/app_bar/app_bar_leading.dart';
import 'package:example/docs/examples/app_bar/app_bar_liquid_glass.dart';
import 'package:example/docs/examples/app_bar/app_bar_middle.dart';
import 'package:example/docs/examples/app_bar/app_bar_scrolled.dart';
import 'package:example/docs/examples/app_bar/app_bar_surface_builder.dart';
import 'package:example/docs/examples/app_bar/app_bar_tabs.dart';
import 'package:example/docs/examples/app_bar/app_bar_translucent.dart';
import 'package:flutter/widgets.dart';

final appBarDoc = ComponentDoc(
  slug: 'app_bar',
  title: 'App Bar',
  description:
      'The bar across the top of a screen, with a logo or back button, a '
      'title, and actions. It comes in three kinds, one with a title, one '
      'with only its buttons, and one with a background of your own '
      '(`surfaceBuilder`). What the first two stand on follows two '
      'settings, whether the bar is Liquid Glass and whether it is '
      'translucent. Its height follows the form factor. Put it in a '
      '`UnaScaffold` so the page scrolls beneath it. For a bar that scrolls '
      'with the page or carries a large title, see `UnaSliverAppBar`.',
  examples: [
    ComponentExample(
      id: 'app_bar_basic',
      title: 'Leading, title and actions',
      description:
          'Without a `middle`, the title fills the space between '
          '`leading` and `actions`, truncates when it runs out, and is the '
          'page\'s heading for a screen reader. A `UnaButton` or `UnaIconButton` '
          'in the bar that names no variant takes the bar\'s. On the bar\'s '
          'surface that is a bare glyph, aligned to the margin by its glyph '
          'rather than its box. On a capsule of Liquid Glass it is a plain '
          'icon, and over a `UnaSliverAppBar.background` picture an outline '
          'disc. Name a variant only to override that.',
      minPreviewHeight: 260,
      builder: (_) => const AppBarBasicExample(),
    ),
    ComponentExample(
      id: 'app_bar_liquid_glass',
      title: 'Una\'s own bar or Liquid Glass',
      description:
          'Una\'s own bar has bare buttons and a hairline under it. On '
          'Liquid Glass the buttons stand on capsules of glass and the bar '
          'has no hairline. With a title it is frosted glass with a '
          'straight lower edge, there from the start. With no title it is '
          'only its buttons, and once the page scrolls under them the page '
          'is blurred more the nearer it is to the top, with nothing laid '
          'over the blur. `liquidGlass` chooses per bar, '
          '`UnaAppBarTheme.liquidGlass` for the app; `auto`, the default, is '
          'Liquid Glass on iOS and macOS at the mobile form factor. A '
          'browser cannot draw the soft edge, so there a glass bar is '
          'una\'s own, opaque, unless the bar or the app says '
          '`LiquidGlassMode.always`, or the theme turns on '
          '`LiquidGlassTheme.webScrollEdge`, which blurs a snapshot of the '
          'page every frame the edge shows. '
          '`UnaAppBar.usesLiquidGlass(context)` says which a page has.',
      minPreviewHeight: 600,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarLiquidGlassExample(),
    ),
    ComponentExample(
      id: 'app_bar_translucent',
      title: 'Translucent or opaque',
      description:
          '`translucent` says whether the page shows through the bar. '
          'True is the page blurred and tinted with the bar colour, and '
          'false is the bar colour at full opacity. On una\'s own bar both '
          'keep the hairline; on Liquid Glass neither has one, and a '
          'translucent bar with no title is only its buttons. It is the '
          'top bar\'s setting, `UnaAppBarTheme.translucent` for the app and '
          'the bar\'s own over it. With neither, a glass bar is '
          'translucent and una\'s own is where the style\'s bar colour is '
          '(its `barOpacity`).',
      minPreviewHeight: 520,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarTranslucentExample(),
    ),
    ComponentExample(
      id: 'app_bar_leading',
      title: 'The leading button it shows by itself',
      description:
          'A bar with no `leading` shows the button its place calls for. '
          'That is a `UnaCloseButton` on a full-screen dialog, a `UnaBackButton` '
          'on a page that can be popped, a menu button over a `UnaScaffold` '
          'with a drawer, and nothing on the first page. '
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
          '`UnaAppBarTheme.centerTitle` sets it for the whole app.',
      minPreviewHeight: 320,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarCenterTitleExample(),
    ),
    ComponentExample(
      id: 'app_bar_bottom',
      title: 'A row under the toolbar',
      description:
          '`bottom` is a second row inside the bar\'s surface and above '
          'its hairline — a `UnaTabBar`, a search field, filter chips. It '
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
          'A `UnaTabBar` in `bottom` and a `UnaTabBarView` as the body share one '
          '`UnaTabsController`, so tap a tab or swipe the page and the other '
          'follows.',
      minPreviewHeight: 520,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarTabsExample(),
    ),
    ComponentExample(
      id: 'app_bar_scrolled',
      title: 'A surface only when scrolled',
      description:
          'With `surfaceBehavior: UnaAppBarSurfaceBehavior.whenScrolled` the '
          'bar\'s panel (the fill, the hairline and the blur) is absent '
          'while the page is at its top and comes in once content scrolls '
          'under the bar. It needs a `UnaScaffold` above it to learn that the '
          'page has moved. The soft edge of a Liquid Glass bar with no '
          'title always works this way, unless the bar itself says '
          '`UnaAppBarSurfaceBehavior.always`.',
      minPreviewHeight: 480,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarScrolledExample(),
    ),
    ComponentExample(
      id: 'app_bar_surface_builder',
      title: 'A background of your own',
      description:
          '`surfaceBuilder` builds what the bar stands on, and the bar '
          'draws nothing of its own, neither fill, hairline, blur nor '
          'scroll edge. The title and the buttons are laid out over it as '
          'always, on glass capsules where the bar is Liquid Glass. The '
          'widget fills the bar\'s box, status bar included, takes no '
          'touches, and is built again as its `UnaAppBarSurfaceState` '
          'changes. The state holds `scrollOffset` and `scrolledUnder` '
          '(how far the page has scrolled under the bar), `size`, '
          '`topInset` and, on a `UnaSliverAppBar`, `overscroll`, `collapse` '
          'and `inlineTitle`. Here a gradient of the page colour comes in '
          'with the scroll. A builder that returns null leaves the bar '
          'with nothing behind it, and the page shows through as it is. A '
          'dark background goes with a light '
          '`UnaAppBarTheme.foregroundColor`.',
      minPreviewHeight: 520,
      padding: const EdgeInsets.all(24),
      builder: (_) => const AppBarSurfaceBuilderExample(),
    ),
    ComponentExample(
      id: 'app_bar_middle',
      title: 'With a middle',
      description:
          'A `middle` is centred in the bar whatever sits on either side, '
          'which is where a `UnaNavigationBar` goes on a wide screen. '
          '`UnaNavigationScaffold` builds this bar for you.',
      minPreviewHeight: 260,
      // The three zones need the width.
      padding: const EdgeInsets.all(16),
      builder: (_) => const AppBarMiddleExample(),
    ),
  ],
);
