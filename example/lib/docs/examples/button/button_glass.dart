import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Buttons over a photograph, on the theme's glass: Liquid Glass on iOS
/// and macOS, frosted glass elsewhere.
class ButtonGlassExample extends StatefulWidget {
  const ButtonGlassExample({super.key});

  @override
  State<ButtonGlassExample> createState() => _ButtonGlassExampleState();
}

class _ButtonGlassExampleState extends State<ButtonGlassExample> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: ClipRRect(
        borderRadius: theme.radii.xl,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/photo_alpine_lake.jpg',
                fit: BoxFit.cover,
                semanticLabel: 'A lake under mountains',
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        UnaIconButton.glass(
                          icon: const PhosphorIcon(PhosphorIconsRegular.x),
                          semanticLabel: 'Close',
                          onPressed: () {},
                        ),
                        const Spacer(),
                        UnaIconButton.glass(
                          icon: const PhosphorIcon(
                            PhosphorIconsRegular.shareNetwork,
                          ),
                          semanticLabel: 'Share',
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        UnaButton.glass(
                          leading: PhosphorIcon(
                            _saved
                                ? PhosphorIconsFill.bookmarkSimple
                                : PhosphorIconsRegular.bookmarkSimple,
                          ),
                          onPressed: () => setState(() => _saved = !_saved),
                          child: Text(_saved ? 'Saved' : 'Save'),
                        ),
                        const UnaButton.glass(child: Text('Book')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
