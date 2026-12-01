// The first snippet of example/example.md, which pub.dev shows on the
// package's Example tab. Keep the two in sync.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaApp(
      theme: UnaThemeData(
        colorScheme: const GraphiteColorScheme.light(),
        // One of the four styles: fluid (the default), crisp, pebble or
        // sharp.
        style: StyleTokens.crisp,
      ),
      darkTheme: UnaThemeData(
        colorScheme: const GraphiteColorScheme.dark(),
        style: StyleTokens.crisp,
      ),
      home: const Center(child: SignUpCard()),
    );
  }
}

class SignUpCard extends StatelessWidget {
  const SignUpCard({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaCard(
      style: const UnaCardTheme(width: 360),
      title: const Text('Create an account'),
      description: const Text('Enter your details to get started.'),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          UnaButton(
            onPressed: () => UnaToaster.of(context).show(
              const UnaToast(title: Text('Account created')),
            ),
            child: const Text('Sign up'),
          ),
        ],
      ),
      child: UnaColumn(
        gap: GapSize.md,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const UnaTextField(placeholder: Text('Email')),
          UnaSelect<String>(
            placeholder: const Text('Plan'),
            options: const [
              UnaSelectOption(value: 'free', child: Text('Free')),
              UnaSelectOption(value: 'pro', child: Text('Pro')),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('the example.md app builds', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Sign up'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('example.md matches this file', () {
    String normalise(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
    String classes(String s) {
      final start = s.indexOf('class App');
      final end = s.indexOf('\n}\n', s.indexOf('class SignUpCard')) + 2;
      return normalise(s.substring(start, end));
    }

    expect(
      classes(File('example.md').readAsStringSync()),
      classes(File('test/example_md_test.dart').readAsStringSync()),
    );
  });
}
