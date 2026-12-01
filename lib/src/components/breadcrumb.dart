import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/components/popover.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/extensions/text_style.dart';

/// {@template UnaBreadcrumb}
/// A breadcrumb navigation component that displays the current page location
/// within a navigational hierarchy.
///
/// Breadcrumbs provide users with a clear understanding of their current
/// location and allow them to navigate back to parent pages in the hierarchy.
///
/// It is a navigation landmark for assistive technology, and its last item
/// is announced as the selected one: the page the reader is on.
/// {@endtemplate}
class UnaBreadcrumb extends StatelessWidget {
  /// {@macro UnaBreadcrumb}
  const UnaBreadcrumb({
    super.key,
    required this.children,
    this.separator,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.verticalDirection,
    this.spacing,
    this.textStyle,
    this.lastItemTextColor,
    this.semanticLabel,
  });

  /// The list of breadcrumb items to display.
  final List<Widget> children;

  /// Custom separator widget between breadcrumb items.
  /// If null, uses the default chevron right icon.
  final Widget? separator;

  /// {@template UnaBreadcrumb.wrapAlignment}
  /// How the children should be placed along the wraps main axis.
  /// {@endtemplate}
  final WrapAlignment? mainAxisAlignment;

  /// {@template UnaBreadcrumb.wrapCrossAxisAlignment}
  /// How the children should be placed along the wraps cross axis.
  /// {@endtemplate}
  final WrapCrossAlignment? crossAxisAlignment;

  /// {@template UnaBreadcrumb.verticalDirection}
  /// The vertical direction to use for the breadcrumb.
  /// {@endtemplate}
  final VerticalDirection? verticalDirection;

  /// {@template UnaBreadcrumb.spacing}
  /// The spacing between breadcrumb items.
  /// Defaults to 10.
  /// {@endtemplate}
  final double? spacing;

  /// {@template UnaBreadcrumb.itemTextStyle}
  /// The style for the breadcrumb link text.
  /// defaults to [UnaTheme.of(context).textTheme.small]
  /// {@endtemplate}
  final TextStyle? textStyle;

  /// {@template UnaBreadcrumb.lastItemTextColor}
  /// The color for the last breadcrumb items text.
  /// defaults to [UnaTheme.of(context).colorScheme.foreground]
  /// {@endtemplate}
  final Color? lastItemTextColor;

  /// The name assistive technology gives the breadcrumb's navigation
  /// landmark. Defaults to the localised "Breadcrumb".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final breadcrumbTheme = theme.breadcrumbTheme;

    final effectiveSeparator =
        separator ??
        breadcrumbTheme.separator ??
        const UnaBreadcrumbSeparator();

    final effectiveMainAxisAlignment =
        mainAxisAlignment ??
        breadcrumbTheme.mainAxisAlignment ??
        WrapAlignment.start;

    final effectiveCrossAxisAlignment =
        crossAxisAlignment ??
        breadcrumbTheme.crossAxisAlignment ??
        WrapCrossAlignment.center;

    final effectiveSpacing = spacing ?? breadcrumbTheme.spacing ?? 10;

    final effectiveTextStyle =
        textStyle ??
        breadcrumbTheme.itemTextStyle ??
        theme.textTheme.small
            .copyWith(fontWeight: FontWeight.normal)
            .fallback(color: theme.colorScheme.mutedForeground);

