import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/src/components/divider.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/raw_components/focusable.dart';
import 'package:una/src/raw_components/pressable.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/activation_keys.dart';
import 'package:una/src/utils/expand_reveal.dart';
import 'package:una/src/utils/extensions/text_style.dart';
import 'package:una/src/utils/gesture_detector.dart';
import 'package:una/src/utils/provider.dart';
import 'package:una/src/utils/spring.dart';

/// {@template UnaAccordionController}
/// A controller for managing the state of a [UnaAccordion] widget.
///
/// Supports both single `UnaAccordionController` and multiple item expansion
/// modes `UnaAccordionController.multiple`.
/// {@endtemplate}
class UnaAccordionController<T> extends ValueNotifier<List<T>> {
  /// {@macro UnaAccordionController}
  UnaAccordionController([T? value])
    : _variant = UnaAccordionVariant.single,
      super(List<T>.unmodifiable([?value]));

  /// Creates a controller for [UnaAccordion.multiple], where any number of
  /// items can be open at once. [value] lists the items open at the start.
  UnaAccordionController.multiple([List<T>? value])
    : _variant = UnaAccordionVariant.multiple,
      super(List<T>.unmodifiable(value ?? <T>[]));

  @override
  set value(List<T> newValue) {
    super.value = List<T>.unmodifiable(newValue);
  }

  final UnaAccordionVariant _variant;

  /// Toggles the expansion state of the item with the given value [v].
  ///
  /// In single mode, expands the item if it's not already expanded, or
  /// collapses it if it is. In multiple mode, adds or removes the item from the
  /// list of expanded items.
  void toggle(T v) {
    switch (_variant) {
      case UnaAccordionVariant.single:
        if (value.contains(v)) {
          value = <T>[];
        } else {
          value = <T>[v];
        }
      case UnaAccordionVariant.multiple:
        if (value.contains(v)) {
          value = value.toList()..remove(v);
        } else {
          value = value.toList()..add(v);
        }
    }
  }
}

/// Variants available for the [UnaAccordion] widget.
enum UnaAccordionVariant {
  /// Only one item can be open at a time. Opening an item closes the others.
  single,

  /// Any number of items can be open at once.
  multiple,
}

/// A customizable accordion widget that manages collapsible items.
///
/// The [UnaAccordion] widget allows users to expand and collapse items,
/// supporting either single or multiple open items at a time. Use
/// [UnaAccordion.multiple] for multiple open items or the default constructor
/// for single-item behavior. Items are defined using [UnaAccordionItem].
class UnaAccordion<T> extends StatefulWidget {
  /// Creates a single-type accordion where only one item can be expanded at a
  /// time.
  UnaAccordion({
    super.key,
    required this.children,
    T? initialValue,
    this.maintainState,
    this.controller,
  }) : variant = UnaAccordionVariant.single,
       initialValues = <T>[?initialValue],
       assert(
         controller == null ||
             controller._variant == UnaAccordionVariant.single,
         'Pass a single-mode UnaAccordionController to UnaAccordion(...)',
       );

  /// Creates a multiple-type accordion where multiple items can be expanded
  /// simultaneously.
  UnaAccordion.multiple({
    super.key,
    required this.children,
    this.initialValues,
    this.maintainState,
    this.controller,
  }) : variant = UnaAccordionVariant.multiple,
       assert(
         controller == null ||
             controller._variant == UnaAccordionVariant.multiple,
         'Pass a multiple-mode UnaAccordionController to '
         'UnaAccordion.multiple(...)',
       );

  /// {@template UnaAccordion.variant}
  /// The type of accordion, either [UnaAccordionVariant.single] or
  /// [UnaAccordionVariant.multiple].
  /// Determines whether only one or multiple items can be expanded at once.
  /// {@endtemplate}
  final UnaAccordionVariant variant;

