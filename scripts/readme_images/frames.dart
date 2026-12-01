import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import 'harness.dart';

/// A soft wash of colour: a few large radial glows over a base colour.
///
/// It is what glass is shown over, so the blur has something to blur.
class Aurora extends StatelessWidget {
  /// Creates a wash of [glows] over [base].
  const Aurora({
    required this.base,
    required this.glows,
    this.child,
    super.key,
  });

  /// The colour under the glows.
  final Color base;

  /// Each glow: its colour, centre (as a fraction of the size) and radius
  /// (as a fraction of the longer side).
  final List<(Color, Alignment, double)> glows;

  /// Drawn over the wash.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AuroraPainter(base, glows),
      child: child,
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.base, this.glows);

  final Color base;
  final List<(Color, Alignment, double)> glows;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = base);
    final side = math.max(size.width, size.height);
    for (final (color, alignment, radius) in glows) {
      final centre = alignment.withinRect(rect);
      final r = radius * side;
      canvas.drawCircle(
        centre,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0, 1],
          ).createShader(Rect.fromCircle(center: centre, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) => false;
}

/// A capture of a running app, scaled to fill its box.
class Capture extends StatelessWidget {
  /// Shows [image].
  const Capture(this.image, {super.key});

  /// The decoded capture.
  final ui.Image image;

  @override
  Widget build(BuildContext context) {
    return RawImage(
      image: image,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
    );
  }
}

const _ink = Color(0xFF0B1220);

/// A desktop window around a capture: a title bar, rounded corners and a
/// shadow. Its height follows the capture's shape.
class CaptureWindow extends StatelessWidget {
  /// Creates a window [width] wide around [image].
  const CaptureWindow({
    required this.image,
    required this.width,
    this.dark = false,
    this.title,
    this.chrome,
    this.shadow = true,
    super.key,
  });

  /// Whether the window casts a shadow.
  final bool shadow;

  /// The capture of the window's content.
  final ui.Image image;

  /// The window's width.
  final double width;

  /// Whether the title bar is dark, for a capture of a dark screen.
  final bool dark;

  /// The title in the middle of the title bar.
  final String? title;

  /// The title bar's colour; a light or dark grey when null.
  final Color? chrome;

  static const _bar = 34.0;
  static const _radius = BorderRadius.all(Radius.circular(14));

  /// The height of a window [width] wide around [image].
  static double heightFor(ui.Image image, double width) =>
      _bar + width * image.height / image.width;

  @override
  Widget build(BuildContext context) {
    final bar =
        chrome ?? (dark ? const Color(0xFF1B1C21) : const Color(0xFFF4F5F7));
    final ink = dark ? const Color(0xFFFFFFFF) : _ink;
    Widget light(Color color) => Container(
      width: 11,
      height: 11,
      margin: const EdgeInsets.only(right: 7),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return DecoratedBox(
      decoration: ShadowDecoration.box(
        borderRadius: _radius,
        shadows: [
          if (shadow) ...[
            BoxShadow(
              color: _ink.withValues(alpha: dark ? .45 : .22),
              blurRadius: 80,
              offset: const Offset(0, 36),
            ),
            BoxShadow(
              color: _ink.withValues(alpha: .12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: _radius,
          border: Border.all(color: ink.withValues(alpha: dark ? .16 : .12)),
        ),
        child: ClipRRect(
          borderRadius: _radius,
          child: SizedBox(
            width: width,
            height: heightFor(image, width),
            child: Column(
              children: [
                Container(
                  height: _bar,
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: bar,
                    border: Border(
                      bottom: BorderSide(color: ink.withValues(alpha: .08)),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            light(const Color(0xFFFF5F57)),
                            light(const Color(0xFFFEBC2E)),
                            light(const Color(0xFF28C840)),
                          ],
                        ),
                      ),
                      if (title case final title?)
                        Text(
                          title,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: ink.withValues(alpha: .55),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(child: Capture(image)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A phone around a capture from the iOS Simulator: a titanium band, the
/// screen's round corners and the island the capture leaves out.
class CapturePhone extends StatelessWidget {
  /// Creates a phone whose screen is [width] wide.
  const CapturePhone({
    required this.image,
    required this.width,
    this.shadow = true,
    super.key,
  });

  /// The capture of the screen.
  final ui.Image image;

  /// The screen's width; the band adds to it.
  final double width;

  /// Whether the phone casts a shadow.
  final bool shadow;

  /// The band's width beside a screen [width] wide.
  static double bandFor(double width) => width * .03;

  /// The size of a phone whose screen is [width] wide around [image].
  static Size sizeFor(ui.Image image, double width) {
    final band = bandFor(width);
    return Size(
      width + band * 2,
      width * image.height / image.width + band * 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final band = bandFor(width);
    final screenRadius = width * .148;
    final outer = BorderRadius.all(Radius.circular(screenRadius + band));
    final size = sizeFor(image, width);
    return Container(
      width: size.width,
      height: size.height,
      padding: EdgeInsets.all(band),
      decoration: ShadowDecoration.box(
        borderRadius: outer,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF55585E),
            Color(0xFF1A1B1F),
            Color(0xFF2B2D32),
            Color(0xFF0E0F12),
          ],
          stops: [0, .35, .7, 1],
        ),
        shadows: [
          if (shadow) ...[
            BoxShadow(
              color: _ink.withValues(alpha: .38),
              blurRadius: 70,
              offset: const Offset(0, 34),
            ),
            BoxShadow(
              color: _ink.withValues(alpha: .18),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: outer,
        border: Border.all(color: const Color(0x38FFFFFF), width: .8),
      ),
      child: DecoratedBox(
        // The black lip between the band and the glass.
        decoration: BoxDecoration(
          color: const Color(0xFF000000),
          borderRadius: BorderRadius.all(
            Radius.circular(screenRadius + band * .45),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(band * .45),
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(screenRadius)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Capture(image),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: width * .3,
                    height: width * .088,
                    margin: EdgeInsets.only(top: width * .03),
                    decoration: BoxDecoration(
                      color: const Color(0xFF000000),
                      borderRadius: BorderRadius.all(
                        Radius.circular(width * .05),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
