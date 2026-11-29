import 'package:example/docs/docs.dart';

final introductionDoc = ComponentDoc(
  slug: 'introduction',
  title: 'Introduction',
  description:
      'A design system for Flutter: more than sixty components, four '
      'styles and one theme, laid out for desktop and phone alike.',
  body: (context) => const DocProse(
    children: [
      DocParagraph(
        'Una kit is a Flutter implementation of a complete design system. '
        'It began as a port of shadcn/ui and keeps its component set and '
        'three of its styles, measured from the reference CSS. On top of '
        'that it has its own default look, soft blue glass, and the pieces '
        'an app needs beyond a web component kit: app and navigation bars, '
        'a scaffold, list rows, chat bubbles, and a theme that knows '
        'whether it is on a phone.',
      ),
      DocParagraph(
        'It builds on the Flutter widgets layer, with no Material '
        'dependency (Cupertino comes in only through the Liquid Glass '
        'adapter), and every visual decision comes from the theme. Swap '
        'the colour scheme, the corner radius or the whole style, and '
        'every component follows.',
      ),
      DocSection(
        title: "What's in the box",
        children: [
          DocBullets(
            items: [
              'Components: buttons, forms, menus, dialogs and sheets, '
                  'the command palette, data table, calendar and '
                  'sidebar, plus app structure (`Scaffold`, `AppBar`, '
                  '`NavigationBar`) and content pieces (`ListTile`, '
                  '`Chip`, `ChatBubble`, `Timeline`).',
              'Four styles (`fluid`, the default, and `crisp`, `pebble`, '
                  '`sharp`) as complete presets: geometry, typography, '
                  'shadows and translucency, switchable with one '
                  'setting.',
              'Two form factors per style: the same widgets come out '
                  'with 36-point buttons in a desktop window and '
                  '44-point ones on a phone.',
              'Seven colour schemes (Slate, the default, Ocean, Graphite, '
                  'Forest, Iris, Ember and Rose), each in light and dark '
                  'and every colour changeable; chart palettes in shades '
                  'of any colour; and three menu finishes: inverted, '
                  'translucent and bold accent.',
              'The Phosphor icon set in six weights, bundled, and one '
                  'motion vocabulary: springs, entrances and moving '
                  'indicators.',
            ],
          ),
        ],
      ),
      DocSection(
        title: 'About these docs',
        children: [
          DocParagraph(
            'Every example on these pages is a real widget. The code under '
            'the Code tab is the exact file the preview runs, so the two '
            'cannot drift apart.',
          ),
          DocParagraph(
            'This app is built with Una kit. Open the theme editor with the '
            'paintbrush button in the top bar and change the style, palette '
            'or radius: every page restyles.',
          ),
          DocParagraph(
            'These docs are at `https://docs.serverpod.dev/una/` and the '
            'package source is at `https://github.com/serverpod/una`.',
          ),
        ],
      ),
      DocSection(
        title: 'Demo apps',
        children: [
          DocParagraph(
            'Five whole apps show Una kit in use. Each runs at '
            '`https://docs.serverpod.dev/<name>/`, with its source at '
            '`https://github.com/serverpod/<name>`:',
          ),
          DocBullets(
            items: [
              'Una Social (`una_social`): a feed, stories, groups and a '
                  'messenger.',
              'Una Cowork (`una_cowork`): team boards with cards you drag.',
              'Una Banking (`una_banking`): accounts, cards, payments and '
                  'savings.',
              'Una Dating (`una_dating`): profiles to swipe, matches and '
                  'chat.',
              'Una Scaffolding (`una_scaffolding`): every way to frame a '
                  'screen, with live toggles.',
            ],
          ),
        ],
      ),
    ],
  ),
);
