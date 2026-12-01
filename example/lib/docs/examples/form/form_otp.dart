import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class FormOtpExample extends StatefulWidget {
  const FormOtpExample({super.key});

  @override
  State<FormOtpExample> createState() => _FormOtpExampleState();
}

class _FormOtpExampleState extends State<FormOtpExample> {
  final formKey = GlobalKey<UnaFormState>();

  @override
  Widget build(BuildContext context) {
    return UnaForm(
      key: formKey,
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: GapSize.lg,
        children: [
          UnaOtpFormField(
            id: 'otp',
            maxLength: 6,
            label: const Text('OTP'),
            description: const Text('Enter your one-time password.'),
            validator: (v) => v.contains(' ') ? 'Fill the whole code' : null,
            children: const [
              UnaOtpFieldGroup(
                children: [
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                ],
              ),
              PhosphorIcon(PhosphorIconsRegular.dotOutline),
              UnaOtpFieldGroup(
                children: [
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                ],
              ),
            ],
          ),
          UnaButton(
            child: const Text('Verify'),
            onPressed: () => formKey.currentState!.saveAndValidate(),
          ),
        ],
      ),
    );
  }
}
