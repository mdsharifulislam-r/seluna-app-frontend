import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/models/trip_model.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class TripRepository extends BaseRepository {
  /// Fetch user's own trips: GET /trip
  Future<List<Trip>> getMyTrips({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.myTrips,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => Trip.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }

  /// Discover community trips: GET /trip/discover
  Future<List<Trip>> getDiscoverTrips({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.discoverTrips,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => Trip.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }

  /// Trip details by ID: GET /trip/:id
  Future<Trip> getTripDetails(String id) async {
    final response = await apiClient.get(ApiEndpoint.tripDetails(id));
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return Trip.fromJson(data);
    }
    throw Exception('Failed to parse trip details');
  }

  /// Create trip: POST /trip (multipart, image required by model)
  Future<Trip> createTrip({
    required String name,
    required String description,
    required String city,
    required String country,
    required String startDate, // YYYY-MM-DD
    required String endDate, // YYYY-MM-DD
    required List<String> travelType,
    required List<String> lookingFor,
    required bool isPublic,
    required File coverImage,
  }) async {
    final formData = FormData();

    formData.fields.addAll(
      tripFields(
        name: name,
        description: description,
        city: city,
        country: country,
        startDate: startDate,
        endDate: endDate,
        travelType: travelType,
        lookingFor: lookingFor,
        isPublic: isPublic,
      ),
    );

    final fileName = coverImage.path.split('/').last.split('\\').last;
    formData.files.add(
      MapEntry(
        'image',
        await MultipartFile.fromFile(coverImage.path, filename: fileName),
      ),
    );

    final response = await apiClient.multipartUpload(
      ApiEndpoint.createTrip,
      formData: formData,
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return Trip.fromJson(data);
    }
    throw Exception('Failed to create trip');
  }

  /// Update trip: PUT /trip/:id
  Future<Trip?> updateTrip(
    String id, {
    String? name,
    String? description,
    String? city,
    String? country,
    String? startDate,
    String? endDate,
    List<String>? travelType,
    List<String>? lookingFor,
    bool? isPublic,
    File? coverImage,
  }) async {
    final formData = FormData();

    if (name != null) formData.fields.add(MapEntry('name', name));
    if (description != null) {
      formData.fields.add(MapEntry('description', description));
    }
    if (city != null) formData.fields.add(MapEntry('city', city));
    if (country != null) formData.fields.add(MapEntry('country', country));
    if (startDate != null) formData.fields.add(MapEntry('start_date', startDate));
    if (endDate != null) formData.fields.add(MapEntry('end_date', endDate));
    if (isPublic != null) formData.fields.add(MapEntry('is_public', '$isPublic'));

    if (travelType != null) {
      for (final style in travelType) {
        formData.fields.add(MapEntry('travel_type[]', style));
      }
    }
    if (lookingFor != null) {
      for (final item in lookingFor) {
        formData.fields.add(MapEntry('looking_for[]', item));
      }
    }

    if (coverImage != null) {
      final fileName = coverImage.path.split('/').last.split('\\').last;
      formData.files.add(
        MapEntry(
          'image',
          await MultipartFile.fromFile(coverImage.path, filename: fileName),
        ),
      );
    }

    final response = await apiClient.patch(
      ApiEndpoint.updateTrip(id),
      data: formData,
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return Trip.fromJson(data);
    }
    return null;
  }

  /// Delete trip: DELETE /trip/:id
  Future<void> deleteTrip(String id) async {
    await apiClient.delete(ApiEndpoint.deleteTrip(id));
  }

  /// Recommended destinations (home feed): GET /user/recommended-places
  Future<List<Map<String, dynamic>>> getRecommendedPlaces({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.recommendedPlaces,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [];
  }

  /// Trending destinations (home feed): GET /user/trending-destinations
  Future<List<Map<String, dynamic>>> getTrendingDestinations({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.trendingDestinations,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [];
  }

  /// Recent travelers (home / suggestions): GET /user/recent-travelers
  Future<List<Map<String, dynamic>>> getRecentTravelers({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.recentTravelers,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [];
  }
}
