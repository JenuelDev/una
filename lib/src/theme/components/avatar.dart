import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'avatar.g.theme.dart';

/// {@template UnaAvatarTheme}
/// Theme for the `UnaAvatar` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaAvatarTheme with _$UnaAvatarTheme {
  /// {@macro UnaAvatarTheme}
  const UnaAvatarTheme({
    bool canMerge = true,
    this.size,
    this.shape,
    this.backgroundColor,
    this.fit,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// {@macro UnaAvatar.size}
  final Size? size;

  /// {@macro UnaAvatar.shape}
  final ShapeBorder? shape;

  /// {@macro UnaAvatar.backgroundColor}
  final Color? backgroundColor;

  /// {@macro UnaAvatar.fit}
  final BoxFit? fit;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaAvatarTheme? lerp(
    UnaAvatarTheme? a,
    UnaAvatarTheme? b,
    double t,
  ) => _$UnaAvatarTheme.lerp(a, b, t);
}
