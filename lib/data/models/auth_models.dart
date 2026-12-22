import 'package:travel_seluna_app/data/models/user_models.dart';

class AuthTokenResponse {
  final String accessToken;
  final String? refreshToken;
  final String role;
  final UserMini? user;

  AuthTokenResponse({
    required this.accessToken,
    this.refreshToken,
    required this.role,
    this.user,
  });

  factory AuthTokenResponse.fromJson(Map<String, dynamic> j) => AuthTokenResponse(
        accessToken: j['accessToken'] as String? ?? '',
        refreshToken: j['refreshToken'] as String?,
        role: j['role'] as String? ?? 'USER',
        user: j['user'] is Map<String, dynamic>
            ? UserMini.fromJson(j['user'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        if (refreshToken != null) 'refreshToken': refreshToken,
        'role': role,
        if (user != null) 'user': user!.toJson(),
      };
}

class VerifyEmailData {
  final String id;
  final String email;
  final String? accessToken;
  final String? refreshToken;
  final bool? isOnboardingCompleted;

  VerifyEmailData({
    required this.id,
    required this.email,
    this.accessToken,
    this.refreshToken,
    this.isOnboardingCompleted,
  });

  factory VerifyEmailData.fromJson(Map<String, dynamic> j) => VerifyEmailData(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        email: j['email'] as String? ?? '',
        accessToken: j['accessToken'] as String?,
        refreshToken: j['refreshToken'] as String?,
        isOnboardingCompleted: j['is_onboarding_completed'] as bool?,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'email': email,
        if (accessToken != null) 'accessToken': accessToken,
        if (isOnboardingCompleted != null)
          'is_onboarding_completed': isOnboardingCompleted,
      };
}
