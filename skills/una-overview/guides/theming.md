# Theming

One `UnaThemeData` drives every component: colour scheme, radius,
typography and per-component overrides.

## Reading the theme

Every component resolves its appearance from the nearest `UnaTheme`. Your
own widgets read it the same way:

```dart
final theme = UnaTheme.of(context);

final primary = theme.colorScheme.primary; // the palette
final body = theme.textTheme.p; // the type scale
final corners = theme.radii.lg; // the radius scale
final style = theme.style; // the active style's tokens
final formFactor = theme.formFactor; // FormFactor.desktop or .mobile
final margins = theme.layoutTheme.pagePadding; // page margins, gaps
```

Build themes once (in the app's root widget is fine; they compare by
value), never in a `build` that runs often: each `UnaThemeData(...)` or
`copyWith` re-derives some seventy component themes
([performance.md](performance.md)).

## Which colour to use

Pick a token by what the colour *does*, never by how it looks in the
default scheme: seven schemes ship, and in each the same role is a
different colour.

| Token | For |
| --- | --- |
| `background` / `foreground` | The page, and the default ink on it: titles, names, body text you want at full strength. |
| `card` / `cardForeground`, `popover` / `popoverForeground` | Surfaces. Components paint them; read them only for a surface of your own. |
| `mutedForeground` | Descriptions, metadata, placeholders, inactive icons. `textTheme.muted` and `caption` are already in it. |
| `foregroundSubtle` | One step louder than muted: chip labels, ghost button labels, a secondary line that must still read. |
| `tint` / `tintForeground` | The brand colour drawn *straight on a surface*: a selected icon, a link, a progress fill, a liked heart, a "Verified" glyph. |
| `primary` / `primaryForeground` | A *fill* that carries text: primary buttons, checked controls, badges. Too dark or too light to read as ink on some pages. |
| `accent` / `accentForeground` | The wash of a selected chip, card or menu row, and the ink *on that wash*. Not a brand ink for a card. |
| `muted`, `secondary` | Quiet fills: a track, a skeleton, a hovered row, a secondary button. |
| `border`, `borderStrong`, `input` | Hairlines; `borderStrong` for outline buttons and key caps on a surface of nearly the same colour; `input` for field outlines. |
| `success` / `successMuted`, `warning`, `destructive` | Status ink and its soft fill. |
| `bar` | The solid colour under app and navigation bars (the style makes it translucent). |
| `chart1`...`chart5` | The series of a chart: `UnaChartPalette.green` in every built-in scheme, or `UnaThemeData(chartPalette:)`'s. |

```dart
final theme = UnaTheme.of(context);
final scheme = theme.colorScheme;

final verified = PhosphorIcon(PhosphorIconsFill.sealCheck, color: scheme.tint);
final age = Text('3 days ago', style: theme.textTheme.caption); // already muted
final author = Text(
  'Ada Lovelace',
  style: theme.textTheme.large.copyWith(color: scheme.foreground),
);
```

Never write a hex colour in a screen. A colour of your own goes in the
scheme's `custom` map (below), so it switches with light and dark.

## Colour schemes

Seven schemes ship, each a light and a dark palette made from one ladder of
lightness, so none is louder than another:

| `ColorSchemes` | Classes | Character |
| --- | --- | --- |
| `slate` (the default) | `SlateColorScheme.light()` / `.dark()` | A quiet slate blue on cool slate greys. |
| `ocean` | `OceanColorScheme` | A standard blue on a cool grey page. |
| `graphite` | `GraphiteColorScheme` | Monochrome: near-black ink as the primary, near-white in the dark. |
| `forest` | `ForestColorScheme` | A deep green on greys with a breath of sage. |
| `iris` | `IrisColorScheme` | A clear violet on cool, faintly violet greys. |
| `ember` | `EmberColorScheme` | A burnt orange on warm stone greys. |
| `rose` | `RoseColorScheme` | A rose red on soft, warm greys. |

Each supplies the whole palette, every optional token included. With no
`colorScheme`, `UnaThemeData` uses Slate in the theme's brightness.
`UnaColorScheme.fromSeed(color, brightness:, neutral:)` builds a scheme of
the same kind from one colour (its hue, tuned for contrast; `neutral` sets
the greys).