    final effectiveLastItemColor =
        lastItemTextColor ??
        breadcrumbTheme.lastItemTextColor ??
        theme.colorScheme.foreground;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label:
          semanticLabel ?? UnaLocalizations.of(context).navigation.breadcrumb,
      child: Wrap(
        alignment: effectiveMainAxisAlignment,
        crossAxisAlignment: effectiveCrossAxisAlignment,
        runSpacing: effectiveSpacing,
        verticalDirection: verticalDirection ?? VerticalDirection.down,
        children: List.generate(children.length, (int index) {
          final current = index == children.length - 1;
          Widget item = DefaultTextStyle(
            style: effectiveTextStyle.copyWith(
              color: current
                  ? effectiveLastItemColor
                  : effectiveTextStyle.color,
            ),
            child: children[index],
          );
          // The page the reader is on: one node, announced as selected,
          // whether it is plain text or a link.
          if (current) {
            item = MergeSemantics(
              child: Semantics(selected: true, child: item),
            );
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              item,
              if (!current)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: effectiveSpacing),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: theme.colorScheme.mutedForeground,
                    ),
                    // A picture of the hierarchy, not something to read.
                    child: ExcludeSemantics(child: effectiveSeparator),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

/// {@template UnaBreadcrumbLink}
/// A clickable breadcrumb item that navigates when tapped.
///
/// This widget wraps content in a clickable area and applies appropriate
/// hover and focus styling for interactive breadcrumb items.
/// {@endtemplate}
class UnaBreadcrumbLink extends StatefulWidget {
  /// {@macro UnaBreadcrumbLink}
  const UnaBreadcrumbLink({
    super.key,
    required this.child,
    this.onPressed,
    this.normalTextColor,
    this.hoverTextColor,
    this.textStyle,
    this.onHover,
  });

  /// The widget to display as the link content.
  final Widget child;

  /// Called when the breadcrumb link is tapped.
  final VoidCallback? onPressed;

  /// {@template UnaBreadcrumb.linkNormalTextColor}
  /// The color for the breadcrumb link text when not hovered.
  /// defaults to [UnaTheme.of(context).colorScheme.mutedForeground]
  /// {@endtemplate}
  final Color? normalTextColor;

  /// {@template UnaBreadcrumb.linkHoverTextColor}
  /// The color for the breadcrumb link text when hovered.
  /// defaults to [UnaTheme.of(context).colorScheme.foreground]
  /// {@endtemplate}
  final Color? hoverTextColor;

  /// {@template UnaBreadcrumb.linkTextStyle}
  /// The style for the breadcrumb link text.
  /// defaults to [UnaTheme.of(context).textTheme.small]
  /// {@endtemplate}
  final TextStyle? textStyle;

  /// Called when the hover state changes.
  final void Function(bool)? onHover;

  @override
  State<UnaBreadcrumbLink> createState() => _BreadcrumbLinkState();
}

class _BreadcrumbLinkState extends State<UnaBreadcrumbLink> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    final effectiveNormalColor =
        widget.normalTextColor ??
        theme.breadcrumbTheme.linkNormalTextColor ??
        theme.colorScheme.mutedForeground;

    final effectiveHoverColor =
        widget.hoverTextColor ??
        theme.breadcrumbTheme.linkHoverTextColor ??
        theme.colorScheme.foreground;

    final effectiveTextColor = isHovered
        ? effectiveHoverColor
        : effectiveNormalColor;

    final effectiveTextStyle =
        widget.textStyle ??
        theme.breadcrumbTheme.linkTextStyle ??
        theme.textTheme.small
            .copyWith(fontWeight: FontWeight.normal)
            .fallback(color: theme.colorScheme.mutedForeground);

    return UnaButton(
      variant: UnaButtonVariant.link,
      // Zero dimensions: the button is as large as its child.
      style: const UnaButtonTheme(
        pressScale: 1,
        padding: EdgeInsets.zero,
        height: 0,
        width: 0,
      ),
      onHover:
          widget.onHover ??
          (isHovered) => setState(() => this.isHovered = isHovered),
      onPressed: widget.onPressed,
      child: DefaultTextStyle(
        style: effectiveTextStyle.copyWith(
          color: effectiveTextColor,
        ),
        child: widget.child,
      ),
    );
  }
}

/// {@template UnaBreadcrumbSeparator}
/// A separator widget used between breadcrumb items.
///
/// This widget provides a visual separator between breadcrumb items.
/// By default, it displays a chevron right icon.
/// {@endtemplate}
class UnaBreadcrumbSeparator extends StatelessWidget {
  /// {@macro UnaBreadcrumbSeparator}
  const UnaBreadcrumbSeparator({
    super.key,
    this.size,
    this.color,
  });

  /// {@template UnaBreadcrumb.separatorSize}
  /// The size of the separator.
  /// defaults value is 14.0
  /// {@endtemplate}
  final double? size;

  /// {@template UnaBreadcrumb.separatorColor}
  /// The color of the separator.
  /// defaults to `UnaColorScheme.mutedForeground`
  /// {@endtemplate}
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final effectiveSeparatorSize =
        size ?? theme.breadcrumbTheme.separatorSize ?? 14.0;
    final effectiveColor =
        color ??
        theme.breadcrumbTheme.separatorColor ??
        theme.colorScheme.mutedForeground;

    return PhosphorIcon(
      PhosphorIconsRegular.caretRight,
      size: effectiveSeparatorSize,
      color: effectiveColor,
    );
  }
}

