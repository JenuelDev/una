# Layout and spacing

Space between things comes from the theme: a scale of five named gaps that
follows the form factor, and a spacing step for everything measured in
units.

## Name the relationship, not the pixel count

A layout rarely means "16 pixels". It means "these are two cards" or "this
label belongs to that icon". `GapSize` names those relationships, and the
theme decides what each one measures:

| `GapSize` | Between | Desktop | Phone |
| --- | --- | --- | --- |
| `xs` | an icon and its label | 4 | 4 |
| `sm` | related controls | 8 | 8 |
| `md` | the rows of a group | 12 | 12 |
| `lg` | cards and sections | 16 | 12 |
| `xl` | the columns of a page | 24 | 16 |

The same line of code yields 16 in a desktop window and 12 on a phone, and
nothing in the layout checks which it is in (see
[form-factors.md](form-factors.md)). Prefer a named gap to
`SizedBox(height: 16)` anywhere the space is between components.

## Using the scale

`UnaRow` and `UnaColumn` take a `gap` and put it between every child;
otherwise they take what `Row` and `Column` take, and `gap` wins over
`spacing`. In a plain `Row` or `Column`, where only some children need
space, use a `Gap`: `Gap.xs()` to `Gap.xl()`, or `Gap.size(size)` for a
step held in a variable. A `Gap` sizes itself along its flex's axis.

```dart
const cards = UnaColumn(
  gap: GapSize.lg, // 16 on a desktop, 12 on a phone
  children: [
    UnaCard(title: Text('Profile')),
    UnaCard(title: Text('Activity')),
  ],
);

const place = Row(
  children: [
    PhosphorIcon(PhosphorIconsRegular.mapPin),
    Gap.xs(),
    Text('Copenhagen'),
    Gap.md(),
    Text('Hybrid'),
  ],
);
```

A card laid out entirely with named gaps: `lg` between its sections, `sm`
between related controls, `xs` between an icon and its label.

```dart
UnaCard(
  child: UnaColumn(
    gap: GapSize.lg,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Senior product designer', style: theme.textTheme.large),
          const Gap.xs(), // one odd gap in a plain Column
          UnaRow(
            gap: GapSize.xs,
            children: [
              PhosphorIcon(
                PhosphorIconsRegular.mapPin,
                color: theme.colorScheme.mutedForeground,
              ),
              Text('Copenhagen', style: theme.textTheme.muted),
            ],
          ),
        ],
      ),
      const UnaDivider(margin: EdgeInsets.zero),
      UnaRow(
        gap: GapSize.sm,
        children: [
          Expanded(
            child: UnaButton(onPressed: () {}, child: const Text('Apply')),
          ),
          UnaButton.outline(onPressed: () {}, child: const Text('Save')),
        ],
      ),
    ],
  ),
)
```

## The layout theme

The scale lives on `UnaThemeData.layoutTheme`, a `LayoutTheme`, with the page
margins (`pagePadding`) and the page width (`pageMaxWidth`). The style
fills it in for the current form factor. Read it for a value the layout
widgets do not cover, and override it like any other component theme:

```dart
// Reading: padding that matches the gap between cards.
final layout = UnaTheme.of(context).layoutTheme;
final inset = EdgeInsets.all(layout.gap(GapSize.lg));

// Overriding: a roomier app.
final roomy = UnaThemeData(
  layoutTheme: const LayoutTheme(
    gapLg: 20,
    gapXl: 32,
    pageMaxWidth: 1120,
  ),
);
```