Charts draw in `chart1`…`chart5`, which every built-in scheme (and every
`UnaColorScheme.fromSeed`) sets to `UnaChartPalette.green`.
`UnaThemeData(chartPalette: UnaChartPalette.blue)` picks another preset —
`multicolor`, `slate`, and one per Tailwind colour from `red` to `rose`,
shadcn/ui's chart themes — and `UnaChartPalette(light: [...], dark: [...])`
is your own. `UnaChartTheme(palette:)` sets the colours of the charts under
it, any number of them.

```dart
UnaApp(
  theme: UnaThemeData(colorScheme: const IrisColorScheme.light()),
  darkTheme: UnaThemeData(
    brightness: Brightness.dark,
    colorScheme: const IrisColorScheme.dark(),
  ),
)
```

For a picker, `ColorSchemes` lists them with a display name and both
palettes, and `UnaColorScheme.fromName` looks one up:

```dart
for (final scheme in ColorSchemes.values) {
  scheme.label; // 'Ocean', 'Graphite', ...
  scheme.of(Brightness.dark); // its dark palette
}
final forest = UnaColorScheme.fromName('forest', brightness: Brightness.dark);
```

There is no `AccentScheme` or `applyAccentScheme`: a brand colour is
`applyAccent` (below); any other change is `copyWith`.

## An accent from one colour

`applyAccent` re-colours a scheme from a single colour and leaves the
neutral palette (page, surfaces, borders, muted tones) alone:

```dart
UnaThemeData(
  colorScheme: const GraphiteColorScheme.light()
      .applyAccent(const Color(0xFF6D28D9)),
)
```

It sets `primary`, a readable `primaryForeground`, the focus `ring` and the text
`selection` (unless `tintSelection: false`). It also moves `tint`,
`tintForeground` and `accentBorder` when the colour has a contrast of at least
4.5:1 against both `background` and `card`. A colour too faint for that (a light
yellow, or a dark navy on a dark page) leaves the tint alone, so give the dark
scheme a lighter tint yourself:

```dart
const brand = Color(0xFF1D4ED8);
final light = const OceanColorScheme.light().applyAccent(brand);
final dark = const OceanColorScheme.dark()
    .applyAccent(brand)
    .copyWith(tint: const Color(0xFF93B4FF));
```

## Customising a scheme

A scheme is a value. Change any colour with `copyWith`, or where you
construct it, and carry your own colours in the `custom` map so they lerp
and switch with the rest of the theme.

```dart
final scheme = const OceanColorScheme.light().copyWith(
  background: const Color(0xFFF7F7F5),
  custom: {'highlight': const Color(0xFFFACC15)},
);

final theme = UnaThemeData(
  colorScheme: const OceanColorScheme.light(
    primary: Color(0xFF16A34A),
    custom: {'highlight': Color(0xFFFACC15)},
  ),
);

// Read it back anywhere:
final highlight = UnaTheme.of(context).colorScheme.custom['highlight'];
```

An extension keeps custom colours as convenient as the built-in ones:

```dart
extension AppColors on UnaColorScheme {
  Color get highlight => custom['highlight']!;
}
```

Define both palettes when you change one: a light-only override leaves
dark mode on the stock colours.

## Component themes

Every component has a theme slot on `UnaThemeData`: `primaryButtonTheme`
(and `outlineButtonTheme`, `ghostButtonTheme`, ... per variant),
`cardTheme`, `textFieldTheme`, `sheetTheme`, and so on. Values you pass are
merged over what the style derives, so an override touches only the
property you name:

```dart
UnaThemeData(
  primaryButtonTheme: const UnaButtonTheme(
    backgroundColor: Color(0xFF16A34A),
  ),
)
```

## Radius

The theme carries one base radius, the `md` step of the scale; the other
steps derive from it by the style's `radiusScale`. In `fluid` the base is 10
and the scale runs sm 6, md 10, lg 12, xl 16, 2xl 18, 3xl 20, 4xl 24;
`crisp`, `pebble` and `sharp` use a base of 8 and Tailwind's factors (6, 8,
10, 14, 16, 24, 32). Each component picks the step its style prescribes.
Read the scale with `UnaTheme.of(context).radii` (`radii.lg`, `radii.xl2`,
`radii.full`).

