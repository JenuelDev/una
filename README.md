# una

[![pub package](https://img.shields.io/pub/v/una.svg)](https://pub.dev/packages/una)
[![Flutter test](https://github.com/serverpod/una/actions/workflows/flutter-test.yaml/badge.svg)](https://github.com/serverpod/una/actions/workflows/flutter-test.yaml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A design system for Flutter: more than a hundred widgets themed by one `ThemeData`, frosted-glass surfaces that become Liquid Glass on iOS and macOS, desktop and phone metrics in the same theme, motion on springs, and no dependency on Material.

![A dashboard on a desktop and a conversation on a phone, both built with una](https://raw.githubusercontent.com/serverpod/una/main/doc/images/hero.webp)

Browse every component, with live previews and their source, in the [component library](https://docs.serverpod.dev/una/). Five apps built with `una` show it at full size: [Una Social](https://docs.serverpod.dev/una_social/) (a feed, stories, groups and a messenger), [Una Cowork](https://docs.serverpod.dev/una_cowork/) (team boards with cards you drag), [Una Banking](https://docs.serverpod.dev/una_banking/) (accounts, cards, payments and savings), [Una Dating](https://docs.serverpod.dev/una_dating/) (profiles to swipe, matches and chat) and [Una Scaffolding](https://docs.serverpod.dev/una_scaffolding/) (every way to frame a screen, with live toggles). Each has its own repository under [github.com/serverpod](https://github.com/serverpod), such as [una_social](https://github.com/serverpod/una_social).

`una` is a fork of [shad](https://pub.dev/packages/shad), a Flutter port of [shadcn/ui](https://ui.shadcn.com). It keeps that component set and theming model, drops the `Shad` prefix, and adds its own default look and what an app needs around the components: a scaffold, bars, sheets, pickers, lists, page layout, and theme-driven spacing and motion.

## Gallery

![Cards, forms, a calendar, list sections, a one-time code field, toasts and more in the default light theme](https://raw.githubusercontent.com/serverpod/una/main/doc/images/components-light.webp)

![The same components in the dark theme](https://raw.githubusercontent.com/serverpod/una/main/doc/images/components-dark.webp)

## Features

- **Components.** Buttons, fields, search and autocomplete, dialogs, sheets, menus, popovers, toasts, tabs, a sidebar, a data table, a calendar and pickers, sliders, chips, lists with swipe actions and reordering, a kanban board, charts, a chat list with streaming text, and more.
- **App structure.** `Scaffold`, `AppBar` and `SliverAppBar`, a top bar, a bottom bar or a rail of destinations (`NavigationScaffold` picks by form factor), a `Sidebar`, and page routes with the iOS back swipe and Android's predictive back.
- **One theme, two form factors.** Every style has desktop and phone metrics, and `UnaApp` picks one from the window width: a `Button` is 36 points tall on a desktop and 44 on a phone, with no `if (isMobile)` in your code.
- **Glass.** Bars, menus, popovers, tooltips and toasts blur what is behind them; cards are translucent. `Glass` puts the same surface anywhere.
- **Liquid Glass on Apple platforms.** On iOS and macOS, native or in a browser, the bars, overlays and lens controls are drawn with [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets), with no change to your code. Call `await LiquidGlass.initialize()` in `main()` to load its shaders before the first frame; `ThemeData(liquidGlass: LiquidGlassTheme(mode: ...))` turns it on everywhere or off.
- **Motion and spacing from the theme.** Durations, springs and the gap scale live on the style, and reduced motion is honoured everywhere.
- **Four styles and seven colour schemes**, each in light and dark, with every token overridable.
- **Forms.** `UnaForm` and a `*FormField` for every input.
- **Phosphor icons** bundled in six weights, and **82 locales**.
- **Material and Cupertino interop**, opt-in.

## Installation

```bash
flutter pub add una
```

## Usage

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaApp(
      theme: ThemeData(),
      darkTheme: ThemeData(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        style: const CardTheme(width: 320),
        title: const Text('Create project'),
        description: const Text('Deploy your new project in one click.'),
        footer: Button(
          onPressed: () {},
          child: const Text('Deploy'),
        ),
        child: const TextField(placeholder: Text('Name of your project')),
      ),
    );
  }
}
```

The [component library](https://docs.serverpod.dev/una/) is the full reference: a page per component, each preview beside the source that renders it, and guides on theming, layout, form factors, motion, forms and overlays.

## Names

Widgets have no prefix: `Button`, `Card`, `Theme`, `ThemeData`. A name that would clash with Flutter's widgets layer takes a `Una` prefix (`UnaApp`, `UnaRow`, `UnaColumn`, `UnaPadding`, `UnaForm`, `UnaTable`, `UnaBorder`, `UnaDecoration`). Some names are shared with Material (`Card`, `Switch`, `Dialog`, `Scaffold`, `AppBar`); in a file that imports both, hide one side or import one with a prefix.

## Theming

`ThemeData()` is the default look: the `fluid` style on the Slate colour scheme. A theme is a style, a colour scheme and a text theme, and each can be replaced on its own:

```dart
ThemeData(
  style: StyleTokens.crisp,
  colorScheme: const IrisColorScheme.light().copyWith(
    primary: const Color(0xFF6D28D9),
  ),
  radius: const BorderRadius.all(Radius.circular(6)),
)
```

Four styles: `fluid` (the default), and `crisp`, `pebble` and `sharp`, made from shadcn/ui's Nova, Maia and Lyra.

![The same card in the fluid, crisp, pebble and sharp styles](https://raw.githubusercontent.com/serverpod/una/main/doc/images/styles.webp)

Seven colour schemes (`ColorSchemes` lists them), each a light and a dark palette on one ladder of lightness, so none is louder than another. Change any colour with `copyWith`, or the accent from one colour with `applyAccent`.

![The Slate, Ocean, Graphite, Forest, Iris, Ember and Rose colour schemes, light and dark](https://raw.githubusercontent.com/serverpod/una/main/doc/images/palettes.webp)

A style is a set of measured tokens: control heights, radii, shadows, type roles, glass, spacing and motion. A change made with `copyWith` reaches the phone metrics too, wherever they did not already differ:

```dart
ThemeData(
  style: StyleTokens.fluid.copyWith(
    cardOpacity: 1, // opaque cards
    gapLg: 20,
  ),
)
```

Each component also has its own theme on `ThemeData` (`cardTheme`, `chipTheme`, `appBarTheme`, …) for overrides beyond the tokens.

## Form factors

![One settings screen in a desktop window and on a phone: the same widgets, with the phone's larger controls and a floating tab bar](https://raw.githubusercontent.com/serverpod/una/main/doc/images/form-factors.webp)

`UnaApp` uses the phone metrics below the theme's `md` breakpoint (768) and the desktop metrics above it; `formFactor:` pins one. Widgets size themselves from the theme, so most screens need no branching. Where a screen is *arranged* differently on a phone, branch on the theme, not the window:

```dart
FormFactorBuilder(
  mobile: (context) => const ConversationList(),
  desktop: (context) => const Row(
    children: [ConversationList(), Expanded(child: Conversation())],
  ),
)
```

## Layout

Name the relationship between two things and let the theme pick the number:

```dart
PageContainer(
  scrollable: true,
  child: UnaColumn(
    gap: GapSize.lg, // 16 on a desktop, 12 on a phone
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Jobs'),
      UnaRow(gap: GapSize.md, children: stats),
      const Gap.xl(),
      results,
    ],
  ),
)
```

`PageContainer` adds the theme's page margins, caps the width, and keeps content clear of a `Scaffold`'s bars while letting it scroll beneath them.

## Icons

The [Phosphor](https://phosphoricons.com) icons are bundled in six weights (regular, bold, fill, light, thin and duotone):

```dart
const PhosphorIcon(PhosphorIconsRegular.house)
const PhosphorIcon(PhosphorIconsFill.house) // a selected state
const PhosphorDuotoneIcon(PhosphorIconsDuotone.bell)
```

`PhosphorIcon` is an `Icon` that thickens a small regular icon's line, so a 16-point icon does not look thin beside a 24-point one; a plain `Icon` works too. A release build keeps only the glyphs your app uses. Phosphor's MIT notice is part of this package's `LICENSE`, which Flutter adds to your app's licence page.

## Fonts

`una` bundles no text fonts: text uses the platform's font (SF on Apple platforms, Roboto on Android, Segoe UI on Windows) until you choose one.

With [`google_fonts`](https://pub.dev/packages/google_fonts), pass a static tear-off such as `GoogleFonts.inter`:

```dart
ThemeData(
  textTheme: TextTheme.fromGoogleFont(GoogleFonts.inter),
)
```

Avoid `GoogleFonts.getFont(name)`, which keeps every Google font in a web build, and a closure made per build, which makes the theme unequal to itself and turns every rebuild into a theme change.

With your own font files, declare them in your `pubspec.yaml` and name the family:

```yaml
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: fonts/Inter[opsz,wght].ttf
```

```dart
ThemeData(
  textTheme: TextTheme(family: 'Inter'),
)
```

The default look was designed around [Geist](https://vercel.com/font); the component library loads it with `GoogleFonts.geist`.

## Material and Cupertino

`package:una/una.dart` does not import Material, and imports Cupertino only in its Liquid Glass adapter. To use Material or Cupertino widgets in a `una` app, also import `package:una/material.dart` and wrap the app in a `UnaMaterial`, which derives a Material theme from the `una` theme and adds the Material and Cupertino localizations and a transparent `Material`:

```dart
import 'package:una/material.dart';
import 'package:una/una.dart';

UnaApp(
  builder: (context, child) => UnaMaterial(child: child!),
  home: const HomePage(),
)
```

To put `una` widgets inside your own `MaterialApp`, use `UnaApp.custom` and `materialThemeFrom(Theme.of(context))`. `package:una/material.dart` uses the Material and Cupertino libraries in the Flutter SDK, not the [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) packages.

## Platform support

Android, iOS, macOS, Windows, Linux and the web, including WebAssembly. Requires Flutter 3.50 or later (Dart 3.14).

## Versioning

`una` is at 0.x: the API can still change between minor versions, with no deprecation shims. Every change is listed in the [changelog](CHANGELOG.md).

## Repository layout

| Path | Contents |
| --- | --- |
| `lib/` | The package: `una.dart`, and the opt-in `material.dart`. |
| `fonts/phosphor/` | The bundled Phosphor icon fonts and their licence. |
| `test/` | The package's tests. |
| `example/` | The component library at <https://docs.serverpod.dev/una/>: a page per component with live previews and their source, guides, and a theme editor. |
| `skills/una-overview/` | An [Agent Skill](https://agentskills.io) describing `una`'s API, for coding agents. |
| `scripts/` | Generators for the colour schemes, the agent skill and the theme editor's token table, and the scenes that render the README's images. |
| `doc/images/` | The README's images. |

## Contributing

Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). To report a security problem, see [SECURITY.md](SECURITY.md).

## Credits

`una` is a fork of [shad](https://pub.dev/packages/shad) by [Serverpod](https://serverpod.dev), which began as [flutter-shadcn-ui](https://github.com/nank1ro/flutter-shadcn-ui) by [Alexandru Mariuti](https://github.com/nank1ro). Its icons are [Phosphor Icons](https://phosphoricons.com), bundled under the MIT License.

## Licence

[MIT](LICENSE)
