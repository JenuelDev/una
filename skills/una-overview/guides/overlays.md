# Overlays: popovers, menus, dialogs, sheets and toasts

Everything that floats above the page. Pick by what the user is doing;
each one presents itself as the form factor expects, with no branch in
your code.

| The user... | Use | On a phone |
| --- | --- | --- |
| needs a little more on the thing they pointed at | `UnaTooltip` (hover or focus), `UnaHoverCard` (rests on a link) | a long press |
| picks an action from a list under a button | `UnaDropdownMenu` | the same menu |
| right-clicks or long-presses something | `UnaContextMenuRegion` | a long press |
| picks one of a few actions about what they touched | `showUnaActionSheet` | a sheet from the bottom |
| works with a small panel tied to a control | `UnaPopover` | consider a sheet |
| must answer before going on | `showUnaDialog` + `UnaDialog` / `UnaDialog.alert` | a dialog fitted to the phone |
| works in a panel beside or over the page | `showUnaSheet` + `UnaSheet` | resting at detents, dragged |
| is told something happened | `UnaToaster.of(context).show(UnaToast(...))` | spans the bottom, swiped away |
| searches or runs a command | `showUnaCommandDialog`, `showUnaSearch` | `showUnaSearch` is a full page |

Every overlay grows from its anchor on the theme's springs and leaves
faster than it arrives; none takes animation parameters (see
[motion.md](motion.md)).

## Popover

A `UnaPopover` anchors `builder`'s content to its `child`. It is open while
`open` is true, or while its `UnaPopoverController` says so:

```dart
class Dimensions extends StatefulWidget {
  const Dimensions({super.key});

  @override
  State<Dimensions> createState() => _DimensionsState();
}

class _DimensionsState extends State<Dimensions> {
  final _popover = UnaPopoverController();

  @override
  void dispose() {
    _popover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UnaPopover(
      controller: _popover,
      showArrow: true,
      builder: (context) => const SizedBox(
        width: 260,
        child: UnaTextField(placeholder: Text('Width')),
      ),
      child: UnaButton.outline(
        onPressed: _popover.toggle,
        child: const Text('Dimensions'),
      ),
    );
  }
}
```

- **One controller for every overlay.** `UnaPopoverController` drives
  `UnaPopover`, `UnaDropdownMenu`, `UnaContextMenu`, `UnaContextMenuRegion`,
  `UnaTooltip`, `UnaSelect` and the date, time and colour pickers: `isOpen`,
  `open()`, `close()`, `toggle()`, `setOpen(bool)`, and `openAt(globalPosition)`
  for a menu at a point. There is no `TooltipController`.
- **Focus.** `requestFocus: true` (the default) moves the focus into the
  popover and traps Tab there; Escape closes it and the focus goes back to
  the trigger. `requestFocus: false` leaves the caret where it is, for a
  list of suggestions under a field (this is what `UnaAutocomplete` does).
  `UnaDropdownMenu`, `UnaContextMenu`, `UnaContextMenuRegion`, `UnaDatePicker`,
  `UnaDateRangePicker`, `UnaTimePicker` and `showUnaPopover` take the same flag.
- A tap outside closes it (`closeOnTapOutside`). A popover opened inside
  another counts as inside it.
- A popover whose anchor is hidden (another tab of an `IndexedStack`, a
  covered route, an `Offstage`) closes with it.
- `showUnaPopover(context:, anchorRect:, builder:)` opens one from code
  against any rectangle (in global coordinates) and returns a `Future`
  like a route.

### Anchors

`anchor:` says where the overlay goes. Each component's default is
right; set it only to place a custom overlay.

- `AnchorAuto(targetAnchor:, followerAnchor:, fallback:)` puts the
  follower's `followerAnchor` point on the child's `targetAnchor` point,
  tries `fallback` (itself an `AnchorAuto`) when that does not fit, and
  then shifts the overlay inward, keeping a small gap from the screen edge.
- `Anchor(childAlignment:, overlayAlignment:)` is a fixed placement.
- `GlobalAnchor(offset)` places the overlay at a point in global
  coordinates, as a context menu does at the pointer.
- "The screen" ends at the software keyboard: an overlay under an anchor
  that stands on the keyboard (the suggestions of a field) opens above it,
  and none is taller than what the keyboard leaves. `Anchor`, the fixed
  placement, is not moved.

## Menus

