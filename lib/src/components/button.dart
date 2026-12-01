import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/bar_button_scope.dart';
import 'package:una/src/components/button_group.dart';
import 'package:una/src/components/decorator.dart';
import 'package:una/src/components/glass.dart';
import 'package:una/src/components/spinner.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/raw_components/pressable.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/debug_check.dart';
import 'package:una/src/utils/motion_color.dart';
import 'package:una/src/utils/pop_in.dart';
import 'package:una/src/utils/separated_iterable.dart';
import 'package:una/src/utils/text_scaled_height.dart';

/// Variants available for the [UnaButton] widget.
enum UnaButtonVariant {
  /// Filled with the primary colour. The default.
  primary,

  /// In the destructive colour, for actions such as delete.
  destructive,

  /// A button with a border.
  outline,

  /// Filled with the secondary colour.
  secondary,

  /// No fill and no border until hovered.
  ghost,

  /// Looks like a text link, underlined on hover.
  link,

  /// On a round piece of the theme's glass: for a button over a
  /// photograph, a map or a video, where any fill would hide what is
  /// under it.
  ///
  /// It is Liquid Glass wherever the app draws Liquid Glass (iOS and
  /// macOS by default, see `LiquidGlassTheme.mode` and
  /// `UnaGlassTheme.liquidGlass`), and una's frosted glass elsewhere: a blur
  /// of what is behind, the glass tint and a hairline. Each is a backdrop
  /// filter, so it is for a few buttons over a picture, not for every row
  /// of a list.
  glass,
}

/// Size options available for the [UnaButton] widget.
///
/// Maps onto shadcn/ui's `size` prop: [regular] is `default`, plus `sm` and
/// `lg`. A `UnaIconButton` takes the same three and reads them as the square
/// sizes, shadcn's `icon`, `icon-sm` and `icon-lg`.
///
/// The concrete metrics for each size come from `UnaButtonSizesTheme`.
enum UnaButtonSize {
  /// The default size, shadcn's `default`.
  regular,

  /// A smaller, denser button.
  sm,

  /// A larger button.
  lg,
}

/// A button: a label, with an optional widget before and after it, that
/// does something when pressed.
///
/// ```dart
/// UnaButton(
///   onPressed: _save,
///   leading: const PhosphorIcon(PhosphorIconsRegular.floppyDisk),
///   child: const Text('Save'),
/// )
/// ```
///
/// It comes in seven variants — primary, secondary, outline, ghost,
/// destructive, link and glass — and three sizes. Pass [variant], or use
/// the named constructors ([UnaButton.outline], [UnaButton.ghost], …), which
/// are shortcuts for it. A button that holds only an icon is a `UnaIconButton`.
///
/// Over a photograph, use [UnaButton.glass]: Liquid Glass on Apple platforms,
/// una's frosted glass elsewhere.
///
/// How it looks comes from the variant's `UnaButtonTheme` in the theme. To
/// change one button, pass a [style]: a `UnaButtonTheme` that is merged over
/// the variant's, so it only says what is different.
///
/// ```dart
/// UnaButton.outline(
///   style: UnaButtonTheme(
///     decoration: theme.buttonDecoration(radius: theme.radii.full),
///     padding: const EdgeInsets.symmetric(horizontal: 20),
///   ),
///   onPressed: _follow,
///   child: const Text('Follow'),
/// )
/// ```
///
/// A press scales the button a little and, with a mouse, hovering changes
/// its colours; both, the focus ring and activation from the keyboard come
/// from `Pressable`, as for every other control. For a gesture a button has
/// no callback for — a double tap, a secondary tap, the moment a press
/// starts — wrap it in a `UnaGestureDetector`.
class UnaButton extends StatefulWidget {
  /// Creates a button: the primary variant unless [variant] says otherwise
  /// or, in a `UnaAppBar` or `UnaSliverAppBar`, the variant the bar gives the
  /// buttons in it.
  const UnaButton({
    super.key,
    this.variant,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  });

  /// Creates a destructive variant button widget, typically for warning or
  /// error actions.
  const UnaButton.destructive({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  }) : variant = UnaButtonVariant.destructive;

  /// Creates an outline variant button widget, typically with a bordered
  /// appearance.
  const UnaButton.outline({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  }) : variant = UnaButtonVariant.outline;