/// {@template UnaBreadcrumbEllipsis}
/// An ellipsis indicator for breadcrumb navigation.
///
/// This widget is used to indicate that there are more breadcrumb items
/// that are not currently visible, typically in a collapsed state.
/// It's often used with dropdown menus to show hidden breadcrumb levels.
/// {@endtemplate}
class UnaBreadcrumbEllipsis extends StatelessWidget {
  /// {@macro UnaBreadcrumbEllipsis}
  const UnaBreadcrumbEllipsis({
    super.key,
    this.size,
  });

  /// {@template UnaBreadcrumb.ellipsisSize}
  /// The size of the ellipsis indicator.
  /// defaults value is 16.0
  /// {@endtemplate}
  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final effectiveSize = size ?? theme.breadcrumbTheme.ellipsisSize ?? 16.0;
    // Read as what it stands for; inside a `UnaBreadcrumbDropdown` it names the
    // button.
    return Semantics(
      label: UnaLocalizations.of(context).navigation.morePages,
      child: ExcludeSemantics(
        child:
            theme.breadcrumbTheme.ellipsis ??
            PhosphorIcon(
              PhosphorIconsRegular.dotsThree,
              size: effectiveSize,
              color: theme.colorScheme.mutedForeground,
            ),
      ),
    );
  }
}

/// {@template UnaBreadcrumbDropdown}
/// A dropdown breadcrumb item that displays a menu when clicked.
///
/// This widget is used to show collapsed breadcrumb items in a dropdown menu,
/// typically represented by an ellipsis. It follows the shadcn/ui pattern of
/// using a popover to show hidden navigation levels.
/// {@endtemplate}
class UnaBreadcrumbDropdown extends StatefulWidget {
  /// {@macro UnaBreadcrumbDropdown}
  const UnaBreadcrumbDropdown({
    super.key,
    required this.child,
    required this.items,
    this.backgroundColor,
    this.padding,
    this.anchor,
    this.arrowGap,
    this.normalTextColor,
    this.hoverTextColor,
    this.showDropdownArrow,
  });

  /// The widget that triggers the dropdown.
  final Widget child;

  /// The list of dropdown menu items to display.
  final List<UnaBreadcrumbDropMenuItem> items;

  /// {@template UnaBreadcrumb.dropdownMenuBackgroundColor}
  /// The color for dropdown menu. defaults to
  /// [UnaTheme.of(context).colorScheme.popover]
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template UnaBreadcrumb.dropdownMenuPadding}
  /// The padding value for dropdown menu. defaults to
  /// [EdgeInsets.all(4)]
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template UnaBreadcrumb.dropdownMenuAnchor}
  /// The anchor configuration for the dropdown popover.
  /// Defaults to
  /// ```dart
  /// AnchorAuto(
  ///   offset: Offset(0, 4),
  ///   targetAnchor: Alignment.bottomLeft,
  ///   followerAnchor: Alignment.bottomRight,
  /// ),
  /// ```
  /// {@endtemplate}
  final AnchorBase? anchor;

  /// {@template UnaBreadcrumb.dropdownArrowGap}
  /// The gap between the child and dropdown icon.
  /// defaults to 4
  /// {@endtemplate}
  final double? arrowGap;

  /// {@macro UnaBreadcrumb.linkNormalTextColor}
  final Color? normalTextColor;

  /// {@macro UnaBreadcrumb.linkHoverTextColor}
  final Color? hoverTextColor;

  /// {@template UnaBreadcrumb.showDropdownArrow}
  /// Whether to show the dropdown arrow icon.
  /// Defaults to true.
  /// {@endtemplate}
  final bool? showDropdownArrow;

  @override
  State<UnaBreadcrumbDropdown> createState() => _BreadcrumbDropdownState();
}

class _BreadcrumbDropdownState extends State<UnaBreadcrumbDropdown> {
  // The trigger's colour, caret and expanded state follow the menu however
  // it opens or closes: its own tap, Escape, a tap outside.
  late final controller = UnaPopoverController()..addListener(_openChanged);
  bool isHovered = false;

