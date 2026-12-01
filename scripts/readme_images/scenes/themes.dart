import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../harness.dart';
import 'common.dart';

/// The size of the themes image.
const themesSize = Size(1440, 860);

/// One panel of [ThemesScene]: a style on a colour scheme.
typedef _Look = ({
  String style,
  String scheme,
  StyleTokens tokens,
  UnaColorScheme colors,
  Brightness brightness,
});

const _looks = <_Look>[
  (
    style: 'fluid',
    scheme: 'Slate',
    tokens: StyleTokens.fluid,
    colors: SlateColorScheme.light(),
    brightness: Brightness.light,
  ),
  (
    style: 'crisp',
    scheme: 'Iris',
    tokens: StyleTokens.crisp,
    colors: IrisColorScheme.light(),
    brightness: Brightness.light,
  ),
  (
    style: 'pebble',
    scheme: 'Forest',
    tokens: StyleTokens.pebble,
    colors: ForestColorScheme.light(),
    brightness: Brightness.light,
  ),
  (
    style: 'sharp',
    scheme: 'Ember',
    tokens: StyleTokens.sharp,
    colors: EmberColorScheme.light(),
    brightness: Brightness.light,
  ),
  (
    style: 'fluid',
    scheme: 'Rose',
    tokens: StyleTokens.fluid,
    colors: RoseColorScheme.dark(),
    brightness: Brightness.dark,
  ),
  (
    style: 'crisp',
    scheme: 'Ocean',
    tokens: StyleTokens.crisp,
    colors: OceanColorScheme.dark(),
    brightness: Brightness.dark,
  ),
  (
    style: 'pebble',
    scheme: 'Graphite',
    tokens: StyleTokens.pebble,
    colors: GraphiteColorScheme.dark(),
    brightness: Brightness.dark,
  ),
  (
    style: 'sharp',
    scheme: 'Iris',
    tokens: StyleTokens.sharp,
    colors: IrisColorScheme.dark(),
    brightness: Brightness.dark,
  ),
];

/// The same small screen eight times: the four styles across, light above
/// and dark below, each on another of the colour schemes.
class ThemesScene extends StatelessWidget {
  /// Creates the image.
  const ThemesScene({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(List<_Look> looks) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, look) in looks.indexed) ...[
            if (i > 0) const SizedBox(width: 20),
            Expanded(child: _LookPanel(look)),
          ],
        ],
      ),
    );
    return ColoredBox(
      color: const Color(0xFFE9ECF2),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            row(_looks.sublist(0, 4)),
            const SizedBox(height: 20),
            row(_looks.sublist(4)),
          ],
        ),
      ),
    );
  }
}

class _LookPanel extends StatelessWidget {
  const _LookPanel(this.look);

  final _Look look;

  @override
  Widget build(BuildContext context) {
    final theme = imageTheme(
      style: look.tokens,
      colorScheme: look.colors,
      brightness: look.brightness,
    );
    final scheme = theme.colorScheme;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      child: Panel(
        theme: theme,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    look.style,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: scheme.foreground,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${look.scheme} · ${look.brightness.name}',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 13,
                      color: scheme.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: _Sample(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card that shows off a look: tabs, a field, a switch, a slider, chips
/// and buttons.
class _Sample extends StatelessWidget {
  const _Sample();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              UnaAvatar(
                '',
                size: const Size.square(36),
                backgroundColor: theme.colorScheme.accent,
                fallback: Text(
                  people[0].initials,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Gap.md(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      people[0].name,
                      style: theme.textTheme.small.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(people[0].role, style: theme.textTheme.caption),
                  ],
                ),
              ),
              const UnaBadge(child: Text('Pro')),
            ],
          ),
          const Gap.md(),
          UnaTabs<String>(
            value: 'profile',
            onChanged: (_) {},
            expandTabs: true,
            tabs: const [
              UnaTab(value: 'profile', child: Text('Profile')),
              UnaTab(value: 'billing', child: Text('Billing')),
            ],
          ),
          const Gap.md(),
          const UnaTextField(
            initialValue: 'Maya',
            leading: PhosphorIcon(PhosphorIconsRegular.user),
          ),
          const Gap.md(),
          UnaSwitch(
            value: true,
            onChanged: (_) {},
            controlAffinity: ControlAffinity.trailing,
            label: const Text('Show online status'),
          ),
          const Gap.md(),
          const UnaSlider(initialValue: 56, max: 100),
          const Gap.md(),
          Row(
            children: [
              Expanded(
                child: UnaButton.outline(
                  onPressed: () {},
                  child: const Text('Cancel'),
                ),
              ),
              const Gap.sm(),
              Expanded(
                child: UnaButton(onPressed: () {}, child: const Text('Save')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
