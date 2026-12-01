// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'accordion.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$UnaAccordionTheme {
  bool get canMerge => true;

  static UnaAccordionTheme? lerp(
    UnaAccordionTheme? a,
    UnaAccordionTheme? b,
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

    return UnaAccordionTheme(
      icon: t < 0.5 ? a.icon : b.icon,
      padding: EdgeInsetsGeometry.lerp(a.padding, b.padding, t),
      underlineTitleOnHover: t < 0.5
          ? a.underlineTitleOnHover
          : b.underlineTitleOnHover,
      titleStyle: TextStyle.lerp(a.titleStyle, b.titleStyle, t),
      maintainState: t < 0.5 ? a.maintainState : b.maintainState,
    );
  }

  UnaAccordionTheme copyWith({
    Widget? icon,
    EdgeInsetsGeometry? padding,
    bool? underlineTitleOnHover,
    TextStyle? titleStyle,
    bool? maintainState,
  }) {
    final _this = (this as UnaAccordionTheme);

    return UnaAccordionTheme(
      icon: icon ?? _this.icon,
      padding: padding ?? _this.padding,
      underlineTitleOnHover:
          underlineTitleOnHover ?? _this.underlineTitleOnHover,
      titleStyle: titleStyle ?? _this.titleStyle,
      maintainState: maintainState ?? _this.maintainState,
    );
  }

  UnaAccordionTheme merge(UnaAccordionTheme? other) {
    final _this = (this as UnaAccordionTheme);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      icon: other.icon,
      padding: other.padding,
      underlineTitleOnHover: other.underlineTitleOnHover,
      titleStyle: _this.titleStyle?.merge(other.titleStyle) ?? other.titleStyle,
      maintainState: other.maintainState,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    if (other.runtimeType != runtimeType) {
      return false;
    }

    final _this = (this as UnaAccordionTheme);
    final _other = (other as UnaAccordionTheme);

    return _other.icon == _this.icon &&
        _other.padding == _this.padding &&
        _other.underlineTitleOnHover == _this.underlineTitleOnHover &&
        _other.titleStyle == _this.titleStyle &&
        _other.maintainState == _this.maintainState;
  }

  @override
  int get hashCode {
    final _this = (this as UnaAccordionTheme);

    return Object.hash(
      runtimeType,
      _this.icon,
      _this.padding,
      _this.underlineTitleOnHover,
      _this.titleStyle,
      _this.maintainState,
    );
  }
}
