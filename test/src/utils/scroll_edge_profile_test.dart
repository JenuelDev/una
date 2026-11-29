import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/scroll_edge_profile.dart';

void main() {
  // A phone's bar: the status bar, a 44-point toolbar and its hairline.
  const status = 59.0;
  const bar = status + 44 + 1;

  group('ScrollEdgeProfile.soft, the edge of Liquid Glass', () {
    // With the edge's reach below the bar.
    const profile = ScrollEdgeProfile.soft(extent: bar + 20);

    test("the blur is strongest at the screen's edge and graded down the "
        'whole edge: most of it under the status bar, a little behind '
        'the toolbar, none held', () {
      expect(profile.isSoft, isTrue);
      expect(profile.hold, 0);
      expect(profile.blurAt(0), 1);
      // Half gone a third of the way down the status bar.
      expect(profile.blurAt(status / 2), lessThan(.6));
      // Behind the toolbar's title and glyphs the page shows through.
      expect(profile.blurAt(status), lessThan(.3));
      expect(profile.blurAt(status + 22), lessThan(.13));
      expect(profile.blurAt(status + 22), greaterThan(.05));
      // All but gone where the bar ends, and gone at the end of its reach.
      expect(profile.blurAt(bar), lessThan(.03));
      expect(profile.blurAt(profile.extent), 0);
      expect(profile.blurAt(profile.extent + 10), 0);
      // The package's own grading for a scroll edge: a square.
      expect(ScrollEdgeProfile.softFalloff, 2);
      expect(profile.blurAt(profile.extent / 2), moreOrLessEquals(.25));
    });

    test('it has no step and no knee, only ever weaker further down', () {
      var last = 1.0;
      for (var y = 0.0; y <= profile.extent; y += .5) {
        final now = profile.blurAt(y);
        expect(now, lessThanOrEqualTo(last));
        expect(last - now, lessThan(.01), reason: 'a step at $y');
        last = now;
      }
    });

    test('a taller bar — a row under the toolbar, a banner — spreads the '
        'same edge over its height', () {
      const taller = ScrollEdgeProfile.soft(extent: bar + 48 + 20);
      for (final share in [0.0, .2, .5, .8, 1.0]) {
        expect(
          taller.blurAt(share * taller.extent),
          moreOrLessEquals(profile.blurAt(share * profile.extent)),
        );
        expect(
          taller.veilAt(share * taller.extent),
          moreOrLessEquals(profile.veilAt(share * profile.extent)),
        );
      }
    });

    test("the veil is the package's soft curve: the page colour, opaque "
        "at the screen's edge, a third of it half way and a long faint "
        'tail that ends before the edge does', () {
      final extent = profile.extent;
      expect(profile.veilAt(0), 1);
      expect(profile.veilAt(.15 * extent), moreOrLessEquals(.7));
      expect(profile.veilAt(.45 * extent), moreOrLessEquals(.3));
      expect(profile.veilAt(.75 * extent), moreOrLessEquals(.04));
      expect(profile.veilAt(.92 * extent), moreOrLessEquals(0));
      expect(profile.veilAt(extent), 0);
      // Behind the toolbar the page shows through it.
      expect(profile.veilAt(status + 22), lessThan(.15));
      var last = profile.veilAt(0);
      for (var y = 0.0; y <= extent; y += .5) {
        final now = profile.veilAt(y);
        expect(now, lessThanOrEqualTo(last + 1e-9), reason: 'at $y');
        expect(last - now, lessThan(.02), reason: 'a step at $y');
        last = now;
      }
    });

    test("its stops are in order, with the veil's corners among them, so "
        'a gradient through them is the curve', () {
      final stops = profile.stops(samples: 24);
      expect(stops.first, 0);
      expect(stops.last, 1);
      for (var i = 1; i < stops.length; i++) {
        expect(stops[i], greaterThan(stops[i - 1]));
      }
      expect(stops, containsAll(<double>[.15, .45, .75, .92]));
      expect(const ScrollEdgeProfile.soft(extent: 0).stops(), [0, 1]);
      expect(const ScrollEdgeProfile.soft(extent: 0).blurAt(0), 0);
    });
  });

  group('ScrollEdgeProfile, the edge that holds: a transparent bar', () {
    const fade = ScrollEdgeProfile.lead + 24;
    const profile = ScrollEdgeProfile(extent: bar + 24, fade: fade);

    test('it is at full strength down the whole bar and lets go at its '
        'end', () {
      expect(profile.isSoft, isFalse);
      for (var y = 0.0; y <= bar - 44 / 3; y++) {
        expect(profile.blurAt(y), 1, reason: 'at $y');
      }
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

    test('a taller bar is held as far down as it reaches', () {
      const row = 48.0;
      const taller = ScrollEdgeProfile(extent: bar + row + 24, fade: fade);
      expect(taller.hold, profile.hold + row);
      expect(taller.blurAt(bar + row / 2), 1);
      expect(profile.blurAt(bar + row / 2), lessThan(.05));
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
