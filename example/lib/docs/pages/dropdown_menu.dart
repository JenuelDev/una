import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/dropdown_menu/dropdown_menu_basic.dart';
import 'package:example/docs/examples/dropdown_menu/dropdown_menu_checkable.dart';

final dropdownMenuDoc = ComponentDoc(
  slug: 'dropdown_menu',
  title: 'Dropdown Menu',
  description:
      'A menu that opens from a trigger, below it and aligned to its '
      'start, flipping to stay on screen. `builder` builds the trigger '
      'with the menu\'s controller. It takes a `UnaContextMenu`\'s items, '
      'scrolls when long, and answers the arrow keys and type-ahead.',
  examples: [
    ComponentExample(
      id: 'dropdown_menu_basic',
      title: 'Default',
      description:
          'A label, a submenu, a `destructive` row and `UnaMenuShortcut`s, '
          'written the way the platform writes them (⌘ on Apple '
          'platforms, Ctrl elsewhere).',
      minPreviewHeight: 320,
      builder: (_) => const DropdownMenuBasicExample(),
    ),
    ComponentExample(
      id: 'dropdown_menu_checkable',
      title: 'Checkbox and radio items',
      description:
          'Checkable rows are controlled. A click toggles one and closes the '
          'menu like any row; Space toggles it and keeps the menu open, so '
          'several can be set in one visit. Every row keeps the check '
          'column free, so the labels line up.',
      minPreviewHeight: 380,
      builder: (_) => const DropdownMenuCheckableExample(),
    ),
  ],
);
