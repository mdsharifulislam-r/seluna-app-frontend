import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';

void main() {
  group('UserModels Tests', () {
    test('NotificationSettings fromJson and toJson', () {
      final json = {
        'all_notifications': true,
        'matches': false,
        'messages': true,
        'events': true,
        'offer_and_updates': false,
      };

      final settings = NotificationSettings.fromJson(json);
      expect(settings.all, isTrue);
      expect(settings.matches, isFalse);
      expect(settings.messages, isTrue);
      expect(settings.events, isTrue);
      expect(settings.offerAndUpdates, isFalse);

      final out = settings.toJson();
      expect(out['all_notifications'], isTrue);
      expect(out['matches'], isFalse);
      expect(out['messages'], isTrue);
      expect(out['events'], isTrue);
      expect(out['offer_and_updates'], isFalse);
    });

    test('UserProfile parses snake_case keys correctly', () {
      final json = {
        '_id': 'user_001',
        'email': 'user@example.com',
        'role': 'USER',
        'image': '/image/avatar.png',
        'location_visibility': 'Show approximate location only',
        'name': 'Sarah Connor',
        'bio': 'Travel enthusiast',
        'city': 'Paris',
        'country': 'France',
        'contact': '+123456789',
        'age': 28,
        'date_of_birth': '1996-05-12T00:00:00.000Z',
        'gallery': ['/image/g1.jpg', '/image/g2.jpg'],
        'interests': ['Photography', 'Hiking'],
        'languages': ['English', 'French'],
        'travel_styles': ['Adventure', 'Backpacking'],
        'verified': true,
        'is_onboarding_completed': true,
        'show_my_age': true,
        'show_up_coming_trips': false,
        'allow_match_suggestions': true,
        'allow_all_events_invitations': true,
        'notifications_settings': {
          'all_notifications': true,
          'matches': true,
          'messages': true,
          'events': true,
          'offer_and_updates': true,
        },
      };

      final profile = UserProfile.fromJson(json);
      expect(profile.id, equals('user_001'));
      expect(profile.email, equals('user@example.com'));
      expect(profile.name, equals('Sarah Connor'));
      expect(profile.city, equals('Paris'));
      expect(profile.country, equals('France'));
      expect(profile.age, equals(28));
      expect(profile.showUpcomingTrips, isFalse);
      expect(profile.gallery.length, equals(2));
      expect(profile.interests, contains('Hiking'));
      expect(profile.languages, contains('French'));

      final privacy = profile.privacyPayload();
      expect(privacy['location_visibility'], equals('Show approximate location only'));
      expect(privacy['show_up_coming_trips'], isFalse);
      expect(privacy['notifications_settings'], isNotNull);
    });

    test('MatchCard and ConnectionRequest parsing', () {
      final cardJson = {
        '_id': 'match_123',
        'name': 'Alex',
        'image': 'https://example.com/alex.jpg',
        'bio': 'Explorer',
        'city': 'Rome',
        'country': 'Italy',
        'age': 25,
        'interests': ['Food', 'Art'],
        'languages': ['Italian', 'English'],
      };

      final card = MatchCard.fromJson(cardJson);
      expect(card.id, equals('match_123'));
      expect(card.name, equals('Alex'));
      expect(card.age, equals(25));
      expect(card.interests, contains('Art'));

      final reqJson = {
        '_id': 'req_456',
        'user': {
          '_id': 'u_789',
          'name': 'Maria',
          'email': 'maria@test.com',
          'city': 'Madrid',
          'country': 'Spain',
          'age': 27,
        },
      };

      final req = ConnectionRequest.fromJson(reqJson);
      expect(req.id, equals('req_456'));
      expect(req.from.name, equals('Maria'));
      expect(req.city, equals('Madrid'));
      expect(req.age, equals(27));
    });
  });
}
