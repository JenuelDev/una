import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A list loading: rows the shape of list tiles, avatar and all.
class SkeletonListExample extends StatelessWidget {
  const SkeletonListExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          UnaSkeletonListTile(),
          UnaSkeletonListTile(trailing: UnaSkeleton.button(width: 64)),
          UnaSkeletonListTile(subtitleLines: 2),
          UnaSkeletonListTile(leading: UnaSkeleton(width: 40, height: 40)),
        ],
      ),
    );
  }
}
