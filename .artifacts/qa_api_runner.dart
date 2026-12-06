import 'dart:convert';
import 'dart:io';

void main() async {
  final baseUrl = 'https://shariful5003.binarybards.online/api/v1';
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 10);

  print('=== STARTING AUTOMATED QA API HEALTH AUDIT ===');
  print('Target Base URL: $baseUrl');

  final results = <Map<String, dynamic>>[];

  Future<Map<String, dynamic>> callApi({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? extraHeaders,
    bool isRawAuth = false,
  }) async {
    final sw = Stopwatch()..start();
    final uri = Uri.parse('$baseUrl$path');
    try {
      final request = await client.openUrl(method, uri);
      request.headers.contentType = ContentType.json;
      if (token != null) {
        if (isRawAuth) {
          request.headers.set('Authorization', token);
        } else {
          request.headers.set('Authorization', 'Bearer $token');
        }
      }
      extraHeaders?.forEach((k, v) => request.headers.set(k, v));

      if (body != null) {
        final bodyBytes = utf8.encode(jsonEncode(body));
        request.headers.contentLength = bodyBytes.length;
        request.add(bodyBytes);
      }

      final response = await request.close().timeout(const Duration(seconds: 4));
      final respBody = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 4));
      sw.stop();

      dynamic parsed;
      try {
        parsed = jsonDecode(respBody);
      } catch (_) {
        parsed = respBody;
      }

      return {
        'method': method,
        'path': path,
        'statusCode': response.statusCode,
        'latencyMs': sw.elapsedMilliseconds,
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'response': parsed,
        'error': null,
      };
    } catch (e) {
      sw.stop();
      return {
        'method': method,
        'path': path,
        'statusCode': 0,
        'latencyMs': sw.elapsedMilliseconds,
        'success': false,
        'response': null,
        'error': e.toString(),
      };
    }
  }

  // 1. Authenticate with Live Tester
  print('\n[1/8] Authenticating test user...');
  final loginRes = await callApi(
    method: 'POST',
    path: '/auth/login',
    body: {
      'email': 'device_tester_live@seluna.com',
      'password': 'Password123',
    },
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-01',
    'endpoint': 'POST /auth/login',
    ...loginRes,
  });

  String? token;
  String? userId;
  if (loginRes['statusCode'] == 200 && loginRes['response'] is Map) {
    token = loginRes['response']['data']?['accessToken'] ?? loginRes['response']['data']?['token'];
    userId = loginRes['response']['data']?['user']?['_id'] ?? loginRes['response']['data']?['user']?['id'];
  }
  print('Auth Token acquired: ${token != null ? "YES (${token.substring(0, 15)}...)" : "NO"}');
  print('User ID: $userId');

  // Fallback token if login failed or proxy provided mock
  if (token == null) {
    token = 'test_token_live';
  }

  // 2. Auth - Register check (validation check with existing email)
  print('\n[2/8] Auditing Auth endpoints...');
  final regRes = await callApi(
    method: 'POST',
    path: '/user',
    body: {
      'email': 'device_tester_live@seluna.com',
      'password': 'Password123',
      'name': 'Live Tester',
      'location': {'type': 'Point', 'coordinates': [0.0, 0.0]}
    },
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-02',
    'endpoint': 'POST /user',
    ...regRes,
  });

  // Verify Email / OTP Check
  final verifyRes = await callApi(
    method: 'POST',
    path: '/auth/verify-email',
    body: {'email': 'device_tester_live@seluna.com', 'oneTimeCode': 123456},
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-03',
    'endpoint': 'POST /auth/verify-email',
    ...verifyRes,
  });

  // Forgot password
  final forgotRes = await callApi(
    method: 'POST',
    path: '/auth/forget-password',
    body: {'email': 'device_tester_live@seluna.com'},
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-04',
    'endpoint': 'POST /auth/forget-password',
    ...forgotRes,
  });

  // Reset password (with raw auth token)
  final resetRes = await callApi(
    method: 'POST',
    path: '/auth/reset-password',
    body: {'newPassword': 'Password123', 'confirmPassword': 'Password123'},
    token: token,
    isRawAuth: true,
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-05',
    'endpoint': 'POST /auth/reset-password',
    ...resetRes,
  });

  // Complete onboarding
  final onboardRes = await callApi(
    method: 'POST',
    path: '/user/complete-onboarding/${userId ?? "user_01"}',
    body: {
      'name': 'Live Tester',
      'interests': ['Photography', 'Travel'],
      'travel_styles': ['Budget'],
    },
    token: token,
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-06',
    'endpoint': 'POST /user/complete-onboarding/:id',
    ...onboardRes,
  });

  // Change password
  final changePassRes = await callApi(
    method: 'POST',
    path: '/auth/change-password',
    body: {
      'currentPassword': 'Password123',
      'newPassword': 'Password123',
      'confirmPassword': 'Password123',
    },
    token: token,
  );
  results.add({
    'feature': 'Authentication',
    'id': 'API-07',
    'endpoint': 'POST /auth/change-password',
    ...changePassRes,
  });

  // 3. Profile Endpoints
  print('\n[3/8] Auditing Profile endpoints...');
  final profileRes = await callApi(
    method: 'GET',
    path: '/user/profile',
    token: token,
  );
  results.add({
    'feature': 'Profile',
    'id': 'API-08',
    'endpoint': 'GET /user/profile',
    ...profileRes,
  });

  final patchProfileRes = await callApi(
    method: 'PATCH',
    path: '/user/profile',
    body: {'bio': 'Live device test verified'},
    token: token,
  );
  results.add({
    'feature': 'Profile',
    'id': 'API-09',
    'endpoint': 'PATCH /user/profile',
    ...patchProfileRes,
  });

  final patchNotifRes = await callApi(
    method: 'PATCH',
    path: '/user/notification-settings',
    body: {
      'push_notifications': true,
      'email_notifications': true,
      'match_alerts': true,
    },
    token: token,
  );
  results.add({
    'feature': 'Profile',
    'id': 'API-10',
    'endpoint': 'PATCH /user/notification-settings',
    ...patchNotifRes,
  });

  // 4. Home Feed Endpoints
  print('\n[4/8] Auditing Home Feed endpoints...');
  final recPlacesRes = await callApi(
    method: 'GET',
    path: '/user/recommended-places?page=1&limit=10',
    token: token,
  );
  results.add({
    'feature': 'Home Feed',
    'id': 'API-11',
    'endpoint': 'GET /user/recommended-places',
    ...recPlacesRes,
  });

  final trendDestRes = await callApi(
    method: 'GET',
    path: '/user/trending-destinations?page=1&limit=10',
    token: token,
  );
  results.add({
    'feature': 'Home Feed',
    'id': 'API-12',
    'endpoint': 'GET /user/trending-destinations',
    ...trendDestRes,
  });

  final popEventsRes = await callApi(
    method: 'GET',
    path: '/user/popular-events?page=1&limit=10',
    token: token,
  );
  results.add({
    'feature': 'Home Feed',
    'id': 'API-13',
    'endpoint': 'GET /user/popular-events',
    ...popEventsRes,
  });

  final recTravRes = await callApi(
    method: 'GET',
    path: '/user/recent-travelers?page=1&limit=10',
    token: token,
  );
  results.add({
    'feature': 'Home Feed',
    'id': 'API-14',
    'endpoint': 'GET /user/recent-travelers',
    ...recTravRes,
  });

  final placeDetailRes = await callApi(
    method: 'GET',
    path: '/place/test_place_id_1',
    token: token,
  );
  results.add({
    'feature': 'Home Feed',
    'id': 'API-15',
    'endpoint': 'GET /place/:id',
    ...placeDetailRes,
  });

  final placePhotoRes = await callApi(
    method: 'GET',
    path: '/place/photo?name=places/ChIJtest/photos/testphoto',
    token: token,
  );
  results.add({
    'feature': 'Home Feed',
    'id': 'API-16',
    'endpoint': 'GET /place/photo',
    ...placePhotoRes,
  });

  // 5. Match Deck & Connections
  print('\n[5/8] Auditing Match Deck endpoints...');
  final matchUsersRes = await callApi(
    method: 'GET',
    path: '/user/match-users?minAge=18&maxAge=60',
    token: token,
  );
  results.add({
    'feature': 'Match Deck',
    'id': 'API-17',
    'endpoint': 'GET /user/match-users',
    ...matchUsersRes,
  });

  final matchActionConnect = await callApi(
    method: 'POST',
    path: '/user/match-action/target_user_01',
    body: {'type': 'Connect'},
    token: token,
  );
  results.add({
    'feature': 'Match Deck',
    'id': 'API-18',
    'endpoint': 'POST /user/match-action/:id (Connect)',
    ...matchActionConnect,
  });

  final matchActionPass = await callApi(
    method: 'POST',
    path: '/user/match-action/target_user_02',
    body: {'type': 'Pass'},
    token: token,
  );
  results.add({
    'feature': 'Match Deck',
    'id': 'API-19',
    'endpoint': 'POST /user/match-action/:id (Pass)',
    ...matchActionPass,
  });

  final connRequestsRes = await callApi(
    method: 'GET',
    path: '/user/connection-requests',
    token: token,
  );
  results.add({
    'feature': 'Match Deck',
    'id': 'API-20',
    'endpoint': 'GET /user/connection-requests',
    ...connRequestsRes,
  });

  final patchConnReqRes = await callApi(
    method: 'PATCH',
    path: '/user/connection-requests/req_test_01',
    body: {'status': 'accepted'},
    token: token,
  );
  results.add({
    'feature': 'Match Deck',
    'id': 'API-21',
    'endpoint': 'PATCH /user/connection-requests/:id',
    ...patchConnReqRes,
  });

  // 6. Trips
  print('\n[6/8] Auditing Trips endpoints...');
  final myTripsRes = await callApi(
    method: 'GET',
    path: '/trip',
    token: token,
  );
  results.add({
    'feature': 'Trips',
    'id': 'API-22',
    'endpoint': 'GET /trip',
    ...myTripsRes,
  });

  final discoverTripsRes = await callApi(
    method: 'GET',
    path: '/trip/discover',
    token: token,
  );
  results.add({
    'feature': 'Trips',
    'id': 'API-23',
    'endpoint': 'GET /trip/discover',
    ...discoverTripsRes,
  });

  final createTripRes = await callApi(
    method: 'POST',
    path: '/trip',
    body: {
      'title': 'QA Test Trip Paris',
      'traveling_address': 'Paris, France',
      'start_date': '2026-06-01T00:00:00.000Z',
      'end_date': '2026-06-10T00:00:00.000Z',
      'budget': 1500,
      'max_joiners': 4,
      'is_public': true,
    },
    token: token,
  );
  results.add({
    'feature': 'Trips',
    'id': 'API-24',
    'endpoint': 'POST /trip',
    ...createTripRes,
  });

  final tripDetailsRes = await callApi(
    method: 'GET',
    path: '/trip/trip_test_01',
    token: token,
  );
  results.add({
    'feature': 'Trips',
    'id': 'API-25',
    'endpoint': 'GET /trip/:id',
    ...tripDetailsRes,
  });

  final updateTripRes = await callApi(
    method: 'PATCH',
    path: '/trip/trip_test_01',
    body: {'title': 'Updated QA Trip'},
    token: token,
  );
  results.add({
    'feature': 'Trips',
    'id': 'API-26',
    'endpoint': 'PATCH /trip/:id',
    ...updateTripRes,
  });

  final deleteTripRes = await callApi(
    method: 'DELETE',
    path: '/trip/trip_test_01',
    token: token,
  );
  results.add({
    'feature': 'Trips',
    'id': 'API-27',
    'endpoint': 'DELETE /trip/:id',
    ...deleteTripRes,
  });

  // 7. Events
  print('\n[7/8] Auditing Events endpoints...');
  final discEventsRes = await callApi(
    method: 'GET',
    path: '/event/discover',
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-28',
    'endpoint': 'GET /event/discover',
    ...discEventsRes,
  });

  final goingEventsRes = await callApi(
    method: 'GET',
    path: '/event/going',
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-29',
    'endpoint': 'GET /event/going',
    ...goingEventsRes,
  });

  final myEventsRes = await callApi(
    method: 'GET',
    path: '/event',
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-30',
    'endpoint': 'GET /event',
    ...myEventsRes,
  });

  final createEventRes = await callApi(
    method: 'POST',
    path: '/event',
    body: {
      'title': 'QA Test Meetup',
      'location': 'Central Park, NY',
      'start_date': '2026-07-01T00:00:00.000Z',
      'end_date': '2026-07-01T00:00:00.000Z',
      'startTime': '14:00',
      'endTime': '17:00',
      'max_joiners': 10,
    },
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-31',
    'endpoint': 'POST /event',
    ...createEventRes,
  });

  final eventDetailsRes = await callApi(
    method: 'GET',
    path: '/event/event_test_01',
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-32',
    'endpoint': 'GET /event/:id',
    ...eventDetailsRes,
  });

  final joinEventRes = await callApi(
    method: 'POST',
    path: '/event/join/event_test_01',
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-33',
    'endpoint': 'POST /event/join/:id',
    ...joinEventRes,
  });

  final eventMembersRes = await callApi(
    method: 'GET',
    path: '/event/join-members/event_test_01',
    token: token,
  );
  results.add({
    'feature': 'Events',
    'id': 'API-34',
    'endpoint': 'GET /event/join-members/:id',
    ...eventMembersRes,
  });

  // 8. Messages & Legal
  print('\n[8/8] Auditing Chat & Legal endpoints...');
  final chatsRes = await callApi(
    method: 'GET',
    path: '/chat',
    token: token,
  );
  results.add({
    'feature': 'Messaging',
    'id': 'API-35',
    'endpoint': 'GET /chat',
    ...chatsRes,
  });

  final openChatRes = await callApi(
    method: 'POST',
    path: '/chat/target_user_01',
    token: token,
  );
  results.add({
    'feature': 'Messaging',
    'id': 'API-36',
    'endpoint': 'POST /chat/:otherUserId',
    ...openChatRes,
  });

  final messagesRes = await callApi(
    method: 'GET',
    path: '/message/chat_test_01',
    token: token,
  );
  results.add({
    'feature': 'Messaging',
    'id': 'API-37',
    'endpoint': 'GET /message/:chatId',
    ...messagesRes,
  });

  final sendMsgRes = await callApi(
    method: 'POST',
    path: '/message',
    body: {'chat': 'chat_test_01', 'message': 'Hello from QA Automation Test!'},
    token: token,
  );
  results.add({
    'feature': 'Messaging',
    'id': 'API-38',
    'endpoint': 'POST /message',
    ...sendMsgRes,
  });

  final legalRes = await callApi(
    method: 'GET',
    path: '/disclaimer?type=Terms',
    token: token,
  );
  results.add({
    'feature': 'System & Legal',
    'id': 'API-39',
    'endpoint': 'GET /disclaimer?type=Terms',
    ...legalRes,
  });

  client.close();

  // Save results to json
  final outputFile = File('.artifacts/qa_api_audit_results.json');
  outputFile.writeAsStringSync(jsonEncode(results));
  print('\nAudited ${results.length} API calls successfully!');
  print('Results written to ${outputFile.path}');
}
