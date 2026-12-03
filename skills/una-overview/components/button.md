# Button

A label that does something when pressed. Seven variants share one small API. Pick the one matching the action's weight, and say anything else about its look with one `style` object. A button that holds only an icon is a `UnaIconButton`.

## Variants

Primary for the main action, secondary and outline for the rest, destructive for irreversible actions, ghost for toolbars and link for inline navigation. Pass `variant:` or use the named constructors.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonVariantsExample extends StatelessWidget {
  const ButtonVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton(
          onPressed: () {},
          child: const Text('Primary'),
        ),
        UnaButton.secondary(
          onPressed: () {},
          child: const Text('Secondary'),
        ),
        UnaButton.destructive(
          onPressed: () {},
          child: const Text('Destructive'),
        ),
        UnaButton.outline(
          onPressed: () {},
          child: const Text('Outline'),
        ),
        UnaButton.ghost(
          onPressed: () {},
          child: const Text('Ghost'),
        ),
        UnaButton.link(
          onPressed: () {},
          child: const Text('Link'),
        ),
      ],
    );
  }
}
```

## Over a picture

`UnaButton.glass` and `UnaIconButton.glass` put a button on a round piece of the theme's glass, for a photograph, a map or a video that any fill would hide. It is Liquid Glass wherever the app draws Liquid Glass (iOS and macOS unless the theme says otherwise) and Serverpod Una's frosted glass elsewhere. Disabled, it dims what is on the glass, not the glass. Each is a backdrop filter, so use a few over a picture, not one on every row of a list.

```dart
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
```

## Sizes

`size` is `UnaButtonSize.sm`, `regular` (the default) or `lg`. The theme sets the metrics of each, larger on a phone.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonSizesExample extends StatelessWidget {
  const ButtonSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton.outline(
          size: UnaButtonSize.sm,
          onPressed: () {},
          child: const Text('Small'),
        ),
        UnaButton.outline(
          onPressed: () {},
          child: const Text('Regular'),
        ),
        UnaButton.outline(
          size: UnaButtonSize.lg,
          onPressed: () {},
          child: const Text('Large'),
        ),
      ],
    );
  }
}
```

## With icon

`leading` and `trailing` place icons around the label.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonIconExample extends StatelessWidget {
  const ButtonIconExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnaButton(
          onPressed: () {},
          leading: const PhosphorIcon(PhosphorIconsRegular.envelopeSimple),
          child: const Text('Login with Email'),
        ),
        UnaButton.outline(
          onPressed: () {},
          trailing: const PhosphorIcon(PhosphorIconsRegular.caretRight),
          child: const Text('Next'),
        ),
      ],
    );
  }
}
```

## Loading

`loading: true` shows a spinner in the place of the leading widget, or over the label when there is none, without changing the size of the button. A loading button ignores presses, keeps the focus and is announced as busy; it is not dimmed like a disabled one.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonLoadingExample extends StatefulWidget {
  const ButtonLoadingExample({super.key});

  @override
  State<ButtonLoadingExample> createState() => _ButtonLoadingExampleState();
}

class _ButtonLoadingExampleState extends State<ButtonLoadingExample> {
  final _busy = <String>{};
  final _timers = <Timer>[];

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  // Stands in for a request: two seconds of work.
  void _run(String action) {
    setState(() => _busy.add(action));
    _timers.add(
      Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _busy.remove(action));
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // With no leading widget the spinner lies over the label, which
        // keeps its room: the button does not change size.
        UnaButton(
          loading: _busy.contains('save'),
          onPressed: () => _run('save'),
          child: const Text('Save changes'),
        ),
        // With one, the spinner takes its place and the label stays.
        UnaButton.outline(
          loading: _busy.contains('export'),
          leading: const PhosphorIcon(PhosphorIconsRegular.downloadSimple),
          onPressed: () => _run('export'),
          child: const Text('Export'),
        ),
        UnaIconButton.outline(
          tooltip: 'Refresh',
          loading: _busy.contains('refresh'),
          onPressed: () => _run('refresh'),
          icon: const PhosphorIcon(PhosphorIconsRegular.arrowsClockwise),
        ),
      ],
    );
  }
}
```

## Restyling one button

A button's look is its variant's `UnaButtonTheme` in the theme. `style` takes the same object for one button, merged over the variant's, so it says only what is different, be that colours for each state, padding, width and height, the decoration, the text style or the icon size. `theme.buttonDecoration(radius:)` reshapes a button and its focus ring together.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonStyleExample extends StatelessWidget {
  const ButtonStyleExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    // The green is dark in a light theme and pale in a dark one.
    final onSuccess = UnaColorScheme.contrastingForeground(scheme.success);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // New corners: the outline and the focus ring follow them.
        UnaButton.outline(
          style: UnaButtonTheme(
            decoration: theme.buttonDecoration(radius: theme.radii.full),
          ),
          onPressed: () {},
          child: const Text('Follow'),
        ),
        // Colours for each state; the rest is still the primary button.
        UnaButton(
          style: UnaButtonTheme(
            backgroundColor: scheme.success,
            hoverBackgroundColor: scheme.success.withValues(alpha: .85),
            foregroundColor: onSuccess,
            hoverForegroundColor: onSuccess,
          ),
          onPressed: () {},
          leading: const PhosphorIcon(PhosphorIconsRegular.check),
          child: const Text('Approve'),
        ),
        // A fixed width, with the label at the start.
        UnaButton.secondary(
          style: const UnaButtonTheme(
            width: 200,
            mainAxisAlignment: MainAxisAlignment.start,
          ),
          onPressed: () {},
          leading: const PhosphorIcon(PhosphorIconsRegular.folder),
          child: const Text('Documents'),
        ),
      ],
    );
  }
}
```

## Other gestures

A button answers a press, a long press and the keyboard. For a double tap, a secondary tap or anything rarer, put a `UnaGestureDetector` around it, and the button keeps its press.

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ButtonGesturesExample extends StatefulWidget {
  const ButtonGesturesExample({super.key});

  @override
  State<ButtonGesturesExample> createState() => _ButtonGesturesExampleState();
}

class _ButtonGesturesExampleState extends State<ButtonGesturesExample> {
  String last = 'Nothing yet';

  void _say(String what) => setState(() => last = what);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        // The button answers a press and a long press; the detector around
        // it adds what a button has no callback for.
        UnaGestureDetector(
          onDoubleTap: () => _say('Double tap'),
          onSecondaryTapDown: (_) => _say('Secondary tap'),
          child: UnaButton.outline(
            onPressed: () => _say('Pressed'),
            onLongPress: () => _say('Long press'),
            leading: const PhosphorIcon(PhosphorIconsRegular.image),
            child: const Text('Photo'),
          ),
        ),
        Text(last, style: theme.textTheme.muted),
      ],
    );
  }
}
```
