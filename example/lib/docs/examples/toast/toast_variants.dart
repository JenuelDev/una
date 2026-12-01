import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToastVariantsExample extends StatelessWidget {
  const ToastVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    void show(UnaToastVariant variant, String title, [String? description]) {
      UnaToaster.of(context).show(
        UnaToast(
          variant: variant,
          title: Text(title),
          description: description == null ? null : Text(description),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        UnaButton.outline(
          child: const Text('Neutral'),
          onPressed: () => show(UnaToastVariant.neutral, 'Link copied'),
        ),
        UnaButton.outline(
          child: const Text('Success'),
          onPressed: () => show(
            UnaToastVariant.success,
            'Changes saved',
            'Your profile is up to date.',
          ),
        ),
        UnaButton.outline(
          child: const Text('Warning'),
          onPressed: () => show(
            UnaToastVariant.warning,
            'Storage almost full',
            '2 GB of 50 GB left.',
          ),
        ),
        UnaButton.outline(
          child: const Text('Destructive'),
          onPressed: () => show(
            UnaToastVariant.destructive,
            'Could not send the message',
            'Check your connection and try again.',
          ),
        ),
      ],
    );
  }
}
