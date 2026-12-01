import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/components/card.dart';
import 'package:una/src/components/form/fields/text_field.dart';
import 'package:una/src/components/tabs.dart';
import 'package:una/src/theme/color_scheme/iris.dart';
import 'package:una/src/theme/components/tabs.dart';
import 'package:una/src/theme/data.dart';

void main() {
  // Helper method to create a test widget wrapped in UnaApp and Scaffold
  Widget createTestWidget(Widget child) {
    return UnaApp(
      theme: UnaThemeData(
        tabsTheme: const UnaTabsTheme(
          tabBarConstraints: BoxConstraints(maxWidth: 400),
          contentConstraints: BoxConstraints(maxWidth: 400),
        ),
      ),
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(body: child),
    );
  }

  Widget createColorTestWidget({
    ({Color selected, Color unselected})? themeForegroundColor,
  }) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      theme: UnaThemeData(
        colorScheme: const IrisColorScheme.light(),
        brightness: Brightness.light,
        tabsTheme: UnaTabsTheme(
          tabBarConstraints: const BoxConstraints(maxWidth: 400),
          contentConstraints: const BoxConstraints(maxWidth: 400),
          tabSelectedForegroundColor: themeForegroundColor?.selected,
          tabForegroundColor: themeForegroundColor?.unselected,
        ),
      ),
      home: Scaffold(
        body: UnaTabs<String>(
          value: 'account',
          // Without it the tabs are inert, and drawn so.
          onChanged: (_) {},
          tabs: [
            UnaTab(
              value: 'account',
              content: UnaCard(
                title: const Text('Account'),
                description: const Text(
                  """Make changes to your account here. Click save when you're done.""",
                ),
                footer: const UnaButton(
                  onPressed: _noop,
                  child: Text('Save changes'),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 16),
                    UnaTextFormField(
                      label: const Text('Name'),
                      initialValue: 'Ale',
                    ),
                    const SizedBox(height: 8),
                    UnaTextFormField(
                      label: const Text('Username'),
                      initialValue: 'nank1ro',
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              child: const Text('AccountTab'),
            ),
            UnaTab(
              value: 'password',
              content: UnaCard(
                title: const Text('Password'),
                description: const Text(
                  """Change your password here. After saving, you'll be logged out.""",
                ),
                footer: const UnaButton(
                  onPressed: _noop,
                  child: Text('Save password'),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    UnaTextFormField(
                      label: const Text('Current password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 8),
                    UnaTextFormField(
                      label: const Text('New password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              child: const Text('PasswordTab'),
            ),
          ],
        ),
      ),
    );
  }

  group('Tabs', () {
    testWidgets('Tabs matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          UnaTabs<String>(
            value: 'account',
            // Without it the tabs are inert, and drawn so.
            onChanged: (_) {},
            tabs: [
              UnaTab(
                value: 'account',
                content: UnaCard(
                  title: const Text('Account'),
                  description: const Text(
                    """Make changes to your account here. Click save when you're done.""",
                  ),
                  footer: const UnaButton(
                    onPressed: _noop,
                    child: Text('Save changes'),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      UnaTextFormField(
                        label: const Text('Name'),
                        initialValue: 'Ale',
                      ),
                      const SizedBox(height: 8),
                      UnaTextFormField(
                        label: const Text('Username'),
                        initialValue: 'nank1ro',
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                child: const Text('Account'),
              ),
              UnaTab(
                value: 'password',
                content: UnaCard(
                  title: const Text('Password'),
                  description: const Text(
                    """Change your password here. After saving, you'll be logged out.""",
                  ),
                  footer: const UnaButton(
                    onPressed: _noop,
                    child: Text('Save password'),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      UnaTextFormField(
                        label: const Text('Current password'),
                        obscureText: true,
                      ),
                      const SizedBox(height: 8),
                      UnaTextFormField(
                        label: const Text('New password'),
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                child: const Text('Password'),
              ),
            ],
          ),
        ),
      );

      await expectLater(
        find.byType(UnaTabs<String>),
        matchesGoldenFile('goldens/tabs.png'),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('Tab applies the correct color to the button when provided '
        'from Theme', (tester) async {
      const redColor = Color(0xFFFF0000);
      const blueColor = Color(0xFF0000FF);
      await tester.pumpWidget(
        createColorTestWidget(
          themeForegroundColor: (selected: blueColor, unselected: redColor),
        ),
      );

      // Test the color of the tab buttons
      final accountTextStyle = tester.widget<DefaultTextStyle>(
        find.widgetWithText(DefaultTextStyle, 'AccountTab').first,
      );
      final passwordTextStyle = tester.widget<DefaultTextStyle>(
        find.widgetWithText(DefaultTextStyle, 'PasswordTab').first,
      );
      expect(accountTextStyle.style.color, blueColor);
      expect(passwordTextStyle.style.color, redColor);

      await tester.pumpAndSettle();
    });
  });
}

/// A callback, so a button is enabled.
void _noop() {}