```dart
UnaDropdownMenu(
  builder: (context, controller, child) => UnaButton.outline(
    onPressed: controller.toggle,
    trailing: const PhosphorIcon(PhosphorIconsRegular.caretDown),
    child: const Text('Sort'),
  ),
  items: [
    const UnaMenuLabel(child: Text('Sort by')),
    UnaMenuRadioGroup<String>(
      value: 'recent',
      onChanged: (value) {},
      children: const [
        UnaMenuRadioItem(value: 'recent', child: Text('Most recent')),
        UnaMenuRadioItem(value: 'relevant', child: Text('Most relevant')),
      ],
    ),
    const UnaMenuDivider(),
    UnaMenuItem(
      leading: const PhosphorIcon(PhosphorIconsRegular.trash),
      destructive: true,
      onPressed: () {},
      child: const Text('Clear history'),
    ),
  ],
)
```

- Rows are `UnaMenuItem` (with `leading`, `trailing`, `shortcut:
  UnaMenuShortcut(SingleActivator(...))`, `destructive`, `items:` for a
  submenu), `UnaMenuCheckboxItem` (`value`, `onChanged`), `UnaMenuRadioGroup` +
  `UnaMenuRadioItem`, `UnaMenuLabel` and `UnaMenuDivider`. The same rows go in
  `UnaContextMenuRegion(items:)`, `UnaMenubar` and `showUnaMenu`.
- Menus flip to stay on screen, scroll when long, and take the arrow keys,
  Enter, type-ahead and Escape (one press closes one submenu).
- `UnaContextMenuRegion(items:, child:)` opens a menu at the pointer on a
  right click and at the finger on a long press. `showUnaMenu(context:,
  items:, position:)` (or `anchorRect:` instead of `position:`) opens one
  from code.
- In the `fluid` style menus are glass; `UnaThemeData(menuTranslucent:
  false)` keeps them solid, and `menuColorScheme` / `menuAccent` restyle
  them (see [theming.md](theming.md)).

## Tooltips and hover cards

```dart
UnaTooltip(
  builder: (context) => const Text('Archive'),
  child: UnaIconButton.ghost(
    icon: const PhosphorIcon(PhosphorIconsRegular.archive),
    semanticLabel: 'Archive',
    onPressed: () {},
  ),
)
```

A tooltip shows on hover after `waitDuration`, on keyboard focus, and under
a held finger; `UnaIconButton(tooltip:)` adds one for you.
`UnaHoverCard(builder:, child:)` is a larger card for a link or a name,
opened after `openDelay` on hover, on focus or on a long press.

## Dialogs

```dart
Future<void> confirmDelete(BuildContext context) async {
  final confirmed = await showUnaDialog<bool>(
    context: context,
    builder: (context) => UnaDialog.alert(
      title: const Text('Delete this post?'),
      description: const Text('This cannot be undone.'),
      actions: [
        UnaButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        UnaButton.destructive(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed ?? false) save();
}
```

- `UnaDialog` has `title`, `description`, `child` and `actions`;
  `UnaDialog.alert` is the variant for a question.
- No close button unless `showCloseButton: true` (`closeIcon` changes the
  glyph, `closeButton` replaces the button). Leave it off wherever a tap
  outside, a drag or Escape already dismisses (dialog, sheet, popover);
  it is for a dialog with `barrierDismissible: false` or a sheet with
  `dismissible: false`.
- At the phone form factor the actions stack at full width (except a row
  you build yourself) and the text is centred.
- The barrier is a light tint over a blur; a tap on it closes the dialog
  unless `barrierDismissible: false`. In a phone's or an iPad's browser
  it is a deeper tint with no blur, and a sheet is solid rather than
  Liquid Glass: the blur cost frames there.
  `UnaDialogTheme(barrierBlurInMobileBrowser: true)` keeps the blur,
  `LiquidGlassMode.always` the sheet's glass.

## Sheets

`showUnaSheet` presents a `UnaSheet` over a barrier; its builder returns one.
A sheet attaches to an edge (`side: UnaSheetSide.bottom` by default, or
`top`, `start`, `end`, `left`, `right`) and, from the bottom, rests at
`detents`:

```dart
showUnaSheet<void>(
  context: context,
  builder: (context) => UnaSheet(
    title: const Text('Filters'),
    detents: const [UnaSheetDetent.medium, UnaSheetDetent.large],
    actions: [
      UnaButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Show results'),
      ),
    ],
    child: const Text('Filter controls'),
  ),
);
```

