import 'package:una/src/utils/text_input_zoom/text_input_zoom_stub.dart'
    if (dart.library.js_interop) 'package:una/src/utils/text_input_zoom/text_input_zoom_web.dart'
    as impl;

/// Keeps Safari on an iPhone from zooming the page in when a text field
/// whose text is under 16 pixels is tapped.
///
/// Safari zooms a page until the text of the input being focused is 16 CSS
/// pixels, and leaves it zoomed. Flutter's text is on a canvas, but the
/// keyboard types into a transparent `<input>` the engine lays over the
/// field in the field's own font size. Since Flutter 3.47 the engine's
/// viewport allows a page to zoom (`maximum-scale=5.0`, for accessibility),
/// so the rule applies.
///
/// It does not show on every tap. The engine focuses its input with
/// `preventScroll`, for which Safari neither scrolls nor zooms. But Safari
/// shows no keyboard for a focus that was not the user's (an `autofocus`,
/// a field focused after a route has opened or a message was sent), and the
/// next tap on that field lands on the input itself: Safari focuses it its
/// own way, and zooms.
///
/// A phone's fields are 16 in every style, so this is a fallback, for a
/// field made smaller: while one has the focus, a style rule sets the
/// input's font to 16 pixels. It is not there otherwise, because Safari lays
/// out its own selection, handles and lens in that input, over Flutter's:
/// in another size they no longer line up with the text Flutter draws.
///
/// [owner] calls it when it takes the focus, before `EditableText` opens
/// its connection (its focus listener is added first), with the font size
/// the engine is given. A no-op off the web and in every browser but iOS's.
///
/// See https://github.com/flutter/flutter/issues/196959.
void preventTextInputZoom(Object owner, double? fontSize) =>
    impl.preventTextInputZoom(owner, fontSize);

/// Takes the rule of [preventTextInputZoom] out again, if [owner] put it
/// there last.
void clearTextInputZoom(Object owner) => impl.clearTextInputZoom(owner);
