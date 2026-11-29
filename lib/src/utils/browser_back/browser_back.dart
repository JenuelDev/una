import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/utils/browser_back/browser_back_stub.dart'
    if (dart.library.js_interop) 'package:una/src/utils/browser_back/browser_back_web.dart'
    as impl;

// The browser going back through its history with an animation of its own.
// Internal.
//
// Safari on an iPhone takes a swipe that starts at the very edge of the
// screen for its own history swipe, which a page cannot stop. It slides a
// picture of the previous page in, and only then tells the page, with a
// `popstate` whose `hasUAVisualTransition` is true. The app then pops the
// page the swipe took away — and played the pop's own animation over a
// page that had already gone: the back animation ran twice. The page also
// hears the touch of that swipe, so its own swipe ran as well and, in an
// app without a router, popped a page and then let the history pop
// another.
//
// So: a page popped just after such a `popstate` leaves at once; a swipe of
// the page's own that is under way gives way to the browser's; and a
// `popRoute` that reports the same back as a swipe of the page's own that
// has already popped is swallowed (`observer`, which `UnaApp` registers
// before the widgets layer's).

/// How long after the browser's animated back a pop still counts as that
/// back.
const _window = Duration(seconds: 1);

/// The browser's animated back through its history.
abstract final class BrowserBack {
  static final Stopwatch _clock = Stopwatch()..start();
  static final List<VoidCallback> _listeners = [];

  static Duration? _wentBackAt;
  static Duration? _swipePopAt;
  static Duration? _swallowFrom;

  static bool _within(Duration? at) =>
      at != null && _clock.elapsed - at <= _window;

  /// Starts listening to the browser, once.
  static void ensureListening() => impl.listen(_wentBack);

  /// Calls [listener] when the browser goes back with an animation of its
  /// own.
  static void addListener(VoidCallback listener) => _listeners.add(listener);

  /// Stops calling [listener].
  static void removeListener(VoidCallback listener) =>
      _listeners.remove(listener);

  /// Whether the browser has just gone back with an animation of its own,
  /// so a page popped now should leave without one.
  static bool get justWentBack => _within(_wentBackAt);

  /// A swipe of the page's own popped its route: the browser's back that
  /// may follow is the same back.
  static void didSwipePop() => _swipePopAt = _clock.elapsed;

  static void _wentBack() {
    _wentBackAt = _clock.elapsed;
    if (_within(_swipePopAt)) {
      _swipePopAt = null;
      _swallowFrom = _wentBackAt;
    }
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  /// Swallows the `popRoute` that reports a back already taken.
  static final WidgetsBindingObserver observer = _Observer();

  /// Acts as if the browser had just gone back with an animation of its
  /// own.
  @visibleForTesting
  static void debugWentBack() => _wentBack();

  /// Forgets every back.
  @visibleForTesting
  static void debugReset() {
    _wentBackAt = null;
    _swipePopAt = null;
    _swallowFrom = null;
  }
}

class _Observer with WidgetsBindingObserver {
  @override
  Future<bool> didPopRoute() async {
    // The engine turns the `popstate` into a `popRoute` in a listener of its
    // own, which may be heard before this package's: let the event finish.
    if (kIsWeb) await Future<void>(() {});
    if (!BrowserBack._within(BrowserBack._swallowFrom)) return false;
    BrowserBack._swallowFrom = null;
    return true;
  }
}
