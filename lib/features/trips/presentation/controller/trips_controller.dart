import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/trip_model.dart';
import 'package:travel_seluna_app/data/repositories/trip_repository.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class TripsController extends BaseController {
  final TripRepository _tripRepository = Get.find<TripRepository>();

  final RxInt selectedIndex = 0.obs;

  final RxList<Map<String, dynamic>> myTrips = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> discoverTrips = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> tripMatches = <Map<String, dynamic>>[].obs;

  // Active selected trip state for Details screen
  final RxMap<String, dynamic> selectedTrip = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadTripsData();
  }

  Map<String, dynamic> _tripToMap(Trip t, {bool isMy = true}) {
    final sDate = t.startDate != null ? DateFormat('MMM d').format(t.startDate!) : '';
    final eDate = t.endDate != null ? DateFormat('d, yyyy').format(t.endDate!) : '';
    final dateRange = sDate.isNotEmpty && eDate.isNotEmpty
        ? '$sDate \u2013 $eDate'
        : (sDate.isNotEmpty ? sDate : '');
    final loc = t.city.isNotEmpty && t.country.isNotEmpty
        ? '${t.city}, ${t.country}'
        : (t.city.isNotEmpty ? t.city : t.country);

    return {
      'id': t.id,
      'title': t.name,
      'location': loc,
      'dates': dateRange,
      'startDate': t.startDate?.toIso8601String().split('T').first ?? '',
      'endDate': t.endDate?.toIso8601String().split('T').first ?? '',
      'city': t.city,
      'country': t.country,
      'overlap': '0 overlapping',
      'image': t.resolvedCoverImageUrl ??
          'https://images.unsplash.com/photo-1555881400-74d7acaacd8b?w=800',
      'status': t.status == 'active' ? 'Active Now' : t.status,
      'description': t.description,
      'travelStyle': t.travelType.isNotEmpty
          ? t.travelType.first
          : 'City Break Travel Style',
      'privacy': t.isPublic ? 'Public trip' : 'Private trip',
      'isPublic': t.isPublic,
      'lookingFor': t.lookingFor,
      'durationDays': t.startDate != null && t.endDate != null
          ? t.endDate!.difference(t.startDate!).inDays
          : 7,
      'isMyTrip': isMy,
      'ownerName': t.user?.name ?? 'Traveler',
      'ownerAvatar': t.user?.resolvedImageUrl ??
          'https://i.ibb.co/z5YHLV9/profile.png',
      'ownerRelation': 'Fellow Traveler',
    };
  }

  Future<void> loadTripsData() async {
    try {
      await runWithLoading(() async {
        final myLoaded = await _tripRepository.getMyTrips();
        final discoverLoaded = await _tripRepository.getDiscoverTrips();

        myTrips.assignAll(myLoaded.map((t) => _tripToMap(t, isMy: true)));
        discoverTrips.assignAll(discoverLoaded.map((t) => _tripToMap(t, isMy: false)));
      });
    } catch (e) {
      // Fallback: gracefully keep any local state
    }
  }

  void changeTab(int index) {
    selectedIndex.value = index;
    loadTripsData();
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      await runWithLoading(() async {
        await _tripRepository.deleteTrip(tripId);
        myTrips.removeWhere((t) => t['id'] == tripId);
        CommonSnackbar.showSuccess(
          title: "Trip Deleted",
          message: "The trip has been deleted successfully.",
        );
      });
    } catch (e) {
      CommonSnackbar.showError(title: "Delete Failed", message: e.toString());
    }
  }

  void viewTripDetails(Map<String, dynamic> trip, bool isMyTrip) {
    selectedTrip.assignAll(trip);
    Get.toNamed(AppRoutes.tripDetails, arguments: {'isMyTrip': isMyTrip});
  }

  Future<void> updateTrip(
    dynamic tripIdOrTitle, [
    String? newTitle,
    String? newDesc,
    String? newDates,
  ]) async {
    final titleToUse =
        newTitle ?? (tripIdOrTitle is String ? tripIdOrTitle : '');
    final descToUse = newDesc ?? selectedTrip['description']?.toString();
    final tripId = selectedTrip['id']?.toString() ??
        (tripIdOrTitle is String && tripIdOrTitle.length >= 12
            ? tripIdOrTitle
            : '');

    if (newTitle != null) selectedTrip['title'] = newTitle;
    if (newDesc != null) selectedTrip['description'] = newDesc;
    if (newDates != null) selectedTrip['dates'] = newDates;
    selectedTrip.refresh();

    final idx = myTrips.indexWhere(
        (t) => t['id'] == tripId || t['title'] == tripIdOrTitle);
    if (idx != -1) {
      if (newTitle != null) myTrips[idx]['title'] = newTitle;
      if (newDesc != null) myTrips[idx]['description'] = newDesc;
      if (newDates != null) myTrips[idx]['dates'] = newDates;
      myTrips.refresh();
    }

    if (tripId.isNotEmpty) {
      try {
        await _tripRepository.updateTrip(
          tripId,
          name: titleToUse,
          description: descToUse,
        );
      } catch (e) {
        debugPrint('Failed to update trip remotely: $e');
      }
    }
  }
}