  /// {@template UnaAccordion.children}
  /// The list of [UnaAccordionItem] widgets that make up the accordion's
  /// content. Each item can be expanded or collapsed independently based on
  /// [variant].
  /// {@endtemplate}
  final Iterable<Widget> children;

  /// {@template UnaAccordion.initialValues}
  /// The values of the items expanded at first: the `initialValue` of a
  /// [UnaAccordion], or every value of a [UnaAccordion.multiple].
  /// {@endtemplate}
  final List<T>? initialValues;

  /// {@template UnaAccordion.maintainState}
  /// Whether to maintain the state of closed items in the widget tree.
  /// If true, closed items remain built but hidden; if false, they are removed.
  /// {@endtemplate}
  final bool? maintainState;

  /// {@macro UnaAccordionController}
  final UnaAccordionController<T>? controller;

  @override
  State<UnaAccordion<T>> createState() => _AccordionState<T>();
}

/// The state of a [UnaAccordion].
///
/// Its items find it in the widget tree to read the controller and
/// [maintainState].
class _AccordionState<T> extends State<UnaAccordion<T>> {
  UnaAccordionController<T>? _controller;

  /// The controller in use: [UnaAccordion.controller] when given, otherwise
  /// an internal one created from [UnaAccordion.initialValues].
  UnaAccordionController<T> get effectiveController {
    if (widget.controller != null) return widget.controller!;
    if (_controller != null) return _controller!;
    return switch (widget.variant) {
      UnaAccordionVariant.single => _controller ??= UnaAccordionController<T>(
        widget.initialValues != null && widget.initialValues!.isNotEmpty
            ? widget.initialValues!.first
            : null,
      ),
      UnaAccordionVariant.multiple =>
        _controller ??= UnaAccordionController<T>.multiple(
          widget.initialValues,
        ),
    };
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant UnaAccordion<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Switched from internal to external controller: dispose internal.
    if (oldWidget.controller == null && widget.controller != null) {
      _controller?.dispose();
      _controller = null;
    }
    // Switched from external to internal or variant changed: recreate lazily.
    if ((oldWidget.controller != null && widget.controller == null) ||
        (oldWidget.variant != widget.variant && widget.controller == null)) {
      _controller?.dispose();
      _controller = null;
    }
  }

  /// Whether closed items stay in the tree.
  ///
  /// Resolves [UnaAccordion.maintainState], then the theme, then false.
  bool get maintainState {
    return widget.maintainState ??
        UnaTheme.of(context, listen: false).accordionTheme.maintainState ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Provider(
      data: this as _AccordionState<dynamic>,
      notifyUpdate: (_) => true,
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: widget.children.toList(),
        ),
      ),
    );
  }
}

/// An individual item within a [UnaAccordion], capable of being expanded or
/// collapsed.
///
/// Each item has a title and content, with customizable appearance and
/// animations.
class UnaAccordionItem<T> extends StatefulWidget {
  /// Creates an accordion item with a specific value, title, and content.
  const UnaAccordionItem({
    super.key,
    required this.value,
    required this.title,
    required this.child,
    this.separator,
    this.icon,
    this.padding,
    this.underlineTitleOnHover,
    this.titleStyle,
    this.focusNode,
    this.trailing,
  });

  /// {@template UnaAccordionItem.value}
  /// The unique value identifying this item within the accordion.
  /// Used to track its expansion state in the [_AccordionState].
  /// {@endtemplate}
  final T value;

  /// {@template UnaAccordionItem.title}
  /// The title widget of the item, typically a [Text] widget, displayed in the
  /// header.
  /// Styled by [titleStyle] or theme defaults.
  /// {@endtemplate}
  final Widget title;

  /// {@template UnaAccordionItem.child}
  /// The content widget displayed when the item is expanded. It opens and
  /// closes on the theme's `Motion.smooth` spring, which keeps its velocity
  /// when interrupted.
  /// {@endtemplate}
  final Widget child;

