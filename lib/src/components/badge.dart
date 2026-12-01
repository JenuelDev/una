import 'package:flutter/widgets.dart';
import 'package:una/src/theme/components/badge.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/debug_check.dart';
import 'package:una/src/utils/pop_in.dart';

/// Variants available for the [UnaBadge] widget.
enum UnaBadgeVariant {
  /// Filled with the primary colour. The default.
  primary,

  /// Filled with the secondary colour.
  secondary,

  /// No fill, with a border.
  outline,

  /// In the destructive colour, for errors and warnings.
  destructive,
}

/// A small pill that states something: a status, a category, a count.
///
/// ```dart
/// UnaBadge.secondary(child: const Text('Draft'))
/// ```
///
/// A badge is read, not pressed: it has no hover, no cursor and no
/// callback. A pill that does something when pressed — a filter, a tag that
/// can be removed, a choice — is a `UnaChip`; the count on the corner of an
/// icon is a `UnaIndicatorBadge`.
///
/// It comes in four variants (primary, secondary, outline, destructive):
/// pass `variant:` or use the named constructors, which are shortcuts for
/// it. A badge whose text changes pops once, so the change is noticed.
class UnaBadge extends StatelessWidget {
  /// Creates a badge: the primary variant unless [variant] says otherwise.
  const UnaBadge({
    super.key,
    this.variant = UnaBadgeVariant.primary,
    required this.child,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.textStyle,
  });

  /// Creates a secondary variant badge widget, typically for less prominent
  /// information.
  const UnaBadge.secondary({
    super.key,
    required this.child,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.textStyle,
  }) : variant = UnaBadgeVariant.secondary;

  /// Creates an outline variant badge widget, typically with a bordered
  /// appearance.
  const UnaBadge.outline({
    super.key,
    required this.child,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.textStyle,
  }) : variant = UnaBadgeVariant.outline;

  /// Creates a destructive variant badge widget, typically for error or warning
  /// states.
  const UnaBadge.destructive({
    super.key,
    required this.child,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.textStyle,
  }) : variant = UnaBadgeVariant.destructive;

  /// {@template UnaBadge.variant}
  /// The variant of the badge, one of [UnaBadgeVariant] options (primary,
  /// secondary, outline, destructive).
  /// Determines the visual style applied through the [UnaTheme].
  /// {@endtemplate}
  final UnaBadgeVariant variant;

  /// {@template UnaBadge.child}
  /// The content widget displayed within the badge, typically a [Text] widget.
  /// Styled with the foreground color and theme text styles.
  /// {@endtemplate}
  final Widget child;

  /// {@template UnaBadge.borderRadius}
  /// The corners of the badge. Defaults to the theme's; null there makes
  /// it a pill.
  /// {@endtemplate}
  final BorderRadius? borderRadius;

  /// {@template UnaBadge.backgroundColor}
  /// The background color of the badge, overriding the theme default if
  /// provided.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template UnaBadge.foregroundColor}
  /// The color of the badge's content (e.g., text), overriding the theme
  /// default if provided.
  /// Ensures readability against the background.
  /// {@endtemplate}
  final Color? foregroundColor;

  /// {@template UnaBadge.padding}
  /// Padding around the badge's content, overriding the theme default if
  /// specified.
  /// Controls the internal spacing of the badge.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template UnaBadge.textStyle}
  /// The text style of the badge's label.
  /// {@endtemplate}
  final TextStyle? textStyle;

  UnaBadgeTheme _badgeTheme(UnaThemeData theme) {
    return switch (variant) {
      UnaBadgeVariant.primary => theme.primaryBadgeTheme,
      UnaBadgeVariant.secondary => theme.secondaryBadgeTheme,
      UnaBadgeVariant.destructive => theme.destructiveBadgeTheme,
      UnaBadgeVariant.outline => theme.outlineBadgeTheme,
    };
  }

  static ShapeBorder _shape(BorderRadius? borderRadius, BorderSide side) =>
      borderRadius == null
      ? StadiumBorder(side: side)
      : RoundedRectangleBorder(borderRadius: borderRadius, side: side);

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasTheme(context));
    final theme = UnaTheme.of(context);
    final badgeTheme = _badgeTheme(theme);
    final label = child;
    final foreground = foregroundColor ?? badgeTheme.foregroundColor;
    final borderColor = badgeTheme.borderColor;
    final side = borderColor == null
        ? BorderSide.none
        : BorderSide(color: borderColor);

    // A badge whose text changes — a count, a status — pops once, so the
    // change is noticed. Only a plain `Text` can be compared.
    return PopOnChange(
      value: label is Text ? (label.data ?? label.textSpan) : null,
      child: Semantics(
        container: true,
        child: Container(
          decoration: ShapeDecoration(
            shape: _shape(borderRadius ?? badgeTheme.borderRadius, side),
            color: backgroundColor ?? badgeTheme.backgroundColor,
          ),
          padding: padding ?? badgeTheme.padding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  size: badgeTheme.iconSize ?? 12,
                  color: foreground,
                ),
                child: DefaultTextStyle(
                  style:
                      (textStyle ??
                              badgeTheme.textStyle ??
                              theme.textTheme.small)
                          .copyWith(color: foreground),
                  textAlign: TextAlign.center,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
