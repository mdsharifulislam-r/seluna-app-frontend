import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_seluna_app/component/layout/drawer_location.dart';
import 'package:travel_seluna_app/core/theme/app_theme.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';
import 'package:travel_seluna_app/services/location/saved_location.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

class _Location extends LocationService {
  LocationResult result = const LocationResult.at(23.8103, 90.4125);

  @override
  Future<LocationResult> current({bool askPermission = true}) async => result;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
  });

  tearDown(Get.reset);

  test('an address has no repeated parts', () {
    expect(
      SavedLocation.shortAddress(
        ['37 Eastern Rd, Dhaka 1212, Bangladesh', null, 'Dhaka', 'Bangladesh'],
      ),
      '37 Eastern Rd, Dhaka 1212, Bangladesh',
    );
  });

  testWidgets('a new position replaces the saved one', (tester) async {
    final storage = SharedPreferencesService.instance;
    final location = _Location();
    Get.put<SharedPreferencesService>(storage);
    Get.put<LocationService>(location);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: DrawerLocation(
              nameFor: (lat, lng) async => 'Place $lat',
            ),
          ),
        ),
      ),
    );
    // A position is saved without a tap, and coordinates stay off screen.
    await tester.pumpAndSettle();
    expect(find.text('Place 23.8103'), findsOneWidget);
    expect(find.textContaining('Long '), findsNothing);
    expect(SavedLocation.read(storage)?.latitude, 23.8103);

    location.result = const LocationResult.at(22.3569, 91.7832);
    await tester.tap(find.text('Get location'));
    await tester.pumpAndSettle();
    expect(find.text('Place 23.8103'), findsNothing);
    expect(SavedLocation.read(storage)?.longitude, 91.7832);

    // A failed refresh keeps the last good position.
    location.result = const LocationResult.failed(LocationIssue.denied);
    await tester.tap(find.text('Get location'));
    await tester.pumpAndSettle();
    expect(find.text('Place 22.3569'), findsOneWidget);
    expect(find.text('Go to app settings'), findsOneWidget);
  });
}
