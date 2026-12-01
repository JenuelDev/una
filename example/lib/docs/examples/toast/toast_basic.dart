import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ToastBasicExample extends StatelessWidget {
  const ToastBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaButton.outline(
      child: const Text('Add to calendar'),
      onPressed: () {
        final toaster = UnaToaster.of(context);
        // The id is how the action finds its own toast again.
        final id = UniqueKey();
        toaster.show(
          UnaToast(
            id: id,
            title: const Text('Scheduled: Catch up'),
            description: const Text('Friday at 5:57 PM'),
            action: UnaButton.outline(
              size: UnaButtonSize.sm,
              child: const Text('Undo'),
              onPressed: () => toaster.dismiss(id),
            ),
          ),
        );
      },
    );
  }
}
