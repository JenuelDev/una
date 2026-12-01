# List Section

A group of rows under one heading, such as the grouped list of a settings page, the sections of a form or a menu of destinations.

## Settings

Rows on a card with a header above and a footer below. A hairline separates two rows and starts where the text does. The rows are `UnaListTile`, `UnaSwitchListTile` and `UnaRadioListTile`. The whole row is the target, and on a phone it is at least a touch target tall.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A settings page: sections of rows on a card, each with a heading and a
/// line of explanation, hairlines starting at the rows' text.
class ListSectionSettingsExample extends StatefulWidget {
  const ListSectionSettingsExample({super.key});

  @override
  State<ListSectionSettingsExample> createState() =>
      _ListSectionSettingsExampleState();
}

enum _Audience {
  everyone('Everyone'),
  connections('Your connections'),
  nobody('No one');

  const _Audience(this.label);

  final String label;
}

class _ListSectionSettingsExampleState
    extends State<ListSectionSettingsExample> {
  bool push = true;
  bool digest = false;
  _Audience audience = _Audience.connections;

  @override
  Widget build(BuildContext context) {
    // A style may set its overlines in capitals; the header is the caller's
    // text, so the caller applies the case.
    final overline = UnaTheme.of(context).style.overline;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaColumn(
        gap: GapSize.lg,
        mainAxisSize: MainAxisSize.min,
        children: [
          UnaListSection(
            header: Text(overline.applyCase('Notifications')),
            footer: const Text('Mentions and replies are always delivered.'),
            children: [
              UnaSwitchListTile(
                secondary: const PhosphorIcon(PhosphorIconsRegular.bell),
                title: const Text('Push notifications'),
                value: push,
                onChanged: (value) => setState(() => push = value),
              ),
              UnaSwitchListTile(
                secondary: const PhosphorIcon(
                  PhosphorIconsRegular.envelopeSimple,
                ),
                title: const Text('Weekly digest'),
                subtitle: const Text('Every Monday morning'),
                value: digest,
                onChanged: (value) => setState(() => digest = value),
              ),
              UnaListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.speakerHigh),
                title: const Text('Sound'),
                value: const Text('Chime'),
                showChevron: true,
                onTap: () {},
              ),
            ],
          ),
          UnaRadioGroup<_Audience>(
            value: audience,
            onChanged: (value) => setState(() => audience = value),
            child: UnaListSection(
              header: Text(overline.applyCase('Who can message you')),
              children: [
                for (final option in _Audience.values)
                  UnaRadioListTile<_Audience>(
                    title: Text(option.label),
                    value: option,
                  ),
              ],
            ),
          ),
          UnaListSection(
            children: [
              UnaListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.signOut),
                title: const Text('Sign out'),
                destructive: true,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

## A form

A form row is a `UnaListTile` with a control as its `trailing`. `headerTrailing` puts a link at the end of the heading.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A form laid out as a section: each row a `UnaListTile` with its control as
/// the trailing widget — a text field, a select, a switch.
class ListSectionFormExample extends StatefulWidget {
  const ListSectionFormExample({super.key});

  @override
  State<ListSectionFormExample> createState() => _ListSectionFormExampleState();
}

class _ListSectionFormExampleState extends State<ListSectionFormExample> {
  final name = TextEditingController(text: 'Maya Lindqvist');
  String language = 'English';
  bool public = true;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final overline = UnaTheme.of(context).style.overline;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaListSection(
        header: Text(overline.applyCase('Profile')),
        headerTrailing: UnaButton.link(
          size: UnaButtonSize.sm,
          onPressed: () {},
          child: const Text('Preview'),
        ),
        footer: const Text('Your name is shown on everything you post.'),
        children: [
          UnaListTile(
            title: const ExcludeSemantics(child: Text('Name')),
            trailing: SizedBox(
              width: 200,
              child: Semantics(
                label: 'Name',
                child: UnaTextField(controller: name),
              ),
            ),
          ),
          UnaListTile(
            title: const ExcludeSemantics(child: Text('Language')),
            trailing: Semantics(
              label: 'Language',
              child: UnaSelect<String>(
                initialValue: language,
                minWidth: 200,
                options: [
                  for (final option in ['English', 'Svenska', 'Deutsch'])
                    UnaSelectOption(value: option, child: Text(option)),
                ],
                selectedOptionBuilder: (context, value) => Text(value),
                onChanged: (value) {
                  if (value != null) setState(() => language = value);
                },
              ),
            ),
          ),
          UnaSwitchListTile(
            title: const Text('Public profile'),
            subtitle: const Text('Anyone on Una Social can find you'),
            value: public,
            onChanged: (value) => setState(() => public = value),
          ),
        ],
      ),
    );
  }
}
```

## Plain

`UnaListSectionVariant.plain` drops the card, and rows run from edge to edge with only hairlines between them.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The plain variant: no card, rows from edge to edge with hairlines that
/// start at the names, whatever the rows lead with.
class ListSectionPlainExample extends StatelessWidget {
  const ListSectionPlainExample({super.key});

  static const _people = [
    ('assets/images/avatar_omar_rahimi.jpg', 'Omar Rahimi', 'Birchline'),
    ('assets/images/avatar_mei_tanaka.jpg', 'Mei Tanaka', 'Lumen Labs'),
    ('assets/images/avatar_claire_dubois.jpg', 'Claire Dubois', 'Collective'),
  ];

  @override
  Widget build(BuildContext context) {
    final overline = UnaTheme.of(context).style.overline;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaListSection(
        variant: UnaListSectionVariant.plain,
        header: Text(overline.applyCase('Suggested')),
        children: [
          for (final (photo, name, company) in _people)
            UnaListTile(
              leading: UnaAvatar(photo, fallback: Text(name[0])),
              title: Text(name),
              subtitle: Text(company),
              showChevron: true,
              onTap: () {},
            ),
        ],
      ),
    );
  }
}
```

## Long lists

A `UnaListSection` builds all of its rows. `UnaSliverListSection` is the same section as a sliver of a `CustomScrollView`, and `UnaSliverListSection.builder` builds its rows as they scroll into view. The card is one decoration behind them, and no row is clipped or composited on its own.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A long list as sections of a scroll view: every country, grouped by its
/// first letter. Each `UnaSliverListSection.builder` builds only the rows that
/// are in view, and its card is painted once behind them.
class ListSectionSliverExample extends StatefulWidget {
  const ListSectionSliverExample({super.key});

  @override
  State<ListSectionSliverExample> createState() =>
      _ListSectionSliverExampleState();
}

class _ListSectionSliverExampleState extends State<ListSectionSliverExample> {
  static const _countries = [
    'Albania', 'Algeria', 'Argentina', 'Armenia', 'Australia', 'Austria', //
    'Bahamas', 'Bangladesh', 'Belgium', 'Bolivia', 'Botswana', 'Brazil',
    'Cambodia', 'Cameroon', 'Canada', 'Chile', 'Colombia', 'Croatia',
    'Denmark', 'Dominica', 'Ecuador', 'Egypt', 'Estonia', 'Ethiopia',
    'Fiji', 'Finland', 'France', 'Georgia', 'Germany', 'Ghana', 'Greece',
  ];

  String selected = 'Denmark';

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<String>>{};
    for (final country in _countries) {
      (groups[country[0]] ??= []).add(country);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400, maxHeight: 420),
      child: CustomScrollView(
        slivers: [
          for (final MapEntry(key: letter, value: countries) in groups.entries)
            UnaSliverListSection.builder(
              header: Text(letter),
              itemCount: countries.length,
              itemBuilder: (context, index) {
                final country = countries[index];
                return UnaListTile(
                  title: Text(country),
                  selected: country == selected,
                  trailing: country == selected
                      ? const PhosphorIcon(PhosphorIconsRegular.check)
                      : null,
                  onTap: () => setState(() => selected = country),
                );
              },
            ),
        ],
      ),
    );
  }
}
```
