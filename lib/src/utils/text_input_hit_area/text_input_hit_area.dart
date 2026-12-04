import 'package:flutter/painting.dart';
import 'package:una/src/utils/text_input_hit_area/text_input_hit_area_stub.dart'
    if (dart.library.js_interop) 'package:una/src/utils/text_input_hit_area/text_input_hit_area_web.dart'
    as impl;

/// Whether a field should grow the engine's hidden input over itself:
/// only in Safari on an iPhone or an iPad (Flutter reports the browser's
/// platform), where the input is what a finger lands on.
bool get textInputHitAreaApplies => impl.textInputHitAreaApplies;

/// Grows the transparent `<input>` the engine lays over a focused field,
/// in a browser on iOS, by [insets] on each side, so that it covers the
/// whole field and not only its line of text.
///
/// Safari shows its Paste callout for a long press on the input itself.
/// The engine sizes the input to the field's `RenderEditable`, which is the
/// text line: in a field 44 points tall, the 12 above it and the 12 under
/// it were the page's, and a long press there lost the focus instead (the
/// browser moved it to the Flutter view), with no callout. So a paste
/// worked or not depending on where the finger was.
///
/// The insets are in the editable's own coordinates, as the engine's
/// geometry is. One field has the focus at a time: the last [owner] to set
/// insets holds the rule, and [clearTextInputHitArea] with that owner
/// takes it out again. A no-op off the web and in every other browser.
void setTextInputHitArea(Object owner, EdgeInsets insets) =>
    impl.setTextInputHitArea(owner, insets);

/// Takes out what [owner] set with [setTextInputHitArea], if it is still
/// [owner]'s.
void clearTextInputHitArea(Object owner) => impl.clearTextInputHitArea(owner);