- Detents: `UnaSheetDetent.content` (as tall as its content, the default),
  `medium` (half), `large`, `full`, and `UnaSheetDetent.fraction(.3)` /
  `UnaSheetDetent.height(320)`. With more than one, the sheet shows a drag
  handle, follows a finger between them and reports `onDetentChanged`; a
  `UnaSheetController` moves it (`animateTo(detent)`, `jumpTo`, `close()`).
- For a long list use `UnaSheet(builder: (context, scrollController) =>
  ListView(controller: scrollController, ...))`: scrolled to its top,
  dragging down moves the sheet.
- Dragged past its lowest detent, or tapped outside, a sheet closes
  (`dismissible: false` on `showUnaSheet` keeps it).
- A `UnaSheet` placed in the tree, for example as `UnaScaffold.bottomSheet`,
  stays beside the content instead of covering it.
- A sheet stands on the software keyboard and a dialog is centred in what
  the keyboard leaves; both scroll their content, so a field in one needs
  no padding and no scroll view of yours ([keyboard.md](keyboard.md)).

## Action sheets

```dart
Future<void> moreActions(BuildContext context) async {
  final choice = await showUnaActionSheet<String>(
    context: context,
    title: const Text('This post'),
    actions: const [
      UnaActionSheetAction(label: Text('Share'), value: 'share'),
      UnaActionSheetAction(label: Text('Report'), value: 'report',
          destructive: true),
    ],
  );
  if (choice == 'report') save();
}
```

On a phone it is a sheet from the bottom with a Cancel row
(`showCancel`); on a desktop a small menu at `anchorRect`, or a dialog.
An action may also take `icon`, `onPressed`, `isDefault` and `enabled`.

## Toasts

`UnaApp` installs one `UnaToaster` above the navigator. Show a toast from
anywhere below it:

```dart
final id = UnaToaster.of(context).show(
  UnaToast(
    variant: UnaToastVariant.success,
    title: const Text('Post published'),
    action: UnaButton.outline(
      size: UnaButtonSize.sm,
      onPressed: () {},
      child: const Text('Undo'),
    ),
  ),
);
```

`show` returns an id for `update(id, toast)` and `dismiss(id)`;
`dismissAll()` clears them. Variants are `neutral`, `success`, `warning`,
`destructive` and `loading` (a spinner; it stays until updated or
dismissed). Toasts stack, pause while hovered or focused, leave after
`duration`, can be swiped away and stay clear of the bottom bar. F6
moves the keyboard focus to them.

## Command palette and search

`showUnaCommandDialog(context:, groups:)` is a filtered list of actions
(`UnaCommandGroup(heading:, items: [UnaCommandItem(label:, onSelected:)])`),
filtered in memory, with full keyboard navigation. `showUnaSearch<T>(context:,
builder: (context, query, close) => ...)` is for results looked up per
query: a page on a phone, a palette on a desktop. The builder runs once
typing pauses (`debounce`) and `close(result)` returns a value.

## Your own floating UI

- Draw it on a `UnaSurface(kind: UnaSurfaceKind.popover, child: ...)` (or
  `UnaSurfaceKind.menu`): the same colours, hairline, shadow and glass as the
  built-in overlays. See [surfaces.md](surfaces.md).
- Place it with a `UnaPopover`, or `showUnaPopover` against a rectangle.
- `Portal(visible:, anchor:, portalBuilder:, child:)` is the primitive
  under all of them: `portalBuilder`'s widget in the overlay, anchored to
  `child`, with no surface, focus handling or motion. Use it only when
  none of the above fits.
- Close it on Escape with `DismissShortcut(isActive: () => isOpen,
  onDismiss: close, child: ...)`. It answers only while active, so the
  dialog around it still closes on the next press; never bind Escape with
  a bare `CallbackShortcuts`.

See also: [popover.md](../components/popover.md),
[dropdown-menu.md](../components/dropdown-menu.md),
[context-menu.md](../components/context-menu.md),
[menubar.md](../components/menubar.md),
[tooltip.md](../components/tooltip.md),
[hover-card.md](../components/hover-card.md),
[dialog.md](../components/dialog.md), [sheet.md](../components/sheet.md),
[action-sheet.md](../components/action-sheet.md),
[toast.md](../components/toast.md), [command.md](../components/command.md),
[search-view.md](../components/search-view.md).
