import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class DestinationDetailsScreen extends GetView<HomeController> {
  const DestinationDetailsScreen({super.key});

  // Custom dark brown map style matching the dark visual design theme
  static const String _darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [
      {"color": "#1f1c19"}
    ]
  },
  {
    "elementType": "labels.icon",
    "stylers": [
      {"visibility": "off"}
    ]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [
      {"color": "#8a7d72"}
    ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [
      {"color": "#1f1c19"}
    ]
  },
  {
    "featureType": "road",
    "elementType": "geometry.fill",
    "stylers": [
      {"color": "#2a2420"}
    ]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [
      {"color": "#382e27"}
    ]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [
      {"color": "#120e0c"}
    ]
  }
]
''';

  // Type-safe helper methods for dynamic Map lookups
  String _getString(Map<String, dynamic> item, String key, {String defaultValue = ''}) {
    return (item[key] as String?) ?? defaultValue;
  }

  int _getInt(Map<String, dynamic> item, String key, {int defaultValue = 0}) {
    return (item[key] as int?) ?? defaultValue;
  }

  double _getDouble(Map<String, dynamic> item, String key, {double defaultValue = 0.0}) {
    return (item[key] as double?) ?? defaultValue;
  }

  List<String> _getStringList(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => e.toString()).toList();
  }

  List<Map<String, String>> _getMapList(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) {
      final map = e as Map<dynamic, dynamic>;
      return {
        'title': (map['title'] as String?) ?? '',
        'desc': (map['desc'] as String?) ?? '',
      };
    }).toList();
  }

  List<Map<String, dynamic>> _getMapListDynamic(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final details = controller.activeDetails;
      if (details.isEmpty) {
        return Scaffold(
          body: MainBackground(
            showAppBar: true,
            title: AppString.destinationDetails,
            showBack: true,
            child: const Center(
              child: CommonText('No destination selected.'),
            ),
          ),
        );
      }

      final String location = _getString(details, 'location');
      final String title = _getString(details, 'title');
      final String image = _getString(details, 'image');
      final String description = _getString(details, 'description');
      final List<String> badges = _getStringList(details, 'badges');
      final List<String> travelTips = _getStringList(details, 'travel_tips');
      final List<String> safetyTips = _getStringList(details, 'safety_tips');
      final List<Map<String, String>> areasToStay = _getMapList(details, 'areas_to_stay');
      final String gettingAround = _getString(details, 'getting_around');

      // Coordinates
      final double lat = _getDouble(details, 'latitude', defaultValue: 48.8566);
      final double lng = _getDouble(details, 'longitude', defaultValue: 2.3522);

      // Additional section data lists
      final List<Map<String, dynamic>> womenHere = _getMapListDynamic(details, 'women_here');
      final List<Map<String, dynamic>> cafes = _getMapListDynamic(details, 'cafes');
      final List<Map<String, dynamic>> restaurants = _getMapListDynamic(details, 'restaurants');
      final List<Map<String, dynamic>> hotels = _getMapListDynamic(details, 'hotels');

      return Scaffold(
        body: MainBackground(
          showAppBar: true,
          title: AppString.destinationDetails,
          showBack: true,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Hero Image Section
                Stack(
                  children: [
                    Image.network(
                      image,
                      height: 280.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 280.h,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.8),
                            ],
                            stops: const [0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16.h,
                      left: 16.w,
                      right: 16.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: context.appColors.textSecondary.withValues(alpha: 0.8),
                                size: 14.r,
                              ),
                              SizedBox(width: 4.w),
                              CommonText(
                                location,
                                color: context.appColors.textSecondary.withValues(alpha: 0.8),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          CommonText(
                            title,
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(height: 8.h),
                          // Badges/Chips
                          Wrap(
                            spacing: 8.w,
                            children: badges.map((badge) {
                              return Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    width: 1.r,
                                  ),
                                  borderRadius: BorderRadius.circular(20.r),
                                  color: Colors.black.withValues(alpha: 0.3),
                                ),
                                child: CommonText(
                                  badge,
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 2. Description
                      CommonText(
                        description,
                        color: context.appColors.textSecondary.withValues(alpha: 0.9),
                        fontSize: 14,
                        height: 1.4,
                      ),
                      SizedBox(height: 20.h),

                      // 3. Interactive Map (GoogleMap Widget with dynamic markers & custom dark styling)
                      SizedBox(
                        height: 180.h,
                        width: double.infinity,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(lat, lng),
                              zoom: 13,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId('destination'),
                                position: LatLng(lat, lng),
                              ),
                            },
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                            onMapCreated: (mapController) {
                              mapController.setMapStyle(_darkMapStyle);
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // 4. Travel Tips
                      _buildSectionHeader(
                        context,
                        icon: "assets/icons/travel_tips.svg",
                        title: AppString.travelTips,
                      ),
                      SizedBox(height: 10.h),
                      ...travelTips.map((tip) => _buildBulletPoint(context, tip)),
                      SizedBox(height: 24.h),

                      // 5. Safety Tips
                      _buildSectionHeader(
                        context,
                        icon: 'assets/icons/safety_tips.svg',
                        title: AppString.safetyTips,
                      ),
                      SizedBox(height: 10.h),
                      ...safetyTips.map((tip) => _buildBulletPoint(context, tip)),
                      SizedBox(height: 24.h),

                      // 6. Best Areas to Stay
                      _buildSectionHeader(
                        context,
                        icon: "assets/icons/best_areas.svg",
                        title: AppString.bestAreasToStay,
                      ),
                      SizedBox(height: 12.h),
                      ...areasToStay.map((area) => _buildAreaCard(context, area)),
                      SizedBox(height: 24.h),

                      // 7. Getting Around
                      _buildSectionHeader(
                        context,
                        icon: "assets/icons/getting_aroound.svg",
                        title: AppString.gettingAround,
                      ),
                      SizedBox(height: 10.h),
                      CommonText(
                        gettingAround,
                        color: context.appColors.textSecondary.withValues(alpha: 0.8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                      SizedBox(height: 24.h),

                      // 8. Women Here (1)
                      if (womenHere.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          icon: "assets/icons/woman_here.svg",
                          title: "${AppString.womenHereLabel} (${womenHere.length})",
                        ),
                        SizedBox(height: 12.h),
                        ...womenHere.map((woman) => _buildWomanCard(context, woman)),
                        SizedBox(height: 24.h),
                      ],

                      // 9. Cafes List
                      if (cafes.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          icon: "assets/icons/cafe.svg",
                          title: AppString.cafesLabel,
                        ),
                        SizedBox(height: 12.h),
                        ...cafes.map((place) => _buildPlaceCard(context, place)),
                        SizedBox(height: 24.h),
                      ],

                      // 10. Restaurants List
                      if (restaurants.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          icon:"assets/icons/restaurant.svg",
                          title: AppString.restaurantsLabel,
                        ),
                        SizedBox(height: 12.h),
                        ...restaurants.map((place) => _buildPlaceCard(context, place)),
                        SizedBox(height: 24.h),
                      ],

                      // 11. Hotels List
                      if (hotels.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          icon: "assets/icons/hotel.svg",
                          title: AppString.hotelsLabel,
                        ),
                        SizedBox(height: 12.h),
                        ...hotels.map((place) => _buildPlaceCard(context, place)),
                        SizedBox(height: 24.h),
                      ],

                      // 12. Report Incorrect Information
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            // Trigger report callback placeholder
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.flag_outlined,
                                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                                  size: 16.r,
                                ),
                                SizedBox(width: 6.w),
                                CommonText(
                                  AppString.reportIncorrectInformation,
                                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // 13. Create trip to Paris
                      CommonButton(titleText: AppString.createTripToParis),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSectionHeader(BuildContext context, {required String icon, required String title}) {
    return Row(
      children: [
        CommonImage(src: icon),
        SizedBox(width: 8.w),
        CommonText(
          title,
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ],
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, left: 4.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            "• ",
            color: context.appColors.buttonGradientStart,
            fontSize: 13,
          ),
          Expanded(
            child: CommonText(
              text,
              color: context.appColors.textSecondary.withValues(alpha: 0.85),
              fontSize: 13,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaCard(BuildContext context, Map<String, String> area) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            area['title']!,
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 2.h),
          CommonText(
            area['desc']!,
            color: context.appColors.textSecondary.withValues(alpha: 0.7),
            fontSize: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildWomanCard(BuildContext context, Map<String, dynamic> woman) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          ClipOval(
            child: Image.network(
              _getString(woman, 'image'),
              width: 44.r,
              height: 44.r,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 44.r,
                height: 44.r,
                color: Colors.grey.shade900,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  _getString(woman, 'name'),
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 2.h),
                CommonText(
                  _getString(woman, 'date'),
                  color: context.appColors.textSecondary.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceCard(BuildContext context, Map<String, dynamic> place) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.network(
              _getString(place, 'image'),
              width: 56.r,
              height: 56.r,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 56.r,
                height: 56.r,
                color: Colors.grey.shade900,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  _getString(place, 'title'),
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: context.appColors.warning,
                      size: 14.r,
                    ),
                    SizedBox(width: 2.w),
                    CommonText(
                      _getDouble(place, 'rating').toString(),
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
