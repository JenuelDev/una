# Contributing to una

Contributions are welcome: bug reports, triage of [existing issues](https://github.com/serverpod/una/issues), tests, fixes, components, and documentation (the example app and `skills/una-overview/`). We talk in GitHub issues and pull requests.

`CLAUDE.md` holds the project's working notes: the API vocabulary, the theme architecture, and the traps found so far. Read the sections on the area you touch.

## Setup

The repository has two Flutter projects, the `una` package at the root and the component library in `example/` (deployed to <https://una.serverpod.dev/>):

```bash
flutter pub get
cd example && flutter pub get && cd ..
```

Run the component library like any Flutter app:

```bash
cd example
flutter run -d chrome # or a device or simulator
```

## Verifying a change

CI (the **Flutter test** workflow) runs these, the package and the example each analysed and tested on its own:

```bash
flutter analyze
flutter test
find test -name '*_web_test.dart' | xargs flutter test --platform chrome
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter pub publish --dry-run

cd example
flutter analyze
flutter test --timeout 120s
cd ..
```

It also checks imports (below), that generated files are up to date, and that the package analyses and passes its tests on the minimum Flutter, 3.50.

### Generated files

- **Component themes.** After changing anything under `lib/src/theme/`, run `dart run build_runner build --delete-conflicting-outputs` and commit the `*.g.theme.dart` files with your change.
- **Translations** use slang's legacy builder: run `dart run slang`, not `build_runner`. Edit only `lib/src/i18n/en.i18n.yaml`; the other locales fall back to English.
- **The agent skill.** `skills/una-overview/components/*.md` are generated from the docs pages by `dart run scripts/generate_skills.dart`. The root suite fails when they are stale.
- **The theme editor's token table.** After adding or documenting a `StyleTokens` field, run `dart run scripts/generate_style_fields.dart`. The root suite fails when it is stale.
- **The public API.** `test/public_api_test.dart` compares every name `lib/una.dart` exports with `test/public_api.txt`. After adding or removing a public name, run `UNA_UPDATE_PUBLIC_API=1 flutter test test/public_api_test.dart` and check the diff.
- **The README's images** are rendered: `flutter test scripts/readme_images/readme_images_test.dart` writes `doc/images/*.webp` (it needs `cwebp`). The component and theme sheets are drawn from scenes; the app images are frames drawn around captures of the running demo apps, kept in `scripts/readme_images/captures/`.

## Adding a component

1. Write the widget in `lib/src/components/<name>.dart` and its theme in `lib/src/theme/components/<name>.dart`, following an existing component. Name it with the `Una` prefix (`UnaAvatar`, `UnaDialog`), and its theme, controller and variants after it (`UnaAvatarTheme`).
2. Export it from `lib/una.dart` and update `test/public_api.txt`.
3. Add its defaults to `lib/src/theme/themes/default_theme_variant.dart`, and add its theme to `UnaThemeData` and to `test/src/theme/theme_data_equality_test.dart`.
4. Add a docs page: an example under `example/lib/docs/examples/<slug>/`, a `ComponentDoc` in `example/lib/docs/pages/<slug>.dart`, entries in `componentDocs` and `componentCategories` in `example/lib/docs/registry.dart`, and the asset directory in `example/pubspec.yaml` if it is new. Then regenerate the skill.
5. Add tests under `test/src/components/`.

For a component or style that comes from shadcn/ui, read colours, padding, radii and type from the shadcn/ui source (`CLAUDE.md` says where); do not guess them.

### API conventions

`CLAUDE.md` ("One API vocabulary") has the full list. In short:

- A value control takes `value` and `onChanged`, and `initialValue` if it can hold its own state. A null callback disables the control.
- The look comes from the theme: a widget takes `style:` (its component theme, merged over the theme's), not colour, size or decoration parameters.
- Variants are an enum passed as `variant:` to the unnamed constructor; named constructors are shortcuts. There is no `.raw`.
- No `effects:`, `duration:` or `curve:` parameters: motion comes from `Motion.of(context)`.
- `enabled`, never `disabled`; `onPressed` on buttons, `onTap` on rows and tiles, `onChanged` for values.

## Code style

- `flutter analyze` must report nothing. The package follows `very_good_analysis`, with the overrides in `analysis_options.yaml`.
- Nothing under `lib/` may import `material.dart`, `cupertino.dart` or `package:una/una.dart`. The exceptions are `lib/material.dart` (the Material interop library) and `lib/src/liquid_glass/`, the only place that imports `liquid_glass_widgets` and Cupertino. The **Check Prohibited Imports** workflow and `test/src/material_interop_test.dart` enforce it.
- Give every public member you add or change a doc comment (`///`).
- Comment intent, trade-offs and constraints, not what the code already says.

## Tests

- New behaviour needs a test; a bug fix needs one that fails without the fix.
- Prefer asserting resolved theme values over pixels.
- Await every golden: `await expectLater(..., matchesGoldenFile(...))`. Inside a plain `expect` a mismatch is never reported.
- Goldens are compared on Linux only; elsewhere the suite skips the comparison (`UNA_COMPARE_GOLDENS=1` forces it, `UNA_SKIP_GOLDENS=1` skips it on Linux too). To update them, run the **Update goldens (Linux)** workflow on your branch (`gh workflow run update-goldens.yml --ref <branch>`) and commit its `updated-goldens` artifact.
- A popover's entrance takes about 290 ms: pump about 12 frames of 50 ms before tapping inside one.

## Pull requests

1. Fork the repository and branch from `main`.
2. Add a summary of your change to `CHANGELOG.md`, in the style already there. A renamed or removed public name goes under "Changed"; there are no deprecation shims while `una` is at 0.x.
3. Do not bump the version in `pubspec.yaml`; maintainers do that when they release.
4. Open the pull request with what changed and why, and link the issue it fixes, if any.
5. Make sure CI passes.

A maintainer merges once the pull request is approved and CI passes. The component library deploys from `main`. Releases are manual: a maintainer bumps `pubspec.yaml` and `CHANGELOG.md` and publishes; no workflow tags or publishes.
