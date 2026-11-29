import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// A `popstate` event, read for the one flag that may be missing.
extension type _PopState(JSObject _) implements JSObject {
  /// Whether the browser animated the navigation itself (Safari's swipe
  /// from the screen edge). Undefined where the browser does not say.
  external JSBoolean? get hasUAVisualTransition;
}

bool _listening = false;

/// Calls [onAnimatedBack] for each history navigation the browser has
/// animated itself.
void listen(void Function() onAnimatedBack) {
  if (_listening) return;
  _listening = true;
  // Capture phase, so it is heard before the engine's own listener turns
  // the same event into a pop.
  web.window.addEventListener(
    'popstate',
    ((web.Event event) {
      if (_PopState(event).hasUAVisualTransition?.toDart ?? false) {
        onAnimatedBack();
      }
    }).toJS,
    true.toJS,
  );
}
