// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'collapsible.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$UnaCollapsibleTheme {
  bool get canMerge => true;

  static UnaCollapsibleTheme? lerp(
    UnaCollapsibleTheme? a,
    UnaCollapsibleTheme? b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }

    if (a == null) {
      return t == 1.0 ? b : null;
    }

    if (b == null) {
      return t == 0.0 ? a : null;
    }

    return UnaCollapsibleTheme(
      crossAxisAlignment: t < 0.5 ? a.crossAxisAlignment : b.crossAxisAlignment,
    );
  }

  UnaCollapsibleTheme copyWith({CrossAxisAlignment? crossAxisAlignment}) {
    final _this = (this as UnaCollapsibleTheme);

    return UnaCollapsibleTheme(
      crossAxisAlignment: crossAxisAlignment ?? _this.crossAxisAlignment,
    );
  }

  UnaCollapsibleTheme merge(UnaCollapsibleTheme? other) {
    final _this = (this as UnaCollapsibleTheme);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(crossAxisAlignment: other.crossAxisAlignment);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    if (other.runtimeType != runtimeType) {
      return false;
    }

    final _this = (this as UnaCollapsibleTheme);
    final _other = (other as UnaCollapsibleTheme);

    return _other.crossAxisAlignment == _this.crossAxisAlignment;
  }

  @override
  int get hashCode {
    final _this = (this as UnaCollapsibleTheme);

    return Object.hash(runtimeType, _this.crossAxisAlignment);
  }
}
