import 'package:example/docs/docs.dart';

final installationDoc = ComponentDoc(
  slug: 'installation',
  title: 'Installation',
  description: 'Add the package, wrap your app in UnaApp, start building.',
  body: (context) => const DocProse(
    children: [
      DocSection(
        title: 'Install the package',
        children: [
          DocParagraph(
            'Add `una` to your project from the command line. It needs '
            'Flutter 3.50 or later.',
          ),
          CodeBlock(code: 'flutter pub add una'),
          DocParagraph(
            'Then add its skills, so a coding agent writes `una` the way '
            'these pages do.',
          ),
          CodeBlock(code: 'dart run skills@ get una'),
          DocParagraph(
            'Everything ships through one import, which brings the '
            'components, theme, Phosphor icons, and motion.',
          ),
          CodeBlock(code: "import 'package:una/una.dart';"),
        ],
      ),
      DocSection(
        title: 'Set up UnaApp',
        children: [
          DocParagraph(
            '`UnaApp` takes the place of `MaterialApp`. It installs the '
            'theme, localizations, navigation, and the overlay layer the '
            'floating components use. With no arguments it uses the light '
            'Slate colour scheme and the default `fluid` style, and lays '
            'itself out for a desktop or a phone from the window width.',
          ),
          CodeBlock(
            code: '''
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const UnaApp(
      home: HomePage(),
    );
  }
}''',
          ),
          DocParagraph(
            'Apps that use the `Router` API use `UnaApp.router` with the '
            'usual `routerConfig` or delegate parameters.',
          ),
        ],
      ),
      DocSection(
        title: 'Dark mode',
        children: [
          DocParagraph(
            'Pass a `theme` and a `darkTheme`, and pick between them with '
            '`themeMode`, which follows the platform by default. Without '
            'a `darkTheme`, the light theme is used in dark mode too.',
          ),
          CodeBlock(
            code: '''
UnaApp(
  themeMode: UnaThemeMode.system,
  theme: UnaThemeData(),
  darkTheme: UnaThemeData(
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)''',
          ),
        ],
      ),
      DocSection(
        title: 'Use the components',
        children: [
          DocParagraph(
            'Components are plain widgets. Icons come from the bundled '
            'Phosphor set.',
          ),
          CodeBlock(
            code: '''
UnaButton(
  leading: const PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
  onPressed: () {},
  child: const Text('Log in with email'),
)''',
          ),
          DocParagraph(
            'A screen is usually a `UnaScaffold` with a `UnaAppBar`, and its '
            'content a `UnaPageContainer`, which supplies the page margins.',
          ),
          CodeBlock(
            code: '''
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaScaffold(
      appBar: const UnaAppBar(title: Text('Home')),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            UnaCard(title: Text('Welcome')),
          ],
        ),
      ),
    );
  }
}''',
          ),
          DocParagraph(
            'From here, the Theming and Styles pages cover how to make it '
            'yours, Form Factors and Layout and Spacing how it adapts to '
            'a phone, and each component page pairs a live preview with '
            'the code that renders it.',
          ),
        ],
      ),
      DocSection(
        title: 'Skills for coding agents',
        children: [
          DocParagraph(
            'The repository has an Agent Skill in `skills/una-overview`. It '
            'holds the API as an agent reads it, with a page per component '
            'and guides on app structure, theming, layout, forms and the '
            'mistakes to avoid. Copy the folder into your project\'s skills '
            'directory (`.claude/skills/` for Claude Code) and the agent '
            'writes Serverpod Una the way these pages do. Its component pages are '
            'generated from this documentation, so the two do not drift.',
          ),
        ],
      ),
    ],
  ),
);
