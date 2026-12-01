import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/segmented_control.dart';

/// A [UnaSegmentedControl] as a field of a `UnaForm`: it holds its value,
/// validates, saves and resets with the form, and shows the field's label,
/// description and error around the control.
///
/// ```dart
/// UnaSegmentedControlFormField<Plan>(
///   id: 'plan',
///   label: const Text('Billing period'),
///   initialValue: Plan.monthly,
///   segments: const [
///     UnaSegment(value: Plan.monthly, label: Text('Monthly')),
///     UnaSegment(value: Plan.yearly, label: Text('Yearly')),
///   ],
///   validator: (plan) => plan == null ? 'Choose a period' : null,
/// )
/// ```
///
/// With no [initialValue] no segment is chosen until the user picks one.
class UnaSegmentedControlFormField<T> extends UnaFormField<T> {
  /// Creates a segmented control form field.
  UnaSegmentedControlFormField({
    required List<UnaSegment<T>> segments,
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    ValueChanged<T>? onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.validator,

    /// Whether the segments share the width of the field.
    bool expands = false,
  }) : super(
         onChanged: onChanged == null
             ? null
             : (value) {
                 if (value is T) onChanged(value);
               },
         builder: (state) => UnaSegmentedControl<T>(
           segments: segments,
           value: state.value,
           expands: expands,
           enabled: (state as _SegmentedControlFormFieldState<T>).enabled,
           onChanged: state.didChange,
         ),
       );

  @override
  UnaFormFieldState<UnaSegmentedControlFormField<T>, T> createState() =>
      _SegmentedControlFormFieldState<T>();
}

/// The state of a [UnaSegmentedControlFormField].
class _SegmentedControlFormFieldState<T>
    extends UnaFormFieldState<UnaSegmentedControlFormField<T>, T> {}
