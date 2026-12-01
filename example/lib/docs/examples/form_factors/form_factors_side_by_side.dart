import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The same widgets under both form factors. Nothing in `_Controls` knows
/// which one it is in; every size comes from the theme above it.
class FormFactorsSideBySideExample extends StatelessWidget {
  const FormFactorsSideBySideExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    Widget column(FormFactor formFactor) {
      return SizedBox(
        width: 260,
        child: UnaTheme(
          data: theme.withFormFactor(formFactor),
          child: _Controls(
            title: switch (formFactor) {
              FormFactor.desktop => 'Desktop',
              FormFactor.mobile => 'Mobile',
            },
          ),
        ),
      );
    }

    return Wrap(
      spacing: 40,
      runSpacing: 32,
      children: [
        column(FormFactor.desktop),
        column(FormFactor.mobile),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final style = theme.style;
    return UnaColumn(
      gap: GapSize.lg,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.h4),
        Text(
          'Buttons ${style.buttonHeight.round()}, fields '
          '${style.inputHeight.round()}, chips ${style.chipHeight.round()}, '
          'body text ${style.body.fontSize.round()}.',
          style: theme.textTheme.p,
        ),
        const UnaTextField(placeholder: Text('Email')),
        UnaButton(onPressed: () {}, child: const Text('Continue')),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            UnaChip(label: Text('Remote'), selected: true),
            UnaChip(label: Text('Hybrid')),
          ],
        ),
        const UnaCheckbox(value: true, label: Text('Remember me')),
      ],
    );
  }
}