`layoutTheme.gap(GapSize.x)` keeps a padding, a `Wrap`'s `spacing` or a
`Row`'s `spacing` on the scale: `EdgeInsets.only(top:
layout.gap(GapSize.xs))`, `Wrap(spacing: layout.gap(GapSize.sm), ...)`.
`UnaThemeData` itself has no `gap` method; an app that reaches for it often
adds a one-line extension on `UnaThemeData`
(`double gap(GapSize s) => layoutTheme.gap(s);`).

An override on `UnaThemeData.layoutTheme` applies to both form factors. To
change the scale for one only, set the style's tokens instead: `gapLg` and
`gapXl` on `StyleTokens`, and on its `mobile` counterpart.

## Page margins

`UnaPageContainer` is the gap scale's counterpart for a whole page: it applies
`layoutTheme.pagePadding` (24 on a desktop, 16 on a phone), caps the page,
margins included, at `pageMaxWidth` (1280) and centres it. A `UnaAppBar` caps
its content to match, so the bar and the page line up. The safe area,
which inside a `UnaScaffold` includes the bars, is added to the padding.

```dart
const jobs = UnaScaffold(
  appBar: UnaAppBar(title: Text('Jobs')),
  body: UnaPageContainer(
    scrollable: true,
    child: UnaColumn(
      gap: GapSize.lg,
      children: [
        UnaCard(title: Text('Recommended')),
        UnaCard(title: Text('Saved')),
      ],
    ),
  ),
);
```

A page of a few cards scrolls with `scrollable: true`, and the page is a
layer of its own, so scrolling repaints nothing. A long feed is a lazy
list instead (a `ListView.builder` or slivers) with the same margins.

- `UnaPageContainer(maxWidth: ...)` centres a page narrower than the app bar
  (a profile, a form); `UnaPageContainer(padding: ...)` replaces the page
  margins, and the safe area is still added.
- **A strip that runs to the screen edge** (a filter bar of chips that
  scrolls sideways on a phone, a row of stories) cannot live inside the
  side margins. Give the page only its vertical margins and let every
  other child take the side margins itself:

```dart
Widget build(BuildContext context) {
  final theme = UnaTheme.of(context);
  final margin = (theme.layoutTheme.pagePadding ?? EdgeInsets.zero)
      .resolve(Directionality.of(context));
  Widget inset(Widget child) => Padding(
    padding: EdgeInsets.only(left: margin.left, right: margin.right),
    child: child,
  );
  return UnaPageContainer(
    scrollable: true,
    padding: EdgeInsets.only(top: margin.top, bottom: margin.bottom),
    child: UnaColumn(
      gap: GapSize.lg,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        inset(Text('Jobs', style: theme.textTheme.h1)),
        UnaChipGroup<String>(
          value: _filter,
          onChanged: (value) => setState(() => _filter = value!),
          allowDeselection: false,
          wrap: false, // one row that scrolls, fading at its edges
          padding: EdgeInsets.symmetric(horizontal: margin.left),
          items: const [
            UnaChipGroupItem(value: 'all', label: Text('All')),
            UnaChipGroupItem(value: 'remote', label: Text('Remote')),
            UnaChipGroupItem(value: 'hybrid', label: Text('Hybrid')),
          ],
        ),
        inset(const UnaCard(title: Text('Results'))),
      ],
    ),
  );
}
```

## Columns that fit the window

On a desktop, decide how many columns fit from the width the page actually
has, not from the form factor, so a window between 800 and 1200 wide
degrades column by column. Read it with a `LayoutBuilder` inside the
`UnaPageContainer`, put `GapSize.xl` between the columns and `GapSize.lg`
between the cards in each:

```dart
UnaPageContainer(
  scrollable: true,
  child: LayoutBuilder(
    builder: (context, constraints) {
      final columnGap = UnaTheme.of(context).layoutTheme.gap(GapSize.xl);
      const railWidth = 320.0;
      final main = UnaColumn(
        gap: GapSize.lg,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: posts,
      );
      if (constraints.maxWidth < 560 + columnGap + railWidth) {
        return main; // the side column drops away (or moves under the feed)
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: columnGap,
        children: [
          Expanded(child: main),
          SizedBox(
            width: railWidth,
            child: UnaColumn(
              gap: GapSize.lg,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: sideCards,
            ),
          ),
        ],
      );
    },
  ),
)
```

A column's *width* is a design value (a 320-point side column) and can be
a constant; the space between things never is. Key columns that come and
go (`ValueKey`), so the one that stays keeps its state. The phone layout
of the same screen is usually a different widget under
`FormFactorBuilder` ([form-factors.md](form-factors.md)).

## Inside a card

A `UnaCard` already pads its content with `theme.cardTheme.padding`, styles
its title and description and spaces them; do not pad inside it again. Lay
the content out with the same gap scale:

- `GapSize.md` between the blocks of a card (header, body, media,
  actions), `GapSize.xs` between a title and its muted line, `GapSize.sm`
  between buttons.
- A `UnaDivider` between sections of a card passes `margin: EdgeInsets.zero`:
  the shadcn-derived styles (`crisp`, `pebble`, `sharp`) give a divider a
  16-point margin of its own.
- Change a card's padding or radius through its `style`, never by
  wrapping it: `UnaCard(style: UnaCardTheme(padding: EdgeInsets.all(
  theme.layoutTheme.gap(GapSize.xl))), child: ...)`.
- A panel laid out like a card without being one takes
  `theme.cardTheme.padding` as its padding, so it lines up.
- Full-width children of a card or a form: `UnaColumn` with
  `crossAxisAlignment: CrossAxisAlignment.stretch`, a `UnaDivider` between
  groups, the primary action above an outline cancel.

## Spacing steps

The second scale is numeric. `UnaThemeData.spacing` is one step, 4 logical
pixels by default, and `spacing: 3`, `Gap(2)` and `UnaPadding.all(4)` are
multiples of it; `theme.spacing(6)` reads a measure in pixels. Steps do
not follow the form factor. They rescale together when the step changes
(`UnaThemeData(spacing: const Spacing(step: 5))`), and the named gaps scale
with them. Use steps for the inside of a component, where a design gives a
specific measure, and the named gaps for the space between components.
`Gap.raw(10)` is in pixels and bypasses both scales, for a value that is
deliberately off them.

```dart
UnaColumn(
  spacing: 3, // 12 at the default step
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const UnaTextField(placeholder: Text('Email')),
    const UnaTextField(placeholder: Text('Password')),
    UnaButton(onPressed: () {}, child: const Text('Sign in')),
  ],
)

Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    Text('Account', style: theme.textTheme.h4),
    const Gap(1), // one step
    Text('Manage your profile.', style: theme.textTheme.muted),
  ],
)
```

## Padding

`UnaPadding` takes steps, not pixels. It has no plain constructor, only
`.all`, `.symmetric`, `.only` and `.directional`:
`UnaPadding.symmetric(horizontal: 6, vertical: 4, child: ...)` is 24 by 16
at the default step.

See also: [page-container.md](../components/page-container.md).
