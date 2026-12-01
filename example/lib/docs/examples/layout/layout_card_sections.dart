import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A card interior laid out with `UnaColumn` spacing and separators.
class LayoutCardSectionsExample extends StatefulWidget {
  const LayoutCardSectionsExample({super.key});

  @override
  State<LayoutCardSectionsExample> createState() =>
      _LayoutCardSectionsExampleState();
}

class _LayoutCardSectionsExampleState extends State<LayoutCardSectionsExample> {
  bool email = true;
  bool push = false;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: UnaCard(
        title: const Text('Notifications'),
        description: const Text('Choose what you want to be notified about'),
        child: UnaColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            UnaCheckbox(
              value: email,
              onChanged: (v) => setState(() => email = v),
              label: const Text('Email'),
            ),
            UnaCheckbox(
              value: push,
              onChanged: (v) => setState(() => push = v),
              label: const Text('Push'),
            ),
            const UnaDivider(
              margin: EdgeInsets.symmetric(vertical: 4),
            ),
            UnaButton(onPressed: () {}, child: const Text('Save preferences')),
          ],
        ),
      ),
    );
  }
}
