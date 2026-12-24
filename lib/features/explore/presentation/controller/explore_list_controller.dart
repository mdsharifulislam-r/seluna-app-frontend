import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:travel_seluna_app/data/models/place_model.dart';
import 'package:travel_seluna_app/data/models/place_models.dart';
import 'package:travel_seluna_app/data/repositories/place_repository.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

enum ExploreFilter { nearest, topRated }

class ExploreListController extends BaseController {
  final RxBool loadFailed = false.obs;
  final PlaceRepository _placeRepository = Get.find<PlaceRepository>();
  final LocationService _location = Get.find<LocationService>();

  /// Set when the phone's position could not be read.
  final Rxn<LocationIssue> locationIssue = Rxn<LocationIssue>();

  /// The server refuses places until the identity check has passed.
  final RxBool identityRequired = false.obs;

  /// Only the newest load may change the screen.
  int _loadId = 0;

  final RxList<PlaceModel> places = <PlaceModel>[].obs;
  final Rx<ExploreFilter> currentFilter = ExploreFilter.nearest.obs;
  final RxString category = ''.obs;

  // Filter States
  final RxList<String> selectedAmenities = <String>[].obs;
  final RxString selectedPrice = 'Any'.obs;
  final RxString selectedRating = 'Any'.obs;

  void initCategory(String cat) {
    places.clear();
    category.value = cat;
    loadPlaces();
  }

  void toggleAmenity(String amenity) {
    if (selectedAmenities.contains(amenity)) {
      selectedAmenities.remove(amenity);
    } else {
      selectedAmenities.add(amenity);
    }
  }

  void resetFilters() {
    selectedAmenities.clear();
    selectedPrice.value = 'Any';
    selectedRating.value = 'Any';
    loadPlaces();
  }

  void applyFilters() {
    Get.back();
    loadPlaces();
  }

  String _mapCategoryToType(String cat) {
    final lower = cat.toLowerCase();
    if (lower.contains('cafe') || lower.contains('coffee')) return 'cafe';
    if (lower.contains('restaurant') || lower.contains('dinner') || lower.contains('food')) {
      return 'restaurant';
    }
    if (lower.contains('hotel') || lower.contains('stay')) return 'hotel';
    return 'cafe';
  }

  PlaceModel _placeItemToModel(PlaceItem item) {
    return PlaceModel(
      id: item.id,
      name: item.name,
      location: item.city ?? item.address ?? 'City',
      fullAddress: item.address,
      distance: item.distanceKm != null ? '${item.distanceKm!.toStringAsFixed(1)} km' : null,
      rating: item.rating ?? 4.5,
      reviewCount: item.reviewCount,
      price: item.priceLabel ?? '€€',
      imageUrl: item.resolvedImageUrl ??
          (item.photos.isNotEmpty
              ? item.photos.first.resolvedUrl
              : ''),
      gallery: item.photos.map((p) => p.resolvedUrl).toList(),
      facilities: item.facilities,
      category: category.value,
    );
  }

  /// Every load reads the current position again, so the results follow the
  /// user around.
  Future<void> loadPlaces({bool askPermission = true}) async {
    final id = ++_loadId;
    loadFailed.value = false;
    identityRequired.value = false;
    locationIssue.value = null;
    setLoading(true);
    try {
      final position = await _location.current(askPermission: askPermission);
      if (id != _loadId) return;
      if (position.issue != null) {
        // Without a position the server would fall back to the profile's city,
        // which is not where the user is.
        places.clear();
        locationIssue.value = position.issue;
        return;
      }

      final result = await _placeRepository.getPlaces(
        type: _mapCategoryToType(category.value),
        lat: position.latitude,
        lng: position.longitude,
        sort: currentFilter.value == ExploreFilter.topRated ? 'top_rated' : 'nearest',
        amenities: selectedAmenities.isNotEmpty ? selectedAmenities.toList() : null,
        price: selectedPrice.value != 'Any' ? selectedPrice.value : null,
        rating: double.tryParse(selectedRating.value.replaceAll('+', '')),
        limit: 20,
      );
      if (id != _loadId) return;
      places.assignAll(result.places.map(_placeItemToModel));
    } catch (error) {
      if (id != _loadId) return;
      places.clear();
      if (error is ApiException && error.isIdentityNotVerified) {
        identityRequired.value = true;
      } else {
        loadFailed.value = true;
      }
    } finally {
      if (id == _loadId) setLoading(false);
    }
  }

  Future<void> openSettings() =>
      locationIssue.value == LocationIssue.serviceOff
          ? _location.openLocationSettings()
          : _location.openAppSettings();

  void setFilter(ExploreFilter filter) {
    currentFilter.value = filter;
    if (filter == ExploreFilter.topRated) {
      places.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      loadPlaces();
    }
  }

  void toggleBookmark(String id) {
    final index = places.indexWhere((p) => p.id == id);
    if (index != -1) {
      final p = places[index];
      final now = Get.find<SavedController>().toggle(
        type: 'place',
        id: p.id,
        title: p.name,
        subtitle: p.location,
        image: p.imageUrl,
      );
      places[index] = p.copyWith(isBookmarked: now);
      CommonSnackbar.showSuccess(
        title: now ? 'Saved' : 'Removed',
        message: now ? '${p.name} added to Saved' : '${p.name} removed from Saved',
      );
    }
  }
}