  void _openChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    controller
      ..removeListener(_openChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    final effectiveDropdownMenuBackgroundColor =
        widget.backgroundColor ??
        theme.breadcrumbTheme.dropdownMenuBackgroundColor ??
        theme.colorScheme.popover;

    final effectiveDropdownMenuPadding =
        widget.padding ??
        theme.breadcrumbTheme.dropdownMenuPadding ??
        const EdgeInsets.all(4);

    final effectiveAnchor =
        widget.anchor ??
        theme.breadcrumbTheme.dropdownMenuAnchor ??
        const AnchorAuto(
          offset: Offset(0, 4),
          targetAnchor: AlignmentDirectional.bottomStart,
          followerAnchor: AlignmentDirectional.bottomEnd,
          fallback: AnchorAuto(
            offset: Offset(0, -4),
            targetAnchor: AlignmentDirectional.topStart,
            followerAnchor: AlignmentDirectional.topEnd,
          ),
        );

    final effectiveArrowGap =
        widget.arrowGap ?? theme.breadcrumbTheme.dropdownArrowGap ?? 4;

    final effectiveNormalTextColor =
        widget.normalTextColor ??
        theme.breadcrumbTheme.linkNormalTextColor ??
        theme.colorScheme.mutedForeground;

    final effectiveHoverTextColor =
        widget.hoverTextColor ??
        theme.breadcrumbTheme.linkHoverTextColor ??
        theme.colorScheme.foreground;

    final effectiveTextColor = isHovered || controller.isOpen
        ? effectiveHoverTextColor
        : effectiveNormalTextColor;

    final effectiveShowDropdownArrow =
        widget.showDropdownArrow ??
        theme.breadcrumbTheme.showDropdownArrow ??
        true;

    final motion = Motion.of(context);

    return UnaPopover(
      anchor: effectiveAnchor,
      decoration: UnaDecoration(
        color: effectiveDropdownMenuBackgroundColor,
      ),
      controller: controller,
      padding: effectiveDropdownMenuPadding,
      builder: (context) => IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.items,
        ),
      ),
      // The link is a node of its own; merged, whether its menu is open is
      // part of it.
      child: MergeSemantics(
        child: Semantics(
          expanded: controller.isOpen,
          child: UnaBreadcrumbLink(
            normalTextColor: effectiveTextColor,
            onHover: (isHovered) => setState(() => this.isHovered = isHovered),
            onPressed: controller.toggle,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: effectiveArrowGap,
              children: [
                widget.child,
                if (effectiveShowDropdownArrow)
                  AnimatedRotation(
                    turns: controller.isOpen ? 0.5 : 0.0,
                    // A turn is movement: under reduced motion it is
                    // immediate.
                    duration: motion.reduced ? Duration.zero : motion.normal,
                    curve: motion.standard,
                    child: PhosphorIcon(
                      PhosphorIconsRegular.caretDown,
                      size: theme.breadcrumbTheme.separatorSize ?? 14,
                      color: effectiveTextColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// {@template UnaBreadcrumb.DropMenuItem}
/// A single item in a breadcrumb dropdown.
///
/// This widget represents a child in a dropdown menu and can
/// contain text, links, or other interactive elements.
/// {@endtemplate}
class UnaBreadcrumbDropMenuItem extends StatelessWidget {
  /// {@macro UnaBreadcrumb.DropMenuItem}
  const UnaBreadcrumbDropMenuItem({
    super.key,
    required this.child,
    this.onPressed,
    this.textStyle,
    this.itemPadding,
  });

  /// The widget to display as the breadcrumb item content.
  final Widget child;

  /// Called when the Widget is tapped.
  final VoidCallback? onPressed;

  /// {@template UnaBreadcrumb.dropdownTextStyle}
  /// The text style for dropdown menu items.
  /// defaults to [UnaTheme.of(context).textTheme.small]
  /// {@endtemplate}
  final TextStyle? textStyle;

  /// {@template UnaBreadcrumb.dropdownItemPadding}
  /// The padding value for dropdown menu items.
  /// defaults to [EdgeInsets.symmetric(horizontal: 12, vertical: 10)]
  /// {@endtemplate}
  final EdgeInsetsGeometry? itemPadding;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final effectiveTextStyle =
        textStyle ??
        theme.breadcrumbTheme.dropdownTextStyle ??
        theme.textTheme.small.fallback(
          color: theme.colorScheme.foreground,
        );
    final effectiveItemPadding =
        itemPadding ??
        theme.breadcrumbTheme.dropdownItemPadding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 10);

    return UnaButton(
      variant: UnaButtonVariant.ghost,
      style: UnaButtonTheme(
        pressScale: 1,
        height: 0,
        width: 0,
        padding: effectiveItemPadding,
        mainAxisAlignment: MainAxisAlignment.start,
      ),
      onPressed: onPressed,
      child: DefaultTextStyle(
        style: effectiveTextStyle,
        child: child,
      ),
    );
  }
}
