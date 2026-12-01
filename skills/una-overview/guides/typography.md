# Typography

`UnaTheme.of(context).textTheme` carries the type scale. Read a role and
hand it to a `Text`:

```dart
Text(
  'Senior product designer',
  style: UnaTheme.of(context).textTheme.h3,
)
```

## Roles

Every style carries an app type scale (`StyleTokens.display`, `headline`,
`title`, `subtitle`, `body`, `small`, `caption`) and writes it into these
names, so a screen written against them is the right size in all four
styles and on both form factors.

| Role | Use for |
| --- | --- |
| `h1` | Page titles (the style's `display` role). |
| `h3` | Section titles, the title of a large card (`headline`). |
| `h4` | Card and dialog titles (`title`). |
| `large` | An emphasised single line: a person's name, a dialog's question (`subtitle`). |
| `p` | Body text (`body`). |
| `small` | Labels and secondary UI text (`small`). |
| `muted` | Descriptions and supporting text, in the muted colour. |
| `caption` | Fine print a size under `muted`: counts, timestamps, sources. |
| `h1Large`, `h2`, `lead`, `blockquote`, `list`, `table` | Prose: articles and documentation. The style does not resize these (except `list`, which follows `body`); `h2` is 30 points, as big as `fluid`'s `h1`. |

Components read their own text styles from their component themes, which
the style derives; they do not need these.

## Changing a weight or colour

Copy a theme style; never write a bare `TextStyle(fontWeight: ...)` for a
span or an override.

```dart
final theme = UnaTheme.of(context);
final bold = theme.textTheme.p.copyWith(fontWeight: FontWeight.w600);
final link = theme.textTheme.small.copyWith(color: theme.colorScheme.tint);
```

A font loaded per weight (as `google_fonts` does) has one family per
weight: a copied theme style resolves the face for its new weight, a
hand-built `TextStyle` silently draws the wrong one. Do not give text a
`fontSize` either: the roles grow on a phone (body 15) and with the
platform's text scale.

## Fonts

`una` bundles no text fonts. Text uses the platform font until a
`UnaTextTheme` names one.

### Your own font files

Declare the font in `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: fonts/Inter[opsz,wght].ttf
```

Then name the family:

```dart
final theme = UnaThemeData(textTheme: UnaTextTheme(family: 'Inter'));
```

### Google Fonts

Add the [google_fonts](https://pub.dev/packages/google_fonts) package and
build the text theme from one of its fonts:

```dart
import 'package:una/una.dart';
import 'package:google_fonts/google_fonts.dart';

final theme = UnaThemeData(
  textTheme: UnaTextTheme.fromGoogleFont(GoogleFonts.inter),
);
```

- Pass a static tear-off such as `GoogleFonts.inter`. Never
  `GoogleFonts.getFont(name)` or `GoogleFonts.asMap()`: either keeps all of
  Google's 1,700 families in a web build (megabytes of JavaScript).
- Build the text theme once: a new closure per build makes the theme
  unequal to itself ([performance.md](performance.md)).
- The default style was designed around Geist; Inter is a close
  alternative. Control heights come from the style, not the font.

## Your own text styles

Add named styles with `custom`, as `UnaColorScheme` does for colours:

```dart
final theme = UnaThemeData(
  textTheme: UnaTextTheme(
    custom: {
      'price': const TextStyle(fontSize: 20, fontFeatures: [
        FontFeature.tabularFigures(),
      ]),
    },
  ),
);
```

`UnaTextTheme.fromGoogleFont(GoogleFonts.inter, custom: {...})` sets custom
styles in the Google font; `UnaTextTheme(family:)` does not, so give each its
`fontFamily` there. Read one back with
`UnaTheme.of(context).textTheme.custom['price']!`, or add an extension:

```dart
extension AppTextStyles on UnaTextTheme {
  TextStyle get price => custom['price']!;
}
```

## Text case

A style's text role may be uppercase (an overline). `TextStyle` has no
text transform and una components take widgets, not strings, so apply
it yourself: `theme.style.overline.applyCase('Section')`.

See also: [styles.md](styles.md), [form-factors.md](form-factors.md).