  /// {@template UnaAccordionItem.separator}
  /// The widget displayed below the item as a separator, defaults to a
  /// `UnaDivider` if null.
  /// {@endtemplate}
  final Widget? separator;

  /// {@template UnaAccordionItem.icon}
  /// The item's icon, a caret pointing down by default. It is shown in the
  /// header and turns half a turn as the item opens.
  /// {@endtemplate}
  final Widget? icon;

  /// {@template UnaAccordionItem.padding}
  /// Padding around the header content, defaults to vertical padding of 16 if
  /// not specified.
  /// Controls the spacing within the item's header.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template UnaAccordionItem.underlineTitleOnHover}
  /// Whether to underline the title when hovered, defaults to true if not
  /// specified.
  /// Enhances visual feedback on mouse hover.
  /// {@endtemplate}
  final bool? underlineTitleOnHover;

  /// {@template UnaAccordionItem.titleStyle}
  /// Style for the title text, overrides theme default if provided.
  /// Controls font size, weight, and other text properties of the
  /// [UnaAccordionItem.title].
  /// {@endtemplate}
  final TextStyle? titleStyle;

  /// {@template UnaAccordionItem.focusNode}
  /// The focus node for keyboard navigation, created internally if not
  /// provided.
  /// Enables focus handling and shortcuts like Enter key toggling.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template UnaAccordionItem.trailing}
  /// An action in the header, between the title and the chevron: a
  /// "Reset" link or a count badge. Taps on it do not toggle the item.
  /// {@endtemplate}
  final Widget? trailing;

  @override
  State<UnaAccordionItem<T>> createState() => _AccordionItemState<T>();
}

