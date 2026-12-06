import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class MatchRepository extends BaseRepository {
  /// Fetch cards for match swipe deck: GET /user/match-users
  Future<List<MatchCard>> getMatchDeck({
    int? minAge,
    int? maxAge,
    List<String>? interests,
    List<String>? languages,
    String? startDate,
    String? endDate,
    String? travelingAddress,
    String? livingAddress,
  }) async {
    final query = <String, dynamic>{};
    if (minAge != null) query['minAge'] = minAge;
    if (maxAge != null) query['maxAge'] = maxAge;
    if (startDate != null) query['startDate'] = startDate;
    if (endDate != null) query['endDate'] = endDate;
    if (travelingAddress != null && travelingAddress.trim().isNotEmpty) {
      query['traveling_address'] = travelingAddress.trim();
    }
    if (livingAddress != null && livingAddress.trim().isNotEmpty) {
      query['living_address'] = livingAddress.trim();
    }
    if (interests != null && interests.isNotEmpty) {
      query['interests'] = interests;
    }
    if (languages != null && languages.isNotEmpty) {
      query['languages'] = languages;
    }

    final response = await apiClient.get(
      ApiEndpoint.matchUsers,
      queryParameters: query,
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => MatchCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }

  /// Perform swipe action (Connect or Pass): POST /user/match-action/:userId
  Future<MatchActionResult> matchAction(
    String userId, {
    required bool connect,
  }) async {
    final response = await apiClient.post(
      ApiEndpoint.matchAction(userId),
      data: {'type': connect ? 'Connect' : 'Pass'},
    );
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return MatchActionResult.fromJson(data);
    }
    return MatchActionResult(isMatch: false);
  }

  /// Alias for matchAction
  Future<MatchActionResult> act(String userId, {required bool connect}) =>
      matchAction(userId, connect: connect);

  /// Get pending connection requests: GET /user/connection-requests
  Future<List<ConnectionRequest>> getConnectionRequests({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await apiClient.get(
      ApiEndpoint.connectionRequests,
      queryParameters: {'page': page, 'limit': limit},
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => ConnectionRequest.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }

  /// Respond to connection request (accept or reject): PATCH /user/connection-requests/:id
  Future<void> respondConnectionRequest(
    String requestId, {
    required bool accept,
  }) async {
    await apiClient.patch(
      ApiEndpoint.respondConnectionRequest(requestId),
      data: {'status': accept ? 'accepted' : 'rejected'},
    );
  }
}
