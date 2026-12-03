import 'package:example/docs/docs.dart';

final fontsDoc = ComponentDoc(
  slug: 'fonts',
  title: 'Fonts',
  description:
      'Serverpod Una bundles no text fonts (only its Phosphor icons). Text uses '
      'the platform font until you choose one, from Google Fonts at '
      'runtime or from your own assets.',
  body: (context) => const DocProse(
    children: [
      DocSection(
        title: 'Google Fonts',
        children: [
          DocParagraph(
            'Add `google_fonts` and build the text theme from one of its '
            'fonts. Faces are fetched the first time they are used; this '
            'app loads every font in its theme editor that way.',
          ),
          CodeBlock(
            code: '''
// flutter pub add google_fonts
UnaThemeData(
  textTheme: UnaTextTheme.fromGoogleFont(GoogleFonts.inter),
)''',
          ),
          DocParagraph(
            'Pass a static tear-off such as `GoogleFonts.inter`. It is the '
            'same object every time, so the theme stays equal to itself, '
            'and the compiler keeps only the fonts you name. '
            '`GoogleFonts.getFont(name)` and `GoogleFonts.asMap()` look a '
            'family up by name, which keeps all 1,700 of the package\'s '
            'families in the app, about 8 MB of JavaScript in a web build. '
            'For a font picker, list a tear-off per font.',
          ),
          DocParagraph(
            'To avoid a flash of the fallback font on the first frame, fetch '
            'the face before `runApp`.',
          ),
          CodeBlock(
            code: '''
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.inter();
  await GoogleFonts.pendingFonts();
  runApp(const App());
}''',
          ),
        ],
      ),
      DocSection(
        title: 'Your own fonts',
        children: [
          DocParagraph(
            'Put the files in your app, declare the family in pubspec.yaml, '
            'and name it in the text theme. Ship the font licence with it.',
          ),
          CodeBlock(
            code: '''
# pubspec.yaml
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: fonts/Inter[opsz,wght].ttf''',
          ),
          CodeBlock(
            code: '''
UnaThemeData(
  textTheme: UnaTextTheme(family: 'Inter'),
)''',
          ),
          DocParagraph(
            'A font from another package is named with its package, as in '
            "`UnaTextTheme(family: 'Inter', package: 'my_fonts')`.",
          ),
        ],
      ),
      DocSection(
        title: 'Which font',
        children: [
          DocParagraph(
            'This app uses Geist, the font the default style was designed '
            'around; Inter is a close and widely available alternative. '
            'Controls keep their heights whatever the font, because '
            'heights come from the style tokens.',
          ),
        ],
      ),
    ],
  ),
);
