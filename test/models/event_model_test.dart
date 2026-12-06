import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';

void main() {
  group('EventModel Tests', () {
    test('EventModel fromBackendJson maps snake_case properties', () {
      final json = {
        '_id': 'event_999',
        'title': 'Sunset Rooftop Mixer',
        'about': 'Casual networking with drinks and views',
        'city': 'Barcelona',
        'country': 'Spain',
        'start_date': '2026-09-15T00:00:00.000Z',
        'startTime': '18:00',
        'endTime': '21:00',
        'meeting_point': 'Hotel Rooftop Lounge',
        'cover_image': '/image/rooftop.png',
        'category': 'NETWORKING',
        'min_age': 21,
        'max_age': 'any',
        'max_joiners': 30,
        'total_joined': 12,
        'languages': ['English', 'Spanish'],
        'is_paid': false,
        'open_to_join': true,
        'status': 'active',
        'is_bookmarked': true,
        'is_joined': true,
        'author': {
          '_id': 'host_101',
          'name': 'Elena',
          'image': 'https://example.com/elena.jpg',
        },
        'attendees': [
          {
            '_id': 'att_1',
            'name': 'Marco',
            'image': 'https://example.com/marco.jpg',
          }
        ],
      };

      final event = EventModel.fromBackendJson(json, currentUserId: 'user_xyz');
      expect(event.id, equals('event_999'));
      expect(event.title, equals('Sunset Rooftop Mixer'));
      expect(event.description, equals('Casual networking with drinks and views'));
      expect(event.city, equals('Barcelona'));
      expect(event.country, equals('Spain'));
      expect(event.startTime, equals('18:00'));
      expect(event.endTime, equals('21:00'));
      expect(event.minAge, equals(21));
      expect(event.maxAge, equals('any'));
      expect(event.maxAttendees, equals(30));
      expect(event.attendeeCount, equals(12));
      expect(event.category, equals('NETWORKING'));
      expect(event.isPaid, isFalse);
      expect(event.openToJoin, isTrue);
      expect(event.isBookmarked, isTrue);
      expect(event.isJoined, isTrue);
      expect(event.isMyEvent, isFalse);
      expect(event.hostName, equals('Elena'));
      expect(event.attendees.length, equals(1));
    });

    test('EventModel fromBackendJson recognizes current user as author', () {
      final json = {
        '_id': 'event_mine',
        'title': 'My Solo Hike',
        'author': 'user_me',
        'start_date': '2026-08-01',
      };

      final event = EventModel.fromBackendJson(json, currentUserId: 'user_me');
      expect(event.isMyEvent, isTrue);
    });
  });
}
