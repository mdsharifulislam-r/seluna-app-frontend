import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/core/network/api_interceptor.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/services/storage/secure_storage_service.dart';

class _FakeSecureStorage extends SecureStorageService {
  final Map<String, String> _store = {'access_token': 'valid-jwt-token'};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async => _store[key] = value;

  @override
  Future<void> delete(String key) async => _store.remove(key);
}

class _FakeErrorHandler extends ErrorInterceptorHandler {
  DioException? rejected;

  @override
  void reject(DioException error, [bool callFollowingErrorInterceptor = false]) {
    rejected = error;
  }

  @override
  void next(DioException error) {}
}

void main() {
  group('ApiInterceptor 403 IDENTITY_NOT_VERIFIED', () {
    test('triggers redirect callback, keeps token, and rejects with ApiException', () async {
      final storage = _FakeSecureStorage();
      final tokenManager = TokenManager(storage);
      await tokenManager.saveTokens(accessToken: 'valid-jwt-token');

      var redirectCount = 0;
      final interceptor = ApiInterceptor(
        tokenManager,
        onIdentityNotVerified: () => redirectCount++,
      );

      final requestOptions = RequestOptions(path: '/trip/discover');
      final response = Response(
        requestOptions: requestOptions,
        statusCode: 403,
        data: {
          'success': false,
          'code': 'IDENTITY_NOT_VERIFIED',
          'message': 'Please verify your identity to use Seluna.',
          'suggestRoute': '/api/v1/verification/session',
          'verification_status': 'none',
        },
      );
      final dioError = DioException(
        requestOptions: requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );

      final handler = _FakeErrorHandler();
      interceptor.onError(dioError, handler);

      expect(redirectCount, 1);
      expect(await tokenManager.accessToken, 'valid-jwt-token');
      expect(TokenManager.hasSession, isTrue);
      expect(handler.rejected, isNotNull);
      final err = handler.rejected!.error;
      expect(err, isA<ApiException>());
      final apiErr = err! as ApiException;
      expect(apiErr.statusCode, 403);
      expect(apiErr.isIdentityNotVerified, isTrue);
      expect(apiErr.isUnverifiedAccount, isFalse);
    });

    test('does not trigger identity redirect for ACCOUNT_NOT_VERIFIED', () {
      final storage = _FakeSecureStorage();
      final tokenManager = TokenManager(storage);

      var redirectCount = 0;
      final interceptor = ApiInterceptor(
        tokenManager,
        onIdentityNotVerified: () => redirectCount++,
      );

      final requestOptions = RequestOptions(path: '/auth/login');
      final response = Response(
        requestOptions: requestOptions,
        statusCode: 403,
        data: {
          'success': false,
          'code': 'ACCOUNT_NOT_VERIFIED',
          'message': 'Verify your email first.',
          'suggestRoute': '/api/v1/auth/verify-email',
        },
      );
      final dioError = DioException(
        requestOptions: requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );

      final handler = _FakeErrorHandler();
      interceptor.onError(dioError, handler);

      expect(redirectCount, 0);
      final apiErr = handler.rejected!.error! as ApiException;
      expect(apiErr.isIdentityNotVerified, isFalse);
      expect(apiErr.isUnverifiedAccount, isTrue);
    });
  });
}
