import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class EventRepository extends BaseRepository {
  /// Discover events (public feed): GET /event/discover
  Future<List<EventModel>> getDiscoverEvents({
    int page = 1,
    int limit = 10,
    String? category,
    String? searchTerm,
    String? currentUserId,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      query['searchTerm'] = searchTerm.trim();
    }
    if (category != null && category.trim().isNotEmpty && category.toUpperCase() != 'ALL') {
      query['category'] = category.trim().toUpperCase();
    }

    final response = await apiClient.get(
      ApiEndpoint.discoverEvents,
      queryParameters: query,
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => EventModel.fromBackendJson(
                  Map<String, dynamic>.from(e as Map),
                  currentUserId: currentUserId,
                ))
            .toList() ??
        [];
  }

  /// Going events (events user has joined): GET /event/going
  Future<List<EventModel>> getGoingEvents({
    int page = 1,
    int limit = 10,
    String? currentUserId,
  }) async {
    final response = await apiClient.get(
      ApiEndpoint.goingEvents,
      queryParameters: {'page': page, 'limit': limit},
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => EventModel.fromBackendJson(
                  Map<String, dynamic>.from(e as Map),
                  currentUserId: currentUserId,
                ))
            .toList() ??
        [];
  }

  /// My events (created by user): GET /event
  Future<List<EventModel>> getMyEvents({
    int page = 1,
    int limit = 10,
    String? currentUserId,
  }) async {
    final response = await apiClient.get(
      ApiEndpoint.myEvents,
      queryParameters: {'page': page, 'limit': limit},
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => EventModel.fromBackendJson(
                  Map<String, dynamic>.from(e as Map),
                  currentUserId: currentUserId,
                ))
            .toList() ??
        [];
  }

  /// Event details by ID: GET /event/:id
  Future<EventModel> getEventDetails(String id, {String? currentUserId}) async {
    final response = await apiClient.get(ApiEndpoint.eventDetails(id));
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return EventModel.fromBackendJson(data, currentUserId: currentUserId);
    }
    throw Exception('Failed to parse event details');
  }

  /// Create event: POST /event (multipart)
  Future<EventModel> createEvent({
    required String title,
    required String category,
    required String about,
    required String date, // YYYY-MM-DD
    required String startTime,
    required String endTime,
    required String city,
    required String country,
    required int maxJoiners,
    required List<String> languages,
    int minAge = 18,
    Object maxAge = 'any',
    bool isPaid = false,
    bool openToJoin = true,
    String? meetingPoint,
    File? coverImage,
  }) async {
    final formData = FormData();

    formData.fields.addAll([
      MapEntry('title', title),
      MapEntry('category', category.toUpperCase()),
      MapEntry('about', about),
      MapEntry('date', date),
      MapEntry('startTime', startTime),
      MapEntry('endTime', endTime),
      MapEntry('city', city),
      MapEntry('country', country),
      MapEntry('max_joiners', maxJoiners.toString()),
      MapEntry('min_age', minAge.toString()),
      MapEntry('max_age', maxAge.toString()),
      MapEntry('is_paid', '$isPaid'),
      MapEntry('open_to_join', '$openToJoin'),
      if (meetingPoint != null && meetingPoint.trim().isNotEmpty)
        MapEntry('meeting_point', meetingPoint.trim()),
    ]);

    for (final lang in languages) {
      formData.fields.add(MapEntry('languages[]', lang));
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

    final response = await apiClient.multipartUpload(
      ApiEndpoint.createEvent,
      formData: formData,
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return EventModel.fromBackendJson(data);
    }
    throw Exception('Failed to create event');
  }

  /// Update event: PATCH /event/:id
  Future<EventModel> updateEvent(
    String id, {
    String? title,
    String? category,
    String? about,
    String? date,
    String? startTime,
    String? endTime,
    String? city,
    String? country,
    int? maxJoiners,
    List<String>? languages,
    int? minAge,
    Object? maxAge,
    bool? isPaid,
    bool? openToJoin,
    String? meetingPoint,
    File? coverImage,
  }) async {
    final formData = FormData();

    if (title != null) formData.fields.add(MapEntry('title', title));
    if (category != null) formData.fields.add(MapEntry('category', category.toUpperCase()));
    if (about != null) formData.fields.add(MapEntry('about', about));
    if (date != null) formData.fields.add(MapEntry('date', date));
    if (startTime != null) formData.fields.add(MapEntry('startTime', startTime));
    if (endTime != null) formData.fields.add(MapEntry('endTime', endTime));
    if (city != null) formData.fields.add(MapEntry('city', city));
    if (country != null) formData.fields.add(MapEntry('country', country));
    if (maxJoiners != null) {
      formData.fields.add(MapEntry('max_joiners', maxJoiners.toString()));
    }
    if (minAge != null) {
      formData.fields.add(MapEntry('min_age', minAge.toString()));
    }
    if (maxAge != null) {
      formData.fields.add(MapEntry('max_age', maxAge.toString()));
    }
    if (isPaid != null) formData.fields.add(MapEntry('is_paid', '$isPaid'));
    if (openToJoin != null) formData.fields.add(MapEntry('open_to_join', '$openToJoin'));
    if (meetingPoint != null) formData.fields.add(MapEntry('meeting_point', meetingPoint));

    if (languages != null) {
      for (final lang in languages) {
        formData.fields.add(MapEntry('languages[]', lang));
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
      ApiEndpoint.updateEvent(id),
      data: formData,
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return EventModel.fromBackendJson(data);
    }
    return getEventDetails(id);
  }

  /// Delete event: DELETE /event/:id
  Future<void> deleteEvent(String id) async {
    await apiClient.delete(ApiEndpoint.deleteEvent(id));
  }

  /// Popular events (home feed): GET /user/popular-events
  /// Items: { _id, title, category, city, country, date, startTime,
  /// cover_image, total_joined, max_joiners, going_users: [{_id,name,image}] }
  Future<List<Map<String, dynamic>>> getPopularEvents({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.popularEvents,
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

  /// Join event: POST /event/join/:id
  Future<void> joinEvent(String id) async {
    await apiClient.post(ApiEndpoint.joinEvent(id));
  }

  /// Leave event: POST /event/leave/:id
  Future<void> leaveEvent(String id) async {
    await apiClient.post(ApiEndpoint.leaveEvent(id));
  }

  /// Get Attendees (Who's coming): GET /event/join-members/:id
  Future<List<UserMini>> getAttendees(String id, {int page = 1, int limit = 20}) async {
    final response = await apiClient.get(
      ApiEndpoint.eventAttendees(id),
      queryParameters: {'page': page, 'limit': limit},
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => UserMini.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }
}