  /// Creates a secondary variant button widget, typically for less prominent
  /// actions.
  const UnaButton.secondary({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  }) : variant = UnaButtonVariant.secondary;

  /// Creates a ghost variant button widget, typically with minimal styling.
  const UnaButton.ghost({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  }) : variant = UnaButtonVariant.ghost;

  /// Creates a link variant button widget, styled like a hyperlink.
  const UnaButton.link({
    super.key,
    required this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  }) : variant = UnaButtonVariant.link;

  /// Creates a button on a round piece of glass: Liquid Glass where the
  /// app draws it, frosted glass elsewhere. For a button over a picture.
  /// See [UnaButtonVariant.glass].
  const UnaButton.glass({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.enabled = true,
    this.loading = false,
    this.expands,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.onFocusChange,
    this.mouseCursor,
    this.semanticLabel,
    this.style,
  }) : variant = UnaButtonVariant.glass;

  /// {@template UnaButton.onPressed}
  /// Called when the button is tapped, or activated from the keyboard with
  /// Enter or Space while it has the focus.
  ///
  /// A button with neither this nor [onLongPress], and not [loading], is
  /// disabled, as if [enabled] were false: dimmed, out of the focus order
  /// and deaf to presses.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@template UnaButton.onLongPress}
  /// Called when the button is held.
  /// {@endtemplate}
  final VoidCallback? onLongPress;

  /// {@template UnaButton.leading}
  /// The widget before the [child], usually an icon. It takes the button's
  /// icon size and foreground colour.
  /// {@endtemplate}
  final Widget? leading;

  /// {@template UnaButton.child}
  /// The label, usually a [Text]. It takes the button's text style and
  /// foreground colour, and is centred.
  /// {@endtemplate}
  final Widget? child;

  /// {@template UnaButton.trailing}
  /// The widget after the [child], usually an icon. It takes the button's
  /// icon size and foreground colour.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template UnaButton.variant}
  /// Which of the theme's button looks this is. The named constructors set
  /// it.
  ///
  /// Null is primary, except in the leading, title and action slots of a
  /// `UnaAppBar` or `UnaSliverAppBar`, where the bar picks the look for what it
  /// is drawn on: ghost on its own surface and on a capsule of Liquid Glass,
  /// outline over a `UnaSliverAppBar.background` picture. Name a variant to
  /// keep it everywhere.
  /// {@endtemplate}
  final UnaButtonVariant? variant;

  /// {@template UnaButton.size}
  /// The size: its height, padding and icon size come from the theme's
  /// `UnaButtonSizesTheme`. Defaults to the variant theme's, which is
  /// [UnaButtonSize.regular] unless a theme says otherwise.
  /// {@endtemplate}
  final UnaButtonSize? size;

  /// {@template UnaButton.mouseCursor}
  /// The cursor over the enabled button. Defaults to the variant theme's,
  /// which is [SystemMouseCursors.click] unless a theme says otherwise.
  /// {@endtemplate}
  final MouseCursor? mouseCursor;

  /// {@template UnaButton.autofocus}
  /// Whether the button takes the focus when it is first built, if nothing
  /// else has it.
  /// {@endtemplate}
  final bool autofocus;

  /// {@template UnaButton.focusNode}
  /// The focus node to use; one is created when null.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template UnaButton.enabled}
  /// Whether the button responds. A disabled button is dimmed by the
  /// theme's `disabledOpacity`, takes no focus and ignores presses. A button
  /// with no [onPressed] or [onLongPress] that is not [loading] is disabled
  /// whatever this says.
  /// {@endtemplate}
  final bool enabled;

  /// {@template UnaButton.loading}
  /// Whether the button's action is in progress.
  ///
  /// A loading button shows a spinner and keeps its size. It ignores
  /// presses, by pointer and by keyboard, without dimming or giving up the
  /// focus, and assistive technology is told that it is busy.
  /// {@endtemplate}
  ///
  /// The spinner takes the place of the [leading] widget or, when there is
  /// none, sits over the label, which keeps its room: the button is exactly
  /// as wide as it was.
  ///
  /// ```dart
  /// UnaButton(
  ///   loading: _saving,
  ///   onPressed: _save,
  ///   child: const Text('Save'),
  /// )
  /// ```
  final bool loading;

