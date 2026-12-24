import 'package:get/get.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/utils/app_log/app_log.dart';
import 'package:travel_seluna_app/utils/constants/storage_keys.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class SplashController extends BaseController {
  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Ask for location as the app opens; the splash waits for the answer.
    final location = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : LocationService();
    await Future.wait<void>([
      Future<void>.delayed(const Duration(seconds: 3)),
      location.askOnLaunch(),
    ]);
    final storage = Get.isRegistered<SharedPreferencesService>()
        ? Get.find<SharedPreferencesService>()
        : SharedPreferencesService.instance;
    final tokenManager = Get.isRegistered<TokenManager>()
        ? Get.find<TokenManager>()
        : null;

    final isAuth = (await tokenManager?.isAuthenticated) ?? false;
    final user = storage.getUser();
    final hasUserToken =
        user?.token != null && user!.token!.trim().isNotEmpty;
    final seenOnboarding = storage.getBool(StorageKeys.onboardingSeen) ?? false;

    AppLog.cache(
      "Is Authenticated: $isAuth, User token: ${user?.token}, Seen onboarding: $seenOnboarding",
      source: "Splash Screen",
    );

    // If token is present and not expired, the user remains logged in permanently across app restarts
    if (isAuth || hasUserToken) {
      final token = (await tokenManager?.accessToken) ?? user?.token;
      if (token != null && token.isNotEmpty) {
        if (!isAuth && tokenManager != null) {
          await tokenManager.saveTokens(accessToken: token);
        }
        if (user == null || user.token == null) {
          final restoredUser = (user ?? UserModel()).copyWith(token: token);
          await storage.saveUser(restoredUser);
        }
      }
      if (user?.verificationRequired == true &&
          !(user?.identityVerified ?? false)) {
        AppLog.info(
          "Identity verification required -> Navigating to Verify Identity",
          source: "Splash Screen",
        );
        Get.offAllNamed(AppRoutes.verifyIdentity);
        return;
      }
      AppLog.info("Valid session active -> Navigating to Home", source: "Splash Screen");
      Get.offAllNamed(AppRoutes.mainBottomNavScreen);
    } else if (!seenOnboarding) {
      Get.offAllNamed(AppRoutes.onboarding);
    } else {
      Get.offAllNamed(AppRoutes.authWelcome);
    }
  }
}
