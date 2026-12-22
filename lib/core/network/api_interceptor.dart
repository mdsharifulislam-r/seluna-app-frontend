import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';

class ApiInterceptor extends Interceptor {
  ApiInterceptor(
    this._tokenManager, {
    void Function()? onIdentityNotVerified,
  }) : _onIdentityNotVerified = onIdentityNotVerified;

  final TokenManager _tokenManager;
  final void Function()? _onIdentityNotVerified;

  /// TESTING ONLY. Shows a "Skip" button on the Verify identity screen, in
  /// release builds too. The backend still answers 403 for unverified accounts.
  /// Turn it off for a store build with --dart-define=VERIFY_SKIP=false
  static const bool skipEnabled =
      bool.fromEnvironment('VERIFY_SKIP', defaultValue: true);

  /// Set by that button for the rest of the app session.
  static bool bypassIdentityGate = false;

  void _handleIdentityNotVerified() {
    if (skipEnabled && bypassIdentityGate) return;
    if (_onIdentityNotVerified != null) {
      _onIdentityNotVerified();
      return;
    }
    if (Get.currentRoute != AppRoutes.verifyIdentity) {
      Get.offAllNamed<dynamic>(AppRoutes.verifyIdentity);
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Check if rawAuth was passed in extra (e.g. for /auth/reset-password)
    if (options.extra.containsKey('rawAuth')) {
      final rawToken = options.extra['rawAuth'];
      if (rawToken != null && rawToken.toString().isNotEmpty) {
        options.headers[ApiConstants.authorization] = rawToken.toString();
      }
    } else {
      final token = await _tokenManager.accessToken;
      if (token != null && token.isNotEmpty && token != 'null' && token != 'undefined') {
        options.headers[ApiConstants.authorization] =
            '${ApiConstants.bearer} $token';
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final b = response.data;
    // Check for unverified account quirk (statusCode 400 with success: true or suggestRoute)
    if (b is Map) {
      final isSuccess = b['success'] == true;
      final suggestRoute = b['suggestRoute'];
      final code = b['code'];
      if (!isSuccess || suggestRoute != null || code == 'ACCOUNT_NOT_VERIFIED') {
        if (code == 'IDENTITY_NOT_VERIFIED') {
          _handleIdentityNotVerified();
        }
        final apiException = ApiException.fromResponse(response.statusCode ?? 400, b);
        handler.reject(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            error: apiException,
            type: DioExceptionType.badResponse,
          ),
        );
        return;
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final b = err.response?.data;

    // 1. Session expiration handling: clear stored tokens on any authenticated 401
    if (status == 401) {
      final path = err.requestOptions.path;
      if (!path.contains('/auth/login') &&
          !path.contains('/auth/verify-email')) {
        await _tokenManager.clear();
        // Session is gone: leave protected screens (once, not per request).
        final current = Get.currentRoute;
        final onAuthFlow = current == '/' ||
            current.startsWith('/auth') ||
            current == AppRoutes.onboarding;
        if (!onAuthFlow) {
          Get.offAllNamed(AppRoutes.authWelcome);
        }
      }
    }

    // 2. Identity verification gate: HTTP 403 with code == 'IDENTITY_NOT_VERIFIED'
    //    Navigate once centrally without logging out or showing a generic toast.
    if (status == 403 && b is Map && b['code'] == 'IDENTITY_NOT_VERIFIED') {
      _handleIdentityNotVerified();
      final apiException = ApiException.fromResponse(403, b);
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          error: apiException,
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }

    // 3. Unverified account handling: HTTP 403 (or legacy 400) with code == 'ACCOUNT_NOT_VERIFIED' or suggestRoute
    if (b is Map && (b['code'] == 'ACCOUNT_NOT_VERIFIED' || b['suggestRoute'] != null)) {
      final apiException = ApiException.fromResponse(status ?? 403, b);
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          error: apiException,
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }

    // 3. Structured backend error envelope handling (400, 403, 404, 409, 429, 500)
    if (b is Map && (b.containsKey('errorMessages') || b.containsKey('message') || b.containsKey('code'))) {
      final apiException = ApiException.fromResponse(status ?? 500, b);
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          error: apiException,
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }

    handler.next(err);
  }
}