  /// {@template UnaButton.statesController}
  /// Holds the button's interaction states ([WidgetState.hovered],
  /// [WidgetState.pressed], [WidgetState.focused] and
  /// [WidgetState.disabled]) for whoever else wants to follow them.
  ///
  /// This is Flutter's own [WidgetStatesController], which changes its
  /// [WidgetStatesController.value] set in place before notifying: a listener
  /// that needs to know which state flipped has to keep its own copy of the
  /// states it last saw.
  /// {@endtemplate}
  final WidgetStatesController? statesController;

  /// {@template UnaButton.onHover}
  /// Called when a mouse pointer enters or leaves the enabled button.
  /// {@endtemplate}
  final ValueChanged<bool>? onHover;

  /// {@template UnaButton.onFocusChange}
  /// Called when the button gains or loses the focus.
  /// {@endtemplate}
  final ValueChanged<bool>? onFocusChange;

  /// {@template UnaButton.expands}
  /// Whether the [UnaButton.child] takes all the room the button has, pushing
  /// [UnaButton.leading] and [UnaButton.trailing] to its ends. Defaults to the
  /// variant theme's, which is false.
  /// {@endtemplate}
  final bool? expands;

  /// {@template UnaButton.semanticLabel}
  /// What assistive technology reads for the button, in place of its
  /// content. A button with a text label does not need one.
  /// {@endtemplate}
  final String? semanticLabel;

  /// {@template UnaButton.style}
  /// Overrides of the variant's look for this one button: colours, padding,
  /// decoration, sizes, text style, press response.
  ///
  /// It is merged over the variant's `UnaButtonTheme` from the theme, so only
  /// the fields that are set change anything, and a
  /// `UnaButtonTheme.decoration` is merged into the variant's rather than
  /// replacing it. Build it from the theme, outside `build` where it does
  /// not depend on anything that changes.
  /// {@endtemplate}
  final UnaButtonTheme? style;

  /// The theme a button of [variant] starts from under [context]: the one
  /// its [style] is merged over.
  static UnaButtonTheme themeOf(
    BuildContext context,
    UnaButtonVariant variant,
  ) {
    return variantTheme(UnaTheme.of(context), variant);
  }

  /// The theme a button of [variant] starts from under [theme]: the
  /// variant's `UnaButtonTheme`, which [themeOf] reads from the context.
  @internal
  static UnaButtonTheme variantTheme(
    UnaThemeData theme,
    UnaButtonVariant variant,
  ) {
    return switch (variant) {
      UnaButtonVariant.primary => theme.primaryButtonTheme,
      UnaButtonVariant.destructive => theme.destructiveButtonTheme,
      UnaButtonVariant.secondary => theme.secondaryButtonTheme,
      UnaButtonVariant.ghost => theme.ghostButtonTheme,
      UnaButtonVariant.outline => theme.outlineButtonTheme,
      UnaButtonVariant.link => theme.linkButtonTheme,
      UnaButtonVariant.glass => theme.glassButtonTheme,
    };
  }

  @override
  State<UnaButton> createState() => _ButtonState();
}

