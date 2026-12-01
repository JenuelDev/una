# Lists: rows, sections, reordering, swipe actions and tables

## Rows

A `UnaListTile` is a row: `leading`, `title`, `subtitle`, a `value` at the
end (a setting's current choice, a file size), `trailing`, and
`showChevron` for a row that opens something. `onTap` makes it pressable;
`selected` and `destructive` colour it.

```dart
UnaListTile(
  leading: const UnaIconTile(icon: PhosphorIcon(PhosphorIconsRegular.bell)),
  title: const Text('Notifications'),
  subtitle: const Text('Push, email and in-app'),
  value: const Text('On'),
  showChevron: true,
  onTap: () {},
)
```

A row with a control is a `UnaSwitchListTile`, `UnaCheckboxListTile` or
`UnaRadioListTile<T>`: the whole row toggles the control and is one semantics
node; `controlAffinity` puts the control at the start or the end, and an icon on
the other side is `secondary` (not `leading`). A radio tile takes only its
`value`: like a `UnaRadio`, it belongs to the `UnaRadioGroup` around it (give
the group the `UnaListSection` as its `child`), which holds `value` and
`onChanged`.

A row that opens to show rows of its own is a `UnaExpansionTile(title:,
children:)` (`open`/`initiallyOpen`/`onOpenChanged`).

## Sections

`UnaListSection` groups rows under a header, the grouped list of a settings
page. `UnaListSectionVariant.card` (the default) sets them on a card with
hairlines between rows; `plain` drops the card.

```dart
UnaListSection(
  header: const Text('Account'),
  footer: const Text('Your email is never shown to other members.'),
  children: [
    UnaListTile(
      title: const Text('Email'),
      value: const Text('ada@example.com'),
    ),
    UnaSwitchListTile(
      title: const Text('Two-factor sign-in'),
      value: true,
      onChanged: (value) {},
    ),
  ],
)
```

- Rows inside a section take its padding, minimum height and square
  press highlight by themselves; do not pad them.
- The hairlines are drawn by the rows, aligned with the title
  (`dividerIndent` moves them, `dividers: false` removes them).

## Long lists are lazy

A list longer than a screenful is built lazily: a `ListView.builder`, or
in a `CustomScrollView` a `UnaSliverListSection.builder` (a `UnaListSection`
whose rows are built as they scroll into view).

```dart
CustomScrollView(
  slivers: [
    UnaSliverAppBar.large(title: const Text('Contacts')),
    UnaSliverListSection.builder(
      header: const Text('All'),
      itemCount: 500,
      itemBuilder: (context, index) => UnaListTile(
        title: Text('Contact $index'),
        onTap: () {},
      ),
    ),
  ],
)
```

`UnaPageContainer(scrollable: true)` is one scroll view around the whole
page: right for a few cards, not for a feed.

## Reordering

`UnaReorderableListView` lets rows be dragged into a new order, with the
board's lift, springs and haptics. It is controlled, and **`to` is counted
after the row is removed** (its final index), so the update is one line:

```dart
class Playlist extends StatefulWidget {
  const Playlist({super.key});

  @override
  State<Playlist> createState() => _PlaylistState();
}

class _PlaylistState extends State<Playlist> {
  final _tracks = ['Intro', 'Northern lights', 'Undertow', 'Coda'];

  @override
  Widget build(BuildContext context) {
    return UnaReorderableListView(
      onReorder: (from, to) =>
          setState(() => _tracks.insert(to, _tracks.removeAt(from))),
      itemSemanticLabel: (index) => _tracks[index],
      children: [
        for (final track in _tracks)
          UnaListTile(
            key: ValueKey(track), // the key belongs to the item
            title: Text(track),
            trailing: const UnaReorderableDragHandle(),
          ),
      ],
    );
  }
}
```

- A finger picks a row up with a long press anywhere on it
  (`longPressToDrag`), or at once by its `UnaReorderableDragHandle`; a mouse
  drags by the handle. From the keyboard, Space picks the focused row up,
  the arrows move it and Space drops it; every step is announced.
- `UnaReorderableListView.builder(itemCount:, itemId:, itemBuilder:)` and
  `UnaSliverReorderableListView` are the lazy forms; `itemId` gives each row a
  stable identity.
- Moving cards between columns as well is a `UnaBoard`; see
  [board-and-chat.md](board-and-chat.md).

## Swipe actions

`UnaSwipeActions` puts actions behind a row, uncovered by swiping it
sideways. With a mouse, a right click shows the same actions as a menu.

```dart
UnaSwipeActions(
  trailing: [
    UnaSwipeAction(
      icon: const PhosphorIcon(PhosphorIconsRegular.trash),
      label: 'Delete',
      destructive: true,
      onPressed: () => true, // true: the row leaves
    ),
  ],
  onRemoved: () {},
  child: const UnaListTile(title: Text('Invoice.pdf')),
)
```

An action's `onPressed` returns whether the row leaves (`true`) or slides
shut; a `Future` keeps the row open until it completes, which is where to
ask "are you sure?". `fullSwipe` (on by default) runs the outermost action
when the row is swiped all the way. Remove the item from your data in
`onRemoved`.

## Pull to refresh

`UnaRefreshIndicator(onRefresh: () async {...}, child: list)` around a
scroll view: pull past the top and it spins until the future completes.

## Tables

| Widget | What it is |
| --- | --- |
| `UnaTable` | The grid: header, body and footer rows of cells you build, laid out lazily in both directions. It knows nothing about your data. |
| `UnaDataTable` | Data features on top of the grid: give it `columns` and a `UnaDataTableController`, and it sorts, filters, selects and pages. |

`UnaDataTableController(rows:, pageSize:)` holds rows in memory.
`UnaDataTableController.remote(pageSize:, onPageRequested:)` asks a server
for one page at a time: the callback gets a `UnaDataTablePageRequest` (page,
page size, sort column and direction, query) and returns a
`UnaDataTablePage(rows:, rowCount:)`. Skeleton rows stand in while a page
loads, and a failure shows a retry button (`errorBuilder` replaces it).

See also: [list-tile.md](../components/list-tile.md),
[list-section.md](../components/list-section.md),
[expansion-tile.md](../components/expansion-tile.md),
[reorderable-list-view.md](../components/reorderable-list-view.md),
[swipe-actions.md](../components/swipe-actions.md),
[refresh-indicator.md](../components/refresh-indicator.md),
[table.md](../components/table.md),
[data-table.md](../components/data-table.md).
