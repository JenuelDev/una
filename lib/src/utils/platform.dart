import 'package:flutter/foundation.dart';

/// Whether [platform] (by default [defaultTargetPlatform]) is one of
/// Apple's: iOS or macOS. On the web Flutter reports the browser's
/// platform, so Safari on an iPhone or a Mac counts too.
@internal
bool isApplePlatform([TargetPlatform? platform]) {
  final effective = platform ?? defaultTargetPlatform;
  return effective == TargetPlatform.iOS || effective == TargetPlatform.macOS;
}

/// Whether [platform] (by default [defaultTargetPlatform]) is macOS.
@internal
bool isMacPlatform([TargetPlatform? platform]) =>
    (platform ?? defaultTargetPlatform) == TargetPlatform.macOS;

/// Whether [platform] (by default [defaultTargetPlatform]) is a touch
/// operating system: Android or iOS.
@internal
bool isTouchPlatform([TargetPlatform? platform]) {
  final effective = platform ?? defaultTargetPlatform;
  return effective == TargetPlatform.android || effective == TargetPlatform.iOS;
}

/// Whether the app runs in a phone's or a tablet's browser: on the web, in
/// iOS or Android. Flutter reports the browser's platform, so Safari on an
/// iPhone counts, and so does Safari on an iPad: it asks for the desktop
/// site and names its platform "Mac", but Flutter's engine reads a "Mac"
/// with more than two touch points as iOS. A Mac, a Windows or a Linux
/// computer does not count, touch screen or not.
///
/// There a phone's GPU draws every frame through WebGL, with nothing kept
/// from the last one, and compiles each new program as it is first used:
/// a full-screen blur under a moving dialog or sheet costs frames that a
/// native app or a computer's browser does not lose.
@internal
bool isMobileBrowser([TargetPlatform? platform]) =>
    (debugIsWebOverride ?? kIsWeb) && isTouchPlatform(platform);

/// Stands in for [kIsWeb] in [isMobileBrowser], for tests, which run on
/// the VM. Put it back with null.
@visibleForTesting
bool? debugIsWebOverride;
