import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';

void main() {
  group('ApiConstants & resolveMediaUrl Tests', () {
    test('returns null for null or empty string', () {
      expect(ApiConstants.resolveMediaUrl(null), isNull);
      expect(ApiConstants.resolveMediaUrl(''), isNull);
      expect(ApiConstants.resolveMediaUrl('   '), isNull);
    });

    test('returns original URL if already absolute http/https', () {
      const url = 'https://images.unsplash.com/photo-1234';
      expect(ApiConstants.resolveMediaUrl(url), equals(url));

      const httpUrl = 'http://example.com/pic.png';
      expect(ApiConstants.resolveMediaUrl(httpUrl), equals(httpUrl));
    });

    test('prefixes relative upload path with host files base url', () {
      const relative = '/image/avatar-123.jpg';
      final resolved = ApiConstants.resolveMediaUrl(relative);

      expect(resolved, isNotNull);
      expect(resolved, startsWith('${ApiConstants.defaultHost}/files'));
      expect(resolved, endsWith('/image/avatar-123.jpg'));
    });

    test('resolves Google place photo references through place photo proxy', () {
      const photoRef = 'places/ChIJN1t_tDeuEmsRUsoyG83frY4/photos/AXCi28...';
      final resolved = ApiConstants.resolveMediaUrl(photoRef);

      expect(resolved, isNotNull);
      expect(resolved, contains('/place/photo?name='));
    });
  });
}
