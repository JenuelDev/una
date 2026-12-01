import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class LicensePageBasicExample extends StatelessWidget {
  const LicensePageBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaButton.outline(
      leading: const PhosphorIcon(PhosphorIconsRegular.scroll),
      // Pushes a page that lists every package the app is built from,
      // read from Flutter's LicenseRegistry.
      onPressed: () => showUnaLicensePage(
        context: context,
        applicationName: 'Una Social',
        applicationVersion: '2.4.0',
        applicationIcon: const PhosphorIcon(PhosphorIconsFill.circlesThree),
        applicationLegalese: '© 2026 Una Social',
      ),
      child: const Text('Open source licenses'),
    );
  }
}
