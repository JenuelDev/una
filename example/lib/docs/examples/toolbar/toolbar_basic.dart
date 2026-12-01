import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A toolbar under a message, as a `UnaScaffold`'s bottom bar: icon actions,
/// and the one labelled button at the end.
class ToolbarBasicExample extends StatefulWidget {
  const ToolbarBasicExample({super.key});

  @override
  State<ToolbarBasicExample> createState() => _ToolbarBasicExampleState();
}

class _ToolbarBasicExampleState extends State<ToolbarBasicExample> {
  String last = 'Nothing yet';
  bool flagged = false;

  void _did(String what) => setState(() => last = what);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaTheme(
      data: theme.withFormFactor(FormFactor.mobile),
      child: Container(
        width: 340,
        height: 420,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: theme.radii.xl2),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: theme.radii.xl2,
        ),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: UnaScaffold(
            appBar: const UnaAppBar(title: Text('Release notes')),
            bottomNavigationBar: UnaToolbar(
              trailing: UnaButton(
                onPressed: () => _did('Replied'),
                child: const Text('Reply'),
              ),
              children: [
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.archive),
                  semanticLabel: 'Archive',
                  onPressed: () => _did('Archived'),
                ),
                UnaIconButton.ghost(
                  icon: PhosphorIcon(
                    flagged
                        ? PhosphorIconsFill.flag
                        : PhosphorIconsRegular.flag,
                  ),
                  semanticLabel: flagged ? 'Remove the flag' : 'Flag',
                  onPressed: () => setState(() {
                    flagged = !flagged;
                    last = flagged ? 'Flagged' : 'Flag removed';
                  }),
                ),
                UnaIconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.trash),
                  semanticLabel: 'Delete',
                  onPressed: () => _did('Deleted'),
                ),
              ],
            ),
            body: UnaPageContainer(
              scrollable: true,
              child: UnaColumn(
                gap: GapSize.md,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(last, style: theme.textTheme.muted),
                  for (var i = 1; i <= 5; i++)
                    UnaCard(
                      title: Text('Note $i'),
                      description: const Text(
                        'The page scrolls beneath the toolbar.',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
