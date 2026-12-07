import 'package:flutter/material.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/data/models/place_model.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ExploreDetailsScreen extends StatelessWidget {
  const ExploreDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PlaceModel place = Get.arguments as PlaceModel;

    return Scaffold(
      body: MainBackground(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildImageGallery(context, place),
                        Padding(
                          padding: EdgeInsets.all(20.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(context, place),
                              SizedBox(height: 16.h),
                              if (place.description != null)
                                CommonText(
                                  place.description!,
                                  fontSize: 14,
                                  color: context.appColors.textSecondary,
                                  height: 1.5,
                                ),
                              SizedBox(height: 24.h),
                              _buildMapSection(context),
                              SizedBox(height: 24.h),
                              _buildInfoSection(context, place),
                              SizedBox(height: 24.h),
                              _buildFacilities(context, place),
                              SizedBox(height: 20.h),
                              _buildReportLink(context),
                              SizedBox(height: 32.h),
                              _buildReviewsSection(context, place),
                              SizedBox(height: 100.h), // Space for directions button
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Custom Top Bar with Back and Bookmark
            Positioned(
              top: MediaQuery.of(context).padding.top + 10.h,
              left: 16.w,
              right: 16.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircleIconButton(
                    context,
                    icon: Icons.arrow_back,
                    onTap: () => Get.back(),
                  ),
                  Obx(() => _buildCircleIconButton(
                        context,
                        icon: Get.find<SavedController>().isSaved('place', place.id)
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        onTap: () {
                          final now = Get.find<SavedController>().toggle(
                            type: 'place',
                            id: place.id,
                            title: place.name,
                            subtitle: place.location,
                            image: place.imageUrl,
                          );
                          CommonSnackbar.showSuccess(
                            title: now ? 'Saved' : 'Removed',
                            message: now
                                ? '${place.name} added to Saved'
                                : '${place.name} removed from Saved',
                          );
                        },
                      )),
                ],
              ),
            ),
            // Directions Button
            Positioned(
              bottom: 24.h,
              left: 20.w,
              right: 20.w,
              child: _buildDirectionsButton(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleIconButton(BuildContext context,
      {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: context.appColors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: context.appColors.white,
          size: 20.r,
        ),
      ),
    );
  }

  Widget _buildImageGallery(BuildContext context, PlaceModel place) {
    return Column(
      children: [
        CommonImage(
          src: place.imageUrl,
          height: 300.h,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
        if (place.gallery.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 12.h, left: 20.w, right: 20.w),
            child: Row(
              children: List.generate(place.gallery.length.clamp(0, 3), (index) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index == 2 ? 0 : 8.w),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: CommonImage(
                        src: place.gallery[index],
                        height: 80.h,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, PlaceModel place) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: context.appColors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: CommonText(
            place.price,
            fontSize: 12,
            color: context.appColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16.h),
        CommonText(
          place.name,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: context.appColors.white,
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              color: context.appColors.textSecondary,
              size: 16,
            ),
            SizedBox(width: 4.w),
            CommonText(
              "${place.fullAddress ?? place.location}${place.distance != null ? ' \u00B7 ${place.distance}' : ''}",
              fontSize: 14,
              color: context.appColors.textSecondary,
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Icon(
              Icons.star,
              color: context.appColors.warning,
              size: 16,
            ),
            SizedBox(width: 4.w),
            CommonText(
              place.rating.toString(),
              fontSize: 14,
              color: context.appColors.white,
              fontWeight: FontWeight.bold,
            ),
            if (place.reviewCount != null) ...[
              CommonText(
                " \u00B7 ${place.reviewCount} ${AppString.reviews}",
                fontSize: 14,
                color: context.appColors.textSecondary,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildMapSection(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CommonImage(
            src: 'https://api.mapbox.com/styles/v1/mapbox/dark-v10/static/12.56,55.67,13,0/600x300?access_token=pk.placeholder',
            height: 150.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: context.appColors.buttonGradientStart.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.location_on,
              color: context.appColors.buttonGradientStart,
              size: 32.r,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, PlaceModel place) {
    return Column(
      children: [
        if (place.openingHours != null)
          _buildInfoRow(context, Icons.access_time, place.openingHours!),
        if (place.phone != null)
          _buildInfoRow(context, Icons.phone_outlined, place.phone!),
        if (place.website != null)
          _buildInfoRow(context, Icons.language_outlined, place.website!, isLink: true),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text, {bool isLink = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Icon(icon, color: context.appColors.textSecondary, size: 20.r),
          SizedBox(width: 12.w),
          Expanded(
            child: CommonText(
              text,
              fontSize: 14,
              color: isLink ? context.appColors.buttonGradientStart : context.appColors.white,
              decoration: isLink ? TextDecoration.underline : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacilities(BuildContext context, PlaceModel place) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          AppString.facilities,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: context.appColors.white,
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: place.facilities.map((facility) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: context.appColors.white.withValues(alpha: 0.1),
                  width: 1.r,
                ),
              ),
              child: CommonText(
                facility,
                fontSize: 12,
                color: context.appColors.white,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReportLink(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.flag_outlined, color: context.appColors.textSecondary, size: 16.r),
        SizedBox(width: 4.w),
        CommonText(
          AppString.reportIncorrectInformation,
          fontSize: 12,
          color: context.appColors.textSecondary,
          decoration: TextDecoration.underline,
        ),
      ],
    );
  }

  Widget _buildReviewsSection(BuildContext context, PlaceModel place) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CommonText(
              "${AppString.memberReviews} (${place.reviews.length})",
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: context.appColors.white,
            ),
            Row(
              children: [
                Icon(Icons.star_outline, color: context.appColors.textSecondary, size: 18.r),
                SizedBox(width: 4.w),
                CommonText(
                  AppString.writeAReview,
                  fontSize: 14,
                  color: context.appColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 20.h),
        ...place.reviews.map((review) => _buildReviewCard(context, review)),
      ],
    );
  }

  Widget _buildReviewCard(BuildContext context, ReviewModel review) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: context.appColors.surfaceSecondary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: CommonText(
                  review.userName[0],
                  color: context.appColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(review.userName,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.white),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < review.rating ? Icons.star : Icons.star_border,
                          color: context.appColors.warning,
                          size: 12.r,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              CommonText(
                DateFormat('d MMM yyyy').format(review.date),
                fontSize: 12,
                color: context.appColors.textSecondary,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          CommonText(
            review.comment,
            fontSize: 14,
            color: context.appColors.white,
          ),
          if (review.photos.isNotEmpty) ...[
            SizedBox(height: 12.h),
            SizedBox(
              height: 80.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: review.photos.length,
                separatorBuilder: (context, index) => SizedBox(width: 8.w),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CommonImage(
                      src: review.photos[index],
                      width: 80.w,
                      height: 80.h,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDirectionsButton(BuildContext context) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.r),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.near_me_outlined, color: context.appColors.white, size: 20.r),
          SizedBox(width: 8.w),
          CommonText(
            AppString.directions,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: context.appColors.white,
          ),
        ],
      ),
    );
  }
}
