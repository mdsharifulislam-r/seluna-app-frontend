import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';

void main() {
  group('ApiEnvelope & ApiResponse Tests', () {
    test('ApiResponse parses successful response without pagination', () {
      final json = {
        'success': true,
        'message': 'Operation successful',
        'data': {'id': '123', 'name': 'John Doe'},
      };

      final response = ApiResponse<Map<String, dynamic>>.fromJson(
        json,
        (data) => data as Map<String, dynamic>,
      );

      expect(response.success, isTrue);
      expect(response.message, equals('Operation successful'));
      expect(response.data?['name'], equals('John Doe'));
      expect(response.pagination, isNull);
    });

    test('ApiResponse parses pagination correctly', () {
      final json = {
        'success': true,
        'message': 'List fetched',
        'pagination': {
          'total': 50,
          'page': 2,
          'limit': 10,
          'totalPage': 5,
        },
        'data': [1, 2, 3],
      };

      final response = ApiResponse<List<dynamic>>.fromJson(
        json,
        (data) => data as List<dynamic>,
      );

      expect(response.success, isTrue);
      expect(response.pagination, isNotNull);
      expect(response.pagination?.total, equals(50));
      expect(response.pagination?.page, equals(2));
      expect(response.pagination?.limit, equals(10));
      expect(response.pagination?.totalPage, equals(5));
      expect(response.data?.length, equals(3));
    });

    test('ApiException recognizes unverified account quirk', () {
      final ex = ApiException(
        message: 'Please verify your email',
        statusCode: 400,
        suggestRoute: '/api/v1/auth/verify-email',
      );

      expect(ex.isUnverifiedAccount, isTrue);
      expect(ex.isUnauthorized, isFalse);
    });

    test('ApiException recognizes unauthorized status code 401', () {
      final ex = ApiException(
        message: 'Unauthorized',
        statusCode: 401,
      );

      expect(ex.isUnauthorized, isTrue);
      expect(ex.isUnverifiedAccount, isFalse);
    });

    test('ApiFieldError stores path and message', () {
      final fieldError = ApiFieldError.fromJson({
        'path': 'email',
        'message': 'Invalid email address',
      });

      expect(fieldError.path, equals('email'));
      expect(fieldError.message, equals('Invalid email address'));
    });
  });
}
