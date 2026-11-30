# App structure: scaffolds, bars, navigation and routes

How a una screen is put together, from one page to the destinations of a
whole app. Every piece follows the form factor by itself: write the screen
once and it becomes a phone screen below the `md` breakpoint (see
[form-factors.md](form-factors.md)).

## One screen: `Scaffold`

A `Scaffold` lays its bars *over* the body, so the page scrolls beneath a
translucent bar, and the body's `MediaQuery` padding includes the bars'
heights: a `PageContainer`, a `ListView` or a `SafeArea` inside it clears
them without being told.

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Inbox'),
    actions: [
      // No variant: the bar picks the look (see "Buttons in bars").
      IconButton(
        icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
    ],
  ),
  floatingActionButton: FloatingActionButton(
    icon: const PhosphorIcon(PhosphorIconsRegular.notePencil),
    label: const Text('Compose'),
    onPressed: () {},
  ),
  body: const PageContainer(
    scrollable: true,
    child: Text('Messages'),
  ),
)
```

| Slot | What goes there |
| --- | --- |
| `appBar` | An `AppBar`. For a bar that scrolls with the page, leave this empty and make a `SliverAppBar` the first sliver of the body. |
| `banner` | A notice under the app bar, usually an `Alert(onDismissed:)`. |
| `bottomNavigationBar` | A `BottomNavigationBar` or a `Toolbar`. The keyboard covers it. |
| `footer` | A strip over the end of the page that rises with the keyboard: a message composer, a row of actions. Wrap one that is not a bar in a `SafeArea`. |
| `bottomSheet` | A panel above the footer that does not block the page: a mini player, an inline `Sheet` resting at its detents. |
| `floatingActionButton` | A `FloatingActionButton`; `floatingActionButtonLocation` is `start`, `center` or `end` (the default). It is kept clear of the bars and the keyboard. |
| `drawer`, `endDrawer` | Panels that slide in from an edge, also by a drag from that edge (`drawerEdgeDragEnabled`, offered only while the page cannot be popped). `Scaffold.of(context).openDrawer()` / `openEndDrawer()`; `onDrawerChanged` / `onEndDrawerChanged` report it. |

- The body is measured in the same layout pass as the bars, so its inset
  is right on the first frame.
- With `resizeToAvoidBottomInset` (the default) the body ends where the
  keyboard begins and sees no `viewInsets.bottom` of its own; the footer,
  the bottom sheet and the FAB ride up with the keyboard. Pass `false` to
  handle the keyboard yourself.
- `systemOverlayStyle` styles the system bars; by default they are
  transparent with icons that read on the page.

## Bars

`AppBar` is a logo or back button, a title and actions. Its height follows
the form factor (and grows when large text needs it).

There are three kinds of top bar, on `AppBar` and `SliverAppBar` alike:
with a `title`, with only its buttons, and with a background of your own
(`surfaceBuilder`). What the first two stand on follows two settings, each
the theme's with the bar's own over it: Liquid Glass (`liquidGlass`,
`AppBarTheme.liquidGlass`, `ThemeData.liquidGlass`) and `translucent`
(`AppBarTheme.translucent`; a top bar's only).

| | `translucent: true` | `translucent: false` |
| --- | --- | --- |
| Una's own bar | the bar colour over the blurred page, a hairline, bare buttons | the bar colour, opaque, a hairline, bare buttons |
| Liquid Glass, with a title | frosted glass, a straight edge, no hairline, buttons on glass capsules | the bar colour, opaque, no hairline, buttons on glass capsules |
| Liquid Glass, no title | only the buttons on their capsules, and a soft blur of the page once it scrolls under them (a blur only: no wash of the page colour) | as with a title |

With neither said, a glass bar is translucent and una's own bar is where
the style's bar colour is (`barOpacity`; the default look's is).

- **Leading is implied.** With no `leading`, a bar on a page that can be
  popped shows a `BackButton`, on a full-screen dialog a `CloseButton`,
  and over a scaffold with a `drawer` a menu button.
  `automaticallyImplyLeading: false` shows nothing. Never hand-build a
  back button.
- **Actions are implied too**: with no `actions` over a scaffold that has
  an `endDrawer`, the bar shows the button that opens it
  (`automaticallyImplyActions`).
- `title` is announced as the page's heading; `centerTitle: true` centres
  it. `middle` is a widget centred in the bar (usually a `NavigationBar`);
  a bar with a `middle` does not announce its title as a heading.
- `bottom` holds a row under the toolbar: a `TabBar` (share a
  `TabsController` with the `TabBarView` in the body), a search field,
  filter chips.
- `surfaceBehavior: AppBarSurfaceBehavior.whenScrolled` keeps the bar bare
  until the page scrolls beneath it. The soft edge of a Liquid Glass bar
  with no title already behaves that way, and so does una's own
  `SliverAppBar` with no title: only its buttons at rest, as discs, then
  the bar's surface (pass `AppBarSurfaceBehavior.always` on the bar to
  keep it at rest). An `AppBar` with no title on una's own bar keeps its
  surface.
- `surfaceBuilder: (context, state) => ...` builds what the bar stands on
  instead: a gradient, a tint that comes in with the scroll. The bar then
  draws no fill, hairline, blur or scroll edge, and still lays out its
  title and buttons (on glass capsules on Liquid Glass). `state` is an
  `AppBarSurfaceState`: `scrollOffset`, `scrolledUnder` (0 to 1 over the
  first 32 points), `size`, `topInset`, and on a `SliverAppBar`
  `overscroll`, `collapse` and `inlineTitle`. Return null for nothing: a
  bar the page shows through as it is. Never fake that with
  `backgroundColor:`.
- A page that puts a picture *behind* its bar needs a bar the picture
  shows through: translucent, `whenScrolled`, or with a `surfaceBuilder`.
  Under an opaque bar the picture's top is covered, so it starts below
  the bar there. `AppBar.usesLiquidGlass(context)` says whether the bar is
  Liquid Glass, which is laid out a little differently
  (`AppBar.heightOf(context)` is its height).
- The bar's content is capped at the page width (`maxWidth`), so it lines
  up with a `PageContainer` below it. A full-bleed tool (a docs browser,
  an editor) passes `maxWidth: double.infinity`.

### Buttons in bars

Write the buttons in a bar's `leading` and `actions` **with no variant**:
`IconButton(icon: ..., semanticLabel: ..., onPressed: ...)`, `Button(...)`.
The bar gives them the look that reads where it is drawn: ghost on its own
surface (the last icon's glyph, not its box, then lines up with the page
margin), an outline disc over a `SliverAppBar`'s picture, plain icons on a
Liquid Glass capsule. `IconButton.ghost` in a bar pins one look and loses
the others. Name a variant only to *mean* something: a pressed-in
`IconButton.secondary` for a panel that is open,
`Button(variant: ButtonVariant.primary, ...)` for the one call to action
(a `Button` with no variant in a bar takes the bar's look, not primary).

```dart
AppBar(
  title: const Text('Messages'),
  actions: [
    IconButton(
      icon: const PhosphorIcon(PhosphorIconsRegular.notePencil),
      semanticLabel: 'New message',
      onPressed: () {},
    ),
    IndicatorBadge(
      count: 3,
      semanticLabel: '3 unread',
      child: IconButton(
        icon: const PhosphorIcon(PhosphorIconsRegular.bell),
        semanticLabel: 'Notifications',
        onPressed: () {},
      ),
    ),
  ],
)
```

Leave icon sizes, paddings and the gap between actions to the bar
(`actionsGap` only where a design packs them tighter). A logo is a widget
in `leading`; a logo and a search field together go in `title`, which is
flexible, so they give way in a narrow window.

### `SliverAppBar`

`SliverAppBar` lives in the scroll view: give the scaffold no `appBar` and
make it the first sliver of the body's `CustomScrollView`. It follows the
scroll in paint, so a collapse builds and lays out nothing.

- The plain bar is `pinned` by default; unpinned with `floating: true` it
  comes back as soon as the reader scrolls up. With
  `overlapsContent: true` it lies over the first sliver instead of above
  it, so a picture or map starts at the top of the screen behind the bar.
- `SliverAppBar.large(title:, subtitle:)` sets the title large at the
  page margin under the toolbar, with a muted line under it; as the page
  scrolls it dissolves under the toolbar and comes back small there. The
  bar is bare until then, only its buttons over the page, and takes its
  surface with the small title. The top-level screen of a phone app
  (Settings, Library, Inbox).
- On `.large`, `background:` fills the expanded area, behind the toolbar
  and the titles, with any widget; `expandedHeight:` sizes it. It is
  shown as it is, scrolls away with the page and stretches when the page
  is pulled down past its top. The bar adds no ground for the titles: over
  a photo, put your own gradient in the background (a `Stack` of the
  picture and a `DecoratedBox`) and make the large title light with
  `largeTitleStyle: TextStyle(color: ...)`; the small title in the
  collapsed bar keeps the bar's colour, and the `subtitle` is styled on
  its own `Text`.
- Wrap each action of a large bar in a `RepaintBoundary` when the bar
  collapses over a picture: the buttons then move instead of repainting.

```dart
CustomScrollView(
  slivers: [
    SliverAppBar.large(
      title: const Text('Ada Lovelace'),
      subtitle: const Text('Analyst, London'),
      expandedHeight: 220,
      background: const Image(
        image: AssetImage('assets/cover.jpg'),
        fit: BoxFit.cover,
      ),
      actions: [
        IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
          semanticLabel: 'More options',
          onPressed: () {},
        ),
      ],
    ),
    SliverList.builder(
      itemCount: 20,
      itemBuilder: (context, index) => ListTile(title: Text('Post $index')),
    ),
  ],
)
```

### Along the bottom

`BottomNavigationBar` carries destinations (below). `Toolbar` carries
actions on what is showing: `children` (usually `IconButton.ghost`s, which
a `Toolbar` does not pick for you), and `leading`/`trailing` for what
stands apart. Both float as a glass pill in a style whose bottom bar
floats, and span the edge otherwise.

## Many destinations: `NavigationScaffold`

An app with several top-level sections gives `NavigationScaffold` one list
of `NavigationDestination`s. `layout:` places them:
`NavigationLayout.auto` (the default) puts them in the app bar (a
`NavigationBar`) on a desktop and in a `BottomNavigationBar` on a phone;
`topBar` and `bottomBar` force one; `rail` puts them down the start edge
under the app bar, an icon over a small label (`ThemeData.navigationRailTheme`,
`railExtended`, `railTrailing`). There is no rail widget to place
yourself; for a panel of sections beside the page, use a `Sidebar`.

```dart
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return NavigationScaffold(
      title: const Text('Acme'),
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: const [
        NavigationDestination(
          icon: PhosphorIcon(PhosphorIconsRegular.house),
          selectedIcon: PhosphorIcon(PhosphorIconsFill.house),
          label: 'Home',
        ),
        NavigationDestination(
          icon: PhosphorIcon(PhosphorIconsRegular.chatCircleDots),
          selectedIcon: PhosphorIcon(PhosphorIconsFill.chatCircleDots),
          label: 'Messages',
          badgeCount: 3,
        ),
      ],
      body: DestinationStack(
        index: _index,
        builders: [
          (context) => const PageContainer(child: Text('Home')),
          (context) => const PageContainer(child: Text('Messages')),
        ],
      ),
    );
  }
}
```

- The selected destination's icon is the fill weight of the same glyph
  (`selectedIcon`); see [icons.md](icons.md).
- `DestinationStack` builds each page the first time it is shown and then
  keeps it alive off stage, so scroll positions and drafts survive a
  switch.
- `action:` is a `NavigationAction` (`icon`, `label`, `onPressed`), the
  one prominent button (Create post): in the middle of the bottom bar, or
  at the top of the rail. The top bar has no place for it; put it in
  `actions` there.
- `showInTopBar`, `showInBottomBar` and `showInRail` (defaults to
  `showInTopBar`) leave a destination out of one bar: Messages and
  Notifications as app-bar buttons on a phone, a "Me" avatar only in the
  bottom bar. `selectedIndex` always indexes the full list.
- The app bar: `leading` (a logo) in every layout; `title` and `actions`
  in the top-bar and rail layouts. With a bottom bar the app bar is
  `leading` plus `mobileActions` (defaulting to `actions`), and
  `mobileAppBar` replaces it whole. `showMobileAppBar: false` drops it for
  a destination that draws its own (a profile whose `SliverAppBar.large`
  cover runs under the status bar), and `showBottomBar: false` drops the
  bottom bar for a screen that needs the whole height (a conversation).
  `bottomBarBuilder` wraps the bar (a `Theme` for a page with a photo
  under it); return the same wrappers on every page.
- It is the app's `Scaffold` and takes that scaffold's other slots, which
  stay while the pages under it change: `drawer`, `endDrawer`,
  `onDrawerChanged`, `onEndDrawerChanged`, `drawerEdgeDragEnabled`,
  `floatingActionButton`, `floatingActionButtonLocation`, `banner`,
  `footer`, `bottomSheet`, `resizeToAvoidBottomInset`,
  `systemOverlayStyle`.
- With one page per destination, a destination's screen is page content,
  normally a `PageContainer`, not a second `Scaffold`: the shell's bars
  are already laid over it. A view that needs the whole screen (a
  conversation, a detail on a phone) is a pushed route with its own
  `Scaffold` and `AppBar`. For a stack of pages per destination, where
  each page brings its own `Scaffold`, see
  [below](#a-stack-per-destination-and-urls).
- The top bar holds the destinations only while they fit. A narrow
  desktop window (a tablet held upright) is better with
  `layout: NavigationLayout.rail`, chosen from a `LayoutBuilder` around
  the scaffold.
- A site-style row of links with drop-down panels is a `NavigationMenu`
  (`NavigationMenuItem`, `NavigationMenuLink`); on a phone it is one
  button that opens a sheet.
- A collapsible side panel of navigation is a `Sidebar` inside a
  `SidebarScaffold` (an icon rail or off-canvas on a desktop, a sheet on a
  phone). It suits a tool with many sections (an admin, a docs browser);
  `NavigationScaffold` suits an app with five or fewer.

```dart
SidebarScaffold(
  sidebar: Sidebar(
    header: const SearchField(placeholder: Text('Search')),
    children: [
      SidebarGroup(
        label: const Text('Workspace'),
        children: [
          SidebarMenu(
            children: [
              SidebarMenuButton(
                selected: true,
                onPressed: () {},
                child: const Text('Projects'),
              ),
              SidebarMenuButton(
                onPressed: () {},
                child: const Text('Members'),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  body: const PageContainer(scrollable: true, child: Text('Projects')),
)
```

`SidebarTrigger()` anywhere under the scaffold toggles it, as does
Cmd/Ctrl+B (`keyboardShortcut: false` turns that off). A
`SidebarController` holds the two states separately: `isOpen` with
`open()`/`close()`/`toggle()`/`setOpen()` for the desktop panel, and
`isMobileOpen` with `openMobile()`/`closeMobile()`/`toggleMobile()` for
the phone sheet. `Sidebar(collapsible:)` is
`SidebarCollapsible.offcanvas` (the default), `icon` or `none`.

## Pages and routes

`UnaApp` pushes `UnaPageRoute`s. On iOS and macOS, on a phone or a tablet,
that is the platform's push: the page slides the whole width in and the
one under it moves a third aside. Elsewhere on a phone the page fades in
while it moves a short way; on a desktop it only rises a few pixels. Push
one the usual way:

```dart
Navigator.of(context).push(
  UnaPageRoute<void>(builder: (context) => const DetailPage()),
);
```

- A pushed page has its own `Scaffold` and `AppBar`; the bar shows the
  back button by itself. On Liquid Glass the bar's buttons stay in place
  and turn into the next page's while the title goes with its page, as on
  iOS 26; a filled bar moves with its page.
- `fullscreenDialog: true` slides the page up and gives its bar a close
  button: a compose screen, a search on a phone.
- Back gestures are on: on iOS and macOS a swipe towards the end side
  from anywhere on the page (a scroller or swipeable row under the finger
  keeps its own drag), from the start edge with a Mac's mouse, and with
  two fingers on its trackpad; the predictive back preview on Android.
  `backGesture: false` turns them off for one route. `UnaPage` is the
  same route for a declarative page list (`Navigator.pages`, a router).
- A list and the detail of what is chosen in it is a `ListDetailLayout`
  (`list:`, `detail:`, `placeholder:`, `listWidth:`, `resizable:`,
  `onDetailClosed:`): side by side on a desktop, the detail pushed over
  the list on a phone, where going back calls `onDetailClosed` (clear the
  selection there). An inbox or a file browser is one; do not build the
  two layouts yourself.

### A stack per destination, and URLs

An app with a bottom bar (or a rail, or a top bar of destinations) keeps a
stack of pages per destination, as iOS and Material apps do: a pushed page
slides in over its destination's root with a back button, the bar stays,
and switching destinations keeps each stack where it was. With URLs on the
web, use a router: `UnaApp.router` and `go_router`'s `StatefulShellRoute`.

- **The shell owns the app's chrome**: one `NavigationScaffold` (or a
  `Scaffold` with a `bottomNavigationBar`) with the destinations, the
  drawers, a FAB, a bottom sheet. Its `body` is the branches' navigators,
  in a `DestinationStack` so a switch animates. Give it no phone app bar
  (`showMobileAppBar: false`).
- **Each page owns its header**: its own `Scaffold` with its own `AppBar`
  or `SliverAppBar.large`, its banner and its content. Leave `leading`
  out: the bar shows the back button on a pushed page, and on a
  destination's root the menu button for the shell's drawer, which it
  finds on the scaffold around the navigator
  (`Scaffold.withDrawerOf(context, end: true)?.openEndDrawer()` for a
  button of your own). On iOS the edge swipe of a pushed page goes back;
  on a root page it opens the shell's drawer.
- **Every route returns an `UnaPage`** from `pageBuilder`, for una's
  transition and back gestures (go_router only knows Material's and
  Cupertino's apps; anything else gets no transition).
- The page's scaffold sits inside the shell's and is inset by the shell's
  bars through the `MediaQuery` padding, so a list scrolls under a
  floating bottom bar and stops above it.

```dart
final router = GoRouter(
  initialLocation: '/trips',
  routes: [
    StatefulShellRoute(
      builder: (context, state, shell) => NavigationScaffold(
        showMobileAppBar: false,
        destinations: destinations,
        selectedIndex: shell.currentIndex,
        // Again on the current destination: back to its root.
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        body: shell,
      ),
      navigatorContainerBuilder: (context, shell, children) =>
          DestinationStack(
            index: shell.currentIndex,
            builders: [for (final child in children) (_) => child],
          ),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/trips',
            pageBuilder: (context, state) =>
                UnaPage(key: state.pageKey, child: const TripsPage()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => UnaPage(
                  key: state.pageKey,
                  child: TripPage(id: state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ]),
        // …a branch per destination.
      ],
    ),
  ],
);

// A page: its own scaffold and bar; the back button comes by itself.
class TripPage extends StatelessWidget {
  // …
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(trip.name)),
    body: ListView(children: [/* … */]),
  );
}
```

`context.push('/trips/lofoten')` pushes in the current branch with the
address following; a link to `/trips/lofoten` opens the trip with a back
button to the list; the browser's back and forward walk the stack. A
route that should cover the bottom bar (a compose screen) takes the root
navigator's key as its `parentNavigatorKey`, and
`UnaPage(fullscreenDialog: true)` slides it up with a close button.

Without a router, `DestinationStack` with a `Navigator` per builder does
the same, minus the URLs.

## Tabs and segments

| Widget | Use it to |
| --- | --- |
| `Tabs` | Show one of several sections of content, with the tab list above it. |
| `TabBar` + `TabBarView` | The same, apart: the list in an `AppBar.bottom`, the pages in the body, sharing a `TabsController`. |
| `SegmentedControl` | Pick one of a few *values* (a filter, a mode), not a view. |
| `ToggleGroup` | Turn several options on or off. |

All of them are controlled: `value` and `onChanged` (or a shared
`TabsController` for a `TabBar` and its `TabBarView`). Tabs are data, not
widgets:

```dart
Tabs<String>(
  value: 'posts',
  onChanged: (value) {},
  tabs: const [
    Tab(value: 'posts', child: Text('Posts'), content: Text('Posts')),
    Tab(value: 'about', child: Text('About'), content: Text('About')),
  ],
)
```

`TabBarVariant.underline` (the `TabBar` default) is text tabs with a line
under the selected one; `TabBarVariant.segmented` (the `Tabs` default) is
a filled strip with a raised pill.

## Insets for floating things

Toasts and other floating UI stay clear of the bars through
`OverlayInsets`: a `Scaffold` reports the screen edges its bars cover, and
the `Toaster` (installed by `UnaApp`) lifts its toasts above them.
Something of your own that floats over the page reads the same value with
`OverlayInsets.watch(context)`.

See also: [scaffold.md](../components/scaffold.md),
[app-bar.md](../components/app-bar.md),
[sliver-app-bar.md](../components/sliver-app-bar.md),
[navigation-bar.md](../components/navigation-bar.md),
[sidebar.md](../components/sidebar.md),
[page-route.md](../components/page-route.md),
[list-detail-layout.md](../components/list-detail-layout.md),
[tab-bar.md](../components/tab-bar.md).
