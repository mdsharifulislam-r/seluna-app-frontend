import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/models/place_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class PlaceRepository extends BaseRepository {
  /// Fetch place filter metadata: GET /place/filters
  Future<PlaceFilters?> getFilters() async {
    try {
      final response = await apiClient.get(ApiEndpoint.placeFilters);
      final resBody = response.data;
      final data = resBody is Map ? resBody['data'] : null;
      if (data is Map<String, dynamic>) {
        return PlaceFilters.fromJson(data);
      }
    } catch (_) {}
    return null;
  }

  /// Query Google places proxy: GET /place
  Future<PlaceListResult> getPlaces({
    required String type, // cafe | restaurant | hotel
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
    final query = <String, dynamic>{
      'type': type,
      'page': page,
      'limit': limit,
    };

    if (lat != null) query['lat'] = lat;
    if (lng != null) query['lng'] = lng;
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (radius != null) query['radius'] = radius;
    if (amenities != null && amenities.isNotEmpty) {
      query['amenities'] = amenities.join(',');
    }
    if (price != null && price.isNotEmpty && price.toLowerCase() != 'any') {
      query['price'] = price;
    }
    if (rating != null) query['rating'] = rating;
    if (sort != null && sort.isNotEmpty) query['sort'] = sort;
    if (pageToken != null && pageToken.isNotEmpty) {
      query['pageToken'] = pageToken;
    }

    final response = await apiClient.get(
      ApiEndpoint.places,
      queryParameters: query,
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return PlaceListResult.fromJson(data);
    }
    return PlaceListResult([], null);
  }

  /// Get place details: GET /place/:placeId
  Future<Map<String, dynamic>> getPlaceDetails(
    String placeId, {
    double? lat,
    double? lng,
  }) async {
    final query = <String, dynamic>{};
    if (lat != null) query['lat'] = lat;
    if (lng != null) query['lng'] = lng;

    final response = await apiClient.get(
      ApiEndpoint.placeDetails(placeId),
      queryParameters: query,
    );
    final resBody = response.data;
    if (resBody is Map && resBody['data'] is Map<String, dynamic>) {
      return resBody['data'] as Map<String, dynamic>;
    }
    return {};
  }

  /// Get deals / offers: GET /deal
  Future<List<Map<String, dynamic>>> getDeals({
    int page = 1,
    int limit = 10,
    String? searchTerm,
  }) async {
    final query = <String, dynamic>{'page': page, 'limit': limit};
    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      query['searchTerm'] = searchTerm.trim();
    }

    final response = await apiClient.get(
      ApiEndpoint.deals,
      queryParameters: query,
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [];
  }
}
