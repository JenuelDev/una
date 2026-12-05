import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/utils/platform.dart';

/// The barrier's tint where the page behind it is not blurred.
///
/// A dialog's barrier is as light as `black/10` because the page behind it
/// is also blurred; without the blur the same tint barely separates the
/// two, so it is deepened two and a half times (`black/25`), as a drawer's
/// scrim is.
@internal
Color unblurredBarrierColor(Color color) =>
    color.withValues(alpha: math.min(color.a * 2.5, 1));

/// The tint and blur of the barrier behind a dialog or a sheet opened
/// under [theme], from the arguments the caller gave ([color],
/// [blurSigma]) and the theme's `primaryDialogTheme`.
///
/// In a phone's browser ([isMobileBrowser]) the theme's blur is dropped
/// and the tint deepened ([unblurredBarrierColor]), unless the theme's
/// `barrierBlurInMobileBrowser` is true: there the blur, grown with the
/// route on every frame, cost a quarter of a second at a time the first
/// times it was drawn. A blur the caller asks for by argument is kept.
@internal
({Color color, double blurSigma}) resolveBarrier(
  UnaThemeData theme, {
  Color? color,
  double? blurSigma,
}) {
  final dialogTheme = theme.primaryDialogTheme;
  final tint = color ?? dialogTheme.barrierColor ?? const Color(0x1a000000);
  if (blurSigma != null) return (color: tint, blurSigma: blurSigma);
  final sigma = dialogTheme.barrierBlurSigma ?? 2;
  if (sigma > 0 &&
      isMobileBrowser() &&
      dialogTheme.barrierBlurInMobileBrowser != true) {
    return (color: unblurredBarrierColor(tint), blurSigma: 0);
  }
  return (color: tint, blurSigma: sigma);
}
