# The board and the chat list

Two controlled widgets for content that moves: a kanban `UnaBoard`, and a
`UnaChatList` with `UnaStreamingText` for a conversation whose replies arrive
token by token. The parent owns the data; each widget reports what
happened and animates to wherever the next build puts things.

## Board

Columns of cards dragged to reorder them and to move them between
columns. The parent owns the lists and applies each `UnaBoardMove`:

```dart
class Tasks extends StatefulWidget {
  const Tasks({super.key});

  @override
  State<Tasks> createState() => _TasksState();
}

class _TasksState extends State<Tasks> {
  final _lists = {
    'todo': ['Write the brief', 'Book the room'],
    'done': ['Send invites'],
  };

  @override
  Widget build(BuildContext context) {
    return UnaBoard<String>(
      columns: [
        for (final MapEntry(key: id, value: items) in _lists.entries)
          UnaBoardColumn(id: id, label: id, items: items),
      ],
      itemId: (task) => task,
      onMove: (move) => setState(
        () => move.apply(_lists[move.fromColumn]!, _lists[move.toColumn]!),
      ),
      itemBuilder: (context, task, details) => UnaCard(child: Text(task)),
    );
  }
}
```

- `UnaBoardMove.toIndex` is counted after the item is taken out, so
  `move.apply(from, to)` (remove, then insert) is all the parent does. A
  parent that refuses, sorts or applies the move later still animates
  correctly.
- A mouse drags a card at once, a finger after a long press
  (`longPressDelay`); `dragTrigger: UnaBoardDragTrigger.handle` restricts the
  drag to a `UnaBoardDragHandle`. From the keyboard, Space picks a focused
  card up, the arrows move it, Space drops it, Escape cancels; every step
  is announced (`itemSemanticLabel`).
- Rules: `limit` and `canAccept` per column, `canMove` on the board. They
  are asked when the target changes, not on every pointer event.
- A `UnaBoardController` moves cards from code (`move`) and scrolls a column
  into view (`showColumn`). On a phone the columns snap one at a time
  (`snap`).
- The board needs a bounded width and height; `shrinkWrap: true` makes
  columns as tall as their cards inside a scrolling page.
- Within one list only, use `UnaReorderableListView` (see
  [lists.md](lists.md)); it is built on the board.

## Chat list

`UnaChatList<T>` is a lazily built, reversed list anchored to its newest
message. Give it the messages oldest first, a stable `idOf`, and an
`itemBuilder`:

```dart
typedef Message = ({String id, String text, bool mine});

Widget conversation(List<Message> messages) {
  return UnaChatList<Message>(
    messages: messages,
    idOf: (message) => message.id,
    directionOf: (message) => message.mine
        ? UnaChatBubbleDirection.outgoing
        : UnaChatBubbleDirection.incoming,
    sameGroup: (a, b) => a.mine == b.mine,
    itemBuilder: (context, item) => UnaChatBubble(
      direction: item.message.mine
          ? UnaChatBubbleDirection.outgoing
          : UnaChatBubbleDirection.incoming,
      showTail: item.isLastInGroup,
      child: Text(item.message.text),
    ),
  );
}
```

- What is added, removed or resized is animated: a new message opens its
  height while it fades and grows from its tail's corner.
- At the end, new and growing content pushes the rest up; once the reader
  has scrolled back, what they are reading holds still and a jump-to-latest
  button appears (`showJumpToLatest`).
- `sameGroup` sets a run of one sender tighter, with one tail
  (`item.isFirstInGroup`, `item.isLastInGroup`); `onStartReached` is the
  place to load older messages.
- `UnaChatListController.scrollToEnd()` scrolls to the newest message.
- Under a `UnaScaffold` the list insets itself by the app bar and the
  `footer` (the composer goes there and rides the keyboard:
  [keyboard.md](keyboard.md)). Give it a `padding` only to replace that.
- `UnaChatBubble` aligns itself to its side, wraps at a fraction of the width
  and follows its content's size on a spring. `UnaTypingIndicator` is the
  three dots that go in one while a reply is pending.

## Streaming text

`UnaStreamingText` reveals text that is still arriving at an even pace, each
piece fading in, instead of popping in a chunk at a time:

```dart
// A string that keeps getting longer: rebuild with more of it.
const growing = UnaStreamingText('The reply so far', streaming: true);

// A stream of chunks.
final streamed = UnaStreamingText.stream(Stream.fromIterable(['Hel', 'lo']));

// A controller: append(chunk) or addStream(stream), then complete().
final controller = UnaStreamingTextController();
final driven = UnaStreamingText.controller(controller);
```

- `placeholder` shows until the first text arrives (a `UnaTypingIndicator`).
- Lines already showing never re-break as more text arrives; when the text
  is complete and revealed it becomes a plain, selectable `Text`.
- The caret breathes while more text is expected (`showCaret`), so the
  widget never settles until `streaming` is false.

See also: [board.md](../components/board.md),
[chat-list.md](../components/chat-list.md),
[chat-bubble.md](../components/chat-bubble.md),
[streaming-text.md](../components/streaming-text.md).
