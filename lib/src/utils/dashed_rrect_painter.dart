import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Paints a dashed rounded rectangle inside its box: a dashed chip's
/// outline, an empty board column's drop target.
///
/// The stroke lies inside the box, its centre line [strokeWidth] / 2 in.
/// The dash pattern is stretched so a whole number of dashes fits each
/// contour and the last one meets the first without a seam.
@internal
class DashedRRectPainter extends CustomPainter {
  /// Creates a painter of a dashed outline.
  const DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.dash,
    required this.gap,
    this.strokeWidth = 1,
    this.insetCorners = true,
    this.atLeastOneDash = false,
  });

  /// The colour of the dashes.
  final Color color;

  /// The corners of the box.
  final BorderRadius radius;

  /// The width of the line.
  final double strokeWidth;

  /// The length of a dash before the pattern is stretched to fit.
  final double dash;

  /// The length of a gap before the pattern is stretched to fit.
  final double gap;

  /// Whether the corners' radii shrink with the inset, so the stroke's
  /// outer edge follows [radius]; false keeps [radius] on the centre line.
  final bool insetCorners;

  /// Whether an outline too short for one dash and gap still gets one
  /// dash; false draws nothing there.
  final bool atLeastOneDash;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final bounds = Offset.zero & size;
    final rrect = insetCorners
        ? radius.toRRect(bounds).deflate(inset)
        : radius.toRRect(bounds.deflate(inset));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var count = (metric.length / (dash + gap)).round();
      if (count == 0) {
        if (!atLeastOneDash) continue;
        count = 1;
      }
      final step = metric.length / count;
      for (var i = 0; i < count; i++) {
        final start = i * step;
        canvas.drawPath(
          metric.extractPath(start, start + step * dash / (dash + gap)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap ||
      oldDelegate.insetCorners != insetCorners ||
      oldDelegate.atLeastOneDash != atLeastOneDash;
}
