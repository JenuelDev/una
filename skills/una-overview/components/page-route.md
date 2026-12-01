# Page Route

How one page replaces another. `UnaPageRoute` is the route `UnaApp` pushes by default. On iOS and macOS, on a phone or a tablet, it is the platform's push, in which the page slides in across the whole width while the one under it moves a third of the way aside. Elsewhere it is a short slide and fade from the end side on a phone, and a few pixels' rise on a desktop. A page can be taken back with a gesture. On iOS and macOS that is a swipe from anywhere on the page, from the start edge with a mouse, or with two fingers on a Mac's trackpad, and on Android a preview of the predictive back gesture. On Liquid Glass the back button and the actions stay in place and turn into the next page's while the title goes with its page, as on iOS 26. `UnaPage` is the same route for a declared page list.

## Pushing pages

`Navigator.push(UnaPageRoute(builder: ...))`. The page follows the finger; let go past the middle, or flick it, and it leaves, otherwise it springs back. `backGesture` is null by default, which follows the platform; `true`, as here, offers the swipe everywhere and `false` switches it off. A `fullscreenDialog` rises from below and has no back gesture, nor has a page under a `PopScope` that refuses to pop.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A navigator in a phone-sized frame. Pages are pushed with
/// `UnaPageRoute`; `backGesture: true` offers the swipe from the start
/// edge on every platform, not only on iOS and macOS.
class PageRoutePushExample extends StatelessWidget {
  const PageRoutePushExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaTheme(
      data: theme.withFormFactor(FormFactor.mobile),
      child: Container(
        width: 340,
        height: 460,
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
          child: Navigator(
            onGenerateRoute: (settings) => UnaPageRoute<void>(
              settings: settings,
              builder: (context) => const _Page(depth: 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.depth, this.dialog = false});

  final int depth;
  final bool dialog;

  void _push(BuildContext context, {bool fullscreenDialog = false}) {
    Navigator.of(context).push(
      UnaPageRoute<void>(
        fullscreenDialog: fullscreenDialog,
        // Drag the page away from its left edge.
        backGesture: true,
        builder: (context) => _Page(depth: depth + 1, dialog: fullscreenDialog),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return UnaScaffold(
      appBar: UnaAppBar(
        // The bar shows the way back by itself: a caret on a page that
        // can be popped, a cross on a full-screen dialog.
        title: Text(dialog ? 'New note' : 'Page $depth'),
      ),
      body: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnaCard(
              title: Text(dialog ? 'A full-screen dialog' : 'Page $depth'),
              description: Text(
                dialog
                    ? 'It rises from below and is closed, not swiped away.'
                    : canPop
                    ? 'Drag from the left edge to go back, or let go '
                          'early and it springs into place again.'
                    : 'The first page of a navigator has nowhere to go '
                          'back to.',
              ),
            ),
            UnaButton(
              onPressed: () => _push(context),
              child: const Text('Push a page'),
            ),
            UnaButton.outline(
              onPressed: () => _push(context, fullscreenDialog: true),
              child: const Text('Open a full-screen dialog'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Declared pages

With `Navigator.pages`, or a router package, pages are values. `UnaPage(child: ...)` shows one through the same route, with `fullscreenDialog`, `maintainState` and `backGesture`. In `go_router`, return it from a route's `pageBuilder` with `key: state.pageKey`.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Declared pages: the list of `UnaPage`s *is* the stack. A swipe back
/// or the back button removes the page, and `onDidRemovePage` brings the
/// state in line. A router package takes the same pages from its
/// `pageBuilder`.
class PageRoutePagesExample extends StatefulWidget {
  const PageRoutePagesExample({super.key});

  @override
  State<PageRoutePagesExample> createState() => _PageRoutePagesExampleState();
}

class _PageRoutePagesExampleState extends State<PageRoutePagesExample> {
  static const _people = ['Ada Okafor', 'Jonas Lind', 'Mei Tanaka'];

  String? open;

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
          child: Navigator(
            pages: [
              UnaPage<void>(
                key: const ValueKey('people'),
                child: UnaScaffold(
                  appBar: const UnaAppBar(title: Text('People')),
                  body: UnaPageContainer(
                    scrollable: true,
                    child: UnaColumn(
                      gap: GapSize.sm,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final person in _people)
                          UnaListTile(
                            title: Text(person),
                            trailing: const PhosphorIcon(
                              PhosphorIconsRegular.caretRight,
                            ),
                            onTap: () => setState(() => open = person),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (open case final person?)
                UnaPage<void>(
                  key: ValueKey(person),
                  backGesture: true,
                  child: UnaScaffold(
                    // The bar's back button pops the page, and
                    // `onDidRemovePage` below clears the state.
                    appBar: UnaAppBar(title: Text(person)),
                    body: UnaPageContainer(
                      child: UnaCard(
                        title: Text(person),
                        description: const Text(
                          'Shown because the state says so. Going back '
                          'clears it.',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            onDidRemovePage: (page) => setState(() => open = null),
          ),
        ),
      ),
    );
  }
}
```