class _AccordionItemState<T> extends State<UnaAccordionItem<T>>
    with SingleTickerProviderStateMixin {
  final hovered = ValueNotifier(false);

  /// Whether the trigger shows its focus ring: focused, and focus is being
  /// shown (after a key, not a click), as `Focusable.visibleOnly` decides.
  final ringVisible = ValueNotifier(false);
  FocusNode? _focusNode;

  FocusNode get focusNode => widget.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _focusNode = FocusNode();
    focusNode.addListener(onFocusChange);
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void didUpdateWidget(covariant UnaAccordionItem<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Internal -> external: detach from internal, attach to external.
    if (oldWidget.focusNode == null && widget.focusNode != null) {
      _focusNode?.removeListener(onFocusChange);
      _focusNode?.dispose();
      _focusNode = null;
      widget.focusNode!.addListener(onFocusChange);
    }
    // External -> internal: detach from external, create internal, attach.
    if (oldWidget.focusNode != null && widget.focusNode == null) {
      oldWidget.focusNode!.removeListener(onFocusChange);
      _focusNode?.dispose();
      _focusNode = FocusNode();
      focusNode.addListener(onFocusChange);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    focusNode.removeListener(onFocusChange);
    _focusNode?.dispose();
    hovered.dispose();
    ringVisible.dispose();
    super.dispose();
  }

  void onFocusChange() {
    hovered.value = focusNode.hasFocus;
    _syncRing();
  }

  void _onHighlightMode(FocusHighlightMode mode) => _syncRing();

  void _syncRing() {
    ringVisible.value =
        focusNode.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
  }

  @override
  Widget build(BuildContext context) {
    final inherited =
        context.watch<_AccordionState<dynamic>>() as _AccordionState<T>;

    return ValueListenableBuilder(
      valueListenable: inherited.effectiveController,
      builder: (context, value, child) {
        final expanded = value.contains(widget.value);
        final theme = UnaTheme.of(context);
        final effectiveSeparator = widget.separator ?? const UnaDivider();

        // The content opens and the chevron turns on one spring.
        final motion = Motion.of(context);
        final spring = motion.smooth;

        final effectiveTitleStyle =
            (widget.titleStyle ??
                    theme.accordionTheme.titleStyle ??
                    theme.textTheme.list.copyWith(
                      fontWeight: FontWeight.w500,
                    ))
                .fallback(color: theme.colorScheme.foreground);

        final effectiveUnderlineTitleOnHover =
            widget.underlineTitleOnHover ??
            theme.accordionTheme.underlineTitleOnHover ??
            true;

        // The theme's icon is drawn as the default one is; an icon given
        // to the item itself is the caller's to size and colour.
        final effectiveIcon =
            widget.icon ??
            IconTheme.merge(
              data: IconThemeData(
                color: theme.colorScheme.foreground,
                size: 16,
              ),
              child:
                  theme.accordionTheme.icon ??
                  const PhosphorIcon(PhosphorIconsRegular.caretDown),
            );

        final effectivePadding =
            widget.padding ??
            theme.accordionTheme.padding ??
            const EdgeInsets.symmetric(vertical: 16);

        // A button that says whether its content is open, as a disclosure
        // is announced on the web.
        final header = Semantics(
          button: true,
          expanded: expanded,
          child: UnaGestureDetector(
            mouseCursor: SystemMouseCursors.click,
            onHover: (value) => hovered.value = value,
            behavior: HitTestBehavior.opaque,
            onTap: () => inherited.effectiveController.toggle(widget.value),
            // The ring goes round the whole trigger, chevron and all, as
            // the reference's `focus-visible:ring` does.
            child: ValueListenableBuilder(
              valueListenable: ringVisible,
              builder: (context, visible, child) => FocusRing(
                visible: visible,
                borderRadius: theme.radii.md,
                child: child!,
              ),
              child: Padding(
                padding: effectivePadding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CallbackShortcuts(
                        bindings: {
                          for (final trigger in activationKeys)
                            trigger: () {
                              inherited.effectiveController.toggle(
                                widget.value,
                              );
                            },
                        },
                        child: Focusable(
                          focusNode: focusNode,
                          // Installs the rule the ring above follows.
                          visibleOnly: true,
                          builder: (context, focused, child) {
                            return ValueListenableBuilder(
                              valueListenable: hovered,
                              builder: (context, hovered, child) {
                                return DefaultTextStyle(
                                  style: effectiveTitleStyle.copyWith(
                                    decoration:
                                        hovered &&
                                            effectiveUnderlineTitleOnHover
                                        ? TextDecoration.underline
                                        : null,
                                  ),
                                  child: child!,
                                );
                              },
                              child: widget.title,
                            );
                          },
                        ),
                      ),
                    ),
                    if (widget.trailing != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 8,
                          end: 8,
                        ),
                        // Its own gesture arena entry, so a tap on the
                        // action does not also toggle the item.
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {},
                          child: widget.trailing,
                        ),
                      ),
                    // The chevron turns on the same spring as the content
                    // opens.
                    SpringBuilder(
                      value: expanded ? 1 : 0,
                      spring: spring,
                      builder: (context, t, child) => Transform.rotate(
                        angle: t * math.pi,
                        child: child,
                      ),
                      child: effectiveIcon,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SpringBuilder(
              value: expanded ? 1 : 0,
              spring: spring,
              builder: (context, t, child) {
                // Gone once fully closed, unless its state is to be kept.
                if (t <= 0 && !expanded && !inherited.maintainState) {
                  return const SizedBox.shrink();
                }
                return ExpandReveal(
                  factor: t,
                  travel: motion.overlayTravel,
                  alignment: Alignment.topCenter,
                  child: child!,
                );
              },
              // Kept while closed, it is still not there to be used: not a
              // Tab stop, not a target and not read out.
              child: ExcludeFocus(
                excluding: !expanded,
                child: IgnorePointer(
                  ignoring: !expanded,
                  child: ExcludeSemantics(
                    excluding: !expanded,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
            effectiveSeparator,
          ],
        );
      },
    );
  }
}
