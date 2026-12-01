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
