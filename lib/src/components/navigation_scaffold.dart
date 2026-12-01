import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/app_bar.dart';
import 'package:una/src/components/navigation_bar.dart';
import 'package:una/src/components/navigation_rail.dart';
import 'package:una/src/components/scaffold.dart';
import 'package:una/src/theme/form_factor.dart';
import 'package:una/src/theme/theme.dart';

/// Where a [UnaNavigationScaffold] puts its destinations.
enum UnaNavigationLayout {
  /// By form factor: a bottom bar on a phone, the top bar on a desktop.
  auto,

  /// A `UnaBottomNavigationBar`, whatever the form factor.
  bottomBar,

  /// A `UnaNavigationBar` in the middle of the app bar, whatever the form
  /// factor.
  topBar,

  /// A rail down the start edge, under the app bar — an icon over a small
  /// label, styled by `UnaThemeData.navigationRailTheme`: a tablet, or a
  /// desktop app whose top bar is needed for other things.
  rail,
}

/// A [UnaScaffold] whose navigation adapts to the theme's form factor.
///
/// On a desktop the [destinations] sit in the middle of the [UnaAppBar],
/// between [leading], [title] and [actions]. On a phone the app bar shrinks to
/// [leading] and [mobileActions], and the destinations move to a
/// [UnaBottomNavigationBar] with [action] in its middle. [layout] overrides the
/// choice, or picks a third: a rail down the start edge
/// ([UnaNavigationLayout.rail]).
///
/// ```dart
/// UnaNavigationScaffold(
///   leading: const Logo(),
///   title: const UnaSearchField(),
///   destinations: destinations,
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   action: UnaNavigationAction(
///     icon: const PhosphorIcon(PhosphorIconsRegular.plus),
///     label: 'Create post',
///     onPressed: _compose,
///   ),
///   body: DestinationStack(index: index, builders: pages),
/// )
/// ```
///
/// A destination can opt out of a bar with
/// [UnaNavigationDestination.showInTopBar],
/// [UnaNavigationDestination.showInBottomBar] and
/// [UnaNavigationDestination.showInRail] — notifications that live in the top
/// bar on a desktop but behind an app bar button on a phone, say.
/// [selectedIndex] and [onDestinationSelected] always use indices into the
/// full [destinations] list.
///
/// The scaffold shows one [body]. To keep each destination's page alive
/// with its scroll offset and state, make the body a `DestinationStack`.
///
/// It is the app's [UnaScaffold], so it takes that scaffold's other slots as
/// well — [drawer], [endDrawer], [floatingActionButton], [banner],
/// [footer], [bottomSheet] — which stay while the pages under it change.
class UnaNavigationScaffold extends StatelessWidget {
  /// Creates an adaptive navigation scaffold.
  const UnaNavigationScaffold({
    required this.destinations,
    required this.selectedIndex,
    required this.body,
    this.onDestinationSelected,
    this.layout = UnaNavigationLayout.auto,
    this.leading,
    this.title,
    this.actions = const [],
    this.mobileActions,
    this.action,
    this.mobileAppBar,
    this.showMobileAppBar = true,
    this.showBottomBar = true,
    this.bottomBarBuilder,
    this.railExtended = false,
    this.railTrailing,
    this.banner,
    this.footer,
    this.bottomSheet,
    this.floatingActionButton,
    this.floatingActionButtonLocation = UnaFloatingActionButtonLocation.end,
    this.drawer,
    this.endDrawer,
    this.onDrawerChanged,
    this.onEndDrawerChanged,
    this.drawerEdgeDragEnabled = true,
    this.resizeToAvoidBottomInset = true,
    this.systemOverlayStyle,
    this.backgroundColor,
    super.key,
  });

  /// Every destination of the app.
  final List<UnaNavigationDestination> destinations;

  /// The index into [destinations] of the selected one.
  final int? selectedIndex;

  /// Called with the index into [destinations] of the one that was tapped.
  final ValueChanged<int>? onDestinationSelected;

  /// The page.
  final Widget body;

  /// Where the destinations go. Defaults to [UnaNavigationLayout.auto].
  final UnaNavigationLayout layout;

  /// The widget at the start of the app bar, usually a logo.
  final Widget? leading;

  /// The widget after [leading] in the top bar and rail layouts, usually a
  /// search field. The bottom bar layout's app bar has no title.
  final Widget? title;

  /// The app bar's actions in the top bar and rail layouts, and in the
  /// bottom bar layout unless [mobileActions] replaces them.
  final List<Widget> actions;

  /// The app bar's actions with a bottom bar. Defaults to [actions].
  final List<Widget>? mobileActions;

  /// The primary action: in the middle of the bottom bar, or at the top of
  /// the rail. The top bar has no place for one; put it in [actions].
  final UnaNavigationAction? action;

  /// Replaces the app bar over a bottom bar, for a screen with its own
  /// header such as a conversation.
  final Widget? mobileAppBar;

  /// Whether the bottom bar layout shows an app bar at all.
  final bool showMobileAppBar;

  /// Whether the bottom bar layout shows its bottom bar. Turn it off for a
  /// screen that needs the whole height, such as a conversation.
  final bool showBottomBar;

  /// Wraps the bottom bar the scaffold builds, in the bottom bar layout:
  /// a `UnaTheme` for a bar that lies on a photograph on some pages (dark
  /// glass and light ink while it does), a `Hero`, a semantics node.
  ///
  /// Return the bar inside the same wrappers whatever the page, so that it
  /// keeps its state — the selection's lens, its springs — when only the
  /// wrapper's settings change.
  final Widget Function(BuildContext context, Widget bar)? bottomBarBuilder;

  /// Whether the rail shows its labels beside the icons, in a wider rail,
  /// rather than under them. A change is animated on the theme's
  /// `Motion.smooth`.
  final bool railExtended;

  /// Shown at the bottom of the rail, centred under the icons: settings,
  /// an avatar.
  final Widget? railTrailing;

  /// See [UnaScaffold.banner].
  final Widget? banner;

  /// See [UnaScaffold.footer].
  final Widget? footer;

  /// See [UnaScaffold.bottomSheet].
  final Widget? bottomSheet;

  /// See [UnaScaffold.floatingActionButton].
  final Widget? floatingActionButton;

  /// See [UnaScaffold.floatingActionButtonLocation].
  final UnaFloatingActionButtonLocation floatingActionButtonLocation;

  /// See [UnaScaffold.drawer]. A page in a navigator under this scaffold
  /// finds it with [UnaScaffold.withDrawerOf], as its bar's menu button does.
  final Widget? drawer;

  /// See [UnaScaffold.endDrawer].
  final Widget? endDrawer;

  /// See [UnaScaffold.onDrawerChanged].
  final ValueChanged<bool>? onDrawerChanged;

  /// See [UnaScaffold.onEndDrawerChanged].
  final ValueChanged<bool>? onEndDrawerChanged;

  /// See [UnaScaffold.drawerEdgeDragEnabled].
  final bool drawerEdgeDragEnabled;

  /// See [UnaScaffold.resizeToAvoidBottomInset].
  final bool resizeToAvoidBottomInset;

  /// See [UnaScaffold.systemOverlayStyle].
  final SystemUiOverlayStyle? systemOverlayStyle;

  /// The page's colour. Defaults to the theme's background.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final resolved = switch (layout) {
      UnaNavigationLayout.auto =>
        theme.formFactor == FormFactor.desktop
            ? UnaNavigationLayout.topBar
            : UnaNavigationLayout.bottomBar,
      final chosen => chosen,
    };

    // The destinations a bar lists, as indices into the full list, and
    // which of them is the selected one.
    (List<int>, int?) shown(bool Function(UnaNavigationDestination) test) {
      final indices = [
        for (final (index, destination) in destinations.indexed)
          if (test(destination)) index,
      ];
      final selected = selectedIndex == null
          ? -1
          : indices.indexOf(selectedIndex!);
      return (indices, selected < 0 ? null : selected);
    }

    ValueChanged<int>? selects(List<int> indices) =>
        onDestinationSelected == null
        ? null
        : (i) => onDestinationSelected!(indices[i]);

    // The page is in the same place in the tree whatever the layout, so a
    // change of layout — a window narrowed past a breakpoint — keeps its
    // state. Only the rail's slot beside it is filled or not.
    Widget page({Widget? rail}) => Builder(
      // Under the scaffold's own media query, which says how far the app
      // bar reaches down.
      builder: (context) {
        final direction = Directionality.of(context);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The rail is part of the page as far as the scaffold goes: it
            // sits under the app bar, and keeps clear of it by the padding
            // the scaffold hands down.
            rail ?? const SizedBox.shrink(),
            Expanded(
              // The start edge is the rail's to keep clear of.
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: rail != null && direction == TextDirection.ltr,
                removeRight: rail != null && direction == TextDirection.rtl,
                child: body,
              ),
            ),
          ],
        );
      },
    );

    // What every layout shares: the slots that are the app's, not a
    // layout's.
    UnaScaffold scaffold({
      required Widget body,
      Widget? appBar,
      Widget? bottomNavigationBar,
    }) => UnaScaffold(
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: body,
      banner: banner,
      footer: footer,
      bottomSheet: bottomSheet,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      drawer: drawer,
      endDrawer: endDrawer,
      onDrawerChanged: onDrawerChanged,
      onEndDrawerChanged: onEndDrawerChanged,
      drawerEdgeDragEnabled: drawerEdgeDragEnabled,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      systemOverlayStyle: systemOverlayStyle,
      backgroundColor: backgroundColor,
    );

    switch (resolved) {
      case UnaNavigationLayout.auto:
      case UnaNavigationLayout.topBar:
        final (indices, selected) = shown((d) => d.showInTopBar);
        return scaffold(
          appBar: UnaAppBar(
            leading: leading,
            title: title,
            middle: UnaNavigationBar(
              destinations: [for (final i in indices) destinations[i]],
              selectedIndex: selected,
              onDestinationSelected: selects(indices),
            ),
            actions: actions,
          ),
          body: page(),
        );
      case UnaNavigationLayout.rail:
        final (indices, selected) = shown(
          (d) => d.showInRail ?? d.showInTopBar,
        );
        return scaffold(
          appBar: UnaAppBar(leading: leading, title: title, actions: actions),
          body: page(
            rail: NavigationRail(
              destinations: [for (final i in indices) destinations[i]],
              selectedIndex: selected,
              onDestinationSelected: selects(indices),
              action: action,
              extended: railExtended,
              trailing: railTrailing,
            ),
          ),
        );
      case UnaNavigationLayout.bottomBar:
        final (indices, selected) = shown((d) => d.showInBottomBar);
        return scaffold(
          appBar: !showMobileAppBar
              ? null
              : mobileAppBar ??
                    UnaAppBar(
                      leading: leading,
                      actions: mobileActions ?? actions,
                    ),
          bottomNavigationBar: !showBottomBar
              ? null
              : Builder(
                  builder: (context) {
                    final bar = UnaBottomNavigationBar(
                      destinations: [for (final i in indices) destinations[i]],
                      selectedIndex: selected,
                      onDestinationSelected: selects(indices),
                      action: action,
                    );
                    return bottomBarBuilder?.call(context, bar) ?? bar;
                  },
                ),
          body: page(),
        );
    }
  }
}
