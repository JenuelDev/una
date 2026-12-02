import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Marks the box of a field: what should be on screen when the text inside
/// it is being edited. A `UnaTextField` marks its own box and an
/// `InputDecorator` the label, the control, the description and the error
/// together.
///
/// It changes nothing by itself: a [RevealField] below reads it.
class FieldBounds extends SingleChildRenderObjectWidget {
  /// Marks the box of [child] as a field's.
  const FieldBounds({required Widget super.child, super.key});

  @override
  RenderFieldBounds createRenderObject(BuildContext context) =>
      RenderFieldBounds();
}

/// The render object of a [FieldBounds].
class RenderFieldBounds extends RenderProxyBox {}

/// Widens what an editable text asks to have shown to the field it is in.
///
/// An `EditableText` that takes the focus, is typed in, or finds the
/// keyboard coming up asks the scroll view around it for its caret, with
/// its `scrollPadding` around it. That leaves the field's label above the
/// view, or its error behind the keyboard. Here the request becomes the
/// largest [FieldBounds] around the text that fits in the scroll view,
/// with the same [padding] over and under it, so the whole field is
/// brought in. A field taller than the view, a long text area, keeps the
/// caret's request.
class RevealField extends SingleChildRenderObjectWidget {
  /// Widens the requests of the editable text in [child].
  const RevealField({
    required this.padding,
    required Widget super.child,
    super.key,
  });

  /// The editable text's `scrollPadding`: what is kept clear over and under
  /// the field, the bars over the scroll view included.
  final EdgeInsets padding;

  @override
  RenderRevealField createRenderObject(BuildContext context) =>
      RenderRevealField(padding: padding);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRevealField renderObject,
  ) {
    renderObject.padding = padding;
  }
}

/// The render object of a [RevealField].
class RenderRevealField extends RenderProxyBox {
  /// Creates the render object of a [RevealField].
  RenderRevealField({required this.padding});

  /// See [RevealField.padding]. Read when a request passes, so a change
  /// needs no layout or paint.
  EdgeInsets padding;

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    final widened = _widened(descendant, rect);
    if (widened == null) {
      super.showOnScreen(
        descendant: descendant,
        rect: rect,
        duration: duration,
        curve: curve,
      );
      return;
    }
    super.showOnScreen(rect: widened, duration: duration, curve: curve);
  }

  /// The request in this box's coordinates, grown to the largest field
  /// around it that the scroll view can show whole; null to leave the
  /// request as it came.
  Rect? _widened(RenderObject? descendant, Rect? rect) {
    if (!attached || !hasSize) return null;

    // The fields this text is in, innermost first, up to the scroll view
    // that will answer. Past it the request is that view's to pass on.
    final fields = <RenderFieldBounds>[];
    RenderBox? viewport;
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderAbstractViewport) {
        final RenderObject view = node;
        if (view is RenderBox && view.hasSize) viewport = view;
        break;
      }
      if (node is RenderFieldBounds && node.hasSize) fields.add(node);
    }
    if (viewport == null || fields.isEmpty) return null;

    final asked = descendant == null || identical(descendant, this)
        ? rect ?? paintBounds
        : MatrixUtils.transformRect(
            descendant.getTransformTo(this),
            rect ?? descendant.paintBounds,
          );

    Rect? widened;
    for (final field in fields) {
      final toHere = Matrix4.tryInvert(getTransformTo(field));
      if (toHere == null) break;
      final box = MatrixUtils.transformRect(toHere, Offset.zero & field.size);
      final top = math.min(asked.top, box.top - padding.top);
      final bottom = math.max(asked.bottom, box.bottom + padding.bottom);
      // Taller than what there is to show it in: a view asked for that
      // shows one end of it, which need not be the end with the caret.
      if (bottom - top > viewport.size.height) break;
      widened = Rect.fromLTRB(asked.left, top, asked.right, bottom);
    }
    return widened;
  }
}
