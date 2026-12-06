import 'dart:convert';
import 'dart:io';

const mockToken =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjY3NDFiNjVlNzE0NGUxMTIyMzM0NDU1NiIsInJvbGUiOiJVU0VSIiwiaWF0IjoxNzAwMDAwMDAwLCJleHAiOjE5MDAwMDAwMDB9.mockSignatureForDeviceTesting1234567890';

final mockUser = {
  '_id': '6741b65e7144e11223344556',
  'name': 'Live Tester',
  'email': 'device_tester_live@seluna.com',
  'role': 'USER',
  'status': 'active',
  'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500',
  'date_of_birth': '1998-05-14',
  'gender': 'Female',
  'living_address': 'London, UK',
  'traveling_address': 'Bali, Indonesia',
  'bio': 'Solo backpacker & digital nomad exploring scenic spots worldwide.',
  'interests': ['Solo Traveling', 'Photography', 'Hiking', 'Cafes', 'Road Trips'],
  'languages': ['English', 'Spanish'],
  'gallery': [
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
    'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=800'
  ],
  'emergency_contact': {'name': 'Jane Watson', 'phone': '+44 7700 900077'},
};

final mockPlaces = [
  {
    '_id': 'place_01',
    'title': 'Santorini Caldera View',
    'location': 'Santorini, Greece',
    'image': 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800',
    'rating': 4.9,
    'reviews_count': 128,
  },
  {
    '_id': 'place_02',
    'title': 'Kyoto Bamboo Grove',
    'location': 'Kyoto, Japan',
    'image': 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800',
    'rating': 4.8,
    'reviews_count': 95,
  },
  {
    '_id': 'place_03',
    'title': 'Banff Lake Louise',
    'location': 'Alberta, Canada',
    'image': 'https://images.unsplash.com/photo-1532274402911-5a369e4c4bb5?w=800',
    'rating': 4.95,
    'reviews_count': 210,
  },
];

final mockDestinations = [
  {
    '_id': 'dest_01',
    'title': 'Bali Sunset Beaches',
    'location': 'Bali, Indonesia',
    'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
    'rating': 4.85,
  },
  {
    '_id': 'dest_02',
    'title': 'Amalfi Coast Cliffs',
    'location': 'Amalfi, Italy',
    'image': 'https://images.unsplash.com/photo-1533105079780-92b9be482077?w=800',
    'rating': 4.9,
  },
];

final mockEvents = [
  {
    '_id': 'event_01',
    'title': 'Sunset Beach Yoga & Sound Bath',
    'location': 'Canggu Beach, Bali',
    'cover_image': 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800',
    'start_date': '2026-12-01',
    'end_date': '2026-12-01',
    'startTime': '17:00',
    'endTime': '19:00',
    'joined_members': 8,
    'max_joiners': 15,
    'is_joined': false,
    'description': 'Relaxing evening yoga on the beach followed by a sound healing bath.',
  },
  {
    '_id': 'event_02',
    'title': 'Old Town Walking & Food Tour',
    'location': 'Rome, Italy',
    'cover_image': 'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?w=800',
    'start_date': '2026-12-05',
    'end_date': '2026-12-05',
    'startTime': '10:00',
    'endTime': '13:00',
    'joined_members': 12,
    'max_joiners': 20,
    'is_joined': true,
    'description': 'Tasting authentic pasta, espresso, and gelato through historic alleyways.',
  },
];

final mockTravelers = [
  {
    '_id': 'user_02',
    'name': 'Elena Rostova',
    'image': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500',
    'living_address': 'Berlin, Germany',
    'traveling_address': 'Bali, Indonesia',
  },
  {
    '_id': 'user_03',
    'name': 'Chloe Dupont',
    'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=500',
    'living_address': 'Paris, France',
    'traveling_address': 'Tokyo, Japan',
  },
];

