import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class SwitchBasicExample extends StatefulWidget {
  const SwitchBasicExample({super.key});

  @override
  State<SwitchBasicExample> createState() => _SwitchBasicExampleState();
}

class _SwitchBasicExampleState extends State<SwitchBasicExample> {
  bool value = false;

  @override
  Widget build(BuildContext context) {
    return UnaSwitch(
      value: value,
      onChanged: (v) => setState(() => value = v),
      label: const Text('Airplane Mode'),
    );
  }
}
