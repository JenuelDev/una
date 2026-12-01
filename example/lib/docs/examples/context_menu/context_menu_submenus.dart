import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ContextMenuSubmenusExample extends StatelessWidget {
  const ContextMenuSubmenusExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    const more = PhosphorIcon(PhosphorIconsRegular.caretRight);
    return UnaContextMenuRegion(
      constraints: const BoxConstraints(minWidth: 220),
      items: const [
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.folderOpen),
          child: Text('Open'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.appWindow),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Preview')),
            UnaMenuItem(child: Text('Text Editor')),
            UnaMenuItem(child: Text('Code')),
            UnaMenuDivider(),
            UnaMenuItem(child: Text('Other...')),
          ],
          child: Text('Open With'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.shareNetwork),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Email')),
            UnaMenuItem(child: Text('Messages')),
            UnaMenuItem(child: Text('AirDrop')),
            UnaMenuItem(
              trailing: more,
              items: [
                UnaMenuItem(child: Text('Copy Link')),
                UnaMenuItem(child: Text('Copy Embed Code')),
                UnaMenuItem(child: Text('Copy as Markdown')),
              ],
              child: Text('Copy'),
            ),
          ],
          child: Text('Share'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.folderSimplePlus),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Desktop')),
            UnaMenuItem(child: Text('Documents')),
            UnaMenuItem(child: Text('Downloads')),
            UnaMenuItem(
              trailing: more,
              items: [
                UnaMenuItem(child: Text('Design')),
                UnaMenuItem(child: Text('Engineering')),
                UnaMenuItem(child: Text('Marketing')),
              ],
              child: Text('Projects'),
            ),
          ],
          child: Text('Move To'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.tag),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Red')),
            UnaMenuItem(child: Text('Orange')),
            UnaMenuItem(child: Text('Green')),
            UnaMenuItem(child: Text('Blue')),
            UnaMenuDivider(),
            UnaMenuItem(child: Text('Edit Tags...')),
          ],
          child: Text('Tags'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.arrowsDownUp),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Name')),
            UnaMenuItem(child: Text('Date Modified')),
            UnaMenuItem(child: Text('Size')),
            UnaMenuItem(child: Text('Kind')),
          ],
          child: Text('Sort By'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.squaresFour),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Icons')),
            UnaMenuItem(child: Text('List')),
            UnaMenuItem(child: Text('Columns')),
            UnaMenuItem(child: Text('Gallery')),
          ],
          child: Text('View As'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.copy),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Duplicate')),
            UnaMenuItem(child: Text('Copy Path')),
            UnaMenuItem(child: Text('Copy Name')),
          ],
          child: Text('Copy'),
        ),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.lightning),
          trailing: more,
          items: [
            UnaMenuItem(child: Text('Compress')),
            UnaMenuItem(child: Text('Convert Image')),
            UnaMenuItem(child: Text('Remove Background')),
            UnaMenuItem(child: Text('Create PDF')),
          ],
          child: Text('Quick Actions'),
        ),
        UnaMenuDivider(),
        UnaMenuItem(
          leading: PhosphorIcon(PhosphorIconsRegular.trash),
          destructive: true,
          child: Text('Move to Trash'),
        ),
      ],
      child: Container(
        width: 300,
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.md,
        ),
        child: const Text('Right click here'),
      ),
    );
  }
}
