import 'package:flutter/widgets.dart';

/// Clips its child to its own box grown by [margin].
///
/// A scroll view clips what it scrolls to its box. When that box is as wide
/// as its content, with the surface's padding around the scroll view rather
/// than in it (a sheet's, a dialog's), anything a child paints past its own
/// edge is cut off at the side: a focus ring, a shadow. The scroll view is
/// told not to clip, and this clips for it, by its box and the room there
/// is around it:
///
/// ```dart
/// MarginClip(
///   margin: EdgeInsets.fromLTRB(padding.left, ring, padding.right, ring),
///   child: SingleChildScrollView(clipBehavior: Clip.none, child: content),
/// )
/// ```
class MarginClip extends StatelessWidget {
  /// Clips [child] to its box grown by [margin].
  const MarginClip({required this.margin, required this.child, super.key});

  /// How far past each edge of the child's box it may still paint.
  final EdgeInsets margin;

  /// What is clipped.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipRect(clipper: _MarginClipper(margin), child: child);
}

class _MarginClipper extends CustomClipper<Rect> {
  const _MarginClipper(this.margin);

  final EdgeInsets margin;

  @override
  Rect getClip(Size size) => margin.inflateRect(Offset.zero & size);

  @override
  bool shouldReclip(_MarginClipper oldClipper) => oldClipper.margin != margin;
}
