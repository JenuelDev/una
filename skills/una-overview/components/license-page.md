# License Page

A page listing the licences of the packages the app is built from, read from Flutter's `LicenseRegistry` and grouped by package. Each package opens on a page of its own.

## Default

`showUnaLicensePage` pushes the page on the nearest navigator (`useRootNavigator` for the root one). The app's name, version, icon and legalese show above the list, each only when given; the name falls back to the app's title. `UnaLicensePage` is the page itself, for a destination of your own.

```dart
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
```
