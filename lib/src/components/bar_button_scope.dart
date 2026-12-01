import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/theme/components/button.dart';

/// The look a bar gives the buttons in it: the [variant] a `UnaButton` or
/// `UnaIconButton` that names none takes, and a [style] merged under every
/// button's own (a capsule of glass rounds the buttons on it, so nothing
/// on it has to be clipped).
///
/// A bar knows what it is drawn on — its own surface, a photograph, a
/// capsule of Liquid Glass — and its buttons do not, so the bar decides
/// and an app writes `UnaIconButton(icon: …, onPressed: …)` in a bar's slots.
/// An overlay opened from a button in a bar is built under the button, so
/// the portal puts [BarButtonScope.none] around it: a menu's buttons are
/// not the bar's.
@internal
class BarButtonScope extends InheritedWidget {
  /// Gives the buttons under [child] the bar's [variant] and [style].
  const BarButtonScope({
    required super.child,
    this.variant,
    this.style,
    this.outlineStyle,
    this.foregroundColor,
    super.key,
  });

  /// Gives the buttons under [child] no look of a bar's.
  const BarButtonScope.none({required super.child, super.key})
    : variant = null,
      style = null,
      outlineStyle = null,
      foregroundColor = null;

  /// The variant of a button that names none. Null leaves it primary.
  final UnaButtonVariant? variant;

  /// Merged under every button's own style.
  final UnaButtonTheme? style;

  /// Merged under the style of an outline button only: the solid fills of
  /// the discs a bar's buttons are where the bar is bare over the page or
  /// a picture, which must not show through.
  final UnaButtonTheme? outlineStyle;

  /// The colour of the bar's own text and icons, when the bar's theme sets
  /// one that is not the scheme's: a ghost button — a bare glyph on the bar
  /// — is drawn in it, as the title beside it is. A button with a surface
  /// of its own keeps its own colours.
  final Color? foregroundColor;

  /// The scope around [context], if any.
  static BarButtonScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BarButtonScope>();

  /// The variant a button under [context] takes when it is given [variant].
  static UnaButtonVariant variantOf(
    BuildContext context,
    UnaButtonVariant? variant, {
    UnaButtonVariant fallback = UnaButtonVariant.primary,
  }) => variant ?? maybeOf(context)?.variant ?? fallback;

  /// [style] with the scope's merged under it, for a button drawn as
  /// [variant].
  static UnaButtonTheme? styleOf(
    BuildContext context,
    UnaButtonTheme? style, {
    UnaButtonVariant? variant,
  }) {
    final scope = maybeOf(context);
    if (scope == null) return style;
    var under = scope.style;
    if (scope.outlineStyle case final outline?
        when variant == UnaButtonVariant.outline) {
      under = under?.merge(outline) ?? outline;
    }
    if (scope.foregroundColor case final color?
        when variant == UnaButtonVariant.ghost) {
      final ink = UnaButtonTheme(
        foregroundColor: color,
        hoverForegroundColor: color,
        pressedForegroundColor: color,
      );
      under = under?.merge(ink) ?? ink;
    }
    if (under == null) return style;
    return under.merge(style);
  }

  @override
  bool updateShouldNotify(BarButtonScope oldWidget) =>
      variant != oldWidget.variant ||
      style != oldWidget.style ||
      outlineStyle != oldWidget.outlineStyle ||
      foregroundColor != oldWidget.foregroundColor;
}