```dart
UnaThemeData(
  radius: const BorderRadius.all(Radius.circular(14)),
)
```

## Menu appearance

`menuColorScheme` renders menu surfaces on another palette (pass the dark
counterpart for the "Inverted" look). `menuTranslucent` is three-state: null
follows the style (glass in `fluid`, solid in `crisp`, `pebble` and
`sharp`), `true` is shadcn's blurred 70% finish, `false` keeps menus
solid. `menuAccent: UnaMenuAccent.bold` fills a highlighted row with the
primary colour; it changes menus only, never the scheme's `accent`.

```dart
UnaThemeData(
  menuColorScheme: const OceanColorScheme.dark(),
  menuTranslucent: true,
  menuAccent: UnaMenuAccent.bold,
)
```

## Focus rings

Focus is shown as an outward ring, only for keyboard focus.
`disableSecondaryBorder: true` switches to a 2px border inside the control,
which stays visible where an outward ring would be clipped.

```dart
UnaThemeData(
  disableSecondaryBorder: true,
)
```

## Other theme switches

```dart
final theme = UnaThemeData(
  motion: Motion.calm, // see motion.md
  haptics: false, // no ticks under a finger (on by default on phones)
  spacing: const Spacing(step: 5), // the spacing unit, 4 by default
  breakpoints: Breakpoints(md: 600), // where the phone layout begins
);
```

`UnaApp` switches between `theme` and `darkTheme` (and any other theme
change) with one rebuild and a cross-fade of the previous frame
(`UnaCrossFadeTheme`), not a per-frame interpolation; an unequal theme per
build is a rebuild and a fade for nothing.

## Interop with Material and Cupertino

`package:una/una.dart` does not import Material, and Cupertino only
through its Liquid Glass adapter ([liquid-glass.md](liquid-glass.md)). To use
their widgets in a una app, import `package:una/material.dart` and wrap the
app in a `UnaMaterial`: it derives a Material theme from the una theme
(Cupertino widgets read theirs from it), adds a transparent `Material` and
the Material and Cupertino localizations when no ancestor provides them:

```dart
import 'package:una/una.dart';
import 'package:una/material.dart';
import 'package:flutter/widgets.dart';

final app = UnaApp(
  themeMode: UnaThemeMode.system,
  builder: (context, child) => UnaMaterial(child: child!),
  home: const HomePage(),
);
```

`UnaMaterial.themeBuilder` adjusts the derived Material `ThemeData`. Every
una component and theme type has the `Una` prefix, so a file can import
both `package:flutter/material.dart` and una: `UnaThemeData` and
Material's `ThemeData`, `UnaCard` and Material's `Card` are different
names. Only `InputDecorator` and three value types (`TimeOfDay`,
`DateTimeRange`, `DayPeriod`) are in both; a file that uses one hides it
from one side, or imports Material with a prefix.
Flutter 3.47 and later mark the SDK's Material and Cupertino libraries
deprecated in favour of the `material_ui` and `cupertino_ui` packages;
`package:una/material.dart` still uses the SDK libraries.

To put una widgets inside your own `MaterialApp` or `CupertinoApp`, use
`UnaApp.custom`. Theme the app with `materialThemeFrom` and wrap its
`builder` in a `UnaAppBuilder`:

```dart
import 'package:una/una.dart';
import 'package:una/material.dart';
import 'package:flutter/material.dart' as m;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaApp.custom(
      themeMode: UnaThemeMode.dark,
      darkTheme: UnaThemeData(
        brightness: Brightness.dark,
        colorScheme: const OceanColorScheme.dark(),
      ),
      appBuilder: (context) {
        return m.MaterialApp(
          theme: materialThemeFrom(UnaTheme.of(context)),
          localizationsDelegates: const [
            GlobalUnaLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (context, child) => UnaAppBuilder(child: child!),
          home: const HomePage(),
        );
      },
    );
  }
}
```

If the app needs the `Router` API, use `MaterialApp.router` or
`CupertinoApp.router` inside `appBuilder`.
