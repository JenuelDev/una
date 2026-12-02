# Forms and values

## Controls are controlled

A control that holds a value shows `value` and reports a change through
`onChanged`; the parent decides what the value becomes. One that can
sensibly hold its own state also takes `initialValue` instead (never
both). A `controller` exists only where there is more to do than hold the
value: opening and closing, scrolling, editing text. Choosing from a set,
the unnamed constructor holds one value and `.multiple` a set (`values`,
`initialValues`, `onValuesChanged`): `UnaSelect`, `UnaToggleGroup`,
`UnaChipGroup`. A null `onChanged` disables the control.

```dart
class Preferences extends StatefulWidget {
  const Preferences({super.key});

  @override
  State<Preferences> createState() => _PreferencesState();
}

class _PreferencesState extends State<Preferences> {
  bool _digest = true;
  String? _language = 'en';
  double _volume = .4;

  @override
  Widget build(BuildContext context) {
    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UnaSwitch(
          value: _digest,
          onChanged: (value) => setState(() => _digest = value),
          label: const Text('Weekly digest'),
        ),
        UnaSelect<String>(
          value: _language,
          onChanged: (value) => setState(() => _language = value),
          placeholder: const Text('Language'),
          options: const [
            UnaSelectOption(value: 'en', label: 'English'),
            UnaSelectOption(value: 'sv', label: 'Svenska'),
          ],
          selectedOptionBuilder: (context, value) =>
              Text(value == 'en' ? 'English' : 'Svenska'),
        ),
        UnaSlider(
          value: _volume,
          onChanged: (value) => setState(() => _volume = value),
        ),
      ],
    );
  }
}
```

Text fields take a `TextEditingController` when you need one; otherwise
`initialValue` + `onChanged`.

## Pickers are fields

`UnaDatePicker`, `UnaDateRangePicker` and `UnaTimePicker` look like a text field
showing the value, and open a calendar in a popover on a desktop and a
bottom sheet (calendar or wheels) on a phone. `UnaDateField` and `UnaTimeField`
are typed, keyboard-first entry in small number fields. `UnaSelect` opens a
list in a popover (on a phone, a bottom sheet for the searchable and
multiple variants). `presentation: PickerPresentation.popover` or `.sheet`
forces one; the default, `.auto`, follows the form factor.

## UnaForm

A `UnaForm` collects its fields' values under their `id`s and runs
their validators. Each field is the control with a `label`, a
`description` and an error line:

```dart
class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _form = GlobalKey<UnaFormState>();

  void _submit() {
    final form = _form.currentState!;
    if (form.saveAndValidate()) {
      final values = form.value; // {'email': ..., 'plan': ..., 'terms': ...}
      UnaToaster.of(context).show(UnaToast(title: Text('Welcome, $values')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnaForm(
      key: _form,
      child: UnaColumn(
        gap: GapSize.lg,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnaTextFormField(
            id: 'email',
            label: const Text('Email'),
            placeholder: const Text('you@example.com'),
            keyboardType: TextInputType.emailAddress,
            validator: (v) => v.contains('@') ? null : 'Enter an email',
          ),
          UnaSelectFormField<String>(
            id: 'plan',
            label: const Text('Plan'),
            placeholder: const Text('Choose a plan'),
            options: const [
              UnaSelectOption(value: 'free', label: 'Free'),
              UnaSelectOption(value: 'pro', label: 'Pro'),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
            validator: (v) => v == null ? 'Choose a plan' : null,
          ),
          UnaCheckboxFormField(
            id: 'terms',
            initialValue: false,
            inputLabel: const Text('I accept the terms'),
            validator: (v) => v ? null : 'Accept the terms to go on',
          ),
          UnaButton(onPressed: _submit, child: const Text('Create account')),
        ],
      ),
    );
  }
}
```

- `saveAndValidate()` saves every field, validates them and moves the
  focus to the first invalid one (`focusOnInvalid`); `validate()`,
  `save()` and `reset()` do one step each. `value` is the map of values by id;
  `setFieldValue(id, value)` and `setFieldError(id, error)` change one.
