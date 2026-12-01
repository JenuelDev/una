import 'package:example/docs/docs.dart';

final themingDoc = ComponentDoc(
  slug: 'theming',
  title: 'Theming',
  description:
      'One `UnaThemeData` drives every component through its colour scheme, '
      'radius, typography, and per-component overrides.',
  body: (context) => const DocProse(
    children: [
      DocSection(
        title: 'Reading the theme',
        children: [
          DocParagraph(
            'Every component resolves its appearance from the nearest '
            '`UnaTheme`. Your own widgets read it the same way.',
          ),
          CodeBlock(
            code: '''
final theme = UnaTheme.of(context);

theme.colorScheme.primary;   // the palette
theme.textTheme.p;           // the type scale
theme.radius;                // the base corner radius
theme.style;                 // the active style preset
theme.formFactor;            // desktop or mobile''',
          ),
        ],
      ),
      DocSection(
        title: 'Colour schemes',
        children: [
          DocParagraph(
            'Seven schemes ship, each a light and a dark palette. They are '
            'Slate (the default, a quiet slate blue), Ocean (a standard '
            'blue), Graphite (monochrome), Forest, Iris, Ember and Rose. '
            'Each supplies the whole palette — page, surfaces, text, lines, '
            'the primary and its tint, status colours and the chart '
            'colours — and all seven are made from one ladder of '
            'lightness, so none is louder than another.',
          ),
          CodeBlock(
            code: '''
UnaApp(
  theme: UnaThemeData(
    colorScheme: const IrisColorScheme.light(),
  ),
  darkTheme: UnaThemeData(
    brightness: Brightness.dark,
    colorScheme: const IrisColorScheme.dark(),
  ),
)''',
          ),
          DocParagraph(
            'To let users pick one at runtime, `ColorSchemes` lists them '
            'with their names and both palettes.',
          ),
          CodeBlock(
            code: '''
for (final scheme in ColorSchemes.values) {
  scheme.label;              // 'Slate', 'Ocean', …
  scheme.of(Brightness.dark); // its dark palette
}
UnaColorScheme.fromName('forest', brightness: Brightness.dark);''',
          ),
        ],
      ),
      DocSection(
        title: 'Chart colours',
        children: [
          DocParagraph(
            'Charts draw their series in the scheme\'s `chart1`…`chart5`, '
            'which every built-in scheme sets to `UnaChartPalette.green`. That '
            'is five shades of one green, a darker one first on a light '
            'page and a lighter one on a dark page. '
            '`UnaThemeData(chartPalette:)` swaps in another. The presets are '
            'shadcn/ui\'s chart themes — `UnaChartPalette.multicolor`, '
            '`slate`, and one per colour from `red` around to `rose` — and '
            'a palette of your own is any colours, light and dark.',
          ),
          CodeBlock(
            code: '''
UnaThemeData(chartPalette: UnaChartPalette.blue)

UnaThemeData(
  chartPalette: const UnaChartPalette(
    light: [Color(0xFF0F766E), Color(0xFFF59E0B), Color(0xFF6366F1)],
    dark: [Color(0xFF2DD4BF), Color(0xFFFBBF24), Color(0xFF818CF8)],
  ),
)''',
          ),
          DocParagraph(
            'For one chart, or a chart with more series than five, '
            '`UnaChartTheme(palette:)` sets the colours of the charts below it.',
          ),
        ],
      ),
      DocSection(
        title: 'Accent from one colour',
        children: [
          DocParagraph(
            '`applyAccent` recolours the primary, the focus ring and the '
            'selection of a scheme from a single colour, with a readable '
            'foreground derived for it. It also moves the `tint` '
            '(selected icons, links, progress fills), `tintForeground` '
            'and `accentBorder` when the colour has a contrast of at '
            'least 4.5:1 against both `background` and `card`; a colour '
            'too faint for that leaves them alone, so set `tint` yourself '
            'with `copyWith`.',
          ),
          CodeBlock(
            code: '''
UnaThemeData(
  colorScheme: const GraphiteColorScheme.light()
      .applyAccent(const Color(0xFF6D28D9)),
)''',
          ),
        ],
      ),
      DocSection(
        title: 'Customising a scheme',
        children: [
          DocParagraph(
            'A scheme is a value. Change any colour with `copyWith` (or '
            'where you construct it), and carry your own colours in the '
            '`custom` map so they lerp and switch with the rest of the '
            'theme. The theme editor exports exactly this.',
          ),
          CodeBlock(
            code: '''
UnaThemeData(
  colorScheme: const OceanColorScheme.light(
    primary: Color(0xFF16A34A),
    custom: {
      'highlight': Color(0xFFFACC15),
    },
  ),
)

// Read it back anywhere:
UnaTheme.of(context).colorScheme.custom['highlight'];''',
          ),
          DocParagraph(
            'An extension keeps custom colours as convenient as the '
            'built-in ones.',
          ),
          CodeBlock(
            code: '''
extension AppColors on UnaColorScheme {
  Color get highlight => custom['highlight']!;
}''',
          ),
        ],
      ),
      DocSection(
        title: 'Component themes',
        children: [
          DocParagraph(
            'Every component has a theme slot on `UnaThemeData`, such as '
            '`primaryButtonTheme`, `cardTheme` and `textFieldTheme`. '
            'Values you pass are merged over what the style derives, so an '
            'override touches exactly the property you name.',
          ),
          CodeBlock(
            code: '''
UnaThemeData(
  primaryButtonTheme: const UnaButtonTheme(
    backgroundColor: Color(0xFF16A34A),
  ),
)''',
          ),
        ],
      ),
      DocSection(
        title: 'Radius',
        children: [
          DocParagraph(
            'The theme carries one base radius, the `md` step of the '
            'scale. Everything else derives from it through the style. In '
            'the default style the base is 10 and the scale runs sm 6, '
            'md 10, lg 12, xl 16, 2xl 18, 3xl 20, 4xl 24. Each component '
            'picks the step its style prescribes, so one setting keeps '
            'cards, dialogs and menu rows in proportion.',
          ),
          CodeBlock(
            code: '''
UnaThemeData(
  radius: const BorderRadius.all(Radius.circular(14)),
)''',
          ),
        ],
      ),
      DocSection(
        title: 'Menu appearance',
        children: [
          DocParagraph(
            'How menus look is a theme setting. `menuColorScheme` '
            'renders menu surfaces on another '
            'palette (pass the dark counterpart for the "Inverted" look) '
            'and `menuAccent` picks how strongly rows highlight. Whether '
            'menus are glass is the style\'s choice — they are in '
            '`fluid`, whose `popoverOpacity` is below 1, and solid in '
            '`crisp`, `pebble` and `sharp` — unless `menuTranslucent` says '
            'otherwise. `true` gives any style the blurred 70% finish, and '
            '`false` keeps menus solid.',
          ),
          CodeBlock(
            code: '''
UnaThemeData(
  menuColorScheme: const OceanColorScheme.dark(),
  menuTranslucent: true,
  menuAccent: UnaMenuAccent.bold,
)''',
          ),
        ],
      ),
      DocSection(
        title: 'Focus rings',
        children: [
          DocParagraph(
            'Focus is shown as an outward ring. Set '
            '`disableSecondaryBorder: true` to switch to the alternative '
            'treatment, a 2px border inside the control, which keeps '
            'focus visible where an outward ring would be clipped.',
          ),
        ],
      ),
    ],
  ),
);
