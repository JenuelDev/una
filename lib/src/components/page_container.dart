import 'package:flutter/widgets.dart';
import 'package:una/src/theme/theme.dart';

/// Centres page content, caps its width and gives it the theme's page
/// margins.
///
/// ```dart
/// UnaScaffold(
///   appBar: const UnaAppBar(title: Text('Jobs')),
///   body: UnaPageContainer(
///     scrollable: true,
///     child: UnaColumn(gap: GapSize.lg, children: sections),
///   ),
/// )
/// ```
///
/// The content is as wide as the window allows, up to the maximum width.
/// The margins and the maximum width come from the theme's `LayoutTheme`, so
/// they tighten on a phone and every screen built on a `UnaPageContainer` lines
/// up with the app bar. The safe area — which inside a `UnaScaffold` includes
/// the app and navigation bars — is added to the padding, so content starts
/// below the bar and can still scroll beneath it when [scrollable].
class UnaPageContainer extends StatelessWidget {
  /// Creates a page container.
  const UnaPageContainer({
    required this.child,
    this.scrollable = false,
    this.maxWidth,
    this.padding,
    this.controller,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  /// The page content.
  final Widget child;

  /// Whether the content scrolls vertically.
  final bool scrollable;

  /// The widest the content grows. Defaults to the theme's page width.
  final double? maxWidth;

  /// The padding around the content, in place of the theme's page margins.
  /// The safe area is added to it.
  final EdgeInsetsGeometry? padding;

  /// The scroll controller, when [scrollable].
  final ScrollController? controller;

  /// Where the content sits when it is narrower than the window.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final layout = UnaTheme.of(context).layoutTheme;
    final safeArea = MediaQuery.paddingOf(context);
    final effectivePadding =
        (padding ?? layout.pagePadding ?? const EdgeInsets.all(24)).add(
          safeArea,
        );
    final content = Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? layout.pageMaxWidth ?? double.infinity,
        ),
        // Fill the page width (up to the maximum) rather than hugging the
        // content, so a column of cards does not need to ask for it.
        child: Container(
          width: double.infinity,
          padding: effectivePadding,
          // The safe area has been spent; descendants must not add it again.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            removeBottom: true,
            removeLeft: true,
            removeRight: true,
            child: child,
          ),
        ),
      ),
    );
    if (!scrollable) return content;
    return SingleChildScrollView(
      controller: controller,
      // A layer of its own: a single-child scroll view paints its child at
      // the scroll offset, so without one every frame of a scroll paints the
      // whole page again — every card, every paragraph, on screen or not —
      // where with one it moves a layer that is already painted.
      child: RepaintBoundary(child: content),
    );
  }
}
