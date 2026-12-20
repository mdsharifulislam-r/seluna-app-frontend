import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({
    super.key,

    // ─── Title ─────────────────────────────────
    this.title,
    this.titleWidget,
    this.titleStyle,
    this.titleWeight = FontWeight.bold,
    this.titleColor,
    this.titleFontSize,
    this.titleSpacing,
    this.centerTitle,

    // ─── Leading ───────────────────────────────
    this.leading,
    this.leadingWidth,
    this.showBack = true,
    this.backButtonWidget,

    // ─── Actions ───────────────────────────────
    this.actions,

    // ─── Appearance ────────────────────────────
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.scrolledUnderElevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.shape,

    // ─── Size & Padding ────────────────────────
    this.toolbarHeight,
    this.toolbarTextStyle,
    this.titleTextStyle,
    this.padding,

    // ─── Bottom (TabBar, etc.) ─────────────────
    this.bottom,

    // ─── System UI Overlay ─────────────────────
    this.systemOverlayStyle,

    // ─── Behavior ──────────────────────────────
    this.primary = true,
    this.excludeHeaderSemantics = false,
    this.forceMaterialTransparency = false,
    this.clipBehavior,
  });

  // ─── Title ─────────────────────────────────
  /// Simple string title — uses CommonText internally.
  final String? title;

  /// Custom title widget — overrides [title] when provided.
  final Widget? titleWidget;

  /// CommonText variant for the string title.
  final TextStyle? titleStyle;

  /// CommonText weight for the string title.
  final FontWeight titleWeight;

  /// Title text color override.
  final Color? titleColor;

  /// Title font size override.
  final double? titleFontSize;

  /// Spacing between leading and title.
  final double? titleSpacing;

  /// Whether the title is centered.
  final bool? centerTitle;

  // ─── Leading ───────────────────────────────
  /// Custom leading widget (replaces default back button).
  final Widget? leading;

  /// Width of the leading widget area.
  final double? leadingWidth;

  /// If true and no leading is provided, shows back button when there's history.
  final bool showBack;

  /// Custom back button widget to override the default iOS chevron.
  final Widget? backButtonWidget;

  // ─── Actions ───────────────────────────────
  /// Trailing action widgets.
  final List<Widget>? actions;

  // ─── Appearance ────────────────────────────
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final double? scrolledUnderElevation;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final ShapeBorder? shape;

  // ─── Size & Padding ────────────────────────
  /// Custom toolbar height (defaults to kToolbarHeight).
  final double? toolbarHeight;

  final TextStyle? toolbarTextStyle;
  final TextStyle? titleTextStyle;

  /// Extra padding around the AppBar content.
  final EdgeInsetsGeometry? padding;

  // ─── Bottom (TabBar, etc.) ─────────────────
  /// Widget to display below the AppBar (e.g. TabBar).
  final PreferredSizeWidget? bottom;

  // ─── System UI ─────────────────────────────
  /// Controls status bar brightness/icons.
  final SystemUiOverlayStyle? systemOverlayStyle;

  // ─── Behavior ──────────────────────────────
  final bool primary;
  final bool excludeHeaderSemantics;
  final bool forceMaterialTransparency;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    // Build the title widget
    final Widget? resolvedTitle =
        titleWidget ??
        (title != null
            ? CommonText(
                title!,
                style: titleStyle ?? context.textTheme.titleMedium,
                fontWeight: titleWeight,
                color: titleColor,
                fontSize: titleFontSize,
              )
            : null);

    // Build the leading/back button widget
    Widget? resolvedLeading = leading;
    if (resolvedLeading == null && showBack) {
      resolvedLeading = Builder(
        builder: (context) {
          final ModalRoute<dynamic>? parentRoute = ModalRoute.of(context);
          final bool canPop = parentRoute?.canPop ?? false;
          if (!canPop) return const SizedBox.shrink();

          return backButtonWidget ??
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE5DCC9)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14B67C67),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: const Color(0xFF2B2621),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              );
        },
      );
    }

    Widget appBar = AppBar(
      // Title
      title: resolvedTitle,
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      titleTextStyle: titleTextStyle,

      // Leading
      leading: resolvedLeading,
      leadingWidth: leadingWidth,
      automaticallyImplyLeading: false,

      // Actions
      actions: actions,

      // Appearance
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: elevation,
      scrolledUnderElevation: scrolledUnderElevation,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      shape: shape,

      // Size
      toolbarHeight: toolbarHeight ?? kToolbarHeight,
      toolbarTextStyle: toolbarTextStyle,

      // Bottom
      bottom: bottom,

      // System UI
      systemOverlayStyle: systemOverlayStyle,

      // Behavior
      primary: primary,
      excludeHeaderSemantics: excludeHeaderSemantics,
      forceMaterialTransparency: forceMaterialTransparency,
      clipBehavior: clipBehavior,
    );

    // Wrap with padding if provided
    if (padding != null) {
      appBar = Padding(padding: padding!, child: appBar);
    }

    return appBar;
  }

  @override
  Size get preferredSize {
    final barHeight = toolbarHeight ?? kToolbarHeight;
    final bottomHeight = bottom?.preferredSize.height ?? 0.0;
    return Size.fromHeight(barHeight + bottomHeight);
  }
}
