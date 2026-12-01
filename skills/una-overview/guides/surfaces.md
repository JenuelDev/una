# Surfaces: Card, Surface, Glass

Three widgets draw a rounded panel. They differ in *where the panel sits*,
not in how translucent it is: the style decides the translucency of all
three (see [styles.md](styles.md)). Never hand-build a panel out of a
`Container` with a colour, a border and a shadow.

| Widget | What it is | Use it for |
| --- | --- | --- |
| `UnaCard` | Content on the page, with a title, description, body and footer and the theme's padding. Translucent in the default style but never blurred, so a page of them costs nothing per frame. | A post, a settings group, a stat, a form: anything that scrolls with the page. |
| `UnaSurface` | The skin of something that floats: the popover's or the menu's colours, hairline, shadow and glass, exactly as `UnaPopover` and the menus paint them. | An overlay you place yourself: a search panel under a field, a custom menu, a hover preview. `UnaPopover` already wraps its content in one. |
| `UnaGlass` | The raw material: a tint over the blurred, saturated backdrop, with a hairline. No padding rules, no text style. | Floating chrome over moving content: a toolbar, a pill, a label on a photo. |

## Choosing a panel

| The content is... | Use |
| --- | --- |
| a block on the page: a post, a stat, a form, a summary | `UnaCard` |
| rows of settings or links, with hairlines between them | `UnaListSection` of `UnaListTile`s / `UnaSwitchListTile`s (it is a card already: do not put it in one) |
| a figure and its label in a grid of numbers | `UnaStatTile` (an icon in a rounded square: `UnaIconTile`) |
| nothing yet, a load that failed, a search with no results | `UnaEmpty(icon:, title:, description:, actions:)`, inside the card or page that would hold the content |
| a small panel tied to a control | `UnaPopover`, or `UnaSurface` placed with `showUnaPopover` |
| a task the user does and returns from: filters, a picker, details | `showUnaSheet` + `UnaSheet`, at detents on a phone |
| a question that must be answered | `showUnaDialog` + `UnaDialog` / `UnaDialog.alert` |
| chrome floating over moving content: a pill on the bar, a label on a photo | `UnaGlass` |

See [overlays.md](overlays.md) for the floating ones and
[lists.md](lists.md) for rows.

## Card

```dart
UnaCard(
  title: const Text('Notifications'),
  description: const Text('Choose what you hear about.'),
  action: UnaIconButton.ghost(
    icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
    semanticLabel: 'More',
    onPressed: () {},
  ),
  footer: UnaButton(onPressed: () {}, child: const Text('Save')),
  child: const Text('Email, push and in-app settings.'),
)
```

- `title` takes the card title style and `description` the muted style;
  `child` is the body, `footer` the actions, `action` a button pinned to
  the end of the header row. `leading` / `trailing` sit beside the whole
  content column.
- `onTap` makes the whole card a button (focusable, with a focus ring and a
  press response); `selected: true` gives it the accent fill, for the open
  item of a list.
- Padding, radius, border and shadow come from `UnaCardTheme`. Change them
  through `style:` (merged over the theme's), never by wrapping the card in
  a `Padding` or a `ClipRRect`:

```dart
final theme = UnaTheme.of(context);
final detail = UnaCard(
  style: UnaCardTheme(
    borderRadius: theme.radii.xl3,
    padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.xl)),
  ),
  child: const Text('Senior product designer'),
);
```

- A list of cards is a `UnaColumn(gap: GapSize.lg, crossAxisAlignment:
  CrossAxisAlignment.stretch)`. Cards stretch to the column; give a card a
  width only in a grid or a rail.
- No built-in style blurs behind cards. `StyleTokens.fluid.copyWith(cardBlur:
  true)` or `UnaCardTheme(blur: ...)` opts in, at a backdrop filter per card
  per frame.

## Surface

```dart
UnaSurface(
  kind: UnaSurfaceKind.popover, // or UnaSurfaceKind.menu
  child: const Text('Anything that floats'),
)
```

Place it with `showUnaPopover` or a `UnaPopover` (see
[overlays.md](overlays.md)); `arrow:` takes a `UnaSurfaceArrow` for a pointer
towards the anchor.

## Glass

```dart
final theme = UnaTheme.of(context);
final nowPlaying = UnaGlass(
  level: UnaGlassLevel.strong, // UnaGlassLevel.regular shows more backdrop
  borderRadius: theme.radii.full,
  padding: EdgeInsets.symmetric(
    horizontal: theme.layoutTheme.gap(GapSize.md),
    vertical: theme.layoutTheme.gap(GapSize.xs),
  ),
  child: const Text('Now playing'),
);
```

- `UnaGlassLevel.strong` for a surface that carries text, `regular` for one
  that mostly shows what is behind it. `color` replaces the tint (a dark
  scrim keeps white labels readable over a photo in both brightnesses).
- **Each frosted `UnaGlass` is a backdrop filter**, a compositing layer
  repainted whenever what is behind it moves. A handful on screen is fine;
  one per row of a list is not. Inside scrolling content, or over a flat
  fill, pass `frosted: false`: the tint and hairline stay, the blur goes.
- Glass on a bar that is already glass (a pill among a `UnaAppBar`'s
  actions) is `frosted: false` too: the bar has blurred the page once.
- A label over a photograph is a plain scrim (`UnaGlass(frosted: false,
  color: ...)` or a gradient), not frosted glass: a blur samples the page
  around the photo as well and turns grey.

## Building your own

- **Shadows.** An outward shadow on a translucent surface must not show
  through it. Use `ShadowDecoration.box(shadows:, color:, borderRadius:,
  border:)`, which takes `BoxDecoration`'s arguments and paints the shadow
  outside the shape only. Never put an outer shadow in a
  `BoxDecoration.boxShadow` here: it washes the fill grey.
- **Blur.** `Backdrop(blur:, saturation:, borderRadius:, child:)` is the
  blur alone, with a tint of your own on top. It does nothing (and costs
  nothing) when `blur` is 0 and `saturation` is 1.
- **Fading glass.** A backdrop filter under an `Opacity` loses its backdrop
  on some renderers (on the web always). Do not wrap glass in `Opacity`,
  `FadeTransition` or `AnimatedOpacity`; the built-in overlays fade inside
  their filter (`BackdropSurface`).
- A brand-coloured glyph or label on a surface is `scheme.tint`, never
  `accentForeground` ([theming.md](theming.md#which-colour-to-use)).

See also: [card.md](../components/card.md),
[surface.md](../components/surface.md), [glass.md](../components/glass.md),
[building-blocks.md](building-blocks.md).
