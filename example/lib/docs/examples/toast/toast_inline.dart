import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToastInlineExample extends StatelessWidget {
  const ToastInlineExample({super.key});

  @override
  Widget build(BuildContext context) {
    // A `UnaToast` is a widget: outside a toaster it is a picture of one.
    return UnaColumn(
      gap: GapSize.md,
      mainAxisSize: MainAxisSize.min,
      children: [
        const UnaToast(title: Text('Link copied')),
        const UnaToast(
          variant: UnaToastVariant.success,
          title: Text('Changes saved'),
          description: Text('Your profile is up to date.'),
        ),
        UnaToast(
          variant: UnaToastVariant.destructive,
          title: const Text('Could not send the message'),
          action: UnaButton.outline(
            size: UnaButtonSize.sm,
            onPressed: () {},
            child: const Text('Retry'),
          ),
        ),
        const UnaToast(
          variant: UnaToastVariant.loading,
          title: Text('Uploading 3 photos…'),
        ),
      ],
    );
  }
}
