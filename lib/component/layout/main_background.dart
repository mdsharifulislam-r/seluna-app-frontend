import 'package:flutter/material.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';

class MainBackground extends StatelessWidget {
  final Widget child;
  final bool showAppBar;
  final String? title;
  final Widget? titleWidget;
  final bool showBack;
  final List<Widget>? actions;
  final VoidCallback? onBackTap;

  const MainBackground({
    super.key,
    required this.child,
    this.showAppBar = false,
    this.title,
    this.titleWidget,
    this.showBack = true,
    this.actions,
    this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    const double appBarHeight = kToolbarHeight;

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFF7F1E8),
      child: Stack(
        children: [
          // Background SVG Asset using bg4
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: context.appColors.bgGradient),
            ),
          ),

          // Content Layer (Padded top if showAppBar is true)
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                top: showAppBar ? (statusBarHeight + appBarHeight) : 0,
              ),
              child: child,
            ),
          ),

          // Stacked Custom App Bar at the top (with no background color)
          if (showAppBar)
            Positioned(
              top: statusBarHeight,
              left: 0,
              right: 0,
              height: appBarHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (showBack)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (context) {
                            final ModalRoute<dynamic>? parentRoute = ModalRoute.of(context);
                            final bool canPop = parentRoute?.canPop ?? false;
                            if (!canPop) return const SizedBox.shrink();

                            return GestureDetector(
                              onTap: onBackTap ?? () => Navigator.maybePop(context),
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
                            );
                          },
                        ),
                      ),
                    if (titleWidget != null)
                      titleWidget!
                    else if (title != null)
                      Positioned(
                        left: 56.w,
                        right: 56.w,
                        child: CommonText(
                          title!,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          serif: true,
                          color: const Color(0xFF2B2621),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (actions != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: actions!,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
