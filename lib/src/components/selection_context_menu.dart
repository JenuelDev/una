import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/context_menu.dart';
import 'package:una/src/components/text_selection.dart';
import 'package:una/src/raw_components/portal.dart';

/// The desktop menu over a selection: a [UnaContextMenu] at the pointer with
/// one row per framework [buttonItems] entry, labelled as the touch toolbar
/// labels it ([UnaTextSelectionToolbar.labelFor]). An entry with no label is
/// left out; with nothing left the menu is empty.
///
/// The caller does its own filtering first. A row acts on the way down, as
/// the press is also a tap outside the field or area, which takes the menu
/// away; [afterPressed] runs after the item's own action.
///
/// Used by `UnaTextField`'s and `UnaSelectionArea`'s default menus.
@internal
Widget desktopSelectionMenu(
  BuildContext context, {
  required TextSelectionToolbarAnchors anchors,
  required Iterable<ContextMenuButtonItem> buttonItems,
  ValueChanged<ContextMenuButtonItem>? afterPressed,
}) {
  final items = [
    for (final item in buttonItems)
      if (UnaTextSelectionToolbar.labelFor(context, item) case final label?)
        UnaMenuItem(
          onTapDown: item.onPressed == null
              ? null
              : (_) {
                  item.onPressed!();
                  afterPressed?.call(item);
                },
          child: Text(label),
        ),
  ];
  if (items.isEmpty) return const SizedBox.shrink();
  return FocusScope(
    // The field or area keeps the focus: losing it would dismiss the
    // overlay before the menu renders, and clear the selection the menu is
    // about.
    canRequestFocus: false,
    child: UnaContextMenu(
      open: true,
      anchor: GlobalAnchor(anchors.primaryAnchor),
      items: items,
      child: const SizedBox.shrink(),
    ),
  );
}
