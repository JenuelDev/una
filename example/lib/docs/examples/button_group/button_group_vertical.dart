import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonGroupVerticalExample extends StatefulWidget {
  const ButtonGroupVerticalExample({super.key});

  @override
  State<ButtonGroupVerticalExample> createState() =>
      _ButtonGroupVerticalExampleState();
}

class _ButtonGroupVerticalExampleState
    extends State<ButtonGroupVerticalExample> {
  var _marks = <String>{'bold'};

  @override
  Widget build(BuildContext context) {
    return UnaRow(
      gap: GapSize.xl,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Zoom controls, stacked.
        UnaButtonGroup(
          axis: Axis.vertical,
          semanticLabel: 'Zoom',
          children: [
            UnaIconButton.outline(
              tooltip: 'Zoom in',
              onPressed: () {},
              icon: const PhosphorIcon(PhosphorIconsRegular.plus),
            ),
            UnaIconButton.outline(
              tooltip: 'Zoom out',
              onPressed: () {},
              icon: const PhosphorIcon(PhosphorIconsRegular.minus),
            ),
          ],
        ),
        // A toggle group with no gap is joined the same way.
        UnaToggleGroup<String>.multiple(
          gap: 0,
          variant: UnaToggleVariant.outline,
          values: _marks,
          onValuesChanged: (marks) => setState(() => _marks = marks),
          items: const [
            UnaToggleGroupItem(
              value: 'bold',
              semanticLabel: 'Bold',
              child: PhosphorIcon(PhosphorIconsRegular.textB),
            ),
            UnaToggleGroupItem(
              value: 'italic',
              semanticLabel: 'Italic',
              child: PhosphorIcon(PhosphorIconsRegular.textItalic),
            ),
            UnaToggleGroupItem(
              value: 'underline',
              semanticLabel: 'Underline',
              child: PhosphorIcon(PhosphorIconsRegular.textUnderline),
            ),
          ],
        ),
      ],
    );
  }
}
