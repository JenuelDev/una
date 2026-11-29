import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/form/form_fields.dart';
import 'package:example/docs/examples/form/form_more_fields.dart';
import 'package:example/docs/examples/form/form_otp.dart';
import 'package:example/docs/examples/form/form_profile.dart';

final formDoc = ComponentDoc(
  slug: 'form',
  title: 'Form',
  description:
      '`UnaForm` collects the value of every form field under its `id` '
      'and validates each field with its own `validator`.',
  examples: [
    ComponentExample(
      id: 'form_profile',
      title: 'Validation and submit',
      description:
          '`saveAndValidate` runs every validator, moves the focus to the '
          'first field that failed and returns whether the form is valid. '
          'The values are in `formKey.currentState!.value`, a map by id.',
      builder: (_) => const FormProfileExample(),
    ),
    ComponentExample(
      id: 'form_fields',
      title: 'Every field type',
      description:
          'Text field, select, textarea, radio group, date picker, time '
          'picker and switch, each as its `…FormField`.',
      minPreviewHeight: 480,
      builder: (_) => const FormFieldsExample(),
    ),
    ComponentExample(
      id: 'form_more_fields',
      title: 'The richer controls',
      description:
          'Autocomplete, date field, chip group, tag field, range slider, '
          'rating and colour picker, as form fields too.',
      minPreviewHeight: 640,
      builder: (_) => const FormMoreFieldsExample(),
    ),
    ComponentExample(
      id: 'form_otp',
      title: 'OTP verification',
      builder: (_) => const FormOtpExample(),
    ),
  ],
);
