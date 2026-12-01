import 'package:flutter/widgets.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/debug_check.dart';
import 'package:una/src/utils/expand_reveal.dart';

/// Controls the open state of a [UnaCollapsible].
class UnaCollapsibleController extends ChangeNotifier {
  /// Creates a controller. [isOpen] sets whether the content starts shown.
  UnaCollapsibleController({bool isOpen = false}) : _open = isOpen;

  bool _open;

  /// Whether the collapsible's content is currently shown.
  bool get isOpen => _open;

  /// Shows the content.
  void open() => setOpen(true);

  /// Hides the content.
  void close() => setOpen(false);

  /// Shows the content if hidden, hides it if shown.
  void toggle() => setOpen(!_open);

  /// Shows the content when [open] is true and hides it otherwise.
  void setOpen(bool open) {
    if (_open == open) return;
    _open = open;
    notifyListeners();
  }
}

/// Builds the trigger of a [UnaCollapsible].
///
/// [open] is the current state and [toggle] flips it.
typedef UnaCollapsibleTriggerBuilder = Widget Function(
  BuildContext context,
  bool open,
  VoidCallback toggle,
);

/// {@template UnaCollapsible}
/// An expandable/collapsible section.
///
/// Mirrors shadcn/ui's `Collapsible`: the primitive underneath an accordion,
/// for when you want a single independently-toggled region rather than a set
/// of them.
///
/// ```dart
/// UnaCollapsible(
///   trigger: (context, open, toggle) => UnaButton.ghost(
///     onPressed: toggle,
///     child: Text(open ? 'Hide' : 'Show'),
///   ),
///   child: const Text('Content'),
/// )
/// ```
///
/// For a group of sections where opening one closes the others, use
/// `UnaAccordion` instead.
/// {@endtemplate}
class UnaCollapsible extends StatefulWidget {
  /// {@macro UnaCollapsible}
  const UnaCollapsible({
    super.key,
    required this.child,
    this.trigger,
    this.controller,
    this.open,
    this.initiallyOpen = false,
    this.onOpenChanged,
    this.crossAxisAlignment,
    this.maintainState = false,
  }) : assert(
         controller == null || open == null,
         'Give a controller or open, not both',
       ),
       assert(
         open == null || !initiallyOpen,
         'Cannot provide both open and initiallyOpen',
       );

  /// The collapsible content.
  final Widget child;

  /// Builds the always-visible trigger.
  ///
  /// Receives the current open state and a callback that flips it, so a
  /// trigger placed here needs no [controller] of its own.
  ///
  /// Optional: leave it null and drive the collapsible from a [controller] when
  /// the trigger lives elsewhere in your layout.
  final UnaCollapsibleTriggerBuilder? trigger;

  /// An external controller for the open state.
  ///
  /// When null an internal one is created, seeded from [initiallyOpen] or
  /// [open].
  final UnaCollapsibleController? controller;

  /// Whether the content is shown, for a parent that holds that state
  /// itself. Non-null, the collapsible is controlled: the [trigger]'s
  /// toggle only calls [onOpenChanged], and the content opens and closes
  /// when the parent changes this value. Null leaves the state to the
  /// collapsible, or to its [controller].
  final bool? open;

  /// Whether the collapsible starts open, when neither [open] nor a
  /// [controller] says.
  final bool initiallyOpen;

  /// Called whenever the open state changes, and, when [open] is set, with
  /// the state the [trigger] asks for.
  final ValueChanged<bool>? onOpenChanged;

  /// {@template UnaCollapsible.crossAxisAlignment}
  /// How the trigger and content are aligned horizontally.
  /// {@endtemplate}
  final CrossAxisAlignment? crossAxisAlignment;

  /// Whether the collapsed content stays in the tree.
  ///
  /// Defaults to `false`, which keeps state out of memory. Set to `true` when
  /// the content holds scroll position or form state worth preserving.
  final bool maintainState;

  @override
  State<UnaCollapsible> createState() => _CollapsibleState();
}

