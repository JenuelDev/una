import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class TooltipKeyboardExample extends StatelessWidget {
  const TooltipKeyboardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaTooltip(
      builder: (context) => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Save Changes'),
          SizedBox(width: 6),
          UnaKbd('S'),
        ],
      ),
      child: UnaIconButton.outline(
        icon: const PhosphorIcon(PhosphorIconsRegular.floppyDisk),
        onPressed: () {},
      ),
    );
  }
}
