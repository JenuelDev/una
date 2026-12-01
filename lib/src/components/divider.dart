import 'package:flutter/widgets.dart';
import 'package:una/src/theme/components/divider.dart';
import 'package:una/src/theme/theme.dart';

/// Variants available for the [UnaDivider] widget.
enum UnaDividerVariant {
  /// A vertical line, used between items in a row.
  vertical,

  /// A horizontal line, used between items in a column.
  horizontal,
}

/// A customizable widget that supports horizontal and vertical separators.
///
/// Typically used to separate content or sections of row, columns, or lists.
class UnaDivider extends StatelessWidget {
  /// Creates a separator: a horizontal line unless [variant] says
  /// otherwise.
  const UnaDivider({
    this.variant = UnaDividerVariant.horizontal,
    this.margin,
    this.thickness,
    this.color,
    this.borderRadius,
    super.key,
  });

  /// Creates a vertical separator, a shortcut for
  /// `UnaDivider(variant: UnaDividerVariant.vertical)`.
  const UnaDivider.vertical({
    this.margin,
    this.thickness,
    this.color,
    this.borderRadius,
    super.key,
  }) : variant = UnaDividerVariant.vertical;

  /// {@template UnaDivider.margin}
  /// The margin (or space) around the separator.
  ///{@endtemplate}
  ///
  /// This will override [UnaDividerTheme.verticalMargin] and
  /// [UnaDividerTheme.horizontalMargin].
  final EdgeInsetsGeometry? margin;

  /// {@template UnaDivider.thickness}
  /// The thickness of the separator.
  /// This controls the height of the horizontal separator and the
  /// width of the vertical separator.
  /// {@endtemplate}
  ///
  /// This will override [UnaDividerTheme.thickness].
  final double? thickness;

  /// {@template UnaDivider.color}
  /// The color of the separator.
  /// {@endtemplate}
  ///
  /// This will override [UnaDividerTheme.color].
  final Color? color;

  /// Whether the line is horizontal, the default, or vertical.
  final UnaDividerVariant variant;

  /// {@template UnaDivider.borderRadius}
  /// The amount of radius for the border of the separator.
  ///
  /// If this is null, then the default radius of [BoxDecoration] will be used.
  /// {@endtemplate}
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final dividerTheme = theme.dividerTheme;

    final effectiveThickness = thickness ?? dividerTheme.thickness ?? 1;
    final effectiveColor =
        color ?? dividerTheme.color ?? theme.colorScheme.border;

    final borderSide = BorderSide(
      color: effectiveColor,
      width: effectiveThickness,
    );

    final defaultMargin = switch (variant) {
      UnaDividerVariant.vertical => dividerTheme.verticalMargin,
      UnaDividerVariant.horizontal => dividerTheme.horizontalMargin,
    };

    final effectiveMargin = margin ?? defaultMargin ?? EdgeInsets.zero;

    return Padding(
      padding: effectiveMargin,
      child: switch (variant) {
        UnaDividerVariant.vertical => DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: borderSide),
            borderRadius: borderRadius,
          ),
          child: SizedBox(width: effectiveThickness, height: double.infinity),
        ),
        UnaDividerVariant.horizontal => DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: borderSide),
            borderRadius: borderRadius,
          ),
          child: SizedBox(height: effectiveThickness, width: double.infinity),
        ),
      },
    );
  }
}