final mockMatches = [
  {
    '_id': 'match_01',
    'name': 'Sophia Martinez',
    'age': 25,
    'image': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800',
    'living_address': 'Barcelona, Spain',
    'traveling_address': 'Kyoto, Japan',
    'bio': 'Art enthusiast, foodie, and spontaneous traveler looking for roadtrip buddies.',
    'interests': ['Art & Museums', 'Photography', 'Vegetarian Food', 'Yoga'],
    'languages': ['Spanish', 'English'],
    'match_percentage': 94,
    'gallery': [
      'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800',
      'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
    ],
  },
  {
    '_id': 'match_02',
    'name': 'Maya Chen',
    'age': 27,
    'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800',
    'living_address': 'Singapore',
    'traveling_address': 'Zurich, Switzerland',
    'bio': 'Mountain lover & trail runner looking for hiking partners.',
    'interests': ['Hiking', 'Trail Running', 'Coffee', 'Mountains'],
    'languages': ['English', 'Mandarin'],
    'match_percentage': 88,
    'gallery': [
      'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800',
    ],
  },
];

final mockTrips = [
  {
    '_id': 'trip_01',
    'title': 'Spring Cherry Blossom Roadtrip',
    'traveling_address': 'Kyoto & Osaka, Japan',
    'start_date': '2026-03-25',
    'end_date': '2026-04-05',
    'cover_image': 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800',
    'description': 'Exploring scenic temples, tea houses, and mountain trails.',
    'budget': 2200,
    'max_joiners': 4,
    'joined_members': 2,
    'is_public': true,
  },
  {
    '_id': 'trip_02',
    'title': 'Swiss Alps Hiking Adventure',
    'traveling_address': 'Interlaken, Switzerland',
    'start_date': '2026-07-10',
    'end_date': '2026-07-20',
    'cover_image': 'https://images.unsplash.com/photo-1530122037265-a5f1f91d3b99?w=800',
    'description': 'Alpine trekking, paragliding, and camping under star-filled skies.',
    'budget': 3000,
    'max_joiners': 6,
    'joined_members': 3,
    'is_public': true,
  },
];

final mockChats = [
  {
    '_id': 'chat_01',
    'last_message': "Can't wait to meet in Bali next week!",
    'last_message_time': '2026-11-23T10:30:00.000Z',
    'unread_count': 2,
    'other': {
      '_id': 'user_02',
      'name': 'Elena Rostova',
      'image': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500',
    },
  },
  {
    '_id': 'chat_02',
    'last_message': 'Sounds great, see you at the cafe!',
    'last_message_time': '2026-11-22T18:45:00.000Z',
    'unread_count': 0,
    'other': {
      '_id': 'user_03',
      'name': 'Chloe Dupont',
      'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=500',
    },
  },
];

