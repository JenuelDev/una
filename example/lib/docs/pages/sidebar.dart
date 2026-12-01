import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/sidebar/sidebar_basic.dart';
import 'package:example/docs/examples/sidebar/sidebar_submenu.dart';

final sidebarDoc = ComponentDoc(
  slug: 'sidebar',
  title: 'Sidebar',
  description:
      'A composable, collapsible side navigation panel. It collapses to an '
      'icon rail or off-canvas, floats or insets, and becomes a modal sheet '
      'on a phone. ⌘B (Ctrl+B elsewhere) toggles it.',
  examples: [
    ComponentExample(
      id: 'sidebar_basic',
      title: 'Icon rail',
      description:
          'With `collapsible: UnaSidebarCollapsible.icon` the sidebar shrinks '
          'to a rail of icons whose menu buttons show their label as a '
          'tooltip. With `rail: true` the inner edge toggles the sidebar '
          'when clicked. This docs app runs on `UnaSidebarScaffold`.',
      minPreviewHeight: 480,
      builder: (_) => const SidebarBasicExample(),
    ),
    ComponentExample(
      id: 'sidebar_submenu',
      title: 'Floating, with sub-menus',
      minPreviewHeight: 480,
      builder: (_) => const SidebarSubmenuExample(),
    ),
  ],
);
