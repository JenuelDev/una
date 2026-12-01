import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Avatars, chips and buttons, each the size its component would be.
class SkeletonControlsExample extends StatelessWidget {
  const SkeletonControlsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            UnaSkeleton.avatar(),
            UnaSkeleton.avatar(),
            UnaSkeleton.avatar(),
            UnaSkeleton.avatar(size: 48),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            UnaSkeleton.chip(),
            UnaSkeleton.chip(width: 96),
            UnaSkeleton.chip(width: 56),
            UnaSkeleton.chip(width: 80),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            UnaSkeleton.button(size: UnaButtonSize.sm),
            UnaSkeleton.button(),
            UnaSkeleton.button(size: UnaButtonSize.lg, width: 120),
          ],
        ),
      ],
    );
  }
}
