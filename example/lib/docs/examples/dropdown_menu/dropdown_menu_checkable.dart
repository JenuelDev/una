import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

enum _PanelSide { top, bottom, end }

class DropdownMenuCheckableExample extends StatefulWidget {
  const DropdownMenuCheckableExample({super.key});

  @override
  State<DropdownMenuCheckableExample> createState() =>
      _DropdownMenuCheckableExampleState();
}

class _DropdownMenuCheckableExampleState
    extends State<DropdownMenuCheckableExample> {
  bool statusBar = true;
  bool minimap = false;
  bool panel = true;
  _PanelSide side = _PanelSide.bottom;

  @override
  Widget build(BuildContext context) {
    return UnaDropdownMenu(
      constraints: const BoxConstraints(minWidth: 224),
      // The rows are controlled: each reports a change, and the rebuild
      // shows it while the menu is still open.
      items: [
        const UnaMenuLabel(child: Text('Appearance')),
        UnaMenuCheckboxItem(
          value: statusBar,
          onChanged: (value) => setState(() => statusBar = value),
          child: const Text('Status bar'),
        ),
        UnaMenuCheckboxItem(
          value: minimap,
          // No callback: the row is shown, and cannot be toggled.
          onChanged: null,
          child: const Text('Minimap'),
        ),
        UnaMenuCheckboxItem(
          value: panel,
          onChanged: (value) => setState(() => panel = value),
          child: const Text('Panel'),
        ),
        const UnaMenuDivider(),
        const UnaMenuLabel(child: Text('Panel position')),
        UnaMenuRadioGroup<_PanelSide>(
          value: side,
          onChanged: (value) => setState(() => side = value),
          children: const [
            UnaMenuRadioItem(value: _PanelSide.top, child: Text('Top')),
            UnaMenuRadioItem(value: _PanelSide.bottom, child: Text('Bottom')),
            UnaMenuRadioItem(value: _PanelSide.end, child: Text('Right')),
          ],
        ),
        const UnaMenuDivider(),
        // A plain row keeps the column of the check marks free, so its
        // label lines up with the ones above.
        UnaMenuItem(
          onPressed: () => setState(() {
            statusBar = true;
            panel = true;
            side = _PanelSide.bottom;
          }),
          child: const Text('Reset layout'),
        ),
      ],
      builder: (context, controller, _) => UnaButton.outline(
        onPressed: controller.toggle,
        leading: const PhosphorIcon(PhosphorIconsRegular.layout),
        child: const Text('View'),
      ),
    );
  }
}
