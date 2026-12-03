import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:una/una.dart';

/// The Serverpod Una logo: the Serverpod mark, "Serverpod", a divider and
/// "Una", drawn from `assets/brand/` in the version for the page under it.
///
/// The logo is a brand asset in fixed colours, so it does not follow the
/// theme's palette; only its ink follows the brightness.
class UnaLogo extends StatelessWidget {
  const UnaLogo({this.onPressed, super.key});

  /// Called when the logo is tapped.
  final VoidCallback? onPressed;

  /// The logo on a dark page and on a light one.
  static const darkAsset = 'assets/brand/serverpod-una-logo-on-dark.svg';
  static const lightAsset = 'assets/brand/serverpod-una-logo-on-light.svg';

  /// The Serverpod mark alone, which the web icons are made from.
  static const markAsset = 'assets/brand/serverpod-mark.svg';

  /// The artwork's own proportions (its view box).
  static const aspectRatio = 367.44 / 68.13;

  static const _label = 'Serverpod Una';

  /// The logo's height: off the theme's scales on purpose, since the
  /// logo is a brand asset.
  static double heightOf(BuildContext context) =>
      UnaTheme.of(context).formFactor == FormFactor.mobile ? 28 : 30;

  /// The width the logo takes in [context].
  static double widthOf(BuildContext context) =>
      (heightOf(context) * aspectRatio).ceilToDouble();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final height = heightOf(context);
    final logo = SvgPicture.asset(
      theme.brightness == Brightness.dark ? darkAsset : lightAsset,
      // Sized up front, so the bar does not move when the picture loads.
      width: widthOf(context),
      height: height,
      excludeFromSemantics: true,
    );

    if (onPressed == null) {
      return Semantics(label: _label, image: true, child: logo);
    }
    return Pressable(
      onPressed: onPressed,
      semanticLabel: '$_label home',
      builder: (context, states) => FocusRing(
        visible: states.contains(WidgetState.focused),
        borderRadius: BorderRadius.circular(height / 4),
        child: logo,
      ),
    );
  }
}
