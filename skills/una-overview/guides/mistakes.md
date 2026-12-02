# Common mistakes

Each of these compiles, runs and looks nearly right. Check a screen
against the list before calling it done.

## Imports and names

| Wrong | Right |
| --- | --- |
| `import 'package:flutter/material.dart';` in a una app | `package:flutter/widgets.dart` + `package:una/una.dart`. Material widgets only through `package:una/material.dart` and `UnaMaterial` ([theming.md](theming.md)). |
| `MaterialApp`, `Scaffold` from Material, `Icons.home` | `UnaApp`, una's `UnaScaffold`, `PhosphorIcon(PhosphorIconsRegular.house)` |
| `StyleTokens.una`, `.nova`, `.maia`, `.lyra`, `unaMobile` | `StyleTokens.fluid`, `.crisp`, `.pebble`, `.sharp`, `fluidMobile` |
| `TealColorScheme`, `ZincColorScheme`, `NeutralColorScheme`, `StoneColorScheme`, `BlueColorScheme` | `SlateColorScheme` (default), `OceanColorScheme`, `GraphiteColorScheme`, `ForestColorScheme`, `IrisColorScheme`, `EmberColorScheme`, `RoseColorScheme` |
| `scheme.applyAccentScheme(AccentScheme.violetLight)` | `scheme.applyAccent(const Color(0xFF7C3AED))` |
| `Button`, `Card`, `ThemeData`, `Theme.of(context)`, `showSheet` (una's names without the prefix) | `UnaButton`, `UnaCard`, `UnaThemeData`, `UnaTheme.of(context)`, `showUnaSheet`: every component, its theme and its show function carry `Una`; `Gap`, `Pressable`, `StyleTokens` and the other utilities do not |
| `Shad*`, `LucideIcons`, `UnaButton.raw`, `UnaButtonSize.icon`, `TooltipController`, `effects:` | none of these exist ([SKILL.md](../SKILL.md)) |
| `Row`/`Column`/`Form`/`Table` where una's is meant | `UnaRow`, `UnaColumn`, `UnaForm`, `UnaTable` (plain `Row` and `Column` are fine when you want Flutter's) |

## Spacing and size

| Wrong | Right |
| --- | --- |
| `SizedBox(height: 16)` between two cards | `UnaColumn(gap: GapSize.lg)` or `const Gap.lg()` |
| `Padding(padding: EdgeInsets.all(24), child: page)` | `UnaPageContainer(child: page)`: margins per form factor, maximum width, safe area |
| `EdgeInsets.only(top: 64)` to clear the app bar | nothing: the `UnaScaffold` puts the bars' heights in the body's `MediaQuery` padding, which `UnaPageContainer` and `ListView` add |
| `Padding` inside a `UnaCard` | the card already pads; change it with `UnaCard(style: UnaCardTheme(padding: ...))` |
| `if (MediaQuery.sizeOf(context).width < 600) ... height: 44` | leave the height to the widget; branch with `FormFactorBuilder` only to rearrange |
| `Text(..., style: TextStyle(fontSize: 18))` | a role: `theme.textTheme.large` |
| `PhosphorIcon(..., size: 16)` inside a `UnaButton` | no `size`: the button hands it down |
| `BorderRadius.circular(12)` | `theme.radii.lg` |
| `UnaDivider()` between sections of a card | `const UnaDivider(margin: EdgeInsets.zero)` |
| `theme.gap(GapSize.md)` | `theme.layoutTheme.gap(GapSize.md)` (UnaThemeData has no `gap`) |

## Colour and type

| Wrong | Right |
| --- | --- |
| `Color(0xFF2563EB)` in a screen | a scheme token; your own colours in the scheme's `custom` map (`scheme.copyWith(custom: {...})`) |
| `scheme.primary` for a link, a selected icon, a progress fill | `scheme.tint`: `primary` is a fill under `primaryForeground` text and may not read as ink |
| `scheme.accentForeground` for brand-coloured text on a card | `scheme.tint`; `accentForeground` is the ink on an `accent` wash |
| `Colors.grey`, `foreground.withValues(alpha: .6)` for secondary text | `textTheme.muted` / `caption`, or `scheme.mutedForeground`; `foregroundSubtle` for one step louder |
| `TextStyle(fontWeight: FontWeight.w600)` on its own | `theme.textTheme.p.copyWith(fontWeight: FontWeight.w600)`: a per-weight font only resolves the face from a theme style |
| `muted.withValues(alpha: .5)` for "half of muted" | `muted.withValues(alpha: muted.a * .5)`: `withValues(alpha:)` replaces the alpha |
| Changing only the light scheme | change both palettes, or dark mode keeps the stock colours |

## Bars and structure

