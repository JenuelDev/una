import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/una.dart';

/// Every outward shadow has to go through [ShadowDecoration] so it is
/// clipped to the element it belongs to. A shadow left on a plain
/// [BoxDecoration] paints behind the whole box — a grey wash under anything
/// translucent — and one wearing [BlurStyle.outer] instead is cut out along its
/// own displaced rectangle, which leaves a hard-edged gap beside the element.
///
/// The styles disagree about which surfaces are shadowed at all — nova shadows
/// only its popovers, sera nearly everything — so this walks all eight rather
/// than trusting the default.
///
/// See `lib/src/utils/shadow.dart`.
void main() {
  final surfaces = <Widget>[
    const UnaCard(title: Text('Card'), child: Text('Body')),
    const UnaTextField(placeholder: Text('Input')),
    const UnaTextarea(placeholder: Text('Textarea')),
    UnaButton(onPressed: () {}, child: const Text('Button')),
    UnaButton.outline(onPressed: () {}, child: const Text('Button')),
    UnaCheckbox(value: true, onChanged: (_) {}),
    UnaSwitch(value: true, onChanged: (_) {}),
    const UnaSlider(initialValue: 50, max: 100),
    UnaSelect<String>(
      onChanged: (_) {},
      options: const [UnaSelectOption(value: 'a', child: Text('A'))],
      selectedOptionBuilder: (context, value) => Text(value),
      placeholder: const Text('Select'),
    ),
    const UnaTabs<String>(
      value: 'a',
      tabs: [UnaTab(value: 'a', child: Text('A'))],
    ),
    const UnaMenubar(
      items: [UnaMenubarItem(items: [], child: Text('File'))],
    ),
    const UnaToast(title: Text('Toast')),
    const UnaDialog(title: Text('Dialog'), child: Text('Body')),
    const UnaBadge(child: Text('Badge')),
    const UnaProgressBar(value: 0.5),
  ];

  for (final style in StyleTokens.all) {
    testWidgets('${style.name} paints no shadow on a raw BoxDecoration', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        UnaApp(
          builder: (context, child) => UnaMaterial(child: child!),
          theme: UnaThemeData(
            colorScheme: const GraphiteColorScheme.light(),
            style: style,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [for (final surface in surfaces) surface],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final offenders = <String>{};
      // `tester.allWidgets`, not `find.byType(Widget)` — byType matches the
      // exact runtime type, so it finds nothing at all for Widget itself.
      for (final widget in tester.allWidgets) {
        final decoration = switch (widget) {
          Container(:final decoration) => decoration,
          DecoratedBox(:final decoration) => decoration,
          AnimatedContainer(:final decoration) => decoration,
          _ => null,
        };
        if (decoration
            case BoxDecoration(
              boxShadow: final shadows?,
            )
            when shadows.isNotEmpty) {
          offenders.add('${widget.runtimeType}: $shadows');
        }
      }

      expect(
        offenders,
        isEmpty,
        reason: 'wrap these in ShadowDecoration:\n${offenders.join('\n')}',
      );
    });
  }
}