- A form field holds its own value: give it `initialValue` (or the form an
  `initialValue` map), not `value`.
- `UnaForm.of(context)` reaches the form from below it.
- `autovalidateMode` decides when errors appear: on the form a
  `UnaAutovalidateMode` (default `alwaysAfterFirstValidation`), on a field
  Flutter's `AutovalidateMode`.
- A checkbox or switch field's own `label` is the field's; the text beside
  the box is `inputLabel` (and `inputDescription`).

### Every form field

| Control | Form field |
| --- | --- |
| `UnaTextField`, `UnaTextarea` | `UnaTextFormField` (and `UnaTextFormField.password`), `UnaTextareaFormField` |
| `UnaAutocomplete`, `UnaTagField`, `UnaNumberField`, `UnaOtpField` | `UnaAutocompleteFormField`, `UnaTagFormField`, `UnaNumberFormField`, `UnaOtpFormField` |
| `UnaCheckbox`, `UnaSwitch` | `UnaCheckboxFormField`, `UnaSwitchFormField` |
| `UnaRadioGroup`, `UnaSegmentedControl` | `UnaRadioGroupFormField`, `UnaSegmentedControlFormField` |
| `UnaToggleGroup`, `UnaToggleGroup.multiple` | `UnaToggleGroupFormField`, `UnaToggleGroupMultipleFormField` |
| `UnaChipGroup`, `UnaChipGroup.multiple` | `UnaChipGroupFormField`, `UnaChipGroupMultipleFormField` |
| `UnaSelect`, `UnaSelect.multiple` | `UnaSelectFormField`, `UnaSelectMultipleFormField` (both with `.withSearch`) |
| `UnaSlider`, `UnaRangeSlider`, `UnaRating` | `UnaSliderFormField`, `UnaRangeSliderFormField`, `UnaRatingFormField` |
| `UnaDatePicker`, `UnaDateRangePicker`, `UnaDateField` | `UnaDatePickerFormField`, `UnaDateRangePickerFormField`, `UnaDateFormField` |
| `UnaTimePicker`, `UnaTimeField` | `UnaTimePickerFormField`, `UnaTimeFormField` |
| `UnaColorPicker` | `UnaColorPickerFormField` |

A control of your own joins a form as a `UnaFormField<T>(id:, builder:)`
(or a subclass); `builder` gets the `FormFieldState<T>` (`value`,
`didChange`, `errorText`).

## Text input details

- `UnaTextField` has `clearable`, `UnaTextField.password` (with a reveal
  button), `showCounter`, and touch selection handles, toolbar and
  magnifier on phones. `UnaSearchField` is a text field for a query (a
  magnifier icon, a clear button; Escape clears, `clearOnEscape: false`
  stops it).
- A focused field scrolls itself clear of the keyboard and of a
  scaffold's footer, whole: with the label, description and error its
  form field gives it. The page it is in has to scroll
  (`UnaPageContainer(scrollable: true)`, a `ListView`); see
  [keyboard.md](keyboard.md) for the whole of it.
- `textInputAction: TextInputAction.next` moves on to the next field;
  dragging the page lets the keyboard go on a phone.
- `UnaKeyboardToolbar` puts previous/next/done above the software keyboard
  (`keyboardToolbarBuilder:` on the field), for a number pad with no
  return key.

See also: [text-field.md](../components/text-field.md),
[select.md](../components/select.md),
[date-picker.md](../components/date-picker.md),
[date-field.md](../components/date-field.md),
[time-picker.md](../components/time-picker.md),
[time-field.md](../components/time-field.md),
[checkbox.md](../components/checkbox.md),
[radio-group.md](../components/radio-group.md),
[otp-field.md](../components/otp-field.md),
[tag-field.md](../components/tag-field.md),
[number-field.md](../components/number-field.md),
[autocomplete.md](../components/autocomplete.md).
