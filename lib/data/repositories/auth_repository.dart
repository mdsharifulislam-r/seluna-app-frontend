import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/models/auth_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class AuthRepository extends BaseRepository {
  /// Register a new user: POST /user
  Future<String> register({
    required String email,
    required String password,
    String? name,
  }) async {
    final response = await apiClient.post(
      ApiEndpoint.register,
      data: {
        'email': email.trim().toLowerCase(),
        'password': password,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        'location': {
          'type': 'Point',
          'coordinates': [0.0, 0.0],
        },
      },
    );
    final data = response.data;
    if (data is Map && data['data'] is Map) {
      return (data['data']['email'] ?? email) as String;
    }
    return email;
  }

  /// Verify 4-digit numeric OTP for signup or password-reset: POST /auth/verify-email
  Future<dynamic> verifyOtp({
    required String email,
    required int code,
  }) async {
    final response = await apiClient.post(
      ApiEndpoint.verifyEmail,
      data: {
        'email': email.trim().toLowerCase(),
        'oneTimeCode': code,
      },
    );
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;

    // Password reset branch returns a raw token string
    if (data is String) {
      return data;
    }
    // Signup branch returns VerifyEmailData object
    if (data is Map<String, dynamic>) {
      return VerifyEmailData.fromJson(data);
    }
    return data;
  }

  /// Complete onboarding profile wizard: POST /user/complete-onboarding/:id
  Future<AuthTokenResponse> completeOnboarding({
    required String userId,
    required String name,
    required List<String> interests,
    List<String> travelStyles = const [],
    required List<File> gallery,
  }) async {
    final formData = FormData();

    formData.fields.add(MapEntry('name', name.trim()));
    for (final interest in interests) {
      formData.fields.add(MapEntry('interests[]', interest));
    }
    for (final style in travelStyles) {
      formData.fields.add(MapEntry('travel_styles[]', style));
    }

    for (final file in gallery) {
      final fileName = file.path.split('/').last.split('\\').last;
      formData.files.add(
        MapEntry(
          'gallery',
          await MultipartFile.fromFile(file.path, filename: fileName),
        ),
      );
    }

    final response = await apiClient.multipartUpload(
      ApiEndpoint.completeOnboarding(userId),
      formData: formData,
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return AuthTokenResponse.fromJson(data);
    }
    return AuthTokenResponse(accessToken: '', role: 'USER');
  }

  /// Log in with email & password: POST /auth/login
  Future<AuthTokenResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      ApiEndpoint.login,
      data: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return AuthTokenResponse.fromJson(data);
    }
    return AuthTokenResponse(accessToken: '', role: 'USER');
  }

  /// Request forgot password 4-digit OTP: POST /auth/forget-password
  Future<void> forgotPassword(String email) async {
    await apiClient.post(
      ApiEndpoint.forgetPassword,
      data: {'email': email.trim().toLowerCase()},
    );
  }

  /// Request a new OTP: POST /auth/resend-otp
  Future<Map<String, dynamic>> resendOtp(String email) async {
    final response = await apiClient.post(
      ApiEndpoint.resendOtp,
      data: {'email': email.trim().toLowerCase()},
    );
    final resBody = response.data;
    if (resBody is Map && resBody['data'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(resBody['data'] as Map);
    }
    return {'email': email};
  }

  /// Reset password with verification token: POST /auth/reset-password
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await apiClient.post(
      ApiEndpoint.resetPassword,
      data: {
        'resetToken': resetToken,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $resetToken'},
        extra: {'rawAuth': 'Bearer $resetToken'},
      ),
    );
  }

  /// Change current password for logged-in user: POST /auth/change-password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await apiClient.post(
      ApiEndpoint.changePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
  }

  /// Fetch legal documents (Terms, Privacy, Guidelines): GET /disclaimer?type=...
  Future<String> getLegal(String type) async {
    final response = await apiClient.get(
      ApiEndpoint.disclaimer,
      queryParameters: {'type': type},
    );
    final resBody = response.data;
    if (resBody is Map && resBody['data'] is String) {
      return resBody['data'] as String;
    }
    return '';
  }
}
