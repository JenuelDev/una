# Liquid Glass

On iOS and macOS — natively and in a browser — una draws its navigation
chrome, floating surfaces and lens controls with Apple's Liquid Glass,
through the `liquid_glass_widgets` package. Everywhere else it draws its
own frosted glass. App code does not change: the same widgets switch
material.

## What app code does about it: nothing

Liquid Glass is a material, not a layout. The metrics of a phone screen are
the same frosted or liquid, and every component that switches decides for
itself at build time. So:

- **Do not branch on the platform.** No `Platform.isIOS`,
  `defaultTargetPlatform`, `kIsWeb` or `LiquidGlass.isActive` in a screen
  to pick a widget, a padding or a colour. Write the una widget and the
  theme decides. (The demo apps, which run on all of them, have none.)
- **Do not build glass yourself** for chrome: use `UnaAppBar`,
  `UnaBottomNavigationBar`, `UnaToolbar`, `UnaGlass`, `UnaSurface`,
  `showUnaSheet`, `showUnaDialog`. A hand-made `BackdropFilter` stays frosted on
  iOS and looks wrong beside the real glass.
- **Leave bar buttons without a variant** (`UnaIconButton(icon: ...)`), so a
  bar can put them on a glass capsule; see
  [app-structure.md](app-structure.md).
- **Let content scroll under the bars.** Use the `UnaScaffold` and a
  `UnaPageContainer`/`ListView`, which inset by the bars' heights; the glass
  only looks like glass with the page moving beneath it.
- **Never wrap glass in `Opacity`** or a `FadeTransition`; the shader
  does not survive an opacity layer any better than a blur.

To decide for the app or for one kind of component, set the theme:

```dart
// The whole app: always (preview it anywhere), never, or auto (default).
UnaThemeData(liquidGlass: const LiquidGlassTheme(mode: LiquidGlassMode.always));

// One component kind, over the theme's mode: a frosted app bar in a
// Liquid Glass app, Liquid Glass on a desktop's top bar.
UnaThemeData(
  appBarTheme: const UnaAppBarTheme(liquidGlass: LiquidGlassMode.never),
  sheetTheme: const UnaSheetTheme(liquidGlass: LiquidGlassMode.always),
);
```

Build those themes once, beside the app's other themes
([performance.md](performance.md)).

