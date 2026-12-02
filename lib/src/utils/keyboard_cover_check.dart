import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/src/components/keyboard_avoider.dart';

/// In debug builds, says so once when the text field in [child] has the
/// focus and its caret is behind the software keyboard: the screen was
/// built with nothing to scroll the field into view, or with a scroll view
/// that reaches under the keys.
///
/// It looks once the keyboard has stopped moving, so a field on its way
/// into view is not reported. `KeyboardAvoider.debugCheckCoveredFields`
/// turns it off.
class KeyboardCoverCheck extends StatefulWidget {
  /// Watches the text field in [child].
  const KeyboardCoverCheck({
    required this.focusNode,
    required this.caretRect,
    required this.child,
    this.label,
    super.key,
  });

  /// The field's focus node.
  final FocusNode focusNode;

  /// The caret in global coordinates, or null while there is none.
  final ValueGetter<Rect?> caretRect;

  /// The field's name, for the message.
  final String? label;

  /// The text field.
  final Widget child;

  /// How long the keyboard has to have been still before the field is
  /// looked at.
  static const settle = Duration(milliseconds: 500);

  @override
  State<KeyboardCoverCheck> createState() => _KeyboardCoverCheckState();
}

class _KeyboardCoverCheckState extends State<KeyboardCoverCheck>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_schedule);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(KeyboardCoverCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode.removeListener(_schedule);
      widget.focusNode.addListener(_schedule);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.focusNode.removeListener(_schedule);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _schedule();

  double get _keyboard {
    final view = View.maybeOf(context);
    return view == null ? 0 : view.viewInsets.bottom / view.devicePixelRatio;
  }

  /// Looks once the keyboard has been still for a while. No timer is
  /// started without a keyboard, which is every desktop and nearly every
  /// test.
  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (_reported ||
        !mounted ||
        !KeyboardAvoider.debugCheckCoveredFields ||
        !widget.focusNode.hasFocus ||
        _keyboard <= 0) {
      return;
    }
    _timer = Timer(KeyboardCoverCheck.settle, _check);
  }

  void _check() {
    _timer = null;
    if (!mounted || _reported || !widget.focusNode.hasFocus) return;
    final keyboard = _keyboard;
    if (keyboard <= 0) return;
    final view = View.of(context);
    final keyboardTop =
        view.physicalSize.height / view.devicePixelRatio - keyboard;

    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final caret =
        widget.caretRect() ?? (box.localToGlobal(Offset.zero) & box.size);
    // The line being typed on has to show: its middle is the least of it.
    if (caret.center.dy <= keyboardTop) return;

    _reported = true;
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    final viewport = scrollable?.context.findRenderObject();
    final String cause;
    if (scrollable == null) {
      cause =
          'No vertical scroll view contains the field, so nothing can bring '
          'it into view. Put the content of the screen in a '
          'UnaPageContainer(scrollable: true), a ListView or a '
          'SingleChildScrollView.';
    } else if (viewport is RenderBox &&
        viewport.attached &&
        viewport.hasSize &&
        viewport.localToGlobal(viewport.size.bottomLeft(Offset.zero)).dy >
            keyboardTop + 1) {
      cause =
          'The scroll view around the field reaches under the keyboard, so '
          'the field is "visible" where it is. Put the screen in a '
          'UnaScaffold, whose body ends at the keyboard (unless its '
          'resizeToAvoidBottomInset is false), or wrap what holds the '
          'scroll view in a KeyboardAvoider.';
    } else {
      cause =
          'The scroll view around the field ends above the keyboard, but '
          'the field is not in what it shows: look for a fixed height or '
          'an overflowing box between the two.';
    }
    final name = widget.label == null ? '' : ' "${widget.label}"';
    debugPrint(
      '══╡ una: a focused text field is behind the keyboard ╞══\n'
      'The text field$name has the focus and its caret is at '
      'y=${caret.center.dy.toStringAsFixed(0)}, under the software '
      'keyboard, which starts at y=${keyboardTop.toStringAsFixed(0)}.\n'
      '$cause\n'
      'See the keyboard guide of the una-overview skill '
      '(guides/keyboard.md). Reported once per field, in debug builds '
      'only; KeyboardAvoider.debugCheckCoveredFields = false turns it off.',
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
