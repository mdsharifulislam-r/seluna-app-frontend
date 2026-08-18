import 'package:get/get.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class TripsController extends BaseController {
  final RxInt selectedIndex = 0.obs;

  final RxList<Map<String, dynamic>> myTrips = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> discoverTrips = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> tripMatches = <Map<String, dynamic>>[].obs;

  // Active selected trip state for Details screen
  final RxMap<String, dynamic> selectedTrip = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTripsData();
  }

  void _loadTripsData() {
    myTrips.assignAll([
      {
        'title': 'Lisbon Getaway',
        'location': 'Lisbon, Portugal',
        'dates': 'Aug 10 – 17, 2026',
        'overlap': '2 overlapping',
        'image': 'https://images.unsplash.com/photo-1555881400-74d7acaacd8b?w=800',
        'status': 'Active Now',
        'description': 'Ready for historic streets, gorgeous tiles, and pastel de nata! Join me for sightseeing and seafood dinners.',
        'travelStyle': 'City Break Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Dinner', 'Sightseeing', 'Culture'],
        'durationDays': 8,
        'latitude': 38.7223,
        'longitude': -9.1393,
      },
      {
        'title': 'Bali Retreat',
        'location': 'Ubud, Indonesia',
        'dates': 'Aug 20 – 28, 2026',
        'overlap': '2 overlapping',
        'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        'status': 'Upcoming',
        'description': 'Chasing waterfalls, exploring monkey forests, and relaxing on sandy beaches. Looking for travel buddies to share scooters and dinners.',
        'travelStyle': 'Adventure Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Nature', 'Scooters', 'Hiking'],
        'durationDays': 9,
        'latitude': -8.5069,
        'longitude': 115.2625,
      },
      {
        'title': 'Lisbon Getaway',
        'location': 'Lisbon, Portugal',
        'dates': 'Aug 10 – 17, 2026',
        'overlap': '2 overlapping',
        'image': 'https://images.unsplash.com/photo-1555881400-74d7acaacd8b?w=800',
        'status': 'Active Now',
        'description': 'Ready for historic streets, gorgeous tiles, and pastel de nata! Join me for sightseeing and seafood dinners.',
        'travelStyle': 'City Break Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Dinner', 'Sightseeing', 'Culture'],
        'durationDays': 8,
        'latitude': 38.7223,
        'longitude': -9.1393,
      },
      {
        'title': 'Bali Retreat',
        'location': 'Ubud, Indonesia',
        'dates': 'Aug 20 – 28, 2026',
        'overlap': '2 overlapping',
        'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        'status': 'Upcoming',
        'description': 'Chasing waterfalls, exploring monkey forests, and relaxing on sandy beaches. Looking for travel buddies to share scooters and dinners.',
        'travelStyle': 'Adventure Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Nature', 'Scooters', 'Hiking'],
        'durationDays': 9,
        'latitude': -8.5069,
        'longitude': 115.2625,
      },
      {
        'title': 'Lisbon Getaway',
        'location': 'Lisbon, Portugal',
        'dates': 'Aug 10 – 17, 2026',
        'overlap': '2 overlapping',
        'image': 'https://images.unsplash.com/photo-1555881400-74d7acaacd8b?w=800',
        'status': 'Active Now',
        'description': 'Ready for historic streets, gorgeous tiles, and pastel de nata! Join me for sightseeing and seafood dinners.',
        'travelStyle': 'City Break Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Dinner', 'Sightseeing', 'Culture'],
        'durationDays': 8,
        'latitude': 38.7223,
        'longitude': -9.1393,
      },
      {
        'title': 'Bali Retreat',
        'location': 'Ubud, Indonesia',
        'dates': 'Aug 20 – 28, 2026',
        'overlap': '2 overlapping',
        'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        'status': 'Upcoming',
        'description': 'Chasing waterfalls, exploring monkey forests, and relaxing on sandy beaches. Looking for travel buddies to share scooters and dinners.',
        'travelStyle': 'Adventure Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Nature', 'Scooters', 'Hiking'],
        'durationDays': 9,
        'latitude': -8.5069,
        'longitude': 115.2625,
      },
    ]);

    discoverTrips.assignAll([
      {
        'title': 'Paris Autumn',
        'location': 'Paris, France',
        'dates': 'Sep 2 – 8, 2026',
        'overlap': '3 overlapping',
        'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
        'status': 'Upcoming',
        'description': 'Walking along the Seine, enjoying freshly baked croissants, and climbing Montmartre under autumn leaves.',
        'travelStyle': 'Romantic Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Museums', 'Cafes', 'History'],
        'durationDays': 7,
        'latitude': 48.8566,
        'longitude': 2.3522,
        'ownerName': 'Isabella Chen',
        'ownerAvatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
        'ownerRelation': 'Friend',
      },
      {
        'title': 'Tokyo Lights',
        'location': 'Tokyo, Japan',
        'dates': 'Oct 10 – 15, 2026',
        'overlap': '1 overlapping',
        'image': 'https://images.unsplash.com/photo-1503899036084-c55cdd92da26?w=800',
        'status': 'Upcoming',
        'description': 'Experiencing high-tech arcades, historic temples in Asakusa, and late night ramen bars in Shibuya.',
        'travelStyle': 'Urban Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Gaming', 'Ramen', 'Tech'],
        'durationDays': 6,
        'latitude': 35.6762,
        'longitude': 139.6503,
        'ownerName': 'Ava Laurent',
        'ownerAvatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
        'ownerRelation': 'Friend',
      },
      {
        'title': 'Paris Autumn',
        'location': 'Paris, France',
        'dates': 'Sep 2 – 8, 2026',
        'overlap': '3 overlapping',
        'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
        'status': 'Upcoming',
        'description': 'Walking along the Seine, enjoying freshly baked croissants, and climbing Montmartre under autumn leaves.',
        'travelStyle': 'Romantic Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Museums', 'Cafes', 'History'],
        'durationDays': 7,
        'latitude': 48.8566,
        'longitude': 2.3522,
        'ownerName': 'Sophie Martin',
        'ownerAvatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
        'ownerRelation': 'Mutual',
      },
      {
        'title': 'Tokyo Lights',
        'location': 'Tokyo, Japan',
        'dates': 'Oct 10 – 15, 2026',
        'overlap': '1 overlapping',
        'image': 'https://images.unsplash.com/photo-1503899036084-c55cdd92da26?w=800',
        'status': 'Upcoming',
        'description': 'Experiencing high-tech arcades, historic temples in Asakusa, and late night ramen bars in Shibuya.',
        'travelStyle': 'Urban Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Gaming', 'Ramen', 'Tech'],
        'durationDays': 6,
        'latitude': 35.6762,
        'longitude': 139.6503,
        'ownerName': 'Maya Rivera',
        'ownerAvatar': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=200',
        'ownerRelation': 'Friend',
      },
      {
        'title': 'Paris Autumn',
        'location': 'Paris, France',
        'dates': 'Sep 2 – 8, 2026',
        'overlap': '3 overlapping',
        'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
        'status': 'Upcoming',
        'description': 'Walking along the Seine, enjoying freshly baked croissants, and climbing Montmartre under autumn leaves.',
        'travelStyle': 'Romantic Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Museums', 'Cafes', 'History'],
        'durationDays': 7,
        'latitude': 48.8566,
        'longitude': 2.3522,
        'ownerName': 'Emma Thompson',
        'ownerAvatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
        'ownerRelation': 'Mutual',
      },
      {
        'title': 'Tokyo Lights',
        'location': 'Tokyo, Japan',
        'dates': 'Oct 10 – 15, 2026',
        'overlap': '1 overlapping',
        'image': 'https://images.unsplash.com/photo-1503899036084-c55cdd92da26?w=800',
        'status': 'Upcoming',
        'description': 'Experiencing high-tech arcades, historic temples in Asakusa, and late night ramen bars in Shibuya.',
        'travelStyle': 'Urban Travel Style',
        'privacy': 'Public trip',
        'lookingFor': ['Gaming', 'Ramen', 'Tech'],
        'durationDays': 6,
        'latitude': 35.6762,
        'longitude': 139.6503,
        'ownerName': 'Isabella Chen',
        'ownerAvatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
        'ownerRelation': 'Friend',
      },
    ]);

    tripMatches.assignAll([
      {
        'name': 'Maya Rivera',
        'location': 'Bali, Indonesia',
        'dates': 'Aug 15 – 22, 2026',
        'percentage': 72,
        'image': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800',
      },
      {
        'name': 'Ava Laurent',
        'location': 'Lisbon, Portugal',
        'dates': 'Aug 10 – 17, 2026',
        'percentage': 77,
        'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=800',
      },
      {
        'name': 'Sophie Martin',
        'location': 'Santorini, Greece',
        'dates': 'Aug 12 – 19, 2026',
        'percentage': 82,
        'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800',
      },
      {
        'name': 'Maya Rivera',
        'location': 'Bali, Indonesia',
        'dates': 'Aug 15 – 22, 2026',
        'percentage': 72,
        'image': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800',
      },
      {
        'name': 'Ava Laurent',
        'location': 'Lisbon, Portugal',
        'dates': 'Aug 10 – 17, 2026',
        'percentage': 77,
        'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=800',
      },
      {
        'name': 'Sophie Martin',
        'location': 'Santorini, Greece',
        'dates': 'Aug 12 – 19, 2026',
        'percentage': 82,
        'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800',
      },
    ]);
  }

  void changeTab(int index) {
    selectedIndex.value = index;
  }

  void viewTripDetails(Map<String, dynamic> trip, bool isMyTrip) {
    selectedTrip.assignAll({
      ...trip,
      'isMyTrip': isMyTrip,
    });
    Get.toNamed(AppRoutes.tripDetails);
  }

  void updateTrip(String oldTitle, String newTitle, String newDescription, String newDates) {
    // 1. Update in selectedTrip active item
    selectedTrip['title'] = newTitle;
    selectedTrip['description'] = newDescription;
    selectedTrip['dates'] = newDates;
    selectedTrip.refresh();

    // 2. Update in myTrips database list items matching oldTitle
    for (var i = 0; i < myTrips.length; i++) {
      if (myTrips[i]['title'] == oldTitle) {
        final updated = Map<String, dynamic>.from(myTrips[i]);
        updated['title'] = newTitle;
        updated['description'] = newDescription;
        updated['dates'] = newDates;
        myTrips[i] = updated;
      }
    }
  }
}
