import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `UnaSpinnerTheme.variant` changes every spinner below that does not choose
/// one — here the buttons' loading spinners.
class SpinnerThemeExample extends StatefulWidget {
  const SpinnerThemeExample({super.key});

  @override
  State<SpinnerThemeExample> createState() => _SpinnerThemeExampleState();
}

class _SpinnerThemeExampleState extends State<SpinnerThemeExample> {
  var _variant = UnaSpinnerVariant.una;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        UnaSegmentedControl<UnaSpinnerVariant>(
          value: _variant,
          onChanged: (variant) => setState(() => _variant = variant),
          segments: [
            for (final variant in UnaSpinnerVariant.values)
              UnaSegment(value: variant, label: Text(variant.name)),
          ],
        ),
        SpinnerThemeScope(variant: _variant),
      ],
    );
  }
}

/// The part of the app that the spinner theme reaches.
class SpinnerThemeScope extends StatelessWidget {
  const SpinnerThemeScope({super.key, required this.variant});

  final UnaSpinnerVariant variant;

  @override
  Widget build(BuildContext context) {
    // In an app this is `UnaThemeData(spinnerTheme: ...)`; here it is set for
    // the buttons below only.
    final ambient = UnaTheme.of(context);
    return UnaTheme(
      data: _themes[variant]![ambient] ??= ambient.copyWith(
        spinnerTheme: UnaSpinnerTheme(variant: variant),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          UnaButton(loading: true, onPressed: () {}, child: const Text('Pay')),
          UnaButton.outline(
            loading: true,
            onPressed: () {},
            child: const Text('Publishing'),
          ),
        ],
      ),
    );
  }

  /// A theme is derived once per variant and ambient theme, not on every
  /// build: `copyWith` derives every component theme again.
  static final _themes = {
    for (final variant in UnaSpinnerVariant.values)
      variant: Expando<UnaThemeData>(),
  };
}
