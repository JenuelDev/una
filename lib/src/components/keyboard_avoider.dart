import 'package:flutter/widgets.dart';

/// Ends its [child] where the software keyboard begins.
///
/// The child is padded at the bottom by the keyboard's height and told of
/// no keyboard (`MediaQuery.viewInsets.bottom` is zero below this widget),
/// so nothing inside makes room for it a second time. It follows the
/// keyboard frame by frame, as the platform reports it, with no animation
/// of its own.
///
/// A `UnaScaffold`, a `UnaSidebarScaffold`, a sheet and a dialog already
/// do this for what they hold. This is for a screen or an overlay of your
/// own that has none of them around it and reaches the bottom of the
/// screen:
///
/// ```dart
/// KeyboardAvoider(
///   child: UnaPageContainer(
///     scrollable: true,
///     child: UnaColumn(gap: GapSize.lg, children: fields),
///   ),
/// )
/// ```
///
/// Making room is half of it: the child still has to scroll for a focused
/// field to be brought into the room that is left. Inside one of the
/// widgets above it changes nothing, since they have taken the inset
/// already.
class KeyboardAvoider extends StatelessWidget {
  /// Creates a widget that keeps [child] clear of the software keyboard.
  const KeyboardAvoider({required this.child, this.enabled = true, super.key});

  /// Whether a debug build says so, once per field, when a `UnaTextField`
  /// that has the focus is behind the software keyboard: its screen has
  /// nothing that scrolls the field into view, or a scroll view that
  /// reaches under the keys. The message names which. On by default; it
  /// does nothing in a profile or release build.
  static bool debugCheckCoveredFields = true;

  /// What ends at the keyboard.
  final Widget child;

  /// Whether the keyboard is avoided. When false the child is laid out as
  /// if this widget were not there, in the same place in the tree, so
  /// switching does not rebuild its state.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final keyboard = enabled ? MediaQuery.viewInsetsOf(context).bottom : 0.0;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      // The same wrappers with the keyboard up, down or not avoided: a
      // wrapper that came and went would re-parent the child.
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: enabled,
        child: child,
      ),
    );
  }
}
