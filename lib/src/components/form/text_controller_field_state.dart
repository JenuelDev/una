import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/form/field.dart';

/// Keeps a text form field's value and its [TextEditingController] in step.
///
/// The controller is the one the widget passes ([controllerOf]) or, when it
/// passes none, one the state creates and disposes. Typing copies the text
/// into the field's value; [didChange] (and so a reset) copies the value
/// into the controller.
@internal
mixin TextControllerFieldState<F extends UnaFormField<String>>
    on UnaFormFieldState<F, String> {
  TextEditingController? _controller;

  /// The controller [widget] passes, or null when it passes none.
  TextEditingController? controllerOf(F widget);

  /// The controller in use: the widget's when given, otherwise an internal
  /// one.
  TextEditingController get controller => controllerOf(widget) ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (controllerOf(widget) == null) {
      _controller = TextEditingController(text: value);
    }
    controller.addListener(onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant F oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = controllerOf(oldWidget);
    final next = controllerOf(widget);
    if (next == old) return;
    // Move the listener with the controller. It used to stay on the old one,
    // and dispose() then removed it from the wrong controller.
    (old ?? _controller)?.removeListener(onControllerChanged);
    if (next != null) {
      _controller?.dispose();
      _controller = null;
    } else {
      _controller = TextEditingController(text: value);
    }
    controller.addListener(onControllerChanged);
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (controller.text != value) {
      controller.text = value ?? '';
    }
  }

  @override
  void dispose() {
    controller.removeListener(onControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  /// Copies the controller's text into the field's value.
  void onControllerChanged() {
    if (controller.text != value) {
      didChange(controller.text);
    }
  }
}
