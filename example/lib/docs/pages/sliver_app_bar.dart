import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/sliver_app_bar/sliver_app_bar_background.dart';
import 'package:example/docs/examples/sliver_app_bar/sliver_app_bar_bottom.dart';
import 'package:example/docs/examples/sliver_app_bar/sliver_app_bar_floating.dart';
import 'package:example/docs/examples/sliver_app_bar/sliver_app_bar_large.dart';
import 'package:example/docs/examples/sliver_app_bar/sliver_app_bar_liquid_glass.dart';
import 'package:example/docs/examples/sliver_app_bar/sliver_app_bar_overlaps.dart';
import 'package:flutter/widgets.dart';

final sliverAppBarDoc = ComponentDoc(
  slug: 'sliver_app_bar',
  title: 'Sliver App Bar',
  description:
      'An app bar that lives in the scroll view. It can carry a large title '
      'that collapses into the toolbar, scroll away with the page, or come '
      'back when the reader turns round. Make it the first sliver of the '
      '`CustomScrollView` in a `UnaScaffold`\'s body and give the scaffold no '
      '`appBar`. It follows the scroll at paint time — scrolling builds and '
      'lays out nothing in it.',
  examples: [
    ComponentExample(
      id: 'sliver_app_bar_large',
      title: 'Large title',
      description:
          '`UnaSliverAppBar.large` sets the title large under the toolbar, at '
          'the page margin. As the page scrolls the large title goes with '
          'it and dissolves as it passes under the toolbar, and the same '
          'title comes in small, on a timer. Until then the bar is bare, '
          'only its buttons over the page; it takes its surface with the '
          'small title. That surface is the bar colour, opaque or over the '
          'blurred page, and on Liquid Glass frosted glass with a straight '
          'edge (see `UnaAppBar` for `liquidGlass` and `translucent`). Only '
          'an opaque bar of Liquid Glass with no picture is filled from '
          'the start. With bouncing physics, pulling down grows the '
          'expanded area and the title a little (`stretch`). The large '
          'title\'s style is `largeTitleStyle`, over '
          '`UnaAppBarTheme.largeTitleStyle`.',
      minPreviewHeight: 620,
      padding: const EdgeInsets.all(24),
      builder: (_) => const SliverAppBarLargeExample(),
    ),
    ComponentExample(
      id: 'sliver_app_bar_bottom',
      title: 'With a search field',
      description:
          '`bottom`, for a search field, a `UnaTabBar` or filter chips, stays '
          'when the title has gone. The bar is measured, so it can be any '
          'height.',
      minPreviewHeight: 620,
      padding: const EdgeInsets.all(24),
      builder: (_) => const SliverAppBarBottomExample(),
    ),
    ComponentExample(
      id: 'sliver_app_bar_background',
      title: 'With a picture',
      description:
          '`background` fills the expanded area behind the title and the '
          'toolbar, and takes any widget. It is shown as it is and scrolls '
          'away with the page, under the toolbar; pulled down past the '
          'top, it stretches. The bar adds nothing to it, so titles that '
          'need a ground on a picture get one from the widget itself, as '
          'the shade here. `largeTitleStyle` makes the large title white; '
          'the small one in the collapsed bar is the same widget and keeps '
          'the bar\'s colour, and the subtitle, shown once, is styled on '
          'its own `Text`. `expandedHeight` gives the picture room.',
      minPreviewHeight: 620,
      padding: const EdgeInsets.all(24),
      builder: (_) => const SliverAppBarBackgroundExample(),
    ),
    ComponentExample(
      id: 'sliver_app_bar_liquid_glass',
      title: 'Una\'s own or Liquid Glass, over a picture',
      description:
          'Over a `background` picture una\'s own bar puts its buttons on '
          'discs, and the glass bar on its capsules. Both are bare at '
          'first, the picture behind their buttons; it goes with the page '
          'as the bar collapses, under the toolbar. When the title is in '
          'the toolbar the bar takes its surface with it. Una\'s own takes '
          'its colour and hairline, the glass bar frosted glass with a '
          'straight edge and no hairline (with `translucent: false`, the '
          'bar colour, opaque).',
      minPreviewHeight: 600,
      padding: const EdgeInsets.all(24),
      builder: (_) => const SliverAppBarLiquidGlassExample(),
    ),
    ComponentExample(
      id: 'sliver_app_bar_overlaps',
      title: 'Over the page',
      description:
          '`overlapsContent` lays the plain bar over the slivers after it '
          'rather than above them. It takes no room in the scroll view, '
          'and a page that opens with a picture starts at the top of the '
          'screen, behind the bar. Here the bar is floating and stands on '
          'a surface of the app\'s own (`surfaceBuilder`), which is '
          'nothing over the picture and a gradient once the page has '
          'scrolled under it. A translucent bar shows the picture through '
          'its blur, and a bar with `UnaAppBarSurfaceBehavior.whenScrolled` '
          'is bare over it.',
      minPreviewHeight: 620,
      padding: const EdgeInsets.all(24),
      builder: (_) => const SliverAppBarOverlapsExample(),
    ),
    ComponentExample(
      id: 'sliver_app_bar_floating',
      title: 'Floating',
      description:
          'The plain constructor looks like a `UnaAppBar`. `pinned`, the '
          'default, keeps it at the top. Unpinned it scrolls away, and '
          'with `floating` it returns as soon as the page moves the other '
          'way, wherever the page is. With no `title` the plain bar is '
          'only its buttons while the page is at its top, on Liquid Glass '
          'on their capsules and on una\'s own bar as discs, and takes its '
          'surface as the page scrolls under it. That is the soft blur on '
          'glass, and the bar colour, translucent or opaque, with its '
          'hairline on una\'s own. '
          '`surfaceBehavior: UnaAppBarSurfaceBehavior.always` on the bar '
          'keeps the surface at rest.',
      minPreviewHeight: 620,
      padding: const EdgeInsets.all(24),
      builder: (_) => const SliverAppBarFloatingExample(),
    ),
  ],
);
