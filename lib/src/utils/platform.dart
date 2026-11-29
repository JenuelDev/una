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
