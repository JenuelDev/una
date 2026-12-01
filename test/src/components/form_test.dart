import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/una.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      home: Scaffold(
        body: child,
      ),
    );
  }

  group('UnaForm - Dot Notation', () {
    testWidgets('converts dot notation field IDs to nested map by default', (
      tester,
    ) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'user.name',
                  initialValue: 'John',
                ),
                UnaTextFormField(
                  id: 'user.email',
                  initialValue: 'john@example.com',
                ),
                UnaTextFormField(
                  id: 'user.age',
                  initialValue: '30',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, const {
        'user': {
          'name': 'John',
          'email': 'john@example.com',
          'age': '30',
        },
      });
    });

    testWidgets('supports initial values with nested structure', (
      tester,
    ) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            initialValue: const {
              'user': {
                'name': 'Jane',
                'email': 'jane@example.com',
              },
            },
            child: Column(
              children: [
                UnaTextFormField(id: 'user.name'),
                UnaTextFormField(id: 'user.email'),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, {
        'user': {
          'name': 'Jane',
          'email': 'jane@example.com',
        },
      });
    });

    testWidgets('handles mixed flat and nested field IDs', (tester) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'username',
                  initialValue: 'john_doe',
                ),
                UnaTextFormField(
                  id: 'user.email',
                  initialValue: 'john@example.com',
                ),
                UnaTextFormField(
                  id: 'user.profile.bio',
                  initialValue: 'Developer',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, {
        'username': 'john_doe',
        'user': {
          'email': 'john@example.com',
          'profile': {
            'bio': 'Developer',
          },
        },
      });
    });

    testWidgets('uses custom separator when specified', (tester) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            fieldIdSeparator: '/',
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'user/name',
                  initialValue: 'John',
                ),
                UnaTextFormField(
                  id: 'user/email',
                  initialValue: 'john@example.com',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, {
        'user': {
          'name': 'John',
          'email': 'john@example.com',
        },
      });
    });

    testWidgets('disables dot notation when fieldIdSeparator is null', (
      tester,
    ) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            fieldIdSeparator: null,
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'user.name',
                  initialValue: 'John',
                ),
                UnaTextFormField(
                  id: 'user.email',
                  initialValue: 'john@example.com',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      // Should remain as flat keys
      expect(formValue, const {
        'user.name': 'John',
        'user.email': 'john@example.com',
      });
    });

    testWidgets('preserves custom initial values in nested structure', (
      tester,
    ) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            initialValue: const {
              'user': {
                'name': 'Initial Name',
                'country': 'Italy', // No field for this
              },
              'custom_field': 'custom_value',
            },
            child: Column(
              children: [
                UnaTextFormField(id: 'user.name'),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, {
        'user': {
          'name': 'Initial Name',
          'country': 'Italy', // Preserved from initial value
        },
        'custom_field': 'custom_value',
      });
    });

    testWidgets('handles deeply nested dot notation', (tester) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'company.department.team.member.name',
                  initialValue: 'Alice',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, const {
        'company': {
          'department': {
            'team': {
              'member': {
                'name': 'Alice',
              },
            },
          },
        },
      });
    });

    testWidgets('updates nested values correctly', (tester) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'user.name',
                  initialValue: 'John',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Update the value
      formKey.currentState!.setFieldValue('user.name', 'Jane');
      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, {
        'user': {
          'name': 'Jane',
        },
      });
    });

    testWidgets('works with different form field types', (tester) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'user.name',
                  initialValue: 'John',
                ),
                UnaCheckboxFormField(
                  id: 'user.active',
                  initialValue: true,
                  label: const Text('Active'),
                ),
                UnaSwitchFormField(
                  id: 'user.verified',
                  initialValue: false,
                  label: const Text('Verified'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, {
        'user': {
          'name': 'John',
          'active': true,
          'verified': false,
        },
      });
    });
  });

  group('UnaForm - onChanged', () {
    testWidgets(
      'fires with new value already present in formKey.currentState!.value',
      (tester) async {
        final formKey = GlobalKey<UnaFormState>();
        var seenValue = <String, dynamic>{};

        await tester.pumpWidget(
          createTestWidget(
            UnaForm(
              key: formKey,
              onChanged: () {
                seenValue = Map<String, dynamic>.from(
                  formKey.currentState!.value,
                );
              },
              child: UnaTextFormField(id: 'username'),
            ),
          ),
        );

        await tester.pumpAndSettle();

        await tester.enterText(find.byType(UnaTextField), 'hello');
        await tester.pumpAndSettle();

        expect(seenValue['username'], 'hello');
      },
    );
  });

  group('UnaForm - reset', () {
    testWidgets('a reset tells a field once that it changed and was reset', (
      tester,
    ) async {
      final formKey = GlobalKey<UnaFormState>();
      final changes = <String>[];
      var resets = 0;
      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: UnaTextFormField(
              id: 'username',
              initialValue: 'ada',
              onChanged: changes.add,
              onReset: () => resets++,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(UnaTextField), 'grace');
      await tester.pump();
      expect(changes, ['grace']);

      formKey.currentState!.reset();
      await tester.pump();
      expect(changes, ['grace', 'ada']);
      expect(resets, 1);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'ada',
      );
      expect(formKey.currentState!.value['username'], 'ada');
    });

    testWidgets('a textarea is told once as well, like a text field', (
      tester,
    ) async {
      final formKey = GlobalKey<UnaFormState>();
      final changes = <String>[];
      var resets = 0;
      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            child: UnaTextareaFormField(
              id: 'bio',
              initialValue: 'ada',
              onChanged: changes.add,
              onReset: () => resets++,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'grace');
      await tester.pump();
      expect(changes, ['grace']);

      // It used to report the reset a second time from its own override.
      formKey.currentState!.reset();
      await tester.pump();
      expect(changes, ['grace', 'ada']);
      expect(resets, 1);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'ada',
      );
      expect(formKey.currentState!.value['bio'], 'ada');
    });
  });

  group('UnaForm - Value Transformers with Dot Notation', () {
    testWidgets('applies transformers to nested values', (tester) async {
      final formKey = GlobalKey<UnaFormState>();

      await tester.pumpWidget(
        createTestWidget(
          UnaForm(
            key: formKey,
            initialValue: const {
              'user': {
                'age': '30',
              },
            },
            child: Column(
              children: [
                UnaTextFormField(
                  id: 'user.age',
                  toValueTransformer: (value) => value,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final formValue = formKey.currentState!.value;

      expect(formValue, const {
        'user': {
          'age': '30',
        },
      });
    });
  });
}
