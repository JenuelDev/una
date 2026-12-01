import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class EmptyBasicExample extends StatelessWidget {
  const EmptyBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaCard(
      style: UnaCardTheme(
        width: 400,
        height: 320,
        columnMainAxisSize: MainAxisSize.max,
      ),
      child: UnaEmpty(
        icon: const PhosphorIcon(PhosphorIconsRegular.tray),
        title: const Text('No messages'),
        description: const Text('Messages you receive will show up here.'),
        actions: [
          UnaButton.outline(
            onPressed: () {},
            child: const Text('Refresh'),
          ),
          UnaButton(
            onPressed: () {},
            child: const Text('Compose'),
          ),
        ],
      ),
    );
  }
}
