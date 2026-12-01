import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A floating action button. It keeps a page margin from the corner and
/// from whatever is at the bottom: add the footer and it travels up; move
/// it and it travels across; remove it and it pops out.
class ScaffoldFloatingActionButtonExample extends StatefulWidget {
  const ScaffoldFloatingActionButtonExample({super.key});

  @override
  State<ScaffoldFloatingActionButtonExample> createState() =>
      _ScaffoldFloatingActionButtonExampleState();
}

class _ScaffoldFloatingActionButtonExampleState
    extends State<ScaffoldFloatingActionButtonExample> {
  var _location = UnaFloatingActionButtonLocation.end;
  bool _footer = false;
  bool _button = true;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return PhoneFrame(
      child: UnaScaffold(
        appBar: const UnaAppBar(title: Text('Notes')),
        floatingActionButtonLocation: _location,
        floatingActionButton: _button
            ? UnaFloatingActionButton(
                icon: const PhosphorIcon(PhosphorIconsRegular.plus),
                label: const Text('New note'),
                onPressed: () {},
              )
            : null,
        footer: _footer
            ? UnaGlass(
                frosted: false,
                borderRadius: BorderRadius.zero,
                padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.md)),
                child: Text('3 notes selected', style: theme.textTheme.small),
              )
            : null,
        body: UnaPageContainer(
          scrollable: true,
          child: UnaColumn(
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: GapSize.md,
            children: [
              Text('Location', style: theme.textTheme.small),
              Wrap(
                spacing: theme.layoutTheme.gap(GapSize.sm),
                runSpacing: theme.layoutTheme.gap(GapSize.sm),
                children: [
                  for (final location in UnaFloatingActionButtonLocation.values)
                    UnaChip(
                      label: Text(location.name),
                      selected: location == _location,
                      onSelected: (_) => setState(() => _location = location),
                    ),
                ],
              ),
              UnaSwitch(
                value: _footer,
                onChanged: (value) => setState(() => _footer = value),
                label: const Text('Footer'),
              ),
              UnaSwitch(
                value: _button,
                onChanged: (value) => setState(() => _button = value),
                label: const Text('Button'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