| Wrong | Right |
| --- | --- |
| `UnaIconButton.ghost(...)` in a `UnaAppBar`'s actions | `UnaIconButton(...)`: the bar picks ghost, an outline disc over a picture, or plain on a Liquid Glass capsule |
| A hand-built back button in `leading` | nothing: the bar implies back, close or menu |
| A `UnaScaffold` inside each destination of a `UnaNavigationScaffold` | page content only; full-screen views are pushed routes with their own `UnaScaffold` |
| `MaterialPageRoute`, `PageRouteBuilder` | `UnaPageRoute` (back gestures, the theme's motion) |
| Two layouts for list and detail, switched by width | `UnaListDetailLayout` |
| A `Row` of `UnaIconButton`s as a bottom bar | `UnaBottomNavigationBar` (destinations) or `UnaToolbar` (actions) |
| A `Container` with a colour, a radius and a `boxShadow` as a panel | `UnaCard`, `UnaSurface` or `UnaGlass` ([surfaces.md](surfaces.md)) |
| `if (Platform.isIOS)` to pick glass, padding or a widget | nothing: the theme and the components decide ([liquid-glass.md](liquid-glass.md)) |

## Glass, motion and performance

| Wrong | Right |
| --- | --- |
| `Opacity`, `FadeTransition`, `AnimatedOpacity` around `UnaGlass`, a bar or a surface | let the overlay fade itself; for your own content use `Entrance` |
| A frosted `UnaGlass` per list row or card | `UnaGlass(frosted: false)` inside scrolling content |
| A `BackdropFilter` for a label on a photo | a plain scrim: `UnaGlass(frosted: false, color: ...)` or a gradient |
| `BoxDecoration(boxShadow: ...)` on a translucent surface | `ShadowDecoration.box(...)` |
| `AnimatedContainer` to fade a fill between states | `AnimatedFill` |
| `duration: const Duration(milliseconds: 300)` in an animation of your own | `Motion.of(context).normal` / `.snappy` / `.smooth` |
| `UnaTheme.of(context).motion` | `Motion.of(context)` (honours reduced motion) |
| `UnaThemeData(...)` or `theme.copyWith(...)` in a `build` | build themes once; a subtree's re-themed copy is cached per ambient theme (an `Expando<UnaThemeData>`) |
| `CurvedAnimation(parent: controller, ...)` in `build` | `controller.drive(CurveTween(curve: ...))` |
| `GoogleFonts.getFont(name)`, `GoogleFonts.asMap()` | `UnaTextTheme.fromGoogleFont(GoogleFonts.geist)` |
| `SingleChildScrollView` + `Column` for a feed | `ListView.builder` / slivers |
| `HapticFeedback.selectionClick()` | `Haptics.selection(context)` |

## The keyboard

A widget test has no keyboard, so none of these fail one that does not
ask ([keyboard.md](keyboard.md) has the test that does).

| Wrong | Right |
| --- | --- |
| A screen with text fields whose body does not scroll (`UnaPageContainer(child: UnaColumn(...))`, a bare `Column`) | `UnaPageContainer(scrollable: true, ...)` or a `ListView`: the field has to have somewhere to go |
| `Column(children: [Expanded(child: list), composer])` as a scaffold's body | `UnaScaffold(footer: composer, body: list)` |
| `Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom))` under a `UnaScaffold`, in a sheet or a dialog | nothing: they end at the keyboard already, and the inset reads 0 inside |
| `resizeToAvoidBottomInset: false` to stop an overflow | keep it on; make the body scroll |
| A focus listener calling `Scrollable.ensureVisible`, a `Future.delayed` waiting for the keyboard | nothing: a focused field brings itself into view, also when the keyboard comes up later |
| `Text('Email')`, a bare `UnaTextField` and an error `Text` in a `Column` | `UnaTextFormField(label:, description:)` with a validator, or an `InputDecorator`: revealed as one field |
| A page or overlay with a field and no `UnaScaffold`, sheet or dialog around it | `KeyboardAvoider(child: scrollingPage)` |

## Behaviour

| Wrong | Right |
| --- | --- |
| `value:` and `initialValue:` both on a control | one: `value` + `onChanged` (controlled) or `initialValue` |
| `onPressed: null` to show a button "inactive" while busy | `loading: true` keeps it focusable and announced; `null` disables it |
| `onPressed: () {}` on a button with nowhere to go | give it a real response: a sheet, a dialog, a toast |
| An icon-only button without `semanticLabel` | always label it |
| `CallbackShortcuts` for Escape | `DismissShortcut(isActive:, onDismiss:)` |
| `ModalRoute.of(context)!.isCurrent` in a key handler | `isShownOnTop(context)` |

See also: [recipes.md](recipes.md), [keyboard.md](keyboard.md),
[performance.md](performance.md).
