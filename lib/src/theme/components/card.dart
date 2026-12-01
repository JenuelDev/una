import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/utils/border.dart';

part 'card.g.theme.dart';

/// {@template UnaCardTheme}
/// Theme for the `UnaCard` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaCardTheme with _$UnaCardTheme {
  /// {@macro UnaCardTheme}
  const UnaCardTheme({
    bool canMerge = true,
    this.backgroundColor,
    this.padding,
    this.borderRadius,
    this.border,
    this.shadows,
    this.width,
    this.height,
    this.rowMainAxisAlignment,
    this.rowCrossAxisAlignment,
    this.columnMainAxisAlignment,
    this.columnCrossAxisAlignment,
    this.rowMainAxisSize,
    this.columnMainAxisSize,
    this.clipBehavior,
    this.titleStyle,
    this.descriptionStyle,
    this.gap,
    this.sectionGap,
    this.blur,
    this.saturation,
    this.pressScale,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The padding inside the card, surrounding all content. The theme's
  /// is the style's `cardPadding` on every side.
  final EdgeInsetsGeometry? padding;

  /// The background color of the card. The theme's is the colour
  /// scheme's `card` at the style's `cardOpacity` (`cardOpacityDark` in
  /// dark mode).
  final Color? backgroundColor;

  /// The border radius of the card’s corners. The theme's is the style's
  /// `cardRadius` step of the radius scale.
  final BorderRadius? borderRadius;

  /// The border surrounding the card. The theme's is a one-point hairline
  /// of the scheme's `foreground` at the style's `cardBorderOpacity`
  /// (`cardBorderOpacityDark` in dark mode), shadcn's
  /// `ring-foreground/10`.
  final UnaBorder? border;

  /// The list of box shadows applied to the card for elevation. The
  /// theme's are the style's `cardShadow` (`cardShadowDark` in dark
  /// mode).
  final List<BoxShadow>? shadows;

  /// The explicit width of the card.
  /// If null, the card sizes to its content or constraints.
  final double? width;

  /// The explicit height of the card.
  /// If null, the card sizes to its content or constraints.
  final double? height;

  /// The main axis alignment of the card’s row (horizontal).
  /// Defaults to [MainAxisAlignment.spaceBetween] if not specified.
  final MainAxisAlignment? rowMainAxisAlignment;

  /// The cross axis alignment of the card’s row (vertical).
  /// Defaults to [CrossAxisAlignment.start] if not specified.
  final CrossAxisAlignment? rowCrossAxisAlignment;

  /// The main axis alignment of the card’s column (vertical).
  /// Defaults to [MainAxisAlignment.start] if not specified.
  final MainAxisAlignment? columnMainAxisAlignment;

  /// The cross axis alignment of the card’s column (horizontal).
  /// Defaults to [CrossAxisAlignment.start] if not specified.
  final CrossAxisAlignment? columnCrossAxisAlignment;

  /// The main axis size of the card’s row.
  /// Defaults to [MainAxisSize.min] if not specified.
  final MainAxisSize? rowMainAxisSize;

  /// The main axis size of the card’s column.
  /// Defaults to [MainAxisSize.min] if not specified.
  final MainAxisSize? columnMainAxisSize;

  /// The clip behavior of the card, controlling how content is clipped.
  /// Defaults to [Clip.antiAlias] if not specified.
  final Clip? clipBehavior;

  /// The text style of the card's `title`. The theme's is the style's
  /// `title` role over the text theme's `large`.
  final TextStyle? titleStyle;

  /// The text style of the card's `description`. The theme's is the
  /// style's `body` role over the text theme's `muted`.
  final TextStyle? descriptionStyle;

  /// The vertical space between the title and its description. The
  /// theme's is the style's `cardGap`.
  final double? gap;

  /// The space between a card's sections — header, content and footer —
  /// shadcn's `gap-(--card-spacing)`. [gap] stays the small gap between the
  /// title and its description. The theme's is the style's `cardPadding`;
  /// null falls back to [gap].
  final double? sectionGap;

  /// The sigma of the backdrop blur behind a translucent card; 0 for none.
  /// The theme's is the style's `glassBlur` where the style's `cardBlur`
  /// is set, and 0 otherwise.
  final double? blur;

  /// How much a blurred card saturates its backdrop; 1 leaves it alone.
  final double? saturation;

  /// The scale of a pressable card while it is pressed; a paint-time
  /// transform that springs back on release. Defaults to the theme's
  /// `Motion.surfacePressScale`; 1 disables it.
  final double? pressScale;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaCardTheme? lerp(
    UnaCardTheme? a,
    UnaCardTheme? b,
    double t,
  ) => _$UnaCardTheme.lerp(a, b, t);

  // The generated `==` compares lists by identity, so a theme built with a
  // non-const list would never equal its own rebuild, and UnaAnimatedTheme
  // would re-lerp on every frame. Compare the lists by value, then let the
  // generated `==` compare everything else against a copy that shares them.
  @override
  bool operator ==(Object other) =>
      other is UnaCardTheme &&
      listEquals(shadows, other.shadows) &&
      super == other.copyWith(shadows: shadows);

  // Equal themes must hash alike, and the lists may differ in identity.
  @override
  int get hashCode => Object.hash(
    runtimeType,
    Object.hashAll(shadows ?? const []),
  );
}
