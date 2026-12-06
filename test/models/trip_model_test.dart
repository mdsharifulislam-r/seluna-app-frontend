import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/data/models/trip_model.dart';

void main() {
  group('TripModel Tests', () {
    test('Trip parses backend response', () {
      final json = {
        '_id': 'trip_001',
        'name': 'Nordic Winter Explorer',
        'city': 'Oslo',
        'country': 'Norway',
        'description': 'Exploring fjords and northern lights',
        'start_date': '2026-12-01T00:00:00.000Z',
        'end_date': '2026-12-10T00:00:00.000Z',
        'cover_image': '/image/oslo.jpg',
        'travel_type': ['Adventure', 'Wellness'],
        'looking_for': ['Sightseeing', 'Photography'],
        'is_public': true,
        'status': 'active',
        'user': {
          '_id': 'u_100',
          'name': 'Astrid',
          'image': 'https://example.com/astrid.jpg',
        },
      };

      final trip = Trip.fromJson(json);
      expect(trip.id, equals('trip_001'));
      expect(trip.name, equals('Nordic Winter Explorer'));
      expect(trip.city, equals('Oslo'));
      expect(trip.country, equals('Norway'));
      expect(trip.travelType, contains('Adventure'));
      expect(trip.lookingFor, contains('Photography'));
      expect(trip.isPublic, isTrue);
      expect(trip.status, equals('active'));
      expect(trip.user?.name, equals('Astrid'));
    });

    test('tripFields serializes multipart lists and booleans correctly', () {
      final fields = tripFields(
        name: 'Summer in Tokyo',
        city: 'Tokyo',
        country: 'Japan',
        description: 'Cherry blossoms and ramen tours',
        startDate: '2027-04-01',
        endDate: '2027-04-14',
        travelType: ['Cultural', 'City Break'],
        lookingFor: ['Foodies', 'Walking'],
        isPublic: false,
      );

      final map = Map.fromEntries(fields);
      expect(map['name'], equals('Summer in Tokyo'));
      expect(map['city'], equals('Tokyo'));
      expect(map['country'], equals('Japan'));
      expect(map['start_date'], equals('2027-04-01'));
      expect(map['is_public'], equals('false'));

      final travelTypeEntries = fields.where((e) => e.key == 'travel_type[]').toList();
      expect(travelTypeEntries.length, equals(2));
      expect(travelTypeEntries.first.value, equals('Cultural'));
      expect(travelTypeEntries.last.value, equals('City Break'));

      final lookingForEntries = fields.where((e) => e.key == 'looking_for[]').toList();
      expect(lookingForEntries.length, equals(2));
    });
  });
}
