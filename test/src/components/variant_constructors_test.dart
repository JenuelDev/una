import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// The unnamed constructor of a widget with variants takes `variant:`, and a
/// named constructor is a shortcut for one value of it.
void main() {
  Widget app(Widget child) => UnaApp(home: Center(child: child));

  test('a named constructor is the unnamed one with its variant', () {
    expect(const UnaDivider().variant, UnaDividerVariant.horizontal);
    expect(const UnaDivider.vertical().variant, UnaDividerVariant.vertical);
    expect(
      const UnaDivider(variant: UnaDividerVariant.vertical).variant,
      const UnaDivider.vertical().variant,
    );

    const label = Text('x');
    // None named: primary, or the look a bar gives its buttons.
    expect(const UnaButton(child: label).variant, isNull);
    expect(
      const UnaButton(variant: UnaButtonVariant.ghost, child: label).variant,
      const UnaButton.ghost(child: label).variant,
    );
    expect(
      const UnaIconButton(
        variant: UnaButtonVariant.outline,
        icon: label,
      ).variant,
      const UnaIconButton.outline(icon: label).variant,
    );
    expect(
      const UnaBadge(variant: UnaBadgeVariant.outline, child: label).variant,
      const UnaBadge.outline(child: label).variant,
    );
    expect(
      const UnaToggle(
        variant: UnaToggleVariant.outline,
        value: false,
        child: label,
      ).variant,
      const UnaToggle.outline(value: false, child: label).variant,
    );
    expect(
      const UnaDialog(variant: UnaDialogVariant.alert).variant,
      const UnaDialog.alert().variant,
    );
    expect(
      const UnaTableCell(
        variant: UnaTableCellVariant.header,
        child: label,
      ).variant,
      const UnaTableCell.header(child: label).variant,
    );
  });

  test('UnaIconButton has no link variant', () {
    expect(
      () =>
          UnaIconButton(variant: UnaButtonVariant.link, icon: const Text('x')),
      throwsAssertionError,
    );
  });

  group('Select', () {
    const options = [UnaSelectOption(value: 'a', child: Text('a'))];

    test('each value shape takes its own two variants', () {
      expect(
        UnaSelect<String>(
          variant: UnaSelectVariant.search,
          options: options,
          onSearchChanged: (_) {},
        ).variant,
        UnaSelectVariant.search,
      );
      expect(
        UnaSelect<String>.multiple(
          variant: UnaSelectVariant.multipleWithSearch,
          options: options,
          onSearchChanged: (_) {},
        ).variant,
        UnaSelectVariant.multipleWithSearch,
      );
      expect(
        () => UnaSelect<String>(
          variant: UnaSelectVariant.multiple,
          options: options,
        ),
        throwsAssertionError,
      );
      expect(
        () => UnaSelect<String>.multiple(
          variant: UnaSelectVariant.search,
          options: options,
        ),
        throwsAssertionError,
      );
      // A search variant needs a way to hear the query.
      expect(
        () => UnaSelect<String>(
          variant: UnaSelectVariant.search,
          options: options,
        ),
        throwsAssertionError,
      );
      // The multiple variant does not.
      expect(
        const UnaSelect<String>.multiple(options: options).variant,
        UnaSelectVariant.multiple,
      );
    });

    testWidgets('the form fields pass their variant on', (tester) async {
      await tester.pumpWidget(
        app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UnaSelectFormField<String>(
                variant: UnaSelectVariant.search,
                options: options,
                placeholder: const Text('one'),
                onSearchChanged: (_) {},
                selectedOptionBuilder: (context, value) => Text(value),
              ),
              UnaSelectFormField<String>(
                options: options,
                placeholder: const Text('one'),
                selectedOptionBuilder: (context, value) => Text(value),
              ),
              UnaSelectMultipleFormField<String>(
                variant: UnaSelectVariant.multipleWithSearch,
                options: options,
                placeholder: const Text('many'),
                onSearchChanged: (_) {},
                selectedOptionsBuilder: (context, values) =>
                    Text(values.join()),
              ),
              UnaSelectMultipleFormField<String>(
                options: options,
                placeholder: const Text('many'),
                selectedOptionsBuilder: (context, values) =>
                    Text(values.join()),
              ),
            ],
          ),
        ),
      );
      final variants = tester
          .widgetList<UnaSelect<String>>(find.byType(UnaSelect<String>))
          .map((select) => select.variant)
          .toList();
      expect(variants, [
        UnaSelectVariant.search,
        UnaSelectVariant.primary,
        UnaSelectVariant.multipleWithSearch,
        UnaSelectVariant.multiple,
      ]);
    });
  });
}
