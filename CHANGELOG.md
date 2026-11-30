## 0.1.0

The first release of `una`, a Flutter design system forked from
[`shad`](https://pub.dev/packages/shad) 1.0.2, with its own default look,
Flutter's vocabulary, form factors, motion, Liquid Glass on Apple platforms
and many new components. It needs Flutter 3.50 or later (Dart 3.14).
The example app is the component library, at
<https://unakit.dev/>; the source is at
<https://github.com/serverpod/una>.

### Changed from shad

#### Names and vocabulary

- **The `Shad` prefix is gone**: `ShadButton` → `Button`, `ShadTheme.of` →
  `Theme.of`, `ShadThemeData` → `ThemeData`. Names that would clash with
  Flutter's widgets layer take a `Una` prefix: `UnaApp`, `UnaRow`,
  `UnaColumn`, `UnaPadding`, `UnaForm`, `UnaFormField`, `UnaTable`,
  `UnaBorder`, `UnaDecoration`, `UnaGestureDetector`, `UnaRadioGroup`,
  `UnaPageRoute` and a few more.
- **Flutter names where they exist**: `ShadInput` → `TextField`,
  `ShadInputFormField` → `TextFormField`, `ShadInputOTP` → `OtpField`,
  `ShadSeparator` → `Divider`, `ShadProgress` → `ProgressBar`, `ShadOption`
  → `SelectOption`, `ShadContextMenuItem` → `MenuItem`. Their themes follow
  (`ThemeData.textFieldTheme`, `dividerTheme`, `progressBarTheme`, …).
- **Everything `@Deprecated` in shad 1.0 is removed**, and there are no
  deprecation shims for the renames below.
- **Flutter's `WidgetState`**: `ShadState` and `ShadStatesController` are
  gone; `Button`, `IconButton` and `Toggle` take a `WidgetStatesController`
  (which changes its `value` set in place).
- `ShadAppType.shadcn` → `UnaAppType.standard`.
- **No `.raw` constructors**: `Button`, `IconButton`, `Badge`, `Toggle`,
  `Dialog`, `Alert`, `UnaTableCell` and `MenuItem` take `variant:`; the named
  constructors are shortcuts. `Select` takes `SelectVariant.primary`/`search`,
  `Select.multiple` `multiple`/`multipleWithSearch`. `Divider()` is
  horizontal.
- **`borderRadius` for a `BorderRadius`** on `Card`, `Dialog`, `Divider`,
  `Menubar`, `SelectOption`, `Skeleton`, `Sheet`, their themes and
  `UnaBorder`; named corners follow (`Command.itemBorderRadius`,
  `CalendarTheme.dayButtonBorderRadius`, …). `ThemeData.radius` stays.
- `cursor` → `mouseCursor` (`Button`, `IconButton`, `UnaGestureDetector`,
  their themes, `MenubarTheme.buttonMouseCursor`, `TabsTheme.tabMouseCursor`);
  `onHoverChange` → `onHover`.
- **Open state**: `visible:` → `open:` on `Popover`, `ContextMenu` and
  `ContextMenuRegion`; `onOpenChange` → `onOpenChanged`;
  `SidebarScaffold.defaultOpen` → `initiallyOpen`, its `child` → `body`.
  Controllers have `isOpen`, `open()`, `close()`, `toggle()`, `setOpen()`:
  `PopoverController.show`/`hide` → `open`/`close`;
  `SidebarController.openMobile` → `isMobileOpen` (`openMobile()`,
  `closeMobile()`, `toggleMobile()`, `setMobileOpen()`), and its
  `toggle(isMobile:)` → `toggle()`.
- `onPressed` → `onTap` on `Card`, `TextField`, `Textarea`, `Select` and their
  form fields; `onPressedAlwaysCalled`/`onPressedOutside` →
  `onTapAlwaysCalled`/`onTapOutside`.
- **Icons are widgets**: `AccordionItem.iconData`,
  `ResizablePanelGroup.handleIconData` and `Dialog.closeIconData` are gone;
  `AccordionTheme.icon`, `ResizableTheme.handleIcon` and the calendar's
  navigation icons are const widgets.
- **No `textDirection` parameters** (`Alert`, `Breadcrumb`, `Button`,
  `ResizablePanelGroup`, `RovingFocus`, their themes, `SelectOption.direction`):
  use a `Directionality`.
- **Smaller renames**: `Popover(popover:)` → `builder:`;
  `Command.onItemSelected` → `onSelected`; `ProgressBar.semanticsLabel`/
  `semanticsValue` → `semanticLabel`/`semanticValue`,
  `backgroundColor`/`minHeight` → `trackColor`/`height`;
  `SidebarMenuButton.isActive`/`SidebarMenuSubButton.isActive` → `selected`;
  `Calendar.hideNavigation`/`hideWeekdayNames` →
  `showNavigation`/`showWeekdayNames`; `Disabled(disabled:)` →
  `Disabled(enabled:)`; `sublabel` → `description` and `direction` →
  `controlAffinity` on checkboxes, radios and switches.
- **No longer exported**: state classes (`AccordionState`,
  `CollapsibleState`, `ContextMenuState`, `CommandState`, `OtpFieldState`,
  `SelectState`, `*FormFieldState`), `MouseAreaSurface`, `PopoverTapGroups`,
  `DefaultResizeGrip`, `PanelInfo`, `ResizeResult`,
  `IndeterminateProgressBar` and `DeterminateProgressBar`.

#### Look and theme

- **A new default look**: `ThemeData()` is the `fluid` style on the Slate
  scheme. For the classic shadcn/ui look pass `style: StyleTokens.crisp`,
  `colorScheme: const GraphiteColorScheme.light()`.
- **Four styles**: `fluid` (default), `crisp`, `pebble` and `sharp` (from
  shadcn's Nova, Maia and Lyra); any token can be set with
  `StyleTokens.copyWith`.
- **Seven colour schemes**: Slate (default), Ocean, Graphite, Forest, Iris,
  Ember and Rose (`ColorSchemes`, `SlateColorScheme`, …), light and dark.
  `BlueColorScheme`, `NeutralColorScheme`, `ZincColorScheme`,
  `StoneColorScheme`, `AccentScheme` and `applyAccentScheme` are gone: use
  `copyWith`, `ColorScheme.applyAccent` or `ColorScheme.fromSeed`.
- **Icons are Phosphor**, not Lucide, bundled in six weights
  (`PhosphorIconsRegular`, `PhosphorIconsBold`, `PhosphorIconsFill`,
  `PhosphorIconsLight`, `PhosphorIconsThin`, `PhosphorIconsDuotone`). In a
  test, find them with `find.bySubtype<Icon>()`.
- **Floating surfaces are glass in `fluid`** (popovers, menus, select lists,
  the command palette, tooltips, toasts); `ThemeData.menuTranslucent` is
  three-state (null follows the style). Menu highlights are a wash of the
  menu's foreground, and `MenuAccent.bold` no longer rewrites the scheme's
  accent.
- Table rows have a faint hover and a tinted selection
  (`TableTheme.rowHoverColor`, `rowSelectedColor`, `footerColor`,
  `footerHoverColor`).
- `UnaApp` cross-fades a theme change (`CrossFadeTheme`) instead of
  interpolating it.
- A custom `ThemeVariant` implements every component theme, and
  `TextTheme.custom` requires a `caption` style.

#### Motion

- **Motion comes from the theme, and `flutter_animate` is gone.** Removed:
  `effects`/`iconEffects`, `reverseDuration`, `popoverReverseDuration`, and
  `duration`/`curve` on overlays, accordion, collapsible, checkbox, radio,
  switch and their themes; `showDialog(animateIn:, animateOut:, variant:)`
  and `DialogTheme.animateIn`/`animateOut`; the toast motion parameters;
  `EntranceEffect`, `SizeEffect`, `PaddingEffect`, `AnimEffect` and the
  `flutter_animate` re-export. Use `ThemeData(motion:)` (`Motion.none` for
  none).
- Controls scale slightly while pressed (`ButtonTheme(pressScale: 1)` turns
  it off), overlays grow from their anchor, tabs and menubar triggers share
  one travelling indicator, and `UnaPageRoute` slides as the platform's push
  does.

#### Buttons and pressing

- **One `style`**: `Button`, `IconButton` and `Toggle` take a `ButtonTheme`
  (`ToggleTheme`) merged over the variant's in place of some thirty colour,
  size and decoration parameters; `MenuItem` (`ContextMenuTheme`), `Card`
  (`CardTheme`), `Dialog` and `Sheet` likewise.
- **A label wider than its button ends in an ellipsis** instead of
  overflowing: `Button` lays its `child` out in the room that is left.
- **Rarer gestures are a `UnaGestureDetector` around the button**.
  `hoverStrategies`, `longPressDuration`, `HoverStrategies`, `HoverStrategy`,
  `ThemeData.hoverStrategies` and `Button.canRequestFocus` are gone.
- A `Button` or `IconButton` with no `onPressed`, no `onLongPress` and not
  loading is disabled. `ButtonSize.icon` is removed: use `IconButton`.
- **`Badge` is a static pill**: `onPressed`, `enabled`,
  `hoverBackgroundColor` and `mouseCursor` are gone (use a `Chip`); `shape`
  → `borderRadius`; `BadgeTheme.borderColor`.
- `UnaGestureDetector` reports true global positions (the shad #319
  workaround is gone).
- Focus shows only after the keyboard is used, as CSS's `:focus-visible`.

#### Overlays

- **One `PopoverController`** for popovers, context menus, tooltips and
  hover cards; `TooltipController` and `UnaContextMenuController` are gone,
  `showAt` → `openAt`.
- **Tap-region plumbing is internal**: `Popover.areaGroupId`,
  `useSameGroupIdForChild`, the context menus' `groupId`, `onHoverArea` and
  tap callbacks, and `groupId` on `Select`, `Calendar` and `TimeField` are
  gone (`Popover.groupId` stays), as is `Popover.focusNode`.
- **Dialogs and sheets have no close button by default**: pass
  `showCloseButton: true` (`closeIcon`, `closeButton`), or set it on the
  theme; `onDismissed` reports a close. `expandActionsWhenTiny` and
  `removeBorderRadiusWhenTiny` are gone.
- **One toast system**: `ShadSonner` and `ShadToaster` are one `Toaster` that
  `UnaApp` provides; `Toaster.of(context).show(Toast(...))` returns an id
  for `update` and `dismiss`. `ToastVariant` is `neutral`, `success`,
  `warning`, `destructive` or `loading`; `Toast.destructive` and `Toast.raw`
  are gone; `ThemeData.toastTheme`/`toasterTheme` replace
  `primaryToastTheme`, `destructiveToastTheme` and `sonnerTheme`. Toasts
  have no close button: swipe, F6 and Escape.
- **Sheets rest on detents**: `Sheet(detents:)` (`SheetDetent.content`,
  `medium`, `large`, `full`, `fraction`, `height`) with a `SheetController`
  replaces `expandable`, `initialSize`, `minSize`, `maxSize`, `snap*`,
  `isScrollControlled`, `animationController`, `dragHandleBuilder` and
  `onSizeChanged`. `showSheet` takes `dismissible` (was `isDismissible`) and
  a `builder` that returns the `Sheet`.
- `MenubarItem` takes only `child`, `items`, `leading`, `trailing`,
  `enabled` and `focusNode`. `Select` has no scroll chevrons
  (`showScrollToTopChevron`, `showScrollToBottomChevron`).

#### Inputs and pickers

- **Value controls are controlled** (`value` + `onChanged`, or
  `initialValue`): the controllers of `Slider`, `RangeSlider`,
  `UnaRadioGroup` (`RadioController`), `ToggleGroup`
  (`ToggleGroupController`) and `Select` (`SelectController`) are gone;
  `Select.popoverController` → `controller`, `Slider.label` →
  `semanticLabel`, `Calendar.selected`/`DatePicker.selected` → `value`,
  `Calendar.fromMonth`/`toMonth` → `min`/`max`.
- **One value, or a set**: unnamed `Select`, `Calendar` and `ToggleGroup`
  hold one value, `.multiple` a set (`values`, `initialValues`,
  `onValuesChanged`); `Accordion.multiple` takes `initialValues`.
  `ToggleGroup` takes `items` (was `children`) and `variant` (was
  `toggleVariant`); `ToggleGroupVariant` is gone. `allowDeselection` is
  shared by selects, toggle groups and pickers.
- A null callback disables a `ToggleGroup`, `UnaRadioGroup` or `Select`.
- **Pickers**: the inline time picker is `TimeField` (`TimeFormField`);
  `TimePicker` opens it in a popover, or wheels on a phone.
  `DatePicker.range` → `DateRangePicker`. `TimePickerController`,
  `TimePickerField`, `TimePickerVariant`, `DatePicker.raw` and
  `DatePickerVariant` are gone; `closeOnSelection` defaults to true;
  `TimeOfDay` has no `period`. Picker triggers look like a text field
  unless given a `variant:`.
- Text fields on a touch screen have selection handles, a toolbar and a
  magnifier by default.
- **Tabs are value-based**: `TabBar<T>` takes `tabs: [Tab(value:, child:)]`,
  `value` and `onChanged`, and `Tab` is a data class. `Tabs<T>` lost
  `tabsGap`, `dragStartBehavior`, `physics`, `padding`, `decoration`,
  `tabBarConstraints` and `contentConstraints`; `TabsController.selected` →
  `value`; `TabsTheme.tabBarAlignment` → `tabAlignment`.

### Added

- **App structure**: form factors (`UnaApp(formFactor:)`,
  `ThemeData.formFactor`, `FormFactorBuilder`); `GapSize`, `Gap`,
  `PageContainer`, `ThemeData.layoutTheme`; `Scaffold` (bars over the body,
  `drawer`, `endDrawer`, `banner`, `footer`, `bottomSheet`,
  `floatingActionButton`, `Scaffold.withDrawerOf`); `AppBar`
  (`translucent` and `AppBarTheme.translucent`: frosted or opaque, on
  una's own bar and on Liquid Glass; `surfaceBuilder`, a background of the
  app's own built from an `AppBarSurfaceState`; `AppBar.usesLiquidGlass`),
  `SliverAppBar` (with no title only its buttons while the page is at its
  top, as discs on una's own bar, and its surface once the page scrolls
  under it), `SliverAppBar.large` (bare until its title is in the
  toolbar; `largeTitleStyle`),
  `BackButton`, `CloseButton`, `FloatingActionButton`, `Toolbar`,
  `ListDetailLayout`, `OverlayInsets`.
- **Navigation**: `NavigationScaffold` (`layout`: `NavigationLayout.auto`,
  `bottomBar`, `topBar`, `rail`; `showBottomBar`, `bottomBarBuilder`,
  `mobileAppBar`, `mobileActions`, `showMobileAppBar`, `railExtended`,
  `railTrailing`, and `Scaffold`'s `drawer`, `endDrawer`,
  `floatingActionButton`, `banner`, `footer`, `bottomSheet`),
  `NavigationBar`, a floating `BottomNavigationBar`, `NavigationDestination`,
  `NavigationAction`, `DestinationStack`, `NavigationMenu`, `TabBarView`,
  `RestorableTabsController`, `SegmentedControl`; back gestures on
  `UnaPageRoute` (iOS swipe, Android predictive back) and `UnaPage`.
- **Overlays**: `ActionSheet`, `showActionSheet`, `HoverCard`,
  `Popover(showArrow:)`, `Popover.requestFocus`, `showMenu`;
  `MenuCheckboxItem`, `MenuRadioGroup`, `MenuRadioItem`, `MenuLabel`,
  `MenuDivider`, `MenuShortcut`; `Sheet` from any edge and inline.
- **Inputs**: `TextField(clearable:, revealable:, showCounter:)`,
  `TextField.password`, `SearchField`, `showSearch`, `Autocomplete`,
  `NumberField`, `TagField`, `DateField`, `Rating`, `ColorPicker`,
  `ColorPickerButton`, `WheelPicker`, `TimeWheelPicker`, `DateWheelPicker`,
  `Chip`, `ChipGroup`, `Checkbox(tristate:)`, `OtpField(obscureText:)`,
  `ControlSize.sm`, touch text selection (`UnaTextSelectionControls`,
  `TextMagnifier`, `SelectionArea`), pickers in a sheet on a phone
  (`PickerPresentation`), and form fields for the new controls.
- **Lists and data**: `ListTile`, `ListSection`, `SliverListSection`,
  `SwitchListTile`, `CheckboxListTile`, `RadioListTile`, `ExpansionTile`,
  `SwipeActions`, `RefreshIndicator`, `Carousel`, `PageIndicator`,
  `ReorderableListView`, `Board`, `ChatList`, `ChatBubble`,
  `TypingIndicator`, `StreamingText`, `DataTableController.remote`,
  `AvatarGroup`, `IconTile`, `StatTile`, `Timeline`, `IndicatorBadge`,
  `Empty`, `Stepper`, `ResizableController.setSizes`.
- **Charts**: `LineChart`, `BarChart`, `DonutChart`, `Sparkline`,
  `ChartLegend`, `ChartTheme`, and `ChartPalette`
  (`ThemeData(chartPalette:)`).
- **Buttons and feedback**: `Button(loading:)`, `ButtonVariant.glass`,
  `ButtonGroup`, `Pressable`, `FocusRing`, `AlertVariant.success`/`warning`/
  `info`, `ProgressRing`, `SpinnerVariant` (`ring` and `una`, a ring of dots
  with a wave running round it), `Skeleton.avatar`, `SkeletonText`,
  `SkeletonCard` and more, `RevealImage`, `LicensePage`.
- **Theming**: `ColorScheme.fromSeed`, `ColorScheme.applyAccent`, colour
  tokens `tint`, `foregroundSubtle`, `success`, `warning`, `borderStrong`,
  `accentBorder` and `bar`; `Glass`, `Backdrop` and glass style tokens
  (`CardTheme(blur:)` frosts cards); `RadiusScale`, `TextTheme.caption`.
- **Motion**: `Motion` (`lively`, `calm`, `none`) on the style,
  `Motion.of(context)` honouring reduced motion, and its building blocks
  (`MotionSpring`, `SpringController`, `SpringBuilder`, `PressScale`,
  `MovingIndicator`, `Entrance`, `PopIn`, `AnimatedFill`, …).
- **Liquid Glass** on iOS and macOS, natively and in a browser, through
  [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets):
  bars, floating surfaces, dialogs, sheets, `Switch`, `Slider` and
  `SegmentedControl`. `ThemeData(liquidGlass: LiquidGlassTheme(mode:))`
  with `LiquidGlassMode.auto`, `always` or `never`, overridable per
  component theme; `LiquidGlass.initialize()` before `runApp`. The soft
  scroll edge under a glass bar with no title, and a docked bottom bar's,
  is a blur of the page and nothing over it: no wash of the page colour.
- **Icons and utilities**: `PhosphorIcon` keeps a small icon's line weight
  (`PhosphorIconTheme`); `Haptics` (`ThemeData(haptics: false)`);
  `DismissShortcut`, `isShownOnTop`, `Focusable.visibleOnly`.
- **Accessibility and localisation**: semantics roles and names on menus,
  tabs, dialogs, landmarks, sliders and pickers; fields named through
  `semanticLabel` or `InputDecoratorScope`; English `UnaLocalizations`
  strings for every new widget, which the other locales fall back to.

### Fixed

- Popovers, menus, select lists, date pickers and tooltips stayed on screen
  when their anchor was hidden (`IndexedStack`, `Offstage`, an `Opacity` of
  zero, a kept-alive page).
- A context menu at a point, `showMenu` and `showPopover(anchorRect:)`
  opened in the wrong place inside a nested navigator; an overlay moved to
  stay on screen touched the edge.
- Escape in a submenu took three presses; the Escape that closed a popover,
  tooltip or select was reported as unhandled.
- On the web, Enter did not activate buttons, checkboxes, radios, switches
  or accordion triggers, and arrow keys did not walk a menu or select.
- A failed validation on an OTP, radio-group, time-picker or date-picker
  form field moved the focus to a node no widget owned.
- Labels were cut off at larger text sizes in tabs, small buttons, toggles
  and calendar cells; the calendar, `Slider` and `RangeSlider` did not
  mirror right to left.
- The date picker showed an empty row above the first week in a popover; a
  calendar whose value was set to null from outside kept its selection.
- A disabled `Button` was dimmed by a fixed half instead of
  `ThemeData.disabledOpacity`; `ButtonTheme.pressedOffset` was a fraction of
  the width; an `IconButton` ignored its variant's size; buttons were not
  one semantics node.
- Hover and selection fills flashed darker midway.
- `ProgressBar` threw when it went indeterminate a second time;
  `Tabs(restorationId:)` threw for non-primitive values and
  `Tabs(expandContent: true)` in a scroll view.
- `SidebarScaffold`'s shortcut acted under a dialog and took Ctrl+B from
  text fields; it is ⌘B on Apple platforms, Ctrl+B elsewhere.
- An uncontrolled `Select.multiple` lost its choice when rebuilt;
  `Select.withSearch` with a custom search field ignored Space and Enter.
- A menubar menu closed by a choice or Escape left the menubar open; a
  `ContextMenu` open from its first build did not take the focus;
  `ContextMenuTheme.subMenuPadding` did not reach submenus; a `Popover`
  could not switch between `controller:` and `open:`.
- Resetting a `UnaForm` called `onChanged` and `onReset` twice.
- A slider thumb jumped when grabbed off-centre, and a sideways swipe in a
  pager moved the page rather than the thumb.
- A sheet's barrier did not lighten while dragged; a dialog's barrier blur
  popped in at the end; a dialog's actions in a `Wrap` did not fill a
  phone's width.
- A field with a custom border radius kept a focus ring of the theme's
  radius; merging a `UnaRoundedSuperellipseBorder` dropped its `offset` and
  `padding`.
- Table hover was far too dark on a translucent `muted`, `UnaTable.list`
  never repainted its hover, and the `DataTable` selection count was not
  localised.
- `SelectOption.hoveredBackgroundColor` was ignored; a controlled
  `ToggleGroup` called `setState` during build; a tooltip re-hovered while
  leaving disappeared anyway.
- A narrow `Dialog`, an open `Tooltip` and a `UnaApp` with no theme derived
  the theme on every build, and `Spinner` rebuilt on every frame.
- Keyboard and assistive technology (reviewed against WAI-ARIA and WCAG 2.2
  AA): checkboxes, switches and radios are one node with their label;
  radio and toggle groups and the calendar are one Tab stop walked with the
  arrows; sliders take Home, End and Page Up/Down; selects, the accordion,
  sortable `DataTable` headers, dialogs, tooltips, menus and the menubar
  follow their ARIA patterns; collapsed content is out of the Tab order;
  `ContextMenuRegion` opens from the Menu key or Shift+F10.
