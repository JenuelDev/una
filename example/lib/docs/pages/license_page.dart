import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/license_page/license_page_basic.dart';

final licensePageDoc = ComponentDoc(
  slug: 'license_page',
  title: 'License Page',
  description:
      'A page listing the licences of the packages the app is built from, '
      'read from Flutter\'s `LicenseRegistry` and grouped by package. Each '
      'package opens on a page of its own.',
  examples: [
    ComponentExample(
      id: 'license_page_basic',
      title: 'Default',
      description:
          '`showUnaLicensePage` pushes the page on the nearest navigator '
          '(`useRootNavigator` for the root one). The app\'s name, version, '
          'icon and legalese show above the list, each only when given; the '
          'name falls back to the app\'s title. `UnaLicensePage` is the page '
          'itself, for a destination of your own.',

      builder: (_) => const LicensePageBasicExample(),
    ),
  ],
);