void main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 5002);
  final client = HttpClient()..connectionTimeout = Duration(milliseconds: 800);
  stdout.writeln('Smart HTTP Proxy & Mock Server running on port 5002');

  await for (final req in server) {
    final path = req.uri.path;
    final method = req.method;
    stdout.writeln('[Proxy] $method $path');

    bool handled = false;
    // 1. Try forwarding to real backend if reachable
    try {
      final targetUri = Uri.parse(
        'http://10.10.26.164:5002$path${req.uri.hasQuery ? "?${req.uri.query}" : ""}',
      );
      final upstreamReq = await client.openUrl(method, targetUri);
      req.headers.forEach((name, values) {
        if (name.toLowerCase() != 'host') {
          for (final v in values) {
            upstreamReq.headers.add(name, v);
          }
        }
      });
      upstreamReq.headers.set('host', '10.10.26.164:5002');
      await upstreamReq.addStream(req).timeout(const Duration(seconds: 2));
      final upstreamRes = await upstreamReq.close().timeout(const Duration(seconds: 2));

      if (upstreamRes.statusCode < 400) {
        req.response.statusCode = upstreamRes.statusCode;
        upstreamRes.headers.forEach((name, values) {
          for (final v in values) {
            req.response.headers.add(name, v);
          }
        });
        await req.response.addStream(upstreamRes).timeout(const Duration(seconds: 2));
        await req.response.close();
        handled = true;
      } else {
        await upstreamRes.drain();
      }
    } catch (_) {
      // Upstream is offline -> smart mock fallback per BACKEND_INTEGRATION_SPEC
    }

    if (handled) continue;

    // Smart Mock Responders
    req.response.headers.contentType = ContentType.json;
    dynamic responseBody;
    int statusCode = 200;

    if (path.endsWith('/api/v1/user') && method == 'POST') {
      responseBody = {
        'success': true,
        'message': 'User created successfully',
        'data': {
          'email': 'device_tester_live@seluna.com',
          'suggestRoute': '/api/v1/auth/verify-email',
        },
      };
    } else if (path.endsWith('/api/v1/auth/verify-email') && method == 'POST') {
      responseBody = {
        'success': true,
        'message': 'Email verified successfully',
        'data': {
          'accessToken': mockToken,
          'user': {
            '_id': '6741b65e7144e11223344556',
            'email': 'device_tester_live@seluna.com',
            'role': 'USER',
            'status': 'in-progress',
          },
        },
      };
    } else if (path.endsWith('/api/v1/auth/login') && method == 'POST') {
      responseBody = {
        'success': true,
        'message': 'Login successful',
        'data': {
          'accessToken': mockToken,
          'user': mockUser,
        },
      };
    } else if (path.contains('/complete-onboarding') && method == 'POST') {
      responseBody = {
        'success': true,
        'message': 'Onboarding completed successfully',
        'data': {
          'accessToken': mockToken,
          'user': mockUser,
        },
      };
    } else if (path.endsWith('/user/profile')) {
      responseBody = {
        'success': true,
        'message': 'Profile fetched successfully',
        'data': mockUser,
      };
    } else if (path.endsWith('/user/recommended-places')) {
      responseBody = {
        'success': true,
        'message': 'Recommended places fetched successfully',
        'pagination': {'total': mockPlaces.length, 'limit': 10, 'page': 1, 'totalPage': 1},
        'data': mockPlaces,
      };
    } else if (path.endsWith('/user/trending-destinations')) {
      responseBody = {
        'success': true,
        'message': 'Trending destinations fetched successfully',
        'pagination': {'total': mockDestinations.length, 'limit': 10, 'page': 1, 'totalPage': 1},
        'data': mockDestinations,
      };
    } else if (path.endsWith('/user/popular-events')) {
      responseBody = {
        'success': true,
        'message': 'Popular events fetched successfully',
        'pagination': {'total': mockEvents.length, 'limit': 10, 'page': 1, 'totalPage': 1},
        'data': mockEvents,
      };
    } else if (path.endsWith('/user/recent-travelers')) {
      responseBody = {
        'success': true,
        'message': 'Recent travelers fetched successfully',
        'pagination': {'total': mockTravelers.length, 'limit': 10, 'page': 1, 'totalPage': 1},
        'data': mockTravelers,
      };
    } else if (path.endsWith('/user/match-users')) {
      responseBody = {
        'success': true,
        'message': 'Matches fetched successfully',
        'data': mockMatches,
      };
    } else if (path.endsWith('/trip') || path.endsWith('/trip/discover')) {
      responseBody = {
        'success': true,
        'message': 'Trips fetched successfully',
        'pagination': {'total': mockTrips.length, 'limit': 10, 'page': 1, 'totalPage': 1},
        'data': mockTrips,
      };
    } else if (path.endsWith('/event') || path.endsWith('/event/discover') || path.endsWith('/event/going')) {
      responseBody = {
        'success': true,
        'message': 'Events fetched successfully',
        'pagination': {'total': mockEvents.length, 'limit': 10, 'page': 1, 'totalPage': 1},
        'data': mockEvents,
      };
    } else if (path.endsWith('/chat')) {
      responseBody = {
        'success': true,
        'message': 'Chats fetched successfully',
        'data': mockChats,
      };
    } else {
      responseBody = {
        'success': true,
        'message': 'OK',
        'data': {},
      };
    }

    try {
      req.response.statusCode = statusCode;
      req.response.write(jsonEncode(responseBody));
      await req.response.close();
    } catch (_) {}
  }
}
