import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/context_menu/context_menu_basic.dart';
import 'package:example/docs/examples/context_menu/context_menu_show_menu.dart';
import 'package:example/docs/examples/context_menu/context_menu_submenus.dart';

final contextMenuDoc = ComponentDoc(
  slug: 'context_menu',
  title: 'Context Menu',
  description:
      'A menu at the pointer. `UnaContextMenuRegion` opens it on a right '
      'click, and on Android and iOS on a long press or a tap '
      '(`longPressEnabled`, `tapEnabled`).',
  examples: [
    ComponentExample(
      id: 'context_menu_basic',
      title: 'Default',
      description:
          'Checkbox rows, a radio group under a label, dividers and '
          'shortcuts. Space toggles a checkable row and keeps the menu '
          'open; Enter and a click do what the row is set to do.',
      minPreviewHeight: 280,
      builder: (_) => const ContextMenuBasicExample(),
    ),
    ComponentExample(
      id: 'context_menu_submenus',
      title: 'Submenus',
      description:
          'Consecutive rows each open a submenu, and two of those nest a '
          'second level. Sweep the pointer down the list and each submenu '
          'closes as soon as the next row is reached.',
      minPreviewHeight: 280,
      builder: (_) => const ContextMenuSubmenusExample(),
    ),
    ComponentExample(
      id: 'context_menu_show_menu',
      title: 'At a point',
      description:
          '`showUnaMenu` opens a menu where there is no widget to anchor it '
          'to, either at a `position` on a canvas or under an '
          '`anchorRect`, both in global coordinates. Its future completes '
          'with the `value` of the row chosen, or null.',
      minPreviewHeight: 280,
      builder: (_) => const ContextMenuShowMenuExample(),
    ),
  ],
);
