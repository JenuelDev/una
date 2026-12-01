import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `centerTitle` puts the title in the centre of the bar — not of the space
/// the buttons leave — the way a pushed page is titled on iOS.
class AppBarCenterTitleExample extends StatelessWidget {
  const AppBarCenterTitleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      height: 260,
      child: UnaScaffold(
        appBar: UnaAppBar(
          centerTitle: true,
          leading: UnaBackButton(onPressed: () {}),
          title: const Text('Notifications'),
          actions: [
            UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.gear),
              semanticLabel: 'Settings',
              onPressed: () {},
            ),
            UnaIconButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.checks),
              semanticLabel: 'Mark all as read',
              onPressed: () {},
            ),
          ],
        ),
        body: Center(
          child: Text(
            'You are all caught up',
            style: UnaTheme.of(context).textTheme.muted,
          ),
        ),
      ),
    );
  }
}
