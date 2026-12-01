# Context Menu

A menu at the pointer. `UnaContextMenuRegion` opens it on a right click, and on Android and iOS on a long press or a tap (`longPressEnabled`, `tapEnabled`).

## Default

Checkbox rows, a radio group under a label, dividers and shortcuts. Space toggles a checkable row and keeps the menu open; Enter and a click do what the row is set to do.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ContextMenuBasicExample extends StatefulWidget {
  const ContextMenuBasicExample({super.key});

  @override
  State<ContextMenuBasicExample> createState() =>
      _ContextMenuBasicExampleState();
}

class _ContextMenuBasicExampleState extends State<ContextMenuBasicExample> {
  bool bookmarks = true;
  bool fullUrls = false;
  String person = 'pedro';

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return UnaContextMenuRegion(
      constraints: const BoxConstraints(minWidth: 260),
      items: [
        // With a checkable row in the menu, every row keeps the column of
        // the check marks free: no `UnaMenuItem.inset` is needed.
        UnaMenuItem(
          // Different keys per platform, so the text is given as it is.
          shortcut: UnaMenuShortcut.text(apple ? '⌘[' : 'Alt+←'),
          child: const Text('Back'),
        ),
        UnaMenuItem(
          enabled: false,
          shortcut: UnaMenuShortcut.text(apple ? '⌘]' : 'Alt+→'),
          child: const Text('Forward'),
        ),
        UnaMenuItem(
          // The same key with the platform's own modifier.
          shortcut: UnaMenuShortcut(
            SingleActivator(
              LogicalKeyboardKey.keyR,
              meta: apple,
              control: !apple,
            ),
          ),
          child: const Text('Reload'),
        ),
        const UnaMenuItem(
          trailing: PhosphorIcon(PhosphorIconsRegular.caretRight),
          items: [
            UnaMenuItem(child: Text('Save Page As...')),
            UnaMenuItem(child: Text('Create Shortcut...')),
            UnaMenuDivider(),
            UnaMenuItem(child: Text('Developer Tools')),
          ],
          child: Text('More Tools'),
        ),
        const UnaMenuDivider(),
        UnaMenuCheckboxItem(
          value: bookmarks,
          onChanged: (value) => setState(() => bookmarks = value),
          child: const Text('Show Bookmarks Bar'),
        ),
        UnaMenuCheckboxItem(
          value: fullUrls,
          onChanged: (value) => setState(() => fullUrls = value),
          child: const Text('Show Full URLs'),
        ),
        const UnaMenuDivider(),
        const UnaMenuLabel(child: Text('People')),
        UnaMenuRadioGroup<String>(
          value: person,
          onChanged: (value) => setState(() => person = value),
          children: const [
            UnaMenuRadioItem(value: 'pedro', child: Text('Pedro Duarte')),
            UnaMenuRadioItem(value: 'colm', child: Text('Colm Tuite')),
          ],
        ),
      ],
      child: Container(
        width: 300,
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.md,
        ),
        child: const Text('Right click here'),
      ),
    );
  }
}
```

## Submenus

Consecutive rows each open a submenu, and two of those nest a second level. Sweep the pointer down the list and each submenu closes as soon as the next row is reached.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ContextMenuSubmenusExample extends StatelessWidget {
  const ContextMenuSubmenusExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    const more = PhosphorIcon(PhosphorIconsRegular.caretRight);
    return UnaContextMenuRegion(
      constraints: const BoxConstraints(minWidth: 220),
      items: const [
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.folderOpen),
          child: Text('Open'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.appWindow),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Preview')),
            UnaMenuItem(child: Text('Text Editor')),
            UnaMenuItem(child: Text('Code')),
            UnaMenuDivider(),
            UnaMenuItem(child: Text('Other...')),
          ],
          child: Text('Open With'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.shareNetwork),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Email')),
            UnaMenuItem(child: Text('Messages')),
            UnaMenuItem(child: Text('AirDrop')),
            UnaMenuItem(
              trailing: more,
              items: [
                UnaMenuItem(child: Text('Copy Link')),
                UnaMenuItem(child: Text('Copy Embed Code')),
                UnaMenuItem(child: Text('Copy as Markdown')),
              ],
              child: Text('Copy'),
            ),
          ],
          child: Text('Share'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.folderSimplePlus),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Desktop')),
            UnaMenuItem(child: Text('Documents')),
            UnaMenuItem(child: Text('Downloads')),
            UnaMenuItem(
              trailing: more,
              items: [
                UnaMenuItem(child: Text('Design')),
                UnaMenuItem(child: Text('Engineering')),
                UnaMenuItem(child: Text('Marketing')),
              ],
              child: Text('Projects'),
            ),
          ],
          child: Text('Move To'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.tag),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Red')),
            UnaMenuItem(child: Text('Orange')),
            UnaMenuItem(child: Text('Green')),
            UnaMenuItem(child: Text('Blue')),
            UnaMenuDivider(),
            UnaMenuItem(child: Text('Edit Tags...')),
          ],
          child: Text('Tags'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.arrowsDownUp),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Name')),
            UnaMenuItem(child: Text('Date Modified')),
            UnaMenuItem(child: Text('Size')),
            UnaMenuItem(child: Text('Kind')),
          ],
          child: Text('Sort By'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.squaresFour),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Icons')),
            UnaMenuItem(child: Text('List')),
            UnaMenuItem(child: Text('Columns')),
            UnaMenuItem(child: Text('Gallery')),
          ],
          child: Text('View As'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.copy),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Duplicate')),
            UnaMenuItem(child: Text('Copy Path')),
            UnaMenuItem(child: Text('Copy Name')),
          ],
          child: Text('Copy'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.lightning),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Compress')),
            UnaMenuItem(child: Text('Convert Image')),
            UnaMenuItem(child: Text('Remove Background')),
            UnaMenuItem(child: Text('Create PDF')),
          ],
          child: Text('Quick Actions'),
        ),
        UnaMenuDivider(),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.trash),
          destructive: true,
          child: Text('Move to Trash'),
        ),
      ],
      child: Container(
        width: 300,
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.md,
        ),
        child: const Text('Right click here'),
      ),
    );
  }
}
```

