import 'package:flutter/widgets.dart';
import 'package:una/src/theme/form_factor.dart';
import 'package:una/src/theme/theme.dart';

/// Builds one of two layouts from the theme's form factor.
///
/// ```dart
/// FormFactorBuilder(
///   mobile: (context) => const ConversationList(),
///   desktop: (context) => const Row(
///     children: [ConversationList(), Expanded(child: Conversation())],
///   ),
/// )
/// ```
///
/// Use it where a screen is arranged differently on a phone, not merely
/// sized differently: sizes already follow the form factor through the
/// theme. Read `UnaTheme.of(context).formFactor` for a one-off branch.
class FormFactorBuilder extends StatelessWidget {
  /// Creates a form-factor switch.
  const FormFactorBuilder({
    required this.mobile,
    required this.desktop,
    super.key,
  });

  /// Builds the layout for a phone-sized screen.
  final WidgetBuilder mobile;

  /// Builds the layout for a desktop-sized screen.
  final WidgetBuilder desktop;

  @override
  Widget build(BuildContext context) =>
      switch (UnaTheme.of(context).formFactor) {
        FormFactor.mobile => mobile(context),
        FormFactor.desktop => desktop(context),
      };
}
