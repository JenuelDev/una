import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The same controls under three motion vocabularies. Motion belongs to the
/// theme: `UnaThemeData(motion: ...)` — or a `copyWith` of the theme around a
/// subtree, as here — changes how every component below it moves, and
/// `Motion.none` switches all of it off.
///
/// `UnaThemeData.copyWith` derives every component theme again, so the scoped
/// theme is made when the theme above or the choice changes and kept in the
/// state — not made again on every build.
class MotionTokensExample extends StatefulWidget {
  const MotionTokensExample({super.key});

  @override
  State<MotionTokensExample> createState() => _MotionTokensExampleState();
}

class _MotionTokensExampleState extends State<MotionTokensExample> {
  static const choices = {
    'Lively': Motion.lively,
    'Calm': Motion.calm,
    'None': Motion.none,
  };

  String choice = 'Lively';
  String tab = 'one';
  bool on = true;

  /// The theme above with the chosen motion.
  late UnaThemeData scoped;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scoped = UnaTheme.of(context).copyWith(motion: choices[choice]);
  }

  void choose(String name) {
    setState(() {
      choice = name;
      scoped = UnaTheme.of(context).copyWith(motion: choices[name]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        UnaToggleGroup<String>(
          value: choice,
          // One vocabulary is always chosen: without this, tapping the
          // selected item would clear the selection.
          allowDeselection: false,
          onChanged: (value) => choose(value!),
          items: [
            for (final name in choices.keys)
              UnaToggleGroupItem(value: name, child: Text(name)),
          ],
        ),
        // Everything below reads its motion from this theme.
        UnaTheme(
          data: scoped,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              UnaTabs<String>(
                value: tab,
                onChanged: (value) => setState(() => tab = value),
                tabs: const [
                  UnaTab(value: 'one', child: Text('Overview')),
                  UnaTab(value: 'two', child: Text('Activity')),
                  UnaTab(value: 'three', child: Text('Settings')),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  UnaSwitch(
                    value: on,
                    onChanged: (value) => setState(() => on = value),
                  ),
                  UnaCheckbox(
                    value: on,
                    onChanged: (value) => setState(() => on = value),
                  ),
                  UnaButton.outline(
                    onPressed: () => setState(() => on = !on),
                    child: const Text('Press me'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
