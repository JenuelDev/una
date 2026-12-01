import 'package:flutter/widgets.dart';

/// Builds what a `UnaAppBar` or a `UnaSliverAppBar` stands on, instead of the
/// bar's own surface (`UnaAppBar.surfaceBuilder`).
///
/// It is built again as [state] changes. Null is nothing: a bar the page
/// shows through as it is.
typedef UnaAppBarSurfaceBuilder = Widget? Function(
  BuildContext context,
  UnaAppBarSurfaceState state,
);

/// What a [UnaAppBarSurfaceBuilder] is told about its bar.
@immutable
class UnaAppBarSurfaceState {
  /// Creates the state of a bar.
  const UnaAppBarSurfaceState({
    required this.size,
    this.topInset = 0,
    this.scrollOffset = 0,
    this.overscroll = 0,
    this.collapse = 1,
    this.inlineTitle = 1,
  });

  /// How far the page scrolls under a bar for una's own surface to come in
  /// all the way: what [scrolledUnder] is measured against.
  static const scrolledUnderExtent = 32.0;

  /// The box the builder's widget fills: the bar as it is when collapsed
  /// — its status bar, its toolbar and the row under it — and, under a
  /// `UnaAppBar`, a scaffold's banner below that.
  final Size size;

  /// How much of the top of [size] is the status bar (or the margin a bar
  /// of Liquid Glass keeps above its buttons where there is none): the
  /// toolbar starts below it.
  final double topInset;

  /// How far the page has scrolled under the bar, in logical pixels: 0
  /// while the page is at its top, never negative.
  ///
  /// A `UnaAppBar` hears it from the nearest `UnaScaffold`; outside one it
  /// stays 0. A `UnaSliverAppBar` reads the scroll view it is in.
  final double scrollOffset;

  /// How far the page is pulled down past its top, in logical pixels.
  /// A `UnaSliverAppBar` reports it; a `UnaAppBar`'s is 0.
  final double overscroll;

  /// How far a `UnaSliverAppBar.large` has collapsed, from 0 (expanded) to 1.
  /// Always 1 for a bar with no large title.
  final double collapse;

  /// How much of a `UnaSliverAppBar.large`'s small title shows in the
  /// toolbar, from 0 to 1: it comes in on a timer once the large one has
  /// gone under, which is when the bar's own surface would. Always 1 for
  /// a bar with no large title.
  final double inlineTitle;

  /// How far content has come in under the bar, from 0 (the page is at its
  /// top) to 1, reached at [scrolledUnderExtent]: what una's own bar shows
  /// its surface by when it shows it once scrolled.
  double get scrolledUnder =>
      (scrollOffset / scrolledUnderExtent).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) =>
      other is UnaAppBarSurfaceState &&
      other.size == size &&
      other.topInset == topInset &&
      other.scrollOffset == scrollOffset &&
      other.overscroll == overscroll &&
      other.collapse == collapse &&
      other.inlineTitle == inlineTitle;

  @override
  int get hashCode => Object.hash(
    size,
    topInset,
    scrollOffset,
    overscroll,
    collapse,
    inlineTitle,
  );

  @override
  String toString() =>
      'UnaAppBarSurfaceState(size: $size, topInset: $topInset, '
      'scrollOffset: $scrollOffset, overscroll: $overscroll, '
      'collapse: $collapse, inlineTitle: $inlineTitle)';
}
