import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_seluna_app/app.dart';
import 'package:travel_seluna_app/core/config/app_config.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/features/splash/presentation/screen/splash_screen.dart';
import 'package:travel_seluna_app/services/storage/secure_storage_service.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

void main() {
  testWidgets('starter app boots to splash screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();

    final secureStorage = SecureStorageService();
    final tokenManager = TokenManager(secureStorage);
    Get.put(secureStorage, permanent: true);
    Get.put(tokenManager, permanent: true);

    await tester.pumpWidget(const StarterApp(config: AppConfig()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    // Advance time past the 3-second splash screen bootstrap timer
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));

    Get.reset();
  });
}
