import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/models/verification_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class VerificationRepository extends BaseRepository {
  /// Fetch current identity verification status: GET /verification/status
  Future<VerificationStatusModel> getStatus() async {
    final response = await apiClient.get(ApiEndpoint.verificationStatus);
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return VerificationStatusModel.fromJson(data);
    }
    if (data is Map) {
      return VerificationStatusModel.fromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Failed to parse verification status');
  }

  /// Create a Veriff verification session: POST /verification/session
  Future<VerificationSessionModel> createSession({String? returnUrl}) async {
    final response = await apiClient.post(
      ApiEndpoint.verificationSession,
      data: returnUrl != null && returnUrl.isNotEmpty
          ? {'returnUrl': returnUrl}
          : null,
    );
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return VerificationSessionModel.fromJson(data);
    }
    if (data is Map) {
      return VerificationSessionModel.fromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Failed to parse verification session');
  }

  /// Request manual review: POST /verification/manual-review
  Future<VerificationStatusModel> requestManualReview() async {
    final response = await apiClient.post(ApiEndpoint.verificationManualReview);
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return VerificationStatusModel.fromJson(data);
    }
    if (data is Map) {
      return VerificationStatusModel.fromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Failed to parse manual review response');
  }
}
