import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/release_velocity.dart';

/// The speed a drag is let go at, over slow frames.
void main() {
  ReleaseVelocityTracker track(List<(int, double)> moves, {int? lift}) {
    final tracker = ReleaseVelocityTracker(PointerDeviceKind.touch);
    for (final (ms, x) in moves) {
      tracker.addPosition(Duration(milliseconds: ms), Offset(x, 0));
    }
    if (lift != null) tracker.releasedAt = Duration(milliseconds: lift);
    return tracker;
  }

  testWidgets('moves 45 ms apart still have a speed', (tester) async {
    final moves = [for (var i = 0; i < 8; i++) (i * 45, i * 9.0)];
    // Flutter's own tracker takes every gap for a stopped finger.
    final plain = VelocityTracker.withKind(PointerDeviceKind.touch);
    for (final (ms, x) in moves) {
      plain.addPosition(Duration(milliseconds: ms), Offset(x, 0));
    }
    expect(plain.getVelocity().pixelsPerSecond.dx, 0);
    final speed = track(moves, lift: 320).getVelocityEstimate()!;
    expect(speed.pixelsPerSecond.dx, moreOrLessEquals(200, epsilon: 1));
  });

  testWidgets('a finger that rested before lifting is still', (tester) async {
    final moves = [for (var i = 0; i < 8; i++) (i * 16, i * 9.0)];
    expect(
      track(moves, lift: 112 + 200).getVelocityEstimate()!.pixelsPerSecond,
      Offset.zero,
    );
    expect(
      track(moves, lift: 120).getVelocityEstimate()!.pixelsPerSecond.dx,
      greaterThan(400),
    );
  });

  testWidgets('it measures only the last stretch', (tester) async {
    // Fast, then slow for the last 100 ms.
    final moves = [
      for (var i = 0; i < 5; i++) (i * 16, i * 30.0),
      for (var i = 1; i <= 6; i++) (64 + i * 20, 120 + i * 2.0),
    ];
    final speed = track(moves, lift: 190).getVelocityEstimate()!;
    expect(speed.pixelsPerSecond.dx, lessThan(150));
  });
}
