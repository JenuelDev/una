// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'time_picker.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$UnaTimePickerTheme {
  bool get canMerge => true;

  static UnaTimePickerTheme? lerp(
    UnaTimePickerTheme? a,
    UnaTimePickerTheme? b,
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

    return UnaTimePickerTheme(
      buttonVariant: t < 0.5 ? a.buttonVariant : b.buttonVariant,
      width: lerpDouble$(a.width, b.width, t),
      popoverPadding: EdgeInsetsGeometry.lerp(
        a.popoverPadding,
        b.popoverPadding,
        t,
      ),
      anchor: t < 0.5 ? a.anchor : b.anchor,
      allowDeselection: t < 0.5 ? a.allowDeselection : b.allowDeselection,
      sheetWheelItems: t < 0.5 ? a.sheetWheelItems : b.sheetWheelItems,
    );
  }

  UnaTimePickerTheme copyWith({
    UnaButtonVariant? buttonVariant,
    double? width,
    EdgeInsetsGeometry? popoverPadding,
    AnchorBase? anchor,
    bool? allowDeselection,
    int? sheetWheelItems,
  }) {
    final _this = (this as UnaTimePickerTheme);

    return UnaTimePickerTheme(
      buttonVariant: buttonVariant ?? _this.buttonVariant,
      width: width ?? _this.width,
      popoverPadding: popoverPadding ?? _this.popoverPadding,
      anchor: anchor ?? _this.anchor,
      allowDeselection: allowDeselection ?? _this.allowDeselection,
      sheetWheelItems: sheetWheelItems ?? _this.sheetWheelItems,
    );
  }

  UnaTimePickerTheme merge(UnaTimePickerTheme? other) {
    final _this = (this as UnaTimePickerTheme);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      buttonVariant: other.buttonVariant,
      width: other.width,
      popoverPadding: other.popoverPadding,
      anchor: other.anchor,
      allowDeselection: other.allowDeselection,
      sheetWheelItems: other.sheetWheelItems,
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

    final _this = (this as UnaTimePickerTheme);
    final _other = (other as UnaTimePickerTheme);

    return _other.buttonVariant == _this.buttonVariant &&
        _other.width == _this.width &&
        _other.popoverPadding == _this.popoverPadding &&
        _other.anchor == _this.anchor &&
        _other.allowDeselection == _this.allowDeselection &&
        _other.sheetWheelItems == _this.sheetWheelItems;
  }

  @override
  int get hashCode {
    final _this = (this as UnaTimePickerTheme);

    return Object.hash(
      runtimeType,
      _this.buttonVariant,
      _this.width,
      _this.popoverPadding,
      _this.anchor,
      _this.allowDeselection,
      _this.sheetWheelItems,
    );
  }
}
