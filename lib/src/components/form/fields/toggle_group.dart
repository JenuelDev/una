import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';
import 'package:una/src/components/toggle.dart';

/// A [UnaToggleGroup] that takes part in a `UnaForm`, with a label, a
/// description and validation. Its value is the selected value, or null.
/// For a set of values, use [UnaToggleGroupMultipleFormField].
///
/// ```dart
/// UnaToggleGroupFormField<String>(
///   id: 'size',
///   label: const Text('Size'),
///   validator: (size) => size == null ? 'Pick a size' : null,
///   items: const [
///     UnaToggleGroupItem(value: 's', child: Text('S')),
///     UnaToggleGroupItem(value: 'm', child: Text('M')),
///     UnaToggleGroupItem(value: 'l', child: Text('L')),
///   ],
/// )
/// ```
class UnaToggleGroupFormField<T> extends UnaFormField<T> {
  /// Creates a toggle group form field that holds one value.
  UnaToggleGroupFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.validator,
    super.initialValue,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,

    /// The items of the group.
    required List<UnaToggleGroupItem<T>> items,

    /// Whether tapping the selected item clears it.
    bool allowDeselection = true,

    /// The visual style of the toggles.
    UnaToggleVariant variant = UnaToggleVariant.primary,

    /// The gap between the items; 0 joins them into one bar.
    double? gap,

    /// The direction the items are laid out in.
    Axis axis = Axis.horizontal,
  }) : super(
         builder: (field) {
           final state = field as _ToggleGroupFormFieldState<T>;
           // The label names the group for assistive technology.
           return Align(
             alignment: AlignmentDirectional.centerStart,
             widthFactor: 1,
             heightFactor: 1,
             child: UnaToggleGroup<T>(
               value: state.value,
               onChanged: state.didChange,
               allowDeselection: allowDeselection,
               enabled: state.enabled,
               variant: variant,
               gap: gap,
               axis: axis,
               items: items,
             ),
           );
         },
       );

  @override
  UnaFormFieldState<UnaToggleGroupFormField<T>, T> createState() =>
      _ToggleGroupFormFieldState<T>();
}

/// The state of a [UnaToggleGroupFormField].
class _ToggleGroupFormFieldState<T>
    extends UnaFormFieldState<UnaToggleGroupFormField<T>, T> {}

/// A [UnaToggleGroup.multiple] that takes part in a `UnaForm`, with a
/// label, a description and validation. Its value is the set of selected
/// values.
///
/// ```dart
/// UnaToggleGroupMultipleFormField<String>(
///   id: 'days',
///   label: const Text('Delivery days'),
///   validator: (days) => days.isEmpty ? 'Pick at least one day' : null,
///   items: const [
///     UnaToggleGroupItem(value: 'mon', child: Text('Mon')),
///     UnaToggleGroupItem(value: 'wed', child: Text('Wed')),
///     UnaToggleGroupItem(value: 'fri', child: Text('Fri')),
///   ],
/// )
/// ```
class UnaToggleGroupMultipleFormField<T> extends UnaFormField<Set<T>> {
  /// Creates a toggle group form field that holds a set of values.
  UnaToggleGroupMultipleFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    ValueChanged<Set<T>>? onChanged,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,

    /// The items of the group.
    required List<UnaToggleGroupItem<T>> items,

    /// The values selected at first. Defaults to none.
    Set<T> initialValue = const {},

    /// Whether the selection may become empty.
    bool allowDeselection = true,

    /// Returns an error message for the selection, or null when it is
    /// valid.
    String? Function(Set<T>)? validator,

    /// The visual style of the toggles.
    UnaToggleVariant variant = UnaToggleVariant.primary,

    /// The gap between the items; 0 joins them into one bar.
    double? gap,

    /// The direction the items are laid out in.
    Axis axis = Axis.horizontal,
  }) : super(
         initialValue: initialValue,
         onChanged: (!enabled || onChanged == null)
             ? null
             : (values) => onChanged(values ?? const {}),
         validator: validator == null
             ? null
             : (values) => validator(values ?? const {}),
         builder: (field) {
           final state = field as _ToggleGroupMultipleFormFieldState<T>;
           // The label names the group for assistive technology.
           return Align(
             alignment: AlignmentDirectional.centerStart,
             widthFactor: 1,
             heightFactor: 1,
             child: UnaToggleGroup<T>.multiple(
               values: state.value ?? <T>{},
               onValuesChanged: state.didChange,
               allowDeselection: allowDeselection,
               enabled: state.enabled,
               variant: variant,
               gap: gap,
               axis: axis,
               items: items,
             ),
           );
         },
       );

  @override
  UnaFormFieldState<UnaToggleGroupMultipleFormField<T>, Set<T>> createState() =>
      _ToggleGroupMultipleFormFieldState<T>();
}

/// The state of a [UnaToggleGroupMultipleFormField].
class _ToggleGroupMultipleFormFieldState<T>
    extends UnaFormFieldState<UnaToggleGroupMultipleFormField<T>, Set<T>> {}
