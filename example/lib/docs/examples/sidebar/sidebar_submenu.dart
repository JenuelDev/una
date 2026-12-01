import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class SidebarSubmenuExample extends StatefulWidget {
  const SidebarSubmenuExample({super.key});

  @override
  State<SidebarSubmenuExample> createState() => _SidebarSubmenuExampleState();
}

class _SidebarSubmenuExampleState extends State<SidebarSubmenuExample> {
  String selected = 'Installation';

  static const _sections = {
    'Getting Started': ['Installation', 'Project Structure'],
    'Building Your Application': ['Routing', 'Data Fetching', 'Rendering'],
  };

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return SizedBox(
      width: 700,
      height: 420,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.lg,
        ),
        child: UnaSidebarScaffold(
          borderRadius: theme.radii.lg,
          sidebar: UnaSidebar(
            variant: UnaSidebarVariant.floating,
            children: [
              UnaSidebarGroup(
                label: const Text('Documentation'),
                children: [
                  UnaSidebarMenu(
                    children: [
                      for (final entry in _sections.entries) ...[
                        UnaSidebarMenuButton(
                          leading: const PhosphorIcon(
                            PhosphorIconsRegular.bookOpen,
                          ),
                          onPressed: () {},
                          child: Text(entry.key),
                        ),
                        UnaSidebarMenuSub(
                          children: [
                            for (final page in entry.value)
                              UnaSidebarMenuSubButton(
                                selected: selected == page,
                                onPressed: () =>
                                    setState(() => selected = page),
                                child: Text(page),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
          body: Center(child: Text(selected)),
        ),
      ),
    );
  }
}
