import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_seluna_app/data/repositories/deal_repository.dart';
import 'package:travel_seluna_app/data/repositories/event_repository.dart';
import 'package:travel_seluna_app/data/repositories/trip_repository.dart';
import 'package:travel_seluna_app/utils/app_log/app_log.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class HomeController extends BaseController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isSwitchOn = false.obs;

  void changeTab(int index) => selectedIndex.value = index;
  void toggleSwitch(bool val) => isSwitchOn.value = val;

  // --- Home feed data (loaded from the API) ---

  final TripRepository _tripRepository = Get.find<TripRepository>();
  final EventRepository _eventRepository = Get.find<EventRepository>();
  final DealRepository _dealRepository = Get.find<DealRepository>();

  final RxList<Map<String, dynamic>> recommendedData =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> trendingData = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> eventsData = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> womenData = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> dealsData = <Map<String, dynamic>>[].obs;

  /// No backend endpoint exists for reviewed places yet; kept empty so the UI
  /// hides the section instead of showing made-up data.
  final RxList<Map<String, dynamic>> reviewsData = <Map<String, dynamic>>[].obs;

  final RxBool feedLoading = false.obs;
  final RxString feedError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadHomeFeed();
  }

  Future<void> loadHomeFeed() async {
    feedLoading.value = true;
    feedError.value = '';
    var failures = 0;

    Future<void> run(Future<void> Function() task) async {
      try {
        await task();
      } catch (e) {
        failures++;
        AppLog.info('Home feed request failed: $e', source: 'Home');
      }
    }

    await Future.wait([
      run(() async {
        final list = await _tripRepository.getRecommendedPlaces(limit: 10);
        recommendedData.assignAll(list.map(_destinationToCard));
      }),
      run(() async {
        final list = await _tripRepository.getTrendingDestinations(limit: 10);
        trendingData.assignAll(list.map(_destinationToCard));
      }),
      run(() async {
        final list = await _eventRepository.getPopularEvents(limit: 10);
        eventsData.assignAll(list.map(_eventToCard));
      }),
      run(() async {
        final list = await _tripRepository.getRecentTravelers(limit: 10);
        womenData.assignAll(list.map(_travelerToCard));
      }),
      run(() async {
        final list = await _dealRepository.getDeals(limit: 10);
        dealsData.assignAll(list.map(_dealToCard));
      }),
    ]);

    if (failures > 0) {
      feedError.value = 'Some sections could not be loaded.';
    }
    feedLoading.value = false;
  }

  String _img(dynamic raw) =>
      ApiConstants.resolveMediaUrl(raw?.toString()) ?? '';

  Map<String, dynamic> _destinationToCard(Map<String, dynamic> m) => {
        'id': '${m['_id'] ?? ''}',
        'image': _img(m['cover_image']),
        'title': '${m['city'] ?? ''}',
        'country': '${m['country'] ?? ''}',
        'count': (m['travelling_soon'] as num?)?.toInt() ?? 0,
      };

  Map<String, dynamic> _eventToCard(Map<String, dynamic> m) {
    final date = DateTime.tryParse('${m['date'] ?? ''}')?.toLocal();
    return {
      'id': '${m['_id'] ?? ''}',
      'image': _img(m['cover_image']),
      'date': date != null ? DateFormat('MMM d').format(date) : '',
      'title': '${m['title'] ?? ''}',
      'location': '${m['city'] ?? ''}',
      'count': (m['total_joined'] as num?)?.toInt() ?? 0,
      'avatars': ((m['going_users'] as List?) ?? const [])
          .whereType<Map>()
          .map((u) => _img(u['image']))
          .where((u) => u.isNotEmpty)
          .toList(),
    };
  }

  Map<String, dynamic> _travelerToCard(Map<String, dynamic> m) {
    final from = '${m['from_city'] ?? ''}';
    final to = '${m['to_city'] ?? ''}';
    return {
      'id': '${m['_id'] ?? ''}',
      'image': _img(m['image']),
      'name': '${m['name'] ?? ''}',
      'route': from.isNotEmpty && to.isNotEmpty ? '$from \u2192 $to' : '$from$to',
      'identity_verified': m['identity_verified'] == true,
    };
  }

  Map<String, dynamic> _dealToCard(Map<String, dynamic> m) {
    final pct = m['discount_percent'];
    return {
      'id': '${m['_id'] ?? ''}',
      'image': _img(m['image']),
      'discount': pct != null ? '$pct% off' : 'Offer',
      'badgeColor': (m['_id'].hashCode.isEven) ? 'info' : 'stone',
      'title': '${m['title'] ?? ''}',
      'location': '${m['address'] ?? ''}',
    };
  }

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
