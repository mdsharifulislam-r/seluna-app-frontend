import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:travel_seluna_app/data/models/place_model.dart';
import 'package:travel_seluna_app/data/models/place_models.dart';
import 'package:travel_seluna_app/data/repositories/place_repository.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

enum ExploreFilter { nearest, topRated }

class ExploreListController extends BaseController {
  final RxBool loadFailed = false.obs;
  final PlaceRepository _placeRepository = Get.find<PlaceRepository>();

  final RxList<PlaceModel> places = <PlaceModel>[].obs;
  final Rx<ExploreFilter> currentFilter = ExploreFilter.nearest.obs;
  final RxString category = ''.obs;

  // Filter States
  final RxList<String> selectedAmenities = <String>[].obs;
  final RxString selectedPrice = 'Any'.obs;
  final RxString selectedRating = 'Any'.obs;

  void initCategory(String cat) {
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

  Future<void> loadPlaces() async {
    loadFailed.value = false;
    try {
      await runWithLoading(() async {
        final type = _mapCategoryToType(category.value);
        final sortVal = currentFilter.value == ExploreFilter.topRated ? 'top_rated' : 'nearest';

        final result = await _placeRepository.getPlaces(
          type: type,
          sort: sortVal,
          amenities: selectedAmenities.isNotEmpty ? selectedAmenities.toList() : null,
          price: selectedPrice.value != 'Any' ? selectedPrice.value : null,
          rating: double.tryParse(selectedRating.value.replaceAll('+', '')),
        );

        places.assignAll(result.places.map(_placeItemToModel));
      });
    } catch (_) {
      places.clear();
      loadFailed.value = true;
    }
  }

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
