import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  testWidgets('UnaTheme.of without a theme says so in a readable error', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    FlutterError? error;
    expect(
      () => UnaTheme.of(context),
      throwsA(
        isA<FlutterError>().having(
          (e) {
            error = e;
            return true;
          },
          'error',
          isTrue,
        ),
      ),
    );
    expect(
      error!.message,
      startsWith(
        'UnaTheme.of() called with a context that does not contain a '
        'UnaTheme.',
      ),
    );
    final text = error.toString();
    expect(text, contains('UnaApp'));
    expect(text, contains('The context used was'));
    // No source indentation or doubled blank lines from a literal.
    expect(text, isNot(contains('\n\n\n')));
    expect(text, isNot(contains('        ')));
  });
}
