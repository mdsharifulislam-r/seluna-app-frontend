import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/place_models.dart';
import 'package:travel_seluna_app/data/repositories/place_repository.dart';
import 'package:travel_seluna_app/features/explore/presentation/controller/explore_list_controller.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';

class _Location extends LocationService {
  LocationResult result = const LocationResult.at(23.78, 90.4);

  @override
  Future<LocationResult> current({bool askPermission = true}) async => result;
}

class _Places extends PlaceRepository {
  final List<(String, double?, double?)> calls = [];

  @override
  Future<PlaceListResult> getPlaces({
    required String type,
    double? lat,
    double? lng,
    String? search,
    int? radius,
    List<String>? amenities,
    String? price,
    double? rating,
    String? sort,
    int page = 1,
    int limit = 10,
    String? pageToken,
  }) async {
    calls.add((type, lat, lng));
    return PlaceListResult([], null);
  }
}

void main() {
  late _Location location;
  late _Places places;
  late ExploreListController controller;

  setUp(() {
    location = _Location();
    places = _Places();
    Get.put<LocationService>(location);
    Get.put<PlaceRepository>(places);
    controller = Get.put(ExploreListController());
  });

  tearDown(Get.reset);

  test('every load sends the position of that moment', () async {
    controller.category.value = 'Restaurants';
    await controller.loadPlaces();
    location.result = const LocationResult.at(22.35, 91.78);
    await controller.loadPlaces();

    expect(places.calls, [
      ('restaurant', 23.78, 90.4),
      ('restaurant', 22.35, 91.78),
    ]);
  });

  test('without permission nothing is requested from the server', () async {
    location.result = const LocationResult.failed(LocationIssue.denied);

    await controller.loadPlaces();

    expect(places.calls, isEmpty);
    expect(controller.locationIssue.value, LocationIssue.denied);
    expect(controller.isLoading.value, isFalse);
  });
}
