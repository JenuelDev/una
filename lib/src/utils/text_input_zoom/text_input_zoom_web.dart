import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// The id of the `<style>` that holds the rule, so a hot restart finds the
/// one it left.
const textInputZoomStyleId = 'una-text-input-zoom';

/// The smallest font size, in CSS pixels, that Safari on iOS focuses an
/// input at without zooming the page.
const double textInputZoomFontSize = 16;

/// The field that set the rule last.
Object? _owner;

/// See `text_input_zoom.dart`.
void preventTextInputZoom(Object owner, double? fontSize) {
  // Flutter reports the browser's platform: an iPhone's and an iPad's
  // browsers are all WebKit.
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  _owner = owner;
  // The engine's own default is 14 for a style with no size.
  if ((fontSize ?? 14) >= textInputZoomFontSize) {
    _remove();
    return;
  }
  if (web.document.getElementById(textInputZoomStyleId) != null) return;
  // `flt-text-editing` is the class of the engine's editing element. The
  // engine sets its font inline, in the field's size, which only an
  // `!important` rule outranks.
  final style = web.HTMLStyleElement()
    ..id = textInputZoomStyleId
    ..textContent =
        '.flt-text-editing { '
        'font-size: ${textInputZoomFontSize.toInt()}px !important; }';
  web.document.head?.append(style);
}

/// See `text_input_zoom.dart`.
void clearTextInputZoom(Object owner) {
  if (!identical(owner, _owner)) return;
  _owner = null;
  _remove();
}

void _remove() => web.document.getElementById(textInputZoomStyleId)?.remove();

/// Takes the rule out again, for a test.
@visibleForTesting
void debugResetTextInputZoom() {
  _owner = null;
  _remove();
}
