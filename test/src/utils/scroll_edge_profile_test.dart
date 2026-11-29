import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/scroll_edge_profile.dart';

void main() {
  group('ScrollEdgeProfile', () {
    // A phone's bar: the status bar, a 44-point toolbar and its hairline,
    // and the edge's reach below it.
    const bar = 59.0 + 44 + 1;
    const fade = ScrollEdgeProfile.lead + 24;
    const profile = ScrollEdgeProfile(extent: bar + 24, fade: fade);

    test('the blur is at full strength down the whole bar: behind the '
        'title and the buttons, not only under the status bar', () {
      // Across the toolbar's glyphs and its title, a third of the way in
      // from either edge of the row.
      for (var y = 0.0; y <= bar - 44 / 3; y++) {
        expect(profile.blurAt(y), 1, reason: 'at $y');
      }
      // Still there where the bar ends, all but gone a line's height
      // below it — where a page at rest has its first line — and gone at
      // the end of its reach.
      expect(profile.blurAt(bar), greaterThan(.35));
      expect(profile.blurAt(bar + 12), lessThan(.08));
      expect(profile.blurAt(bar + 24), 0);
    });

    test('it lets go without a step, only ever weaker further down', () {
      var last = 1.0;
      for (var y = 0.0; y <= profile.extent; y += .5) {
        final now = profile.blurAt(y);
        expect(now, lessThanOrEqualTo(last));
        expect(last - now, lessThan(.05), reason: 'a step at $y');
        last = now;
      }
    });

    test('a taller bar — a row under the toolbar, a banner — is blurred as '
        'far down as it reaches', () {
      const row = 48.0;
      const taller = ScrollEdgeProfile(extent: bar + row + 24, fade: fade);
      expect(taller.hold, profile.hold + row);
      // The middle of the row under the toolbar.
      expect(taller.blurAt(bar + row / 2), 1);
      expect(profile.blurAt(bar + row / 2), lessThan(.05));
      // And it lets go over the same distance.
      expect(taller.blurAt(bar + row), profile.blurAt(bar));
    });

    test("the veil is densest at the screen's edge, still there behind "
        'the toolbar, and eased out to nothing', () {
      expect(profile.veilAt(0), greaterThan(.7));
      expect(profile.veilAt(bar - 22), greaterThan(.5));
      expect(profile.veilAt(profile.extent), 0);
      var last = profile.veilAt(0);
      for (var y = 0.0; y <= profile.extent; y += .5) {
        final now = profile.veilAt(y);
        expect(now, lessThanOrEqualTo(last + 1e-9), reason: 'at $y');
        expect(last - now, lessThan(.03), reason: 'a step at $y');
        last = now;
      }
      // With nothing blurred under it the veil is denser, and never more
      // than opaque.
      const scrim = ScrollEdgeProfile(
        extent: bar + 24,
        fade: fade,
        density: 1.25,
      );
      expect(scrim.veilAt(40), greaterThan(profile.veilAt(40)));
      expect(scrim.veilAt(0), lessThanOrEqualTo(1));
    });

    test('its stops are in order from one end to the other, close together '
        'where it lets go', () {
      final stops = profile.stops(samples: 24);
      expect(stops.first, 0);
      expect(stops.last, 1);
      for (var i = 1; i < stops.length; i++) {
        expect(stops[i], greaterThan(stops[i - 1]));
      }
      expect(stops[1], moreOrLessEquals(profile.hold / profile.extent));
      // An edge that is all ease-out has no hold to mark.
      const short = ScrollEdgeProfile(extent: 20, fade: 32);
      expect(short.fade, 20);
      expect(short.stops().first, 0);
      expect(short.blurAt(0), 1);
      expect(short.blurAt(20), 0);
    });
  });

  group('ScrollEdgeVeilPainter', () {
    test('repaints for what it paints, and not for an equal gradient', () {
      const gradient = LinearGradient(
        colors: [Color(0x99000000), Color(0x00000000)],
      );
      ScrollEdgeVeilPainter painter({
        Color color = const Color(0xffffffff),
        Gradient? gradient,
        double density = 1,
      }) => ScrollEdgeVeilPainter(
        color: color,
        fade: 32,
        gradient: gradient,
        density: density,
      );
      expect(painter().shouldRepaint(painter()), isFalse);
      expect(
        painter(gradient: gradient).shouldRepaint(
          painter(
            gradient: const LinearGradient(
              colors: [Color(0x99000000), Color(0x00000000)],
            ),
          ),
        ),
        isFalse,
      );
      expect(painter().shouldRepaint(painter(gradient: gradient)), isTrue);
      expect(painter().shouldRepaint(painter(density: 1.25)), isTrue);
      expect(
        painter().shouldRepaint(painter(color: const Color(0xff000000))),
        isTrue,
      );
    });
  });
}
