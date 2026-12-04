import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:web/web.dart' as web;

/// The id of the `<style>` that holds the rule, so a hot restart finds the
/// one it left.
const textInputHitAreaStyleId = 'una-text-input-hit-area';

Object? _owner;
EdgeInsets? _insets;

/// See `text_input_hit_area.dart`.
bool get textInputHitAreaApplies => defaultTargetPlatform == TargetPlatform.iOS;

/// See `text_input_hit_area.dart`.
void setTextInputHitArea(Object owner, EdgeInsets insets) {
  if (!textInputHitAreaApplies) return;
  if (identical(owner, _owner) && insets == _insets) return;
  _owner = owner;
  _insets = insets;
  String px(double value) => '${value.toStringAsFixed(2)}px';
  final EdgeInsets(:left, :top, :right, :bottom) = insets;
  // `flt-text-editing` is the class of the engine's editing element, whose
  // border, margin and transform origin the engine sets inline: only an
  // `!important` rule outranks them. A transparent border grows the box
  // around the text, the negative margin keeps the text where it was, and
  // the transform's origin at the text's corner keeps the engine's
  // transform (the editable's, scale included) placing the text where
  // Flutter draws it. A border and not padding: the engine places a
  // pointer on the input from its `offsetX` and `offsetY`, which count
  // from the padding's edge, so padding would move every touch by the
  // inset (and a touch near the field's lower edge would land outside it).
  // The element is transparent: none of it shows.
  _style().textContent =
      '.flt-text-editing { '
      'box-sizing: content-box !important; '
      'border-style: solid !important; '
      'border-color: transparent !important; '
      'border-width: ${px(top)} ${px(right)} ${px(bottom)} ${px(left)} '
      '!important; '
      'margin: ${px(-top)} ${px(-right)} ${px(-bottom)} ${px(-left)} '
      '!important; '
      'transform-origin: ${px(left)} ${px(top)} 0 !important; }';
}

/// See `text_input_hit_area.dart`.
void clearTextInputHitArea(Object owner) {
  if (!identical(owner, _owner)) return;
  _owner = null;
  _insets = null;
  web.document.getElementById(textInputHitAreaStyleId)?.remove();
}

web.Element _style() {
  final existing = web.document.getElementById(textInputHitAreaStyleId);
  if (existing != null) return existing;
  final style = web.HTMLStyleElement()..id = textInputHitAreaStyleId;
  web.document.head?.append(style);
  return style;
}

/// Takes the rule out again, for a test.
@visibleForTesting
void debugResetTextInputHitArea() {
  _owner = null;
  _insets = null;
  web.document.getElementById(textInputHitAreaStyleId)?.remove();
}
