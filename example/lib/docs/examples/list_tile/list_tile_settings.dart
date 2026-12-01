import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Settings rows: an icon tile in front, a control, a value or a chevron
/// behind, and a subtitle that is allowed to wrap to two lines.
class ListTileSettingsExample extends StatefulWidget {
  const ListTileSettingsExample({super.key});

  @override
  State<ListTileSettingsExample> createState() =>
      _ListTileSettingsExampleState();
}

class _ListTileSettingsExampleState extends State<ListTileSettingsExample> {
  bool digest = true;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaCard(
        style: UnaCardTheme(padding: const EdgeInsets.all(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UnaListTile(
              leading: const UnaIconTile(
                icon: PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
              ),
              title: const Text('Weekly digest'),
              subtitle: const Text(
                'A summary of what your network posted, every Monday '
                'morning.',
              ),
              subtitleMaxLines: 2,
              trailing: UnaSwitch(
                value: digest,
                onChanged: (value) => setState(() => digest = value),
              ),
            ),
            UnaListTile(
              leading: const UnaIconTile(
                icon: PhosphorIcon(PhosphorIconsRegular.lockSimple),
              ),
              title: const Text('Privacy'),
              subtitle: const Text('Who can see your profile and activity'),
              showChevron: true,
              onTap: () {},
            ),
            UnaListTile(
              leading: const UnaIconTile(
                icon: PhosphorIcon(PhosphorIconsRegular.translate),
              ),
              title: const Text('Language'),
              value: const Text('English'),
              showChevron: true,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
