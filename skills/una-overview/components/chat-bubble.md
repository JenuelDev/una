# Chat Bubble

One message in a conversation. A `UnaChatBubble` aligns itself to its side, wraps at a fraction of the available width (or `maxWidth`) and squares off the corner nearest the sender into a tail. `UnaTypingIndicator` is the three pulsing dots that go in one.

## Incoming and outgoing

`direction` picks the side and the fill. Set `showTail` to false for all but the last bubble of a run.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A short exchange. Only the last bubble of each run keeps its tail, and a
/// bubble never grows past a fraction of the width, so long messages wrap.
class ChatBubbleConversationExample extends StatelessWidget {
  const ChatBubbleConversationExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnaChatBubble(
            showTail: false,
            child: Text('Morning! Did the research summary come through?'),
          ),
          Gap.xs(),
          UnaChatBubble(child: Text('I sent it late last night.')),
          Gap.md(),
          UnaChatBubble(
            direction: UnaChatBubbleDirection.outgoing,
            showTail: false,
            child: Text('It did, thank you.'),
          ),
          Gap.xs(),
          UnaChatBubble(
            direction: UnaChatBubbleDirection.outgoing,
            child: Text(
              'The part about onboarding drop-off is exactly what we '
              'needed for Thursday. Can I quote it in the deck?',
            ),
          ),
        ],
      ),
    );
  }
}
```

## Typing indicator

The dots stop while animations are disabled or their route is covered. Name who is typing in `semanticLabel`.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `UnaTypingIndicator` in an incoming bubble, beside the sender's avatar.
class ChatBubbleTypingExample extends StatelessWidget {
  const ChatBubbleTypingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: const UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.md,
        children: [
          UnaChatBubble(
            direction: UnaChatBubbleDirection.outgoing,
            child: Text('Can I quote it in the deck?'),
          ),
          UnaRow(
            crossAxisAlignment: CrossAxisAlignment.end,
            gap: GapSize.sm,
            children: [
              UnaAvatar(
                'assets/images/avatar_omar_rahimi.jpg',
                size: Size.square(28),
                fallback: Text('O'),
              ),
              // The bubble sizes itself against the width it is given.
              Expanded(
                child: UnaChatBubble(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: UnaTypingIndicator(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

## An attachment

`color`, `foregroundColor`, `border` and `padding` restyle a single bubble.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A bubble is a container: any widget works as its child. An attachment
/// swaps the fill for the card colour and adds a border.
class ChatBubbleAttachmentExample extends StatelessWidget {
  const ChatBubbleAttachmentExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.xs,
        children: [
          const UnaChatBubble(
            showTail: false,
            child: Text('Here is the map from the workshop.'),
          ),
          UnaChatBubble(
            color: theme.colorScheme.card,
            foregroundColor: theme.colorScheme.foreground,
            border: Border.all(color: theme.colorScheme.border),
            padding: const EdgeInsets.all(10),
            child: UnaRow(
              mainAxisSize: MainAxisSize.min,
              gap: GapSize.sm,
              children: [
                const UnaIconTile(
                  icon: PhosphorIcon(PhosphorIconsRegular.image),
                ),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'onboarding-map.jpg',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.small,
                      ),
                      Text('840 KB', style: theme.textTheme.muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```
