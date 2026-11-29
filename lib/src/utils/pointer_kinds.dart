import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// A finger or a pen: the pointers that drag what a mouse would select or
/// leave alone. Spread it into a set that adds a mouse or a trackpad.
@internal
const Set<PointerDeviceKind> touchPointerKinds = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};
