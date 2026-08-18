import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class HomeController extends BaseController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isSwitchOn = false.obs;

  void changeTab(int index) => selectedIndex.value = index;
  void toggleSwitch(bool val) => isSwitchOn.value = val;

  // --- See All Section Data Lists ---

  final List<Map<String, dynamic>> recommendedData = const [
    {'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500', 'title': 'Paris', 'country': 'France', 'count': 13},
    {'image': 'https://images.unsplash.com/photo-1527668752968-14dc70a27c95?w=500', 'title': 'Lucerne', 'country': 'Switzerland', 'count': 13},
    {'image': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=500', 'title': 'Lisbon', 'country': 'Portugal', 'count': 13},
    {'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=500', 'title': 'Santorini', 'country': 'Greece', 'count': 25},
    {'image': 'https://images.unsplash.com/photo-1533900298318-6b8da08a523e?w=500', 'title': 'Rome', 'country': 'Italy', 'count': 9},
    {'image': 'https://images.unsplash.com/photo-1503899036084-c55cdd92da26?w=500', 'title': 'Tokyo', 'country': 'Japan', 'count': 20},
  ];

  final List<Map<String, dynamic>> trendingData = const [
    {'image': 'https://images.unsplash.com/photo-1507608869274-d3177c8bb4c7?w=500', 'title': 'Cappadocia', 'country': 'T\u00fcrkiye', 'count': 3},
    {'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=500', 'title': 'Bali', 'country': 'Indonesia', 'count': 3},
    {'image': 'https://images.unsplash.com/photo-1533900298318-6b8da08a523e?w=500', 'title': 'Amalfi Coast', 'country': 'Italy', 'count': 3},
    {'image': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=500', 'title': 'Kyoto', 'country': 'Japan', 'count': 5},
    {'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500', 'title': 'Paris', 'country': 'France', 'count': 12},
    {'image': 'https://images.unsplash.com/photo-1539650116574-8efeb43e2750?w=500', 'title': 'Cairo', 'country': 'Egypt', 'count': 2},
  ];

  final List<Map<String, dynamic>> eventsData = const [
    {'image': 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=500', 'date': 'Aug 10', 'title': 'Sunset Yoga', 'location': 'Santorini', 'count': 8},
    {'image': 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=500', 'date': 'Aug 10', 'title': 'Wine & Paint', 'location': 'Paris', 'count': 8},
    {'image': 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=500', 'date': 'Aug 12', 'title': 'Cooking Class', 'location': 'Rome', 'count': 12},
    {'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=500', 'date': 'Aug 15', 'title': 'Beach Volleyball', 'location': 'Bali', 'count': 15},
  ];

  final List<Map<String, dynamic>> womenData = const [
    {'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300', 'name': 'Isabella', 'route': 'Berlin \u2192 Paris'},
    {'image': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=300', 'name': 'Maya', 'route': 'London \u2192 Bali'},
    {'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=300', 'name': 'Hana', 'route': 'Seoul \u2192 Tokyo'},
    {'image': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=300', 'name': 'Sophia', 'route': 'New York \u2192 Rome'},
    {'image': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=300', 'name': 'Emma', 'route': 'Toronto \u2192 Lisbon'},
  ];

  final List<Map<String, dynamic>> dealsData = const [
    {'image': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=500', 'discount': '20% off', 'badgeColor': 'info', 'title': 'Lisbon stay', 'location': 'Lisbon'},
    {'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=500', 'discount': '15% off', 'badgeColor': 'stone', 'title': 'Bali retreat', 'location': 'Ubud'},
    {'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500', 'discount': '10% off', 'badgeColor': 'info', 'title': 'Paris getaway', 'location': 'Paris'},
    {'image': 'https://images.unsplash.com/photo-1503899036084-c55cdd92da26?w=500', 'discount': '25% off', 'badgeColor': 'stone', 'title': 'Tokyo escape', 'location': 'Kyoto'},
  ];

  final List<Map<String, dynamic>> reviewsData = const [
    {'image': 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=150', 'title': 'Caf\u00e9 Norden', 'rating': 4.9, 'category': 'Caf\u00e9', 'city': 'Copenhagen', 'review': 'Perfect morning latte spot'},
    {'image': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=150', 'title': 'Maison du Parc', 'rating': 4.8, 'category': 'Hotel', 'city': 'Paris', 'review': 'Quiet garden views'},
    {'image': 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=150', 'title': 'Bambu Indah', 'rating': 4.9, 'category': 'Hotel', 'city': 'Bali', 'review': 'Magical jungle stay'},
    {'image': 'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=150', 'title': 'The Ritz London', 'rating': 4.7, 'category': 'Hotel', 'city': 'London', 'review': 'Traditional afternoon tea experience'},
  ];

  List<Map<String, dynamic>> getDataByType(String type) {
    switch (type) {
      case 'recommended':
        return recommendedData;
      case 'trending':
        return trendingData;
      case 'events':
        return eventsData;
      case 'women':
        return womenData;
      case 'deals':
        return dealsData;
      case 'reviews':
        return reviewsData;
      default:
        return [];
    }
  }

  // --- Destination Details Controller Logic ---

  final RxMap<String, dynamic> activeDetails = <String, dynamic>{}.obs;

  final Map<String, Map<String, dynamic>> destinationDetailsData = {
    'Paris': {
      'location': AppString.parisLocation,
      'title': AppString.parisTitle,
      'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
      'badges': [AppString.badgeEurope, AppString.badgeMild, AppString.badgeSoloFriendly],
      'description': AppString.parisDescription,
      'map_center': 'Paris,France',
      'latitude': 48.8566,
      'longitude': 2.3522,
      'travel_tips': [
        AppString.tipNavigo,
        AppString.tipPicnic,
        AppString.tipMuseum,
        AppString.tipBonjour,
      ],
      'safety_tips': [
        AppString.safetyPickpocket,
        AppString.safetyZipped,
        AppString.safetyStations,
      ],
      'areas_to_stay': [
        {'title': AppString.areaLeMarais, 'desc': AppString.areaLeMaraisDesc},
        {'title': AppString.areaCanal, 'desc': AppString.areaCanalDesc},
        {'title': AppString.areaMontmartre, 'desc': AppString.areaMontmartreDesc},
      ],
      'getting_around': AppString.gettingAroundDesc,
      'women_here': [
        {
          'name': AppString.memberIsabellaChen,
          'date': AppString.dateIsabella,
          'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100',
        },
      ],
      'cafes': [
        {
          'title': AppString.cafeDeFlore,
          'rating': 4.5,
          'image': 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=200',
        },
        {
          'title': AppString.cafeBoot,
          'rating': 4.6,
          'image': 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=200',
        },
      ],
      'restaurants': [
        {
          'title': AppString.restSushi,
          'rating': 4.9,
          'image': 'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=200',
        },
        {
          'title': AppString.restOlive,
          'rating': 4.6,
          'image': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=200',
        },
        {
          'title': AppString.restBistro,
          'rating': 4.5,
          'image': 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=200',
        },
      ],
      'hotels': [
        {
          'title': AppString.hotelMaison,
          'rating': 4.8,
          'image': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=200',
        },
      ],
    },
  };

  void loadDestinationDetails(String city) {
    // If the city is not registered in our map, fall back to Paris details
    final details = destinationDetailsData[city] ?? destinationDetailsData['Paris']!;
    activeDetails.value = details;
    Get.toNamed(AppRoutes.destinationDetails);
  }
}
