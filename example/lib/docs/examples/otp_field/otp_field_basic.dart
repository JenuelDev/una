import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class OtpFieldBasicExample extends StatelessWidget {
  const OtpFieldBasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaOtpField(
      maxLength: 6,
      onChanged: (value) {},
      children: const [
        UnaOtpFieldGroup(
          children: [
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
          ],
        ),
        PhosphorIcon(PhosphorIconsRegular.dotOutline),
        UnaOtpFieldGroup(
          children: [
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
          ],
        ),
      ],
    );
  }
}
