import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// The id of the `<style>` that holds the rule, so a hot restart finds the
/// one it left.
const textInputZoomStyleId = 'una-text-input-zoom';

/// The smallest font size, in CSS pixels, that Safari on iOS focuses an
/// input at without zooming the page.
const double textInputZoomFontSize = 16;

bool _done = false;

/// See `text_input_zoom.dart`.
void preventTextInputZoom() {
  if (_done) return;
  // Flutter reports the browser's platform: an iPhone's and an iPad's
  // browsers are all WebKit. Not latched while it is another, so a test
  // that changes the platform is heard.
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  _done = true;
  if (web.document.getElementById(textInputZoomStyleId) != null) return;
  // `flt-text-editing` is the class of the engine's editing element. The
  // engine sets its font inline, in the field's size, which only an
  // `!important` rule outranks. Every size becomes 16, a larger one too:
  // the element is transparent, and Safari zooms for nothing from 16 up.
  final style = web.HTMLStyleElement()
    ..id = textInputZoomStyleId
    ..textContent =
        '.flt-text-editing { '
        'font-size: ${textInputZoomFontSize.toInt()}px !important; }';
  web.document.head?.append(style);
}

/// Takes the rule out again, for a test.
@visibleForTesting
void debugResetTextInputZoom() {
  _done = false;
  web.document.getElementById(textInputZoomStyleId)?.remove();
}