/// The state of a [UnaCollapsible].
class _CollapsibleState extends State<UnaCollapsible>
    with SingleTickerProviderStateMixin {
  UnaCollapsibleController? _internalController;

  /// The controller in use: [UnaCollapsible.controller] when given, otherwise
  /// an internal one.
  UnaCollapsibleController get controller =>
      widget.controller ?? _internalController!;

  late final AnimationController _animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: controller.isOpen ? 1 : 0,
  );

  late final CurvedAnimation _sizeFactor = CurvedAnimation(
    parent: _animationController,
    curve: Curves.easeInOut,
  );

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = UnaCollapsibleController(
        isOpen: widget.open ?? widget.initiallyOpen,
      );
    }
    controller.addListener(_onOpenChanged);
  }

  @override
  void didUpdateWidget(UnaCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent's own changes are not reported back to it.
    _followingParent = true;
    try {
      if (widget.controller != oldWidget.controller) {
        (oldWidget.controller ?? _internalController)?.removeListener(
          _onOpenChanged,
        );
        if (widget.controller == null) {
          _internalController ??= UnaCollapsibleController(
            isOpen: oldWidget.controller?.isOpen ?? widget.initiallyOpen,
          );
        }
        controller.addListener(_onOpenChanged);
        _onOpenChanged();
      }
      if (widget.open != null) controller.setOpen(widget.open!);
    } finally {
      _followingParent = false;
    }
  }

  /// Whether the controller is being changed for the parent, in
  /// [didUpdateWidget].
  bool _followingParent = false;

  /// The trigger's toggle: asks the parent when it holds the state.
  void _toggle() {
    final open = widget.open;
    if (open == null) return controller.toggle();
    widget.onOpenChanged?.call(!open);
  }

  @override
  void dispose() {
    controller.removeListener(_onOpenChanged);
    _internalController?.dispose();
    _sizeFactor.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onOpenChanged() {
    if (controller.isOpen) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
    if (!_followingParent && widget.open == null) {
      widget.onOpenChanged?.call(controller.isOpen);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasTheme(context));
    final theme = UnaTheme.of(context);
    final collapsibleTheme = theme.collapsibleTheme;

    // Open and shut on the surface spring, for as long as it takes to
    // settle.
    final motion = Motion.of(context);
    final curve = motion.smooth.curve;
    _animationController.duration = motion.smooth.settleDuration;
    _sizeFactor
      ..curve = curve
      // Flipped, the same curve decelerates into the closed state too
      // instead of running backwards and stopping dead.
      ..reverseCurve = curve.flipped;

    final effectiveCrossAxisAlignment =
        widget.crossAxisAlignment ??
        collapsibleTheme.crossAxisAlignment ??
        CrossAxisAlignment.stretch;

    final open = controller.isOpen;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: effectiveCrossAxisAlignment,
      children: [
        if (widget.trigger != null)
          // One node: the trigger, saying whether its content is open, as
          // a disclosure button is announced on the web.
          MergeSemantics(
            child: Semantics(
              expanded: open,
              child: widget.trigger!(context, open, _toggle),
            ),
          ),
        AnimatedBuilder(
          animation: _sizeFactor,
          builder: (context, child) {
            // Skip building the content entirely while fully collapsed,
            // unless the caller asked to keep its state.
            if (_sizeFactor.value == 0 && !widget.maintainState) {
              return const SizedBox.shrink();
            }
            // Anchored to the top start: only the height animates, and the
            // content fades in as it is uncovered.
            return ExpandReveal(
              factor: _sizeFactor.value,
              travel: motion.overlayTravel,
              child: child!,
            );
          },
          // Kept while closing (or closed, with maintainState), it is not
          // there to be used: not a Tab stop, not a target, not read out.
          child: ExcludeFocus(
            excluding: !open,
            child: IgnorePointer(
              ignoring: !open,
              child: ExcludeSemantics(
                excluding: !open,
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
