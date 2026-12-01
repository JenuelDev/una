import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

enum NotifyAbout {
  all('All new messages'),
  mentions('Direct messages and mentions'),
  nothing('Nothing');

  const NotifyAbout(this.message);

  final String message;
}

/// Every form field variant in a single form.
class FormFieldsExample extends StatefulWidget {
  const FormFieldsExample({super.key});

  @override
  State<FormFieldsExample> createState() => _FormFieldsExampleState();
}

class _FormFieldsExampleState extends State<FormFieldsExample> {
  final formKey = GlobalKey<UnaFormState>();

  static const verifiedEmails = [
    'm@example.com',
    'm@google.com',
    'm@support.com',
  ];

  @override
  Widget build(BuildContext context) {
    return UnaForm(
      key: formKey,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 350),
        child: UnaColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: GapSize.lg,
          children: [
            UnaTextFormField(
              id: 'username',
              label: const Text('Username'),
              placeholder: const Text('Enter your username'),
            ),
            UnaSelectFormField<String>(
              id: 'email',
              label: const Text('Email'),
              placeholder: const Text('Select a verified email'),
              options: [
                for (final email in verifiedEmails)
                  UnaSelectOption(value: email, child: Text(email)),
              ],
              selectedOptionBuilder: (context, value) => Text(value),
            ),
            UnaTextareaFormField(
              id: 'bio',
              label: const Text('Bio'),
              placeholder: const Text('Tell us about yourself...'),
            ),
            UnaRadioGroupFormField<NotifyAbout>(
              id: 'notify',
              label: const Text('Notify me about'),
              items: [
                for (final option in NotifyAbout.values)
                  UnaRadio(value: option, label: Text(option.message)),
              ],
            ),
            UnaDatePickerFormField(
              id: 'date',
              label: const Text('Date of birth'),
            ),
            UnaTimePickerFormField(
              id: 'time',
              label: const Text('Pick a time'),
            ),
            UnaSwitchFormField(
              id: 'marketing',
              initialValue: false,
              inputLabel: const Text('Marketing emails'),
            ),
            UnaButton(
              child: const Text('Submit'),
              onPressed: () => formKey.currentState!.saveAndValidate(),
            ),
          ],
        ),
      ),
    );
  }
}
