import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/place_model.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

enum ExploreFilter { nearest, topRated }

class ExploreListController extends BaseController {
  final RxList<PlaceModel> places = <PlaceModel>[].obs;
  final Rx<ExploreFilter> currentFilter = ExploreFilter.nearest.obs;
  final RxString category = ''.obs;

  // Filter States
  final RxList<String> selectedAmenities = <String>[].obs;
  final RxString selectedPrice = 'Any'.obs;
  final RxString selectedRating = 'Any'.obs;

  void initCategory(String cat) {
    category.value = cat;
    _loadMockData();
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
  }

  void applyFilters() {
    // In a real app, this would filter the data from API
    // For mock, we can just close the bottom sheet
    Get.back();
  }

  void _loadMockData() {
    // Mock data for Cafes
    if (category.value.toLowerCase() == 'cafes') {
      places.assignAll([
        PlaceModel(
          id: '1',
          name: 'Café Norden',
          location: 'Copenhagen',
          fullAddress: 'Copenhagen, Denmark',
          distance: '0.4 km',
          rating: 4.9,
          reviewCount: 312,
          price: '€€€',
          imageUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800',
          gallery: [
             'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=500',
             'https://images.unsplash.com/photo-1517248135467-4c7ed9d42c77?w=500',
             'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=500',
          ],
          description: 'A bright Scandinavian café on Strøget serving organic coffee, smørrebrød and seasonal cakes. A favourite for a relaxed morning or a working afternoon.',
          openingHours: 'Mon–Sun 08:00–22:00',
          phone: '+45 33 12 00 22',
          website: 'cafenorden.dk',
          facilities: ['Wi-Fi', 'Work-friendly', 'Outdoor seating', 'Vegan options', 'Solo-friendly', 'Wheelchair accessible'],
          reviews: [
            ReviewModel(
              userName: 'Ava Laurent',
              rating: 5.0,
              date: DateTime(2026, 8, 14),
              comment: 'Perfect morning latte spot',
              photos: ['https://images.unsplash.com/photo-1559339352-11d035aa65de?w=200'],
            ),
          ],
          category: 'cafes',
        ),
        PlaceModel(
          id: '2',
          name: 'Democratic Coffee',
          location: 'Copenhagen',
          rating: 4.7,
          price: '€€',
          imageUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=500',
          category: 'cafes',
        ),
        PlaceModel(
          id: '3',
          name: 'Hello, Kristof',
          location: 'Copenhagen',
          rating: 4.8,
          price: '€€€',
          imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=500',
          category: 'cafes',
        ),
        PlaceModel(
          id: '4',
          name: 'Original Coffee',
          location: 'Copenhagen',
          rating: 4.6,
          price: '€€',
          imageUrl: 'https://images.unsplash.com/photo-1559925393-8be0ec41b5ec?w=500',
          category: 'cafes',
        ),
      ]);
    } else if (category.value.toLowerCase() == 'restaurants') {
      places.assignAll([
        PlaceModel(
          id: '101',
          name: 'Noma',
          location: 'Copenhagen',
          rating: 4.9,
          price: '€€€€',
          imageUrl: 'https://images.unsplash.com/photo-1514362545857-3bc16c4c7d1b?w=500',
          category: 'restaurants',
        ),
        PlaceModel(
          id: '102',
          name: 'Geranium',
          location: 'Copenhagen',
          rating: 4.8,
          price: '€€€€',
          imageUrl: 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=500',
          category: 'restaurants',
        ),
      ]);
    } else {
       // Generic mock for others
       places.assignAll(List.generate(5, (index) => PlaceModel(
         id: 'gen_$index',
         name: '${category.value} Item $index',
         location: 'City $index',
         rating: 4.0 + (index % 10) / 10,
         price: '€€',
         imageUrl: 'https://images.unsplash.com/photo-1506748686214-e9df14d4d9d0?w=500',
         category: category.value,
       )));
    }
  }

  void setFilter(ExploreFilter filter) {
    currentFilter.value = filter;
    if (filter == ExploreFilter.topRated) {
      places.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      _loadMockData(); // Reset to "nearest" (default mock order)
    }
  }

  void toggleBookmark(String id) {
    final index = places.indexWhere((p) => p.id == id);
    if (index != -1) {
      places[index] = places[index].copyWith(isBookmarked: !places[index].isBookmarked);
    }
  }
}
