import 'package:example/docs/phone_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// `translucent`, on and off, on una's own bar and on Liquid Glass. On: the
/// page under the bar blurred and tinted with the bar colour. Off: the bar
/// colour, opaque. The photo starts under the bar; scroll a list to bring
/// the rows under it.
class AppBarTranslucentExample extends StatelessWidget {
  const AppBarTranslucentExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: WrapAlignment.center,
      children: [
        _Screen(label: 'Translucent', translucent: true),
        _Screen(label: 'Opaque', translucent: false),
        _Screen(
          label: 'Liquid Glass, translucent',
          translucent: true,
          glass: true,
        ),
        _Screen(label: 'Liquid Glass, opaque', translucent: false, glass: true),
      ],
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({
    required this.label,
    required this.translucent,
    this.glass = false,
  });

  final String label;
  final bool translucent;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(label, style: theme.textTheme.small),
        PhoneFrame(
          height: 420,
          child: UnaScaffold(
            appBar: UnaAppBar(
              translucent: translucent,
              liquidGlass: glass
                  ? LiquidGlassMode.always
                  : LiquidGlassMode.never,
              title: const Text('Lofoten'),
              actions: [
                UnaIconButton(
                  icon: const PhosphorIcon(PhosphorIconsRegular.heart),
                  semanticLabel: 'Save',
                  onPressed: () {},
                ),
              ],
            ),
            // No padding of its own: the photo starts under the bar.
            body: ListView(
              padding: EdgeInsets.zero,
              children: [
                Image.asset(
                  'assets/images/photo_alpine_lake.jpg',
                  height: 240,
                  fit: BoxFit.cover,
                ),
                for (final name in const [
                  'Reine',
                  'Hamnøy',
                  'Sakrisøy',
                  'Nusfjord',
                  'Henningsvær',
                  'Kvalvika',
                  'Ryten',
                  'Haukland',
                ])
                  UnaListTile(
                    title: Text(name),
                    showChevron: true,
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
