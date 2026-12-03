import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// Paints the web app's icons in `web/icons/`: the Serverpod mark
/// (`assets/brand/serverpod-mark.svg`) on a dark blue gradient.
///
/// Not part of the suite (it is outside `test/`). From `example/`:
///
///     flutter test scripts/web_icons_test.dart
///
/// The favicon (`web/favicon.png`, `web/favicon.ico`) is serverpod.dev's
/// and is not written here. The plain icons are a rounded tile on a
/// transparent ground; the squares a platform masks itself (the maskable
/// icons, the Apple touch icon) are full bleed, with the mark inside the
/// maskable safe zone.
void main() {
  testWidgets('writes the web icons', (tester) async {
    await tester.runAsync(() async {
      final svg = File('assets/brand/serverpod-mark.svg').readAsStringSync();
      final mark = await vg.loadPicture(SvgStringLoader(svg), null);

      Future<void> icon(
        String path,
        int size, {
        required double markHeight,
        bool tile = false,
      }) async {
        final side = size.toDouble();
        final box = Offset.zero & Size.square(side);
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        if (tile) {
          canvas.clipRSuperellipse(
            RSuperellipse.fromRectAndRadius(
              box.deflate(side * .04),
              Radius.circular(side * .22),
            ),
          );
        }
        canvas.drawRect(
          box,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF173A86), Color(0xFF0B1A3A), Color(0xFF060D20)],
              stops: [0, .55, 1],
            ).createShader(box),
        );
        // A soft light from above, behind the mark.
        canvas.drawRect(
          box,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0, -.35),
              radius: .7,
              colors: [
                const Color(0xFF3CC5FE).withValues(alpha: .22),
                const Color(0xFF3CC5FE).withValues(alpha: 0),
              ],
            ).createShader(box),
        );
        final art = mark.size;
        final scale = side * markHeight / art.height;
        canvas
          ..save()
          ..translate(
            (side - art.width * scale) / 2,
            (side - art.height * scale) / 2,
          )
          ..scale(scale)
          ..drawPicture(mark.picture)
          ..restore();
        final image = await recorder.endRecording().toImage(size, size);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
      }

      // The mark is about two-thirds as wide as it is tall, so a height of
      // .5 keeps it inside the maskable safe zone (a circle of .8).
      assert(math.sqrt(.34 * .34 + .25 * .25) * .5 * 2 < .8);
      await icon('web/icons/Icon-192.png', 192, markHeight: .56, tile: true);
      await icon('web/icons/Icon-512.png', 512, markHeight: .56, tile: true);
      // iOS rounds the touch icon itself and fills transparency with black.
      await icon('web/icons/apple-touch-icon.png', 180, markHeight: .58);
      await icon('web/icons/Icon-maskable-192.png', 192, markHeight: .5);
      await icon('web/icons/Icon-maskable-512.png', 512, markHeight: .5);
      mark.picture.dispose();
    });
  });
}