class _ButtonState extends State<UnaButton> {
  /// Whether the button has been built in its loading state. From then on
  /// the label keeps the wrapper the spinner is swapped in under, so it is
  /// not re-parented — and its state lost — each time loading ends.
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasTheme(context));
    final theme = UnaTheme.of(context);
    final iconTheme = IconTheme.of(context);
    final variant = BarButtonScope.variantOf(context, widget.variant);
    final style = UnaButton.variantTheme(
      theme,
      variant,
    ).merge(BarButtonScope.styleOf(context, widget.style, variant: variant));
    final glass = variant == UnaButtonVariant.glass;

    final sizes = style.sizesTheme;
    final sizeTheme = switch (widget.size ??
        style.size ??
        UnaButtonSize.regular) {
      UnaButtonSize.regular =>
        sizes?.regular ?? theme.buttonSizesTheme.regular!,
      UnaButtonSize.sm => sizes?.sm ?? theme.buttonSizesTheme.sm!,
      UnaButtonSize.lg => sizes?.lg ?? theme.buttonSizesTheme.lg!,
    };

    var decoration = style.decoration ?? const UnaDecoration();
    // In a `UnaButtonGroup` the corners and the edge towards a neighbour are
    // the group's to decide.
    final group = UnaButtonGroupScope.maybeOf(context);
    if (group != null) {
      decoration = group.join(
        decoration,
        Directionality.of(context),
        fallback: theme.decoration,
      );
    }
    decoration = decoration.copyWith(
      gradient: style.gradient,
      shadows: style.shadows,
    );

    final foreground = style.foregroundColor ?? theme.colorScheme.foreground;
    final hoverForeground = style.hoverForegroundColor ?? foreground;
    final textStyle = style.textStyle ?? theme.textTheme.small;
    final gap = style.gap ?? 8;
    final expands = widget.expands ?? style.expands ?? false;

    final width = style.width ?? sizeTheme.width ?? 0;
    final height = style.height ?? sizeTheme.height;
    // The style height is the height at the platform's text size: a larger
    // text scale lets the button grow to keep its label whole, and at a
    // scale of 1 this is the height itself.
    final maxHeight = textScaledMaxHeight(context, height);
    // Null keeps whatever the ambient IconTheme says, rather than falling
    // back to Flutter's 24 — but every shipped style sets one.
    final iconSize = style.iconSize ?? sizeTheme.iconSize ?? iconTheme.size;
    final padding = style.padding ?? sizeTheme.padding;

    final motion = Motion.of(context);
    final transitionDuration = style.transitionDuration ?? motion.fast;
    // shadcn/ui nudges a button down a pixel while active
    // (`active:translate-y-px`), animated by its `transition-all`.
    final pressedOffset = style.pressedOffset ?? const Offset(0, 1);
    final pressDuration =
        style.pressAnimationDuration ?? const Duration(milliseconds: 100);

    final loading = widget.loading;
    // A loading button is busy, not disabled: it keeps the focus and its
    // look while it has no callback to offer.
    final enabled =
        widget.enabled &&
        (loading || widget.onPressed != null || widget.onLongPress != null);

    return Pressable(
      // Busy: there, and in the focus order, but not to be pressed.
      onPressed: loading ? null : widget.onPressed,
      onLongPress: loading ? null : widget.onLongPress,
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      statesController: widget.statesController,
      onHover: widget.onHover,
      onFocusChange: widget.onFocusChange,
      mouseCursor: loading
          ? MouseCursor.defer
          : widget.mouseCursor ?? style.mouseCursor ?? SystemMouseCursors.click,
      semanticLabel: widget.semanticLabel,
      // One node: the role, the label, whether it can be pressed and the
      // tap. Without it they are merged into whatever container is above,
      // with the text beside the button.
      semanticContainer: true,
      semanticValue: loading
          ? UnaLocalizations.of(context).button.loading
          : null,
      // The press is acknowledged by a scale, a paint-time transform: the
      // button's box, and so its height, never changes.
      pressScale: style.pressScale,
      builder: (context, states) {
        final enabled = !states.contains(WidgetState.disabled);
        final pressed =
            enabled && !loading && states.contains(WidgetState.pressed);
        // A finger has no hover: while it is down the button looks as it
        // does under a pointer, which is also what a held mouse button
        // shows.
        final hovered =
            pressed ||
            (enabled && !loading && states.contains(WidgetState.hovered));

        final background = pressed && style.pressedBackgroundColor != null
            ? style.pressedBackgroundColor
            : hovered
            ? style.hoverBackgroundColor
            : style.backgroundColor;
        final content = pressed && style.pressedForegroundColor != null
            ? style.pressedForegroundColor!
            : hovered
            ? hoverForeground
            : foreground;

        var child = widget.child;

        // The spinner takes the place of the leading widget, or lies over
        // the label when there is none. What it replaces stays in the
        // layout, unseen, so the button does not change size.
        var leading = widget.leading;
        if (loading) _hasLoaded = true;
        if (_hasLoaded) {
          final spinnerSize = iconSize ?? 16;
          if (leading != null) {
            leading = _LoadingSwap(
              loading: loading,
              spinnerSize: spinnerSize,
              child: leading,
            );
          } else if (child != null) {
            // A Flexible label has to stay directly under the Row, so the
            // swap goes inside it and the label's own flex is kept.
            final flexible = child is Flexible ? child : null;
            final swapped = _LoadingSwap(
              loading: loading,
              spinnerSize: spinnerSize,
              child: flexible?.child ?? child,
            );
            child = flexible == null
                ? swapped
                : Flexible(
                    key: flexible.key,
                    flex: flexible.flex,
                    fit: flexible.fit,
                    child: swapped,
                  );
          }
        }

        // A child that is already Flexible (or Expanded) brings its own
        // flex. Wrapping it in Expanded would put it under the Expanded
        // instead of directly under the Row, which Flutter rejects as an
        // incorrect use of ParentDataWidget.
        //
        // A label that is neither gets the room that is left and no more:
        // in a button narrower than its content, a text label ends in an
        // ellipsis instead of overflowing. With room to spare nothing
        // changes, as the row is as small as its children.
        if (child != null && child is! Flexible) {
          child = expands ? Expanded(child: child) : Flexible(child: child);
        }

        // Requires a real handler as well as the enabled state: a button
        // with no onPressed does nothing, so it should not appear to
        // depress.
        final depressed = pressed && widget.onPressed != null;

        // Disabled, a button is drawn at the theme's disabled opacity. In a
        // group its outline is a hairline shared with its neighbours, so
        // there only the fill and the content are dimmed: a disabled
        // button's edge would otherwise be a paler stretch of the group's.
        // On glass too: an opacity around a backdrop filter takes its blur
        // away.
        final dim = enabled ? 1.0 : theme.disabledOpacity;
        final dimsInside = group != null || glass;
        final outerDim = dimsInside ? 1.0 : dim;
        final innerDim = dimsInside ? dim : 1.0;
        Color? dimmed(Color? color) => color == null || innerDim == 1
            ? color
            : color.withValues(alpha: color.a * innerDim);
        final shadows = innerDim == 1 || decoration.shadows == null
            ? decoration.shadows
            : [
                for (final shadow in decoration.shadows!)
                  shadow.copyWith(color: dimmed(shadow.color)),
              ];

        return _PressShift(
          offset: depressed ? pressedOffset : Offset.zero,
          duration: pressDuration,
          // Hover and press change the colours over a short fade rather
          // than at once. Each fade starts from the colour on screen, so
          // leaving mid-fade turns around without a flash.
          child: AnimatedColorBuilder(
            color: content,
            duration: transitionDuration,
            curve: motion.standard,
            builder: (context, color, child) => IconTheme(
              data: iconTheme.copyWith(color: color, size: iconSize),
              child: DefaultTextStyle(
                style: textStyle.copyWith(
                  color: color,
                  decoration: hovered
                      ? style.hoverTextDecoration
                      : style.textDecoration,
                  decorationColor: foreground,
                  decorationStyle: TextDecorationStyle.solid,
                ),
                textAlign: TextAlign.center,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                child: child!,
              ),
            ),
            child: Opacity(
              opacity: outerDim,
              child: AbsorbPointer(
                absorbing: !enabled,
                // The size constraints sit *outside* the decorator so the
                // border — and the focus reserve of the
                // no-secondary-border variant — is counted into the
                // button's height, the way CSS `h-9` is border-box.
                // Constraining inside made an outline button 2px taller
                // than a primary one.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: width,
                    // A width of 0 leaves the button as wide as its
                    // content.
                    maxWidth: width == 0 ? double.infinity : width,
                    minHeight: height,
                    // And a height of 0 as tall.
                    maxHeight: height == 0 ? double.infinity : maxHeight,
                  ),
                  child: _GlassUnder(
                    glass: glass,
                    borderRadius:
                        (decoration.border?.borderRadius ?? theme.radii.full)
                            .resolve(Directionality.of(context)),
                    child: AnimatedColorBuilder(
                      color: dimmed(background ?? decoration.color),
                      duration: transitionDuration,
                      curve: motion.standard,
                      builder: (context, color, child) => Decorator(
                        decoration: color == null && innerDim == 1
                            ? decoration
                            : decoration.copyWith(
                                color: color,
                                shadows: shadows,
                              ),
                        focused: states.contains(WidgetState.focused),
                        child: child,
                      ),
                      child: SelectionContainer.disabled(
                        child: Opacity(
                          opacity: innerDim,
                          child: Padding(
                            padding: padding,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment:
                                  style.crossAxisAlignment ??
                                  CrossAxisAlignment.center,
                              mainAxisAlignment:
                                  style.mainAxisAlignment ??
                                  MainAxisAlignment.center,
                              children: [
                                ?leading,
                                ?child,
                                ?widget.trailing,
                              ].separatedBy(SizedBox(width: gap)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How much of the glass colour a frosted glass button lays over what is
/// behind it.
const double _clearGlassOpacity = .32;

/// [child] on a piece of glass of [borderRadius], when [glass]: Liquid
/// Glass where the app draws it, the theme's frosted glass elsewhere.
///
/// The glass is behind the button, not around it: the button's fill and
/// shadow are painted after it (a shadow sampled by the filter would be
/// blurred back into the glass as a grey wash), and its focus ring, outside
/// its edge, is not clipped by the glass. Any other variant is the child
/// alone: the bars switch their buttons between ghost and outline as a
/// picture comes and goes, never to glass, and every other button would
/// pay for a stack.
class _GlassUnder extends StatelessWidget {
  const _GlassUnder({
    required this.glass,
    required this.borderRadius,
    required this.child,
  });

  final bool glass;
  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!glass) return child;
    final theme = UnaTheme.of(context);
    final radius = borderRadius.topLeft.x;
    // Liquid Glass is the package's own, as it draws it. Frosted glass is
    // una's, to see through: what is behind blurred and saturated as the
    // theme's glass is, under a third of the glass colour. The panels'
    // levels (.7, .9 of it) made a button over a photograph a solid disc.
    final glassTheme = theme.glassTheme;
    final card = glassTheme.color ?? theme.colorScheme.card;
    final tint = card.withValues(alpha: card.a * _clearGlassOpacity);
    return Stack(
      // The button's size constraints reach it unchanged: a loose stack let
      // a 56-point disc shrink to its icon, in the disc's corner.
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: LiquidGlass.isActive(context, theme.glassTheme.liquidGlass)
              ? LiquidGlassSurface(
                  capsule: radius >= 999,
                  radius: radius,
                  // Rendered at the package's best: a control is lit by
                  // the finger.
                  interactive: true,
                  child: const SizedBox.expand(),
                )
              : UnaGlass(
                  color: tint,
                  blur: glassTheme.blur,
                  saturation: glassTheme.saturation,
                  borderRadius: borderRadius,
                ),
        ),
        child,
      ],
    );
  }
}

/// Moves [child] by [offset], in logical pixels, easing to each new one.
///
/// A translation in paint: the button's box stays where it is, and a pure
/// translation costs no layer.
class _PressShift extends StatelessWidget {
  const _PressShift({
    required this.offset,
    required this.duration,
    required this.child,
  });

  final Offset offset;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(end: offset),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, value, child) =>
          Transform.translate(offset: value, child: child),
      child: child,
    );
  }
}

/// Shows a spinner in the place of [child] while [loading]: the child stays
/// in the layout, unseen, so nothing around it moves.
class _LoadingSwap extends StatefulWidget {
  const _LoadingSwap({
    required this.loading,
    required this.spinnerSize,
    required this.child,
  });

  final bool loading;
  final double spinnerSize;
  final Widget child;

  @override
  State<_LoadingSwap> createState() => _LoadingSwapState();
}

class _LoadingSwapState extends State<_LoadingSwap> {
  /// What is shown. It follows the widget, except that a swap created
  /// already loading — the button's first time — starts out not loading
  /// and turns in its first frame, so that time is animated like the rest.
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _loading = widget.loading);
      });
    }
  }

  @override
  void didUpdateWidget(_LoadingSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loading = widget.loading;
  }

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    return Stack(
      alignment: Alignment.center,
      // A spinner larger than a one-letter label still shows whole.
      clipBehavior: Clip.none,
      children: [
        AnimatedOpacity(
          opacity: _loading ? 0 : 1,
          duration: motion.fast,
          curve: motion.standard,
          // Unseen, it is still the button's name.
          alwaysIncludeSemantics: true,
          child: widget.child,
        ),
        // Out of the tree when it is not showing: a spinner never rests.
        // It is not read: the button says that it is busy.
        Positioned.fill(
          child: Center(
            child: PopIn(
              visible: _loading,
              child: ExcludeSemantics(
                child: UnaSpinner(size: widget.spinnerSize),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
