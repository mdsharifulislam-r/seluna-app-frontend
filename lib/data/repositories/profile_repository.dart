import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/repositories/image_part.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class ProfileRepository extends BaseRepository {
  /// Fetch current authenticated user's profile: GET /user/profile
  Future<UserProfile> getProfile() async {
    final response = await apiClient.get(ApiEndpoint.profile);
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return UserProfile.fromJson(data);
    }
    throw Exception('Failed to parse user profile');
  }

  /// Update user profile, preferences, or privacy settings: PATCH /user/profile
  /// Uses multipart format with `data` JSON string to support both current backend and P-03.
  Future<UserProfile> updateProfile({
    Map<String, dynamic>? data,
    File? avatar,
    List<File>? gallery,
  }) async {
    final formData = FormData();

    if (data != null && data.isNotEmpty) {
      formData.fields.add(MapEntry('data', jsonEncode(data)));
    }

    if (avatar != null) {
      formData.files.add(MapEntry('image', await imagePart(avatar)));
    }

    if (gallery != null && gallery.isNotEmpty) {
      for (final file in gallery) {
        formData.files.add(MapEntry('gallery', await imagePart(file)));
      }
    }

    final response = await apiClient.patch(
      ApiEndpoint.profile,
      data: formData,
    );

    final resBody = response.data;
    final resData = resBody is Map ? resBody['data'] : null;
    if (resData is Map<String, dynamic>) {
      return UserProfile.fromJson(resData);
    }
    return getProfile();
  }

  /// Turns a shown photo URL back into the path the server stores,
  /// for example `/gallery/a.jpg`.
  static String galleryPath(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    return path.startsWith('/files/') ? path.substring('/files'.length) : path;
  }

  /// Whether the server can delete single photos and keep a list on upload.
  /// An empty delete changes nothing: it is rejected as invalid (400) when the
  /// route exists and as unknown (404) when it does not.
  Future<bool> supportsGalleryEditing() async {
    try {
      await apiClient.delete(ApiEndpoint.profileGallery, data: <String, dynamic>{});
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 400) return true;
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  /// DELETE /user/profile/gallery
  Future<UserProfile> deleteGalleryPhoto(String url) async {
    final response = await apiClient.delete(
      ApiEndpoint.profileGallery,
      data: {'image': galleryPath(url)},
    );
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return UserProfile.fromJson(data);
    }
    return getProfile();
  }

  /// Fetch public profile details of another user: GET /user/details/:id
  Future<Map<String, dynamic>> getUserDetails(String userId) async {
    final response = await apiClient.get(ApiEndpoint.userDetails(userId));
    final resBody = response.data;
    if (resBody is Map && resBody['data'] is Map<String, dynamic>) {
      return resBody['data'] as Map<String, dynamic>;
    }
    return {};
  }

  /// Update notification settings: PATCH /user/notification-settings
  Future<NotificationSettings> updateNotificationSettings(
    Map<String, dynamic> settings,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoint.notificationSettings,
      data: settings,
    );
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return NotificationSettings.fromJson(data);
    }
    return NotificationSettings();
  }

  /// Delete account: DELETE /user/profile
  Future<void> deleteAccount({String? password}) async {
    await apiClient.delete(
      ApiEndpoint.deleteAccount,
      data: password != null && password.trim().isNotEmpty
          ? {'password': password.trim()}
          : null,
    );
  }

  /// Get friends list: GET /user/friends
  Future<List<FriendItem>> getFriends({int page = 1, int limit = 10}) async {
    final response = await apiClient.get(
      ApiEndpoint.friends,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => FriendItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }

  /// Get blocked members list: GET /user/blocked-members
  Future<List<BlockedMemberItem>> getBlockedMembers({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await apiClient.get(
      ApiEndpoint.blockedMembers,
      queryParameters: {'page': page, 'limit': limit},
    );
    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map(
              (e) =>
                  BlockedMemberItem.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList() ??
        [];
  }

  /// Toggle block / unblock a user: POST /user/block/:id
  Future<bool> toggleBlockUser(String userId) async {
    final response = await apiClient.post(ApiEndpoint.toggleBlock(userId));
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map && data['is_blocked'] is bool) {
      return data['is_blocked'] as bool;
    }
    return true;
  }
}
