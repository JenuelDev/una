import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A menu of actions is a `UnaDropdownMenu` anchored above the button.
class FloatingActionButtonMenuExample extends StatelessWidget {
  const FloatingActionButtonMenuExample({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = UnaTheme.of(context).layoutTheme.gap(GapSize.sm);
    return UnaDropdownMenu(
      // The menu's bottom end corner on the button's top end corner.
      anchor: Anchor(
        childAlignment: AlignmentDirectional.topEnd,
        overlayAlignment: AlignmentDirectional.bottomEnd,
        offset: Offset(0, -gap),
      ),
      constraints: const BoxConstraints(minWidth: 200),
      items: const [
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.notePencil),
          child: Text('Post'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.image),
          child: Text('Photo'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.chartBar),
          child: Text('Poll'),
        ),
      ],
      builder: (context, controller, _) => UnaFloatingActionButton(
        icon: const PhosphorIcon(PhosphorIconsRegular.plus),
        label: const Text('Create'),
        onPressed: controller.toggle,
      ),
    );
  }
}
