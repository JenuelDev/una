import 'package:flutter/widgets.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/extensions/text_style.dart';

/// Which side of its label a `UnaCheckbox`, a `UnaRadio` or a `UnaSwitch` sits
/// on, and which side of its row the control of a `UnaSwitchListTile`, a
/// `UnaCheckboxListTile` or a `UnaRadioListTile`.
enum ControlAffinity {
  /// The control comes first and the label follows it: on the left where
  /// text runs left to right.
  leading,

  /// The label comes first and the control follows it.
  trailing,
}

/// Lays out a control beside its label and description, on the side
/// [affinity] names.
///
/// Internal to the package: the row `UnaCheckbox`, `UnaRadio` and `UnaSwitch`
/// share.
class ControlLabelRow extends StatelessWidget {
  /// Creates the row of a labelled control.
  const ControlLabelRow({
    required this.control,
    required this.affinity,
    required this.labelPadding,
    required this.crossAxisAlignment,
    this.label,
    super.key,
  });

  /// The checkbox, radio or switch.
  final Widget control;

  /// The label and description, already styled; null for a bare control.
  final Widget? label;

  /// The side the control is on.
  final ControlAffinity affinity;

  /// The padding around [label], written for a leading control: its start
  /// is the gap to the control. It is mirrored for a trailing one.
  final EdgeInsetsGeometry labelPadding;

  /// How the control and the label line up across the row.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    if (label == null) return control;
    final direction = Directionality.of(context);
    final leading = affinity == ControlAffinity.leading;
    final padding = labelPadding.resolve(direction);
    final text = Flexible(
      child: Padding(
        // The gap stays between the label and the control.
        padding: leading
            ? padding
            : padding.copyWith(left: padding.right, right: padding.left),
        child: label,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: leading ? [control, text] : [text, control],
    );
  }
}

/// The label and description beside a `UnaCheckbox`, a `UnaRadio` or a
/// `UnaSwitch`, one above the other, in the styles the three share: the label
/// in the foreground at medium weight, the description muted.
///
/// Either may be missing; with neither there is nothing to show, and the
/// callers pass no label to [ControlLabelRow] at all.
///
/// Internal to the package.
class ControlLabel extends StatelessWidget {
  /// Creates the text beside a control.
  const ControlLabel({
    this.label,
    this.description,
    this.onTap,
    super.key,
  }) : assert(
         label != null || description != null,
         'A control label needs a label or a description',
       );

  /// The control's name.
  final Widget? label;

  /// The line under the name.
  final Widget? description;

  /// Called on a tap on the text, for a control whose own gesture does not
  /// reach its label (the glass switch). Left out of the semantics: the
  /// control carries the tap action itself.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final label = this.label;
    final description = this.description;
    Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          DefaultTextStyle(
            style: theme.textTheme.muted.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.foreground,
            ),
            child: label,
          ),
        if (description != null)
          DefaultTextStyle(
            style: theme.textTheme.muted.fallback(
              color: theme.colorScheme.mutedForeground,
            ),
            child: description,
          ),
      ],
    );
    if (onTap != null) {
      column = GestureDetector(
        excludeFromSemantics: true,
        onTap: onTap,
        child: column,
      );
    }
    return MouseRegion(cursor: SystemMouseCursors.click, child: column);
  }
}
