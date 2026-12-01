// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'divider.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$UnaDividerTheme {
  bool get canMerge => true;

  static UnaDividerTheme? lerp(
    UnaDividerTheme? a,
    UnaDividerTheme? b,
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

    return UnaDividerTheme(
      color: Color.lerp(a.color, b.color, t),
      thickness: lerpDouble$(a.thickness, b.thickness, t),
      verticalMargin: EdgeInsetsGeometry.lerp(
        a.verticalMargin,
        b.verticalMargin,
        t,
      ),
      horizontalMargin: EdgeInsetsGeometry.lerp(
        a.horizontalMargin,
        b.horizontalMargin,
        t,
      ),
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      ),
    );
  }

  UnaDividerTheme copyWith({
    Color? color,
    double? thickness,
    EdgeInsetsGeometry? verticalMargin,
    EdgeInsetsGeometry? horizontalMargin,
    BorderRadiusGeometry? borderRadius,
  }) {
    final _this = (this as UnaDividerTheme);

    return UnaDividerTheme(
      color: color ?? _this.color,
      thickness: thickness ?? _this.thickness,
      verticalMargin: verticalMargin ?? _this.verticalMargin,
      horizontalMargin: horizontalMargin ?? _this.horizontalMargin,
      borderRadius: borderRadius ?? _this.borderRadius,
    );
  }

  UnaDividerTheme merge(UnaDividerTheme? other) {
    final _this = (this as UnaDividerTheme);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      color: other.color,
      thickness: other.thickness,
      verticalMargin: other.verticalMargin,
      horizontalMargin: other.horizontalMargin,
      borderRadius: other.borderRadius,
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

    final _this = (this as UnaDividerTheme);
    final _other = (other as UnaDividerTheme);

    return _other.color == _this.color &&
        _other.thickness == _this.thickness &&
        _other.verticalMargin == _this.verticalMargin &&
        _other.horizontalMargin == _this.horizontalMargin &&
        _other.borderRadius == _this.borderRadius;
  }

  @override
  int get hashCode {
    final _this = (this as UnaDividerTheme);

    return Object.hash(
      runtimeType,
      _this.color,
      _this.thickness,
      _this.verticalMargin,
      _this.horizontalMargin,
      _this.borderRadius,
    );
  }
}
