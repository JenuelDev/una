import 'package:flutter/widgets.dart';
import 'package:una/src/theme/theme.dart';

/// Asserts that [context] has a [UnaTheme] ancestor.
///
/// Throws a [FlutterError] in debug mode when there is none. Always returns
/// true, so call it inside an `assert`.
bool debugCheckHasTheme(BuildContext context) {
  assert(() {
    if (context.widget is! UnaInheritedTheme &&
        context.getElementForInheritedWidgetOfExactType<UnaInheritedTheme>() ==
            null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary('No UnaTheme widget ancestor found.'),
        ErrorDescription(
          '${context.widget.runtimeType} widgets require a UnaTheme widget '
          'ancestor.',
        ),
        context.describeWidget(
          'The specific widget that could not find a UnaTheme ancestor was',
        ),
        context.describeOwnershipChain(
          'The ownership chain for the affected widget is',
        ),
        ErrorHint(
          'No UnaTheme ancestor could be found starting from the context '
          'that was passed to UnaTheme.of(). This can happen because the '
          'app is not wrapped with the Una widget.',
        ),
      ]);
    }
    return true;
  }());
  return true;
}
