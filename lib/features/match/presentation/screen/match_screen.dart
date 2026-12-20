import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/badge/verified_badge.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/match/presentation/controller/match_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> with TickerProviderStateMixin {
  final MatchController controller = Get.find<MatchController>();

  // Interactive Drag & Spring mechanics
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;
  late AnimationController _springController;
  late Animation<Offset> _springAnimation;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _springController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
      _springController.stop();
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
    });

    final threshold = 120.w;
    if (_dragOffset.dx > threshold) {
      // Connect Swipe Right
      _completeSwipe(true);
    } else if (_dragOffset.dx < -threshold) {
      // Pass Swipe Left
      _completeSwipe(false);
    } else {
      // Return back to center with elastic bounce physics
      _springAnimation = _springController.drive(
        Tween<Offset>(
          begin: _dragOffset,
          end: Offset.zero,
        ),
      );
      _springController.reset();
      _springController.animateWith(
        SpringSimulation(
          const SpringDescription(
            mass: 0.8,
            stiffness: 140,
            damping: 14,
          ),
          0.0,
          1.0,
          0.0,
        ),
      );
      _springController.addListener(_onSpringUpdate);
    }
  }

  void _onSpringUpdate() {
    setState(() {
      _dragOffset = _springAnimation.value;
    });
  }

  void _completeSwipe(bool isConnect) {
    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset = Offset(isConnect ? screenWidth * 1.5 : -screenWidth * 1.5, _dragOffset.dy);

    _springAnimation = _springController.drive(
      Tween<Offset>(
        begin: _dragOffset,
        end: targetOffset,
      ),
    );

    _springController.reset();
    _springController.animateTo(1.0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut).then((_) {
      if (isConnect) {
        controller.swipeRight();
      } else {
        controller.swipeLeft();
      }
      setState(() {
        _dragOffset = Offset.zero;
      });
    });
  }

  void _swipeCard(bool isConnect) {
    if (controller.remainingProfiles.isEmpty) return;
    _completeSwipe(isConnect);
  }

  // Type-safe helper methods for dynamic Map lookups
  String _getString(Map<String, dynamic> item, String key) {
    return (item[key] as String?) ?? '';
  }

  int _getInt(Map<String, dynamic> item, String key) {
    return (item[key] as int?) ?? 0;
  }

  List<String> _getStringList(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => e.toString()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      showAppBar: false,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Custom Match Header Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        AppString.navMatch,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.white,
                      ),
                      SizedBox(height: 2.h),
                      CommonText(
                        AppString.findNextTravelConnection,
                        fontSize: 13,
                        color: context.appColors.textSecondary,
                      ),
                    ],
                  ),
                  // Filter Tune Button
                  GestureDetector(
                    onTap: () {
                      controller.showFilterBottomSheet(context);
                    },
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: context.appColors.white.withValues(alpha: 0.03),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.appColors.white.withValues(alpha: 0.08),
                          width: 1.r,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.tune_rounded,
                        color: context.appColors.white,
                        size: 20.r,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Card Stack/Matches Deck
            Expanded(
              child: Obx(() {
                final list = controller.remainingProfiles;
                if (list.isEmpty) {
                  if (controller.isLoading.value) {
                    return _buildLoadingState(context);
                  }
                  return _buildEmptyState(context);
                }

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: List.generate(list.length, (index) {
                      final item = list[index];
                      final isTopCard = index == list.length - 1;

                      if (isTopCard) {
                        // Top active swipable card
                        final angle = (_dragOffset.dx / 20) * (3.14159 / 180);
                        return Transform.translate(
                          offset: _dragOffset,
                          child: Transform.rotate(
                            angle: angle,
                            child: GestureDetector(
                              onPanStart: _onPanStart,
                              onPanUpdate: _onPanUpdate,
                              onPanEnd: _onPanEnd,
                              child: _buildStaticCard(context, item),
                            ),
                          ),
                        );
                      } else if (index == list.length - 2) {
                        // Background second card (adds 3D stack effect)
                        return Transform.scale(
                          scale: 0.95,
                          child: Transform.translate(
                            offset: Offset(0, 16.h),
                            child: _buildStaticCard(context, item),
                          ),
                        );
                      } else {
                        // Hide lower cards for rendering performance
                        return const SizedBox.shrink();
                      }
                    }),
                  ),
                );
              }),
            ),

            // Connected Bottom Action Navigation Row (Pass / Connect buttons)
            Obx(() {
              final list = controller.remainingProfiles;
              if (list.isEmpty) {
                return SizedBox(height: 24.h);
              }
              return _buildActionButtons(context);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticCard(BuildContext context, Map<String, dynamic> item) {
    final String name = _getString(item, 'name');
    final int age = _getInt(item, 'age');
    final String homeCity = _getString(item, 'home_city');
    final String destCity = _getString(item, 'dest_city');
    final String bio = _getString(item, 'bio');
    final String mainImage = _getString(item, 'image');
    final List<String> interests = _getStringList(item, 'interests');

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32.r),
        image: DecorationImage(
          image: NetworkImage(mainImage),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: context.appColors.black.withValues(alpha: 0.15),
            blurRadius: 16.r,
            spreadRadius: 2.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32.r),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              context.appColors.black.withValues(alpha: 0.1),
              context.appColors.black.withValues(alpha: 0.85),
            ],
            stops: const [0.5, 0.95],
          ),
        ),
        padding: EdgeInsets.all(20.r),
        child: Stack(
          children: [
            // Floating Info Translucent Circle (Top Right of Card overlay)
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  controller.viewProfileDetails(item);
                },
                child: Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: context.appColors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.info_outline_rounded,
                    color: context.appColors.white.withValues(alpha: 0.9),
                    size: 20.r,
                  ),
                ),
              ),
            ),

            // Profile Details Column (Bottom of Stack)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Name, Age & Verified Badge
                  Row(
                    children: [
                      Flexible(
                        child: CommonText(
                          "$name, $age",
                          color: context.appColors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item['identity_verified'] == true) ...[
                        SizedBox(width: 6.w),
                        const VerifiedBadge(size: 18),
                      ],
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // Location Pins Row
                  Row(
                    children: [
                      // Living City Pin
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: context.appColors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: context.appColors.white.withValues(alpha: 0.15),
                            width: 1.r,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: context.appColors.white.withValues(alpha: 0.7),
                              size: 13.r,
                            ),
                            SizedBox(width: 4.w),
                            CommonText(
                              homeCity,
                              color: context.appColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),

                      // Destination City Pin
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: context.appColors.buttonGradientStart.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: context.appColors.buttonGradientStart.withValues(alpha: 0.4),
                            width: 1.r,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.airplanemode_active_rounded,
                              color: context.appColors.white.withValues(alpha: 0.9),
                              size: 13.r,
                            ),
                            SizedBox(width: 4.w),
                            CommonText(
                              destCity,
                              color: context.appColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // Bio
                  CommonText(
                    bio,
                    color: context.appColors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    height: 1.4,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 14.h),

                  // Interests Wrap
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: interests.map((tag) {
                      final isHighlight = tag.startsWith('+');
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: isHighlight
                              ? context.appColors.white.withValues(alpha: 0.15)
                              : context.appColors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: context.appColors.white.withValues(alpha: 0.12),
                            width: 1.r,
                          ),
                        ),
                        child: CommonText(
                          tag,
                          color: context.appColors.white.withValues(alpha: 0.9),
                          fontSize: 11,
                          fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w400,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 44.r,
            height: 44.r,
            child: CircularProgressIndicator(
              strokeWidth: 3.r,
              color: context.appColors.buttonGradientStart,
              backgroundColor: context.appColors.border,
            ),
          ),
          SizedBox(height: 16.h),
          CommonText(
            'Finding travel connections…',
            color: context.appColors.textSecondary,
            fontSize: 13,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 24.w),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: context.appColors.border,
            width: 1.r,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Airplane Icon in Circle
            Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: context.appColors.buttonGradientStart.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.airplanemode_active_rounded,
                color: context.appColors.buttonGradientStart,
                size: 26.r,
              ),
            ),
            SizedBox(height: 20.h),

            // Title
            CommonText(
              AppString.youAreAllCaughtUp,
              color: context.appColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),

            // Subtitle
            CommonText(
              AppString.noMoreConnections,
              color: context.appColors.textSecondary,
              fontSize: 13,
              height: 1.4,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),

            // Refresh Button (Gold Gradient)
            GestureDetector(
              onTap: () {
                controller.refreshProfiles();
              },
              child: Container(
                width: 140.w,
                height: 44.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  gradient: LinearGradient(
                    colors: [
                      context.appColors.buttonGradientStart,
                      context.appColors.buttonGradientEnd,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                alignment: Alignment.center,
                child: CommonText(
                  AppString.refresh,
                  color: context.appColors.onImage,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h, top: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pass Button (X in circle)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _swipeCard(false),
                child: Container(
                  width: 64.r,
                  height: 64.r,
                  decoration: BoxDecoration(
                    color: context.appColors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.appColors.white.withValues(alpha: 0.08),
                      width: 1.r,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.close_rounded,
                    color: context.appColors.error,
                    size: 32.r,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              CommonText(
                AppString.pass,
                color: context.appColors.textSecondary.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ],
          ),
          SizedBox(width: 48.w),

          // Connect Button (User+ in Gold Gradient circle)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _swipeCard(true),
                child: Container(
                  width: 64.r,
                  height: 64.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        context.appColors.buttonGradientStart,
                        context.appColors.buttonGradientEnd,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.buttonGradientStart.withValues(alpha: 0.3),
                        blurRadius: 8.r,
                        spreadRadius: 1.r,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    color: context.appColors.white,
                    size: 26.r,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              CommonText(
                AppString.connect,
                color: context.appColors.textSecondary.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
