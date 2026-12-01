import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/data.dart';

final _expandedActionsThemes = Expando<UnaThemeData>();

/// [theme] with every button variant as wide as its parent: what the actions
/// of a dialog or sheet on a narrow screen are built under.
///
/// `UnaThemeData.copyWith` runs the theme factory again, so the result is kept
/// per theme. Deriving it in `build` paid for every component theme on each
/// build of each open dialog, and handed the actions a new `UnaThemeData` to
/// compare against the last one.
UnaThemeData expandedActionsThemeOf(UnaThemeData theme) {
  return _expandedActionsThemes[theme] ??= () {
    UnaButtonTheme expanded(UnaButtonTheme button) =>
        button.copyWith(width: double.infinity, expands: true);
    return theme.copyWith(
      primaryButtonTheme: expanded(theme.primaryButtonTheme),
      secondaryButtonTheme: expanded(theme.secondaryButtonTheme),
      outlineButtonTheme: expanded(theme.outlineButtonTheme),
      ghostButtonTheme: expanded(theme.ghostButtonTheme),
      destructiveButtonTheme: expanded(theme.destructiveButtonTheme),
      glassButtonTheme: expanded(theme.glassButtonTheme),
    );
  }();
}
