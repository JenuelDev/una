import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../frames.dart';

/// The size of the hero image.
const heroSize = Size(1600, 940);

/// The captures [HeroScene] shows.
const heroCaptures = [
  'cowork-desktop-board',
  'social-phone-home',
  'banking-phone-home',
];

/// The hero: Una Cowork's board in a desktop window, with Una Social and
/// Una Banking on phones in front of it.
class HeroScene extends StatelessWidget {
  /// Creates the hero from [captures].
  const HeroScene(this.captures, {super.key});

  /// The decoded captures, by name.
  final Map<String, ui.Image> captures;

  @override
  Widget build(BuildContext context) {
    const phone = 262.0;
    return Aurora(
      base: const Color(0xFFEEF1F8),
      glows: const [
        (Color(0xFFAEBBFF), Alignment(-1.05, -1), .55),
        (Color(0xFF9FE8D4), Alignment(.1, 1.25), .5),
        (Color(0xFFFFC9B5), Alignment(1.1, -.2), .45),
        (Color(0xFFF7C1E3), Alignment(-.9, 1.1), .38),
        (Color(0xFFC9D8FF), Alignment(.9, 1.1), .35),
      ],
      child: Stack(
        children: [
          Positioned(
            left: 250,
            top: 84,
            child: CaptureWindow(
              image: captures['cowork-desktop-board']!,
              width: 1100,
              title: 'Una Cowork',
            ),
          ),
          Positioned(
            left: 166,
            top: 262,
            child: CapturePhone(
              image: captures['social-phone-home']!,
              width: phone,
            ),
          ),
          Positioned(
            right: 166,
            top: 262,
            child: CapturePhone(
              image: captures['banking-phone-home']!,
              width: phone,
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the demo apps: its desktop window and its phone.
class AppShot {
  /// Describes an app's image.
  const AppShot({
    required this.name,
    required this.title,
    required this.desktop,
    required this.phone,
    required this.base,
    required this.glows,
    this.dark = false,
  });

  /// The image's name: `app-<name>`.
  final String name;

  /// The window's title.
  final String title;

  /// The capture in the window.
  final String desktop;

  /// The capture on the phone.
  final String phone;

  /// The colour behind them.
  final Color base;

  /// The glows over [base].
  final List<(Color, Alignment, double)> glows;

  /// Whether the desktop capture is of a dark screen.
  final bool dark;
}

/// The four demo apps, in the order the README shows them.
const appShots = [
  AppShot(
    name: 'social',
    title: 'Una Social',
    desktop: 'social-desktop-home',
    phone: 'social-phone-home',
    base: Color(0xFFECEEFB),
    glows: [
      (Color(0xFFA5A0FF), Alignment.topLeft, .6),
      (Color(0xFFBFE3FF), Alignment(1, 1.1), .55),
      (Color(0xFFF5C6F0), Alignment(1.1, -.9), .4),
    ],
  ),
  AppShot(
    name: 'cowork',
    title: 'Una Cowork',
    desktop: 'cowork-desktop-board',
    phone: 'cowork-phone-home',
    base: Color(0xFFE9F5F0),
    glows: [
      (Color(0xFF8FE3C0), Alignment.topLeft, .6),
      (Color(0xFFB7E4F4), Alignment(1, 1.1), .55),
      (Color(0xFFE4F0B0), Alignment(1.1, -.9), .4),
    ],
  ),
  AppShot(
    name: 'banking',
    title: 'Una Banking',
    desktop: 'banking-desktop-home',
    phone: 'banking-phone-cards',
    dark: true,
    base: Color(0xFF16121A),
    glows: [
      (Color(0xFFB8432B), Alignment.topLeft, .6),
      (Color(0xFF6B2A52), Alignment(1, 1.1), .6),
      (Color(0xFF3C2A6B), Alignment(1.1, -.9), .4),
    ],
  ),
  AppShot(
    name: 'dating',
    title: 'Una Dating',
    desktop: 'dating-desktop-discover',
    phone: 'dating-phone-discover',
    base: Color(0xFFFBEDF3),
    glows: [
      (Color(0xFFFFA9CC), Alignment.topLeft, .6),
      (Color(0xFFFFD1A6), Alignment(1, 1.1), .55),
      (Color(0xFFE0B8FF), Alignment(1.1, -.9), .4),
    ],
  ),
];

/// The size of an app's image.
const appSize = Size(1280, 800);

/// An app in a desktop window with its phone in front.
class AppScene extends StatelessWidget {
  /// Creates the image of [shot] from [captures].
  const AppScene(this.shot, this.captures, {super.key});

  /// Which app.
  final AppShot shot;

  /// The decoded captures, by name.
  final Map<String, ui.Image> captures;

  @override
  Widget build(BuildContext context) {
    return Aurora(
      base: shot.base,
      glows: shot.glows,
      child: Stack(
        children: [
          Positioned(
            left: 64,
            top: 72,
            child: CaptureWindow(
              image: captures[shot.desktop]!,
              width: 980,
              dark: shot.dark,
              title: shot.title,
            ),
          ),
          Positioned(
            right: 56,
            top: 176,
            child: CapturePhone(image: captures[shot.phone]!, width: 262),
          ),
        ],
      ),
    );
  }
}

/// The size of the Liquid Glass image.
const liquidGlassSize = Size(1600, 900);

/// The captures [LiquidGlassScene] shows, left to right.
const liquidGlassCaptures = [
  'dating-phone-discover',
  'social-phone-sheet',
  'banking-phone-profile',
  'social-phone-events',
  'cowork-phone-board',
];

/// Five phones from the iOS Simulator, where the bars, sheets and lens
/// controls are Liquid Glass.
class LiquidGlassScene extends StatelessWidget {
  /// Creates the image from [captures].
  const LiquidGlassScene(this.captures, {super.key});

  /// The decoded captures, by name.
  final Map<String, ui.Image> captures;

  @override
  Widget build(BuildContext context) {
    const phone = 262.0;
    const step = 306.0;
    const first = (1600 - step * 4 - phone * 1.06) / 2;
    return Aurora(
      base: const Color(0xFF0B0E1A),
      glows: const [
        (Color(0xFF3B46C4), Alignment(-1, -1.1), .55),
        (Color(0xFF0F7F78), Alignment(.2, 1.4), .5),
        (Color(0xFF8A2F6B), Alignment(1.1, -.6), .45),
        (Color(0xFF7A3B1E), Alignment(-.9, 1.3), .35),
      ],
      child: Stack(
        children: [
          for (final (i, name) in liquidGlassCaptures.indexed)
            Positioned(
              left: first + step * i,
              top: i.isEven ? 188 : 108,
              child: CapturePhone(image: captures[name]!, width: phone),
            ),
        ],
      ),
    );
  }
}

/// The size of the form factors image.
const formFactorsSize = Size(1600, 860);

/// The captures [FormFactorsScene] shows.
const formFactorsCaptures = [
  'banking-desktop-analytics',
  'banking-phone-analytics',
];

/// One screen of Una Banking in a desktop window and on a phone.
class FormFactorsScene extends StatelessWidget {
  /// Creates the image from [captures].
  const FormFactorsScene(this.captures, {super.key});

  /// The decoded captures, by name.
  final Map<String, ui.Image> captures;

  @override
  Widget build(BuildContext context) {
    final window = captures['banking-desktop-analytics']!;
    final phone = captures['banking-phone-analytics']!;
    // The phone is as tall as the window, band included, and both stand
    // on the same line.
    const windowWidth = 1050.0;
    final height = CaptureWindow.heightFor(window, windowWidth);
    final phoneWidth = height / CapturePhone.sizeFor(phone, 1).height;
    final top = (formFactorsSize.height - height) / 2;
    return Aurora(
      base: const Color(0xFF131016),
      glows: const [
        (Color(0xFF8E3A26), Alignment.topLeft, .5),
        (Color(0xFF3A2C78), Alignment(1.1, .9), .55),
        (Color(0xFF5C2449), Alignment(.2, 1.4), .4),
      ],
      child: Stack(
        children: [
          Positioned(
            left: 76,
            top: top,
            child: CaptureWindow(
              image: window,
              width: windowWidth,
              dark: true,
              title: 'Una Banking',
            ),
          ),
          Positioned(
            right: 84,
            top: top,
            child: CapturePhone(image: phone, width: phoneWidth),
          ),
        ],
      ),
    );
  }
}

/// The size of the theme editor image.
const themeEditorSize = Size(1600, 1060);

/// The captures [ThemeEditorScene] shows.
const themeEditorCaptures = ['kit-desktop-showcase'];

/// The component library with the theme editor docked beside it.
class ThemeEditorScene extends StatelessWidget {
  /// Creates the image from [captures].
  const ThemeEditorScene(this.captures, {super.key});

  /// The decoded captures, by name.
  final Map<String, ui.Image> captures;

  @override
  Widget build(BuildContext context) {
    return Aurora(
      base: const Color(0xFFEEF1F6),
      glows: const [
        (Color(0xFFB4C4F2), Alignment.topLeft, .55),
        (Color(0xFFBFE8E0), Alignment(1.1, 1.1), .5),
        (Color(0xFFE3D2F7), Alignment(1.1, -1), .35),
      ],
      child: Center(
        child: CaptureWindow(
          image: captures['kit-desktop-showcase']!,
          width: 1440,
          title: 'unakit.dev',
        ),
      ),
    );
  }
}
