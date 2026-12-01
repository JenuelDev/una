import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class StepperStatesExample extends StatefulWidget {
  const StepperStatesExample({super.key});

  @override
  State<StepperStatesExample> createState() => _StepperStatesExampleState();
}

class _StepperStatesExampleState extends State<StepperStatesExample> {
  var _step = 2;

  @override
  Widget build(BuildContext context) {
    return UnaStepper(
      currentStep: _step,
      onStepTapped: (step) => setState(() => _step = step),
      // Your own controls in place of Continue and Cancel.
      controlsBuilder: (context, controls) => UnaRow(
        gap: GapSize.sm,
        children: [
          UnaButton.outline(
            enabled: !controls.isFirst,
            leading: const PhosphorIcon(PhosphorIconsRegular.arrowLeft),
            onPressed: () => setState(() => _step--),
            child: const Text('Previous'),
          ),
          UnaButton(
            enabled: !controls.isLast,
            trailing: const PhosphorIcon(PhosphorIconsRegular.arrowRight),
            onPressed: () => setState(() => _step++),
            child: Text(
              'Step ${controls.currentStep + 2} of ${controls.stepCount}',
            ),
          ),
        ],
      ),
      steps: const [
        UnaStep(
          title: Text('Cart'),
          icon: PhosphorIcon(PhosphorIconsRegular.shoppingCart),
        ),
        UnaStep(
          title: Text('Shipping'),
          subtitle: Text('Address not found'),
          // Whatever its place, this step says something is wrong.
          state: UnaStepState.error,
          icon: PhosphorIcon(PhosphorIconsRegular.truck),
        ),
        UnaStep(
          title: Text('Payment'),
          icon: PhosphorIcon(PhosphorIconsRegular.creditCard),
        ),
        UnaStep(
          title: Text('Gift wrap'),
          subtitle: Text('Sold out'),
          state: UnaStepState.disabled,
          icon: PhosphorIcon(PhosphorIconsRegular.gift),
        ),
        UnaStep(
          title: Text('Done'),
          icon: PhosphorIcon(PhosphorIconsRegular.flagCheckered),
        ),
      ],
    );
  }
}