## At a point

`showUnaMenu` opens a menu where there is no widget to anchor it to, either at a `position` on a canvas or under an `anchorRect`, both in global coordinates. Its future completes with the `value` of the row chosen, or null.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

enum _CellAction { copy, fill, clear }

class ContextMenuShowMenuExample extends StatefulWidget {
  const ContextMenuShowMenuExample({super.key});

  @override
  State<ContextMenuShowMenuExample> createState() =>
      _ContextMenuShowMenuExampleState();
}

class _ContextMenuShowMenuExampleState
    extends State<ContextMenuShowMenuExample> {
  static const _columns = 4;
  static const _rows = 3;

  final _filled = <int>{1, 6};
  String _last = 'Right click or long press a cell';

  // A grid painted as one widget has no widget per cell to hang a menu on:
  // the menu is shown at the point of the press, and the future says what
  // was chosen.
  Future<void> _openMenu(Offset globalPosition, int cell) async {
    final name = '${'ABCD'[cell % _columns]}${cell ~/ _columns + 1}';
    final action = await showUnaMenu<_CellAction>(
      context: context,
      position: globalPosition,
      items: [
        UnaMenuLabel(child: Text('Cell $name')),
        const UnaMenuItem(
          value: _CellAction.copy,
          leading: PhosphorIcon(PhosphorIconsRegular.copy),
          child: Text('Copy'),
        ),
        const UnaMenuItem(
          value: _CellAction.fill,
          leading: PhosphorIcon(PhosphorIconsRegular.paintBucket),
          child: Text('Fill'),
        ),
        const UnaMenuDivider(),
        UnaMenuItem(
          value: _CellAction.clear,
          enabled: _filled.contains(cell),
          destructive: true,
          leading: const PhosphorIcon(PhosphorIconsRegular.eraser),
          child: const Text('Clear'),
        ),
      ],
    );
    if (!mounted) return;
    setState(() {
      switch (action) {
        case _CellAction.fill:
          _filled.add(cell);
        case _CellAction.clear:
          _filled.remove(cell);
        case _CellAction.copy || null:
          break;
      }
      _last = action == null ? 'Dismissed' : '${action.name} $name';
    });
  }

  int _cellAt(Offset local, Size size) {
    final column = (local.dx / size.width * _columns).floor();
    final row = (local.dy / size.height * _rows).floor();
    return row.clamp(0, _rows - 1) * _columns + column.clamp(0, _columns - 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    const size = Size(320, 168);
    return UnaColumn(
      mainAxisSize: MainAxisSize.min,
      gap: GapSize.sm,
      children: [
        GestureDetector(
          onSecondaryTapDown: (details) => _openMenu(
            details.globalPosition,
            _cellAt(details.localPosition, size),
          ),
          onLongPressStart: (details) => _openMenu(
            details.globalPosition,
            _cellAt(details.localPosition, size),
          ),
          child: CustomPaint(
            size: size,
            painter: _GridPainter(
              columns: _columns,
              rows: _rows,
              filled: Set.of(_filled),
              line: theme.colorScheme.border,
              fill: theme.colorScheme.accent,
              radius: theme.radii.md,
            ),
          ),
        ),
        Text(_last, style: theme.textTheme.muted),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.columns,
    required this.rows,
    required this.filled,
    required this.line,
    required this.fill,
    required this.radius,
  });

  final int columns;
  final int rows;
  final Set<int> filled;
  final Color line;
  final Color fill;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = Size(size.width / columns, size.height / rows);
    final outline = radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipRRect(outline);
    for (final index in filled) {
      final origin = Offset(
        index % columns * cell.width,
        index ~/ columns * cell.height,
      );
      canvas.drawRect(origin & cell, Paint()..color = fill);
    }
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke;
    for (var column = 1; column < columns; column++) {
      final x = column * cell.width;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), stroke);
    }
    for (var row = 1; row < rows; row++) {
      final y = row * cell.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), stroke);
    }
    canvas
      ..restore()
      ..drawRRect(outline.deflate(.5), stroke);
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      !_sameCells(filled, oldDelegate.filled) ||
      line != oldDelegate.line ||
      fill != oldDelegate.fill ||
      radius != oldDelegate.radius;

  static bool _sameCells(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);
}
```
