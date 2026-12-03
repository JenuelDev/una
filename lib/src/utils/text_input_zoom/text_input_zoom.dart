import 'package:una/src/utils/text_input_zoom/text_input_zoom_stub.dart'
    if (dart.library.js_interop) 'package:una/src/utils/text_input_zoom/text_input_zoom_web.dart'
    as impl;

/// Keeps Safari on an iPhone from zooming the page in when a text field is
/// tapped.
///
/// Safari zooms a page until the text of the input being focused is 16 CSS
/// pixels, and leaves it zoomed. Flutter's text is on a canvas, but the
/// keyboard types into a transparent `<input>` the engine lays over the
/// field in the field's own font size, and a phone's fields are smaller than
/// 16 (15 in the default style). Since Flutter 3.47 the engine's viewport
/// allows a page to zoom (`maximum-scale=5.0`, for accessibility), so the
/// rule applies.
///
/// It does not show on every tap. The engine focuses its input with
/// `preventScroll`, for which Safari neither scrolls nor zooms. But Safari
/// shows no keyboard for a focus that was not the user's (an `autofocus`,
/// a field focused after a route has opened or a message was sent), and the
/// next tap on that field lands on the input itself: Safari focuses it its
/// own way, and zooms.
///
/// So the input's font size gets a floor of 16 pixels in a style rule, which
/// is what the engine does for its semantic text fields. The input is
/// transparent: its font size shows nowhere. Flutter's viewport, and with it
/// a pinch to zoom, is left alone.
///
/// Called by every `UnaTextField`; it does its work once. A no-op off the
/// web and in every browser but iOS's.
///
/// See https://github.com/flutter/flutter/issues/196959.
void preventTextInputZoom() => impl.preventTextInputZoom();
