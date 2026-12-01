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
