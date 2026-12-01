import 'package:flutter/widgets.dart';
import 'package:una/src/icons/phosphor_font_anchor.dart';
import 'package:una/src/theme/data.dart';

/// Provides a [UnaThemeData] to its descendants.
///
/// `UnaApp` inserts one. Use [UnaTheme.merge] to override part of the theme
/// for a subtree.
class UnaTheme extends StatelessWidget {
  /// Creates a widget that applies [data] to [child].
  const UnaTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme for descendant widgets.
  final UnaThemeData data;

  /// The widget below this widget in the tree.
  final Widget child;

  /// Returns the nearest [UnaThemeData].
  ///
  /// Throws a [FlutterError] when there is no [UnaTheme] ancestor. When
  /// [listen] is true, [context] rebuilds when the theme changes.
  static UnaThemeData of(BuildContext context, {bool listen = true}) {
    final provider = maybeOf(context, listen: listen);
    if (provider == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary(
          'UnaTheme.of() called with a context that does not contain a '
          'UnaTheme.',
        ),
        ErrorDescription(
          'No UnaTheme ancestor could be found starting from the context '
          'that was passed to UnaTheme.of(). This can happen because you do '
          'not have a UnaApp widget (which introduces a UnaTheme), or it can '
          'happen if the context you use comes from a widget above this '
          'widget.',
        ),
        context.describeElement('The context used was'),
      ]);
    }
    return provider;
  }

  /// Creates a [UnaThemeData] that overrides the [UnaThemeData] in
  /// scope at this point in the widget tree.
  ///
  /// The given [data] is merged with the [data] from the default [UnaTheme]
  /// for the [BuildContext] where the widget is inserted.
  static Widget merge({
    Key? key,
    UnaThemeData? data,
    required Widget child,
  }) {
    return Builder(
      key: key,
      builder: (BuildContext context) {
        final parent = UnaTheme.of(context);
        return UnaTheme(data: parent.merge(data), child: child);
      },
    );
  }

  /// Returns the nearest [UnaThemeData], or null when there is no [UnaTheme]
  /// ancestor.
  ///
  /// When [listen] is true, [context] rebuilds when the theme changes.
  static UnaThemeData? maybeOf(
    BuildContext context, {
    bool listen = true,
  }) {
    if (listen) {
      return context
          .dependOnInheritedWidgetOfExactType<UnaInheritedTheme>()
          ?.theme
          .data;
    }
    final provider = context
        .getElementForInheritedWidgetOfExactType<UnaInheritedTheme>()
        ?.widget;

    return (provider as UnaInheritedTheme?)?.theme.data;
  }

  @override
  Widget build(BuildContext context) {
    return UnaInheritedTheme(
      theme: this,
      // Every una app has a theme, which makes this the place to keep
      // the icon fonts it does not use from being bundled whole.
      child: PhosphorFontAnchor.all(child: child),
    );
  }
}

/// The inherited widget that [UnaTheme] inserts.
///
/// It lets [InheritedTheme.capture] carry the theme into routes and overlays.
class UnaInheritedTheme extends InheritedTheme {
  /// Creates an inherited theme for [theme].
  const UnaInheritedTheme({
    super.key,
    required this.theme,
    required super.child,
  });

  /// The [UnaTheme] that inserted this widget.
  final UnaTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) {
    return UnaTheme(data: theme.data, child: child);
  }

  @override
  bool updateShouldNotify(UnaInheritedTheme oldWidget) =>
      theme.data != oldWidget.theme.data;
}

/// An interpolation between two [UnaThemeData]s.
///
/// This class specializes the interpolation of [Tween<UnaThemeData>] to call
/// the [UnaThemeData.lerp] method.
///
/// See [Tween] for a discussion on how to use interpolation objects.
class UnaThemeDataTween extends Tween<UnaThemeData> {
  /// Creates a [UnaThemeData] tween.
  ///
  /// The [begin] and [end] properties must be non-null before the tween is
  /// first used, but the arguments can be null if the values are going to be
  /// filled in later.
  UnaThemeDataTween({super.begin, super.end});

  /// Whether [begin] and [end] are laid out for different form factors.
  bool get _changesFormFactor {
    final from = begin;
    final to = end;
    return from != null && to != null && from.formFactor != to.formFactor;
  }

  // Overridden as well as [lerp]: a [Tween] never calls `lerp` at either end
  // — at t == 0 it hands back [begin] — and an implicit animation's first
  // frame is t == 0. Checking in `lerp` alone therefore still built one
  // frame of the old form factor's layout in a window that was already the
  // new size, which is exactly the frame a desktop app bar overflows a
  // phone-width window on.
  @override
  UnaThemeData transform(double t) {
    if (_changesFormFactor) return end!;
    return super.transform(t);
  }

  @override
  UnaThemeData lerp(double t) {
    // Two form factors are two layouts, not the ends of a range: 40-point
    // buttons on the way from 36 to 44 belong to neither. Interpolating would
    // also keep the old layout's metrics on screen for half the transition
    // while the window is already the new size, which is when things
    // overflow. So a change of form factor takes effect at once.
    if (_changesFormFactor) return end!;
    return UnaThemeData.lerp(begin, end, t)!;
  }
}

/// Animated version of [UnaTheme] which automatically transitions the colors
/// etc, over a given duration whenever the given theme changes.
class UnaAnimatedTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated theme.
  ///
  /// By default, the theme transition uses a linear curve.
  const UnaAnimatedTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// Specifies the color and typography values for descendant widgets.
  final UnaThemeData data;

  /// The widget below this widget in the tree.
  final Widget child;

  @override
  AnimatedWidgetBaseState<UnaAnimatedTheme> createState() =>
      _AnimatedThemeState();
}

class _AnimatedThemeState extends AnimatedWidgetBaseState<UnaAnimatedTheme> {
  UnaThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data =
        visitor(
              _data,
              widget.data,
              (dynamic value) =>
                  UnaThemeDataTween(begin: value as UnaThemeData),
            )!
            as UnaThemeDataTween;
  }

  @override
  Widget build(BuildContext context) {
    return UnaTheme(
      data: _data!.evaluate(animation),
      child: widget.child,
    );
  }
}
