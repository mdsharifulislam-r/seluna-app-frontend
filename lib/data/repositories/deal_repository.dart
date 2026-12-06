import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class DealRepository extends BaseRepository {
  /// GET /deal -> data: [{ _id, title, description, ref_url, image, address,
  /// discount_percent?, coupon_code?, ... }]
  Future<List<Map<String, dynamic>>> getDeals({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.deals,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    final list = body is Map ? body['data'] : null;
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
