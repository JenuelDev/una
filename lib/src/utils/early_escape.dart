import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/utils/route_on_top.dart';

/// Hears Escape wherever the focus is, through
/// [FocusManager.addEarlyKeyEventHandler], for an overlay that the focus
/// may have no part in (one opened by the pointer).
///
/// Listening is switched with [listen] and must be stopped in the owner's
/// `dispose`. A press is taken only while the [owner] is mounted and
/// [isShownOnTop], and [shouldDismiss] says yes — that is where the owner
/// says whether its overlay is open and the focus is not somewhere its own
/// bindings hear the key. Then [onDismiss] runs and the key is handled.
@internal
class EarlyEscape {
  /// Listens on behalf of [owner].
  EarlyEscape({
    required this.owner,
    required this.shouldDismiss,
    required this.onDismiss,
  });

  /// The state whose overlay Escape closes.
  final State owner;

  /// Whether this press of Escape is the owner's.
  final bool Function() shouldDismiss;

  /// Closes the owner's overlay.
  final VoidCallback onDismiss;

  bool _listening = false;

  /// Starts or stops listening.
  void listen(bool listen) {
    if (listen == _listening) return;
    _listening = listen;
    if (listen) {
      FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    } else {
      FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    }
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !owner.mounted ||
        !shouldDismiss() ||
        // An early handler hears the key wherever the focus is: under a
        // dialog, or in a part of the tree that is not shown, the key is
        // someone else's.
        !isShownOnTop(owner.context)) {
      return KeyEventResult.ignored;
    }
    onDismiss();
    return KeyEventResult.handled;
  }
}
