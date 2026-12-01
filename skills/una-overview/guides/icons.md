# Icons

The Phosphor icon set ships inside the package: 1,512 icons in six weights,
exported from `package:una/una.dart`. There is no icon dependency to
add, nothing to declare in `pubspec.yaml`, and no `LucideIcons`.

## Using an icon

Each weight is a class of constants named after the icon:

| Class | Weight | Type |
| --- | --- | --- |
| `PhosphorIconsThin` | Thin | `IconData` |
| `PhosphorIconsLight` | Light | `IconData` |
| `PhosphorIconsRegular` | Regular, the one the components use | `IconData` |
| `PhosphorIconsBold` | Bold | `IconData` |
| `PhosphorIconsFill` | Filled, for selected states | `IconData` |
| `PhosphorIconsDuotone` | Outline over a translucent fill | `PhosphorDuotoneIconData` |

```dart
const PhosphorIcon(PhosphorIconsRegular.house)
```

Draw a regular icon with `PhosphorIcon`, not `Icon`: it is an `Icon`
subclass with the same parameters that keeps a small icon's line from
thinning (see "Optical weight").

Names are the camelCase form of the names on
[phosphoricons.com](https://phosphoricons.com): `chat-circle-dots` is
`chatCircleDots`, `magnifying-glass` is `magnifyingGlass`. Common ones: `house`,
`magnifyingGlass`, `bell`, `chatCircleDots`, `usersThree`, `user`, `briefcase`,
`bookmarkSimple`, `heart`, `shareNetwork`, `paperPlaneTilt`, `gear`,
`calendarBlank`, `mapPin`, `image`, `paperclip`, `plus`, `check`, `x`,
`caretRight`, `caretDown`, `arrowLeft`, `dotsThree`, `trash`, `notePencil`,
`envelopeSimple`, `sun`, `moon`. If a name does not resolve, look it up rather
than guessing: Phosphor has no `search`, `settings`, `close`, `edit` or `mail`;
those are `magnifyingGlass`, `gear`, `x`, `pencilSimple` or `notePencil`, and
`envelopeSimple`.

The constants are `const IconData`, so icon tree-shaking keeps only the
glyphs an app uses. Never construct an `IconData` at runtime (to switch an
icon's family, say): a non-constant `IconData` fails a release build.

## Optical weight

The regular weight draws its line as a fixed share of the icon, a sixteenth of
its size: 1.5 px at 24 but 1 px at 16 and 0.75 px at 12, so small icons look
thin beside large ones. `PhosphorIcon` resolves its size as `Icon` does (its own
`size`, else the ambient `IconTheme`, scaled with text when `applyTextScaling`
is set) and, for a `PhosphorIconsRegular` icon smaller than 24, paints the
glyph with a fine outline of its own colour, thickening every line by the
same amount.

| Size | Line as the font has it | Line as `PhosphorIcon` draws it (default) |
| --- | --- | --- |
| 12 | 0.75 px | 1.13 px |
| 14 | 0.88 px | 1.19 px |
| 16 | 1.00 px | 1.25 px |
| 18 | 1.13 px | 1.31 px |
| 20 | 1.25 px | 1.38 px |
| 24 and up | 1.50 px and up | unchanged |

Rules:

- Write `PhosphorIcon(PhosphorIconsRegular.x)` and leave the weight to the
  theme. Do not pick `PhosphorIconsBold` for a small icon by hand.
- Only `PhosphorIconsRegular` icons are thickened. `Bold`, `Light`, `Thin`
  and `Fill`, another font's `IconData` and any icon of 24 or more are drawn
  as given, so `PhosphorIcon(selected ? PhosphorIconsFill.heart :
  PhosphorIconsRegular.heart)` is fine.
- A plain `Icon(PhosphorIconsRegular.x)` still works and is always the font's
  own line; use it to pin one icon.
- The icon's box, baseline, semantics and hit area are an `Icon`'s. Half the
  outline (at most a fifth of a pixel by default) may be painted outside the box
  where a glyph touches its edge; do not wrap a bare icon in a clip exactly its
  size.

The two style tokens are `iconOpticalSize` (24: the size drawn as the font has
it) and `iconOpticalStrength` (0.5: how much of the difference a smaller icon
makes up; 1 holds the 1.5 px line all the way down, 0 switches it off). They
resolve into `UnaThemeData.phosphorIconTheme`:

```dart
// For the app, through the style.
final stronger = UnaThemeData(
  style: StyleTokens.fluid.copyWith(iconOpticalStrength: .8),
);

// Off for the app: every regular icon is the font's own.
final off = UnaThemeData(
  style: StyleTokens.fluid.copyWith(iconOpticalStrength: 0),
);

// Or the component theme directly.
final themed = UnaThemeData(
  phosphorIconTheme: const PhosphorIconTheme(strength: 0),
);

// The line an icon of a size is drawn with, in logical pixels.
final line = UnaTheme.of(context).phosphorIconTheme.strokeAt(16); // 1.25
```

In tests `find.byIcon(PhosphorIconsRegular.house)` and `find.widgetWithIcon`
find a `PhosphorIcon` once; `find.byType(Icon)` does not (use
`find.byType(PhosphorIcon)` or `find.bySubtype<Icon>()`). A thickened icon
has no `RichText` beneath it.

## Regular and fill for selected states

The convention throughout una: the regular weight at rest, the fill weight
of the same icon when selected (what `UnaNavigationDestination.selectedIcon`
is for). The same name in both classes, so a toggle swaps only the class:

```dart
final scheme = UnaTheme.of(context).colorScheme;
final save = UnaIconButton.ghost(
  icon: PhosphorIcon(
    saved
        ? PhosphorIconsFill.bookmarkSimple
        : PhosphorIconsRegular.bookmarkSimple,
    color: saved ? scheme.tint : null,
  ),
  semanticLabel: saved ? 'Remove from saved' : 'Save',
  onPressed: () => setState(() => saved = !saved),
);
```

## Duotone

A duotone icon is two glyphs, so `PhosphorIconsDuotone.x` is a
`PhosphorDuotoneIconData` and is drawn by `PhosphorDuotoneIcon`, not by `Icon`
or `PhosphorIcon`. Size and colour default to the ambient `IconTheme`; the fill
layer is the same colour at `secondaryOpacity` (0.2) unless `secondaryColor` is
given. `cellSignalNone` and `wifiNone` have no fill layer.

```dart
const bell = PhosphorDuotoneIcon(PhosphorIconsDuotone.bellRinging, size: 24);

final scheme = UnaTheme.of(context).colorScheme;
final sun = PhosphorDuotoneIcon(
  PhosphorIconsDuotone.sun,
  color: scheme.foreground,
  secondaryColor: scheme.warning,
  secondaryOpacity: .6,
);
```

## Sizes come from the theme

A button hands its icon size down through an `IconTheme`: in `fluid` 18 in a
button, 16 in a small one and 20 in an icon button; every style sets its
own, and chips, navigation bars and icon tiles do the same. Do not pass
`size:` to an icon inside a component; an explicit `size` still wins where
one icon has to differ.

```dart
final newPost = UnaButton(
  leading: const PhosphorIcon(PhosphorIconsRegular.plus), // no size
  onPressed: () {},
  child: const Text('New post'),
);

final bell = UnaIconButton.ghost(
  icon: const PhosphorIcon(PhosphorIconsRegular.bell),
  semanticLabel: 'Notifications', // an icon-only control needs a label
  onPressed: () {},
);
```

Outside a component an icon takes the ambient `IconTheme`, 24 by default.
An icon inline with text (a pin before a place, a caret after a label) is
sized from that text, so it follows the role on every form factor and text
scale:

```dart
final theme = UnaTheme.of(context);
final style = theme.textTheme.muted;
final place = UnaRow(
  gap: GapSize.xs,
  mainAxisSize: MainAxisSize.min,
  children: [
    PhosphorIcon(
      PhosphorIconsRegular.mapPin,
      size: ((style.fontSize ?? 14) * 1.15).roundToDouble(),
      color: theme.colorScheme.mutedForeground,
    ),
    Text('Copenhagen', style: style),
  ],
);
```

A glyph that stands alone in a row of your own takes the size the theme's
buttons use, `theme.style.buttonIconSize` (or `iconButtonIconSize` for a
larger one).

## Direction

The constants do not mirror in right-to-left layouts (that would flip
checkmarks and logos). Components pick directional chevrons themselves; in
your own code choose `caretLeft` or `caretRight` from
`Directionality.of(context)`.

## Other icon sets

Every icon slot takes a widget, so an `Icon` from another font, an SVG or an
image works in its place.
