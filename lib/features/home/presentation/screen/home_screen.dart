import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/exclusive_deals.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/explore_categories.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/home_header.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/popular_events.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/recently_reviewed_places.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/recommended_destinations.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/trending_destinations.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/women_travelling_soon.dart';
import 'package:travel_seluna_app/utils/constants/app_assets.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      child: Stack(
        children: [
          Positioned.fill(
            child: CommonImage(
                fit: BoxFit.fill,
                src: AppImages.homeBg),

          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Static Header containing profile, greetings, notifications & search
              HomeHeader(),

              // Scrollable body containing all target section items
              Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Explore Categories horizontal grid (Cafes, Restaurants, etc.)
                      ExploreCategories(),

                      // Recommended for you cards horizontal scroll
                      RecommendedDestinations(),

                      // Trending destinations cards horizontal scroll
                      TrendingDestinations(),

                      // Popular events cards horizontal scroll with overlaps attendee counts
                      PopularEvents(),

                      // Women travelling soon profiles horizontal scroll
                      WomenTravellingSoon(),

                      // Exclusive deals horizontal scroll
                      ExclusiveDeals(),

                      // Recently reviewed places vertical stack
                      RecentlyReviewedPlaces(),

                      // Extra space at bottom
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