## Setup

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlass.initialize(); // loads the shaders before the first frame
  runApp(const MyApp());
}
```

Without `initialize()` the first glass surfaces come in a frame or two late.
If the shaders fail to load, una falls back to frosted glass for the
life of the app. Never call it in a widget test.

## The switch

```dart
UnaThemeData(
  liquidGlass: const LiquidGlassTheme(
    mode: LiquidGlassMode.auto, // auto (default) | always | never
    style: GlassStyle.ios27,    // or GlassStyle.ios26
    quality: null,              // GlassQuality.premium / standard / minimal
    adaptiveQuality: false,
    webScrollEdge: false,       // see "Platforms"
    light: GlassThemeSettings(blur: 8), // any of the package's settings; also dark:
  ),
)
```

- `auto` is Liquid Glass when `defaultTargetPlatform` is iOS or macOS —
  Flutter web reports the browser's platform, so Safari on an iPhone or a
  Mac counts.
- Every component that switches has a nullable `liquidGlass` on its component
  theme that wins over the theme's mode: `UnaAppBarTheme`,
  `UnaBottomNavigationBarTheme` (also `UnaToolbar`), `UnaNavigationRailTheme`,
  `UnaFloatingActionButtonTheme`, `UnaGlassTheme`, `UnaPopoverTheme` (popovers,
  menus, select lists, `UnaSurface`), `UnaCommandTheme`, `UnaDialogTheme`,
  `UnaSheetTheme`, `UnaToastTheme`, `UnaSwitchTheme`, `UnaSliderTheme`,
  `UnaTabsTheme` (`UnaSegmentedControl`).
- Under Increase Contrast (`MediaQuery.highContrastOf`) una draws
  frosted glass unless `respectSystemAccessibility: false` (which also
  stops the package honouring Reduce Motion).
- The glass is tinted from the scheme's `bar` colour
  (`tintFromColorScheme: false` keeps the package's neutral tint).

## What switches

| una | On Liquid Glass |
| --- | --- |
| `UnaAppBar` (phone and tablet) | A leading button and the actions sit on glass capsules (round buttons, no clip, so a badge hangs over the edge); a logo or title stands bare. No hairline. With a title the bar is frosted glass with a straight lower edge (`translucent: false`: the bar colour, opaque). With no title it is only the capsules, and the content under them is blurred more the nearer the top, a little past the bar, once the page scrolls: a blur only, with no wash of the page colour over it. A `UnaSliverAppBar.large` is bare until its title is in the toolbar. A desktop top bar stays una's own unless `UnaAppBarTheme(liquidGlass: LiquidGlassMode.always)`. |
| `UnaBottomNavigationBar` (floating, with a selection) | The package's `GlassTabBar.bottom`: a lens slides between tabs; `action` floats beside the tabs on its own capsule. |
| `UnaToolbar` and a docked bottom bar | No slab: the page under them blurred from the bottom up, with no wash of the page colour, the controls standing on it (without shader filters, solid with a hairline). A floating `UnaToolbar` is a glass capsule. |
| `UnaNavigationScaffold`'s rail | Glass material, una layout. |
| `UnaGlass` (frosted, no custom `color`) | Glass material. Scrims and `frosted: false` stay. |
| `UnaDropdownMenu`, a root `UnaContextMenu` (phone and tablet) | Morphs out of its trigger on a spring (the package's `GlassPopover`), driven by its `UnaPopoverController`. Desktop, right-click, long-press and submenus stay una popovers. |
| `UnaPopover`, menus, `UnaSelect` list, `UnaSurface`, `UnaCommand` in a dialog, `UnaDialog`, `UnaSheet`, toasts | Glass material, una layout and behaviour; the entrance fade drives the glass's visibility. A popover with an arrow stays frosted. |
| `UnaSwitch`, `UnaSlider`, `UnaSegmentedControl` | The package's `GlassSwitch`, `GlassSlider`, `GlassSegmentedControl` (lens under the finger). A slider with a value bubble always shown or division marks, and a segmented control with no selection or with a non-`Text` label and no `semanticLabel`, stay una's. |
| `UnaTooltip`, cards, list tiles, fields, content buttons | Unchanged. |

## Sizes

`StyleTokens.fluidMobile` uses Liquid Glass's metrics (app bar 44, tab bar
64, switch 58 × 26, slider thumb 28, popover and dialog radius 24), so a
phone layout is the same frosted or liquid. Desktop (macOS included) keeps
una's sizes.

## Platforms

The full material needs Impeller's shader filters (iOS, macOS, Android).
On the web and Skia the package draws its `standard` tier by itself (blur,
rim, highlights, no refraction), and una adjusts:

- A top bar that would be Liquid Glass is solid: una's own bar, its colour
  opaque, with its hairline and no capsules.
  `LiquidGlassTheme(webScrollEdge: true)`, or `LiquidGlassMode.always`
  from the bar or the app, keeps the glass; the soft edge of a bar with no
  title then costs a snapshot of the page under the bar every frame.
- The presets' invisible 0.6 blur is dropped, so it costs no backdrop pass.
- Overlays are made legible: a stronger blur, a whitened body and una's
  hairline edge (the package's `frost`, which iOS uses for that, is
  Impeller-only).

`LiquidGlass.initialize()` also keeps the package's progress messages out
of the console. Tests run as Android, so `auto` is frosted; set
`debugDefaultTargetPlatformOverride = TargetPlatform.iOS` (and reset it) to
exercise the Liquid Glass path.
