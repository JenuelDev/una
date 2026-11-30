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
      }
    });

    test('its stops are even and in order, so a gradient through them '
        'is the curve', () {
      final stops = profile.stops(samples: 24);
      expect(stops, hasLength(25));
      expect(stops.first, 0);
      expect(stops.last, 1);
      for (var i = 1; i < stops.length; i++) {
        expect(stops[i] - stops[i - 1], moreOrLessEquals(1 / 24));
      }
      expect(const ScrollEdgeProfile.soft(extent: 0).stops(), [0, 1]);
      expect(const ScrollEdgeProfile.soft(extent: 0).blurAt(0), 0);
    });
  });
}
