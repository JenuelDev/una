// Renders the images in the README to doc/images/.
//
//   flutter test scripts/readme_images/readme_images_test.dart
//
// Pass a name to render one image:
//
//   flutter test scripts/readme_images/readme_images_test.dart --name hero
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';
import 'scenes/captures.dart';
import 'scenes/components.dart';
import 'scenes/themes.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  testWidgets('hero', (tester) async {
    final captures = await loadCaptures(tester, heroCaptures);
    await shoot(tester, 'hero', heroSize, HeroScene(captures));
  });

  for (final shot in appShots) {
    testWidgets('app-${shot.name}', (tester) async {
      final captures = await loadCaptures(tester, [shot.desktop, shot.phone]);
      await shoot(
        tester,
        'app-${shot.name}',
        appSize,
        AppScene(shot, captures),
      );
    });
  }

  testWidgets('liquid-glass', (tester) async {
    final captures = await loadCaptures(tester, liquidGlassCaptures);
    await shoot(
      tester,
      'liquid-glass',
      liquidGlassSize,
      LiquidGlassScene(captures),
    );
  });

  testWidgets('form-factors', (tester) async {
    final captures = await loadCaptures(tester, formFactorsCaptures);
    await shoot(
      tester,
      'form-factors',
      formFactorsSize,
      FormFactorsScene(captures),
    );
  });

  testWidgets('theme-editor', (tester) async {
    final captures = await loadCaptures(tester, themeEditorCaptures);
    await shoot(
      tester,
      'theme-editor',
      themeEditorSize,
      ThemeEditorScene(captures),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('components-${brightness.name}', (tester) async {
      await shoot(
        tester,
        'components-${brightness.name}',
        componentsSize,
        ComponentsScene(brightness: brightness),
      );
    });
  }

  testWidgets('themes', (tester) async {
    await shoot(tester, 'themes', themesSize, const ThemesScene());
  });
}
