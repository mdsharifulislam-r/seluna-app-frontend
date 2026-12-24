import 'package:get/get.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:travel_seluna_app/core/config/app_lifecycle_observer.dart';
import 'package:travel_seluna_app/data/repositories/auth_repository.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/data/repositories/event_repository.dart';
import 'package:travel_seluna_app/data/repositories/trip_repository.dart';
import 'package:travel_seluna_app/data/repositories/match_repository.dart';
import 'package:travel_seluna_app/data/repositories/chat_repository.dart';
import 'package:travel_seluna_app/data/repositories/place_repository.dart';
import 'package:travel_seluna_app/data/repositories/notification_repository.dart';
import 'package:travel_seluna_app/data/repositories/deal_repository.dart';
import 'package:travel_seluna_app/data/repositories/verification_repository.dart';
import 'package:travel_seluna_app/features/verification/presentation/controller/verification_controller.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:travel_seluna_app/features/notifications/presentation/controller/notification_settings_controller.dart';
import 'package:travel_seluna_app/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/edite_preferences_controller.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/edit_privacy_controller.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/blocked_members_controller.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/help_support_controller.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/delete_account_controller.dart';
import 'package:travel_seluna_app/features/settings/presentation/controller/settings_controller.dart';
import 'package:travel_seluna_app/features/splash/presentation/controller/splash_controller.dart';
import 'package:travel_seluna_app/features/system/presentation/controller/system_controller.dart';
import 'package:travel_seluna_app/features/match/presentation/controller/match_controller.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/trips_controller.dart';
import 'package:travel_seluna_app/features/explore/presentation/controller/explore_list_controller.dart';
import 'package:travel_seluna_app/features/friends/presentation/controller/friends_controller.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/create_event_controller.dart';
import 'package:travel_seluna_app/features/message/presentation/controller/message_controller.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/create_trip_controller.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/services/connectivity/connectivity_service.dart';
import 'package:travel_seluna_app/services/dialog/dialog_service.dart';
import 'package:travel_seluna_app/services/notification/notification_service.dart';
import 'package:travel_seluna_app/utils/errors/global_error_handler.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_controller.dart';

class DependencyInjection extends Bindings {
  @override
  void dependencies() {
    Get.putAsync(() => AppLifecycleObserver().init());

    // Services
    Get.lazyPut(() => SharedPreferencesService.instance, fenix: true);
    Get.put(ConnectivityService(), permanent: true);
    Get.put(DialogService(), permanent: true);
    Get.putAsync(() => NotificationService().init());
    Get.put(GlobalErrorHandler(), permanent: true);

    // Repositories
    Get.lazyPut(() => AuthRepository(), fenix: true);
    Get.lazyPut(() => ProfileRepository(), fenix: true);
    Get.lazyPut(() => EventRepository(), fenix: true);
    Get.lazyPut(() => TripRepository(), fenix: true);
    Get.lazyPut(() => MatchRepository(), fenix: true);
    Get.lazyPut(() => ChatRepository(), fenix: true);
    Get.lazyPut(() => PlaceRepository(), fenix: true);
    Get.lazyPut(() => NotificationRepository(), fenix: true);
    Get.lazyPut(() => DealRepository(), fenix: true);
    Get.lazyPut(() => VerificationRepository(), fenix: true);

    // Controllers
    Get.lazyPut(() => MainBottomNavController(), fenix: true);
    Get.lazyPut(() => LocationService(), fenix: true);
    Get.lazyPut(() => SplashController(), fenix: true);
    Get.lazyPut(() => OnboardingController(), fenix: true);
    // Permanent: its text controllers are shared by the register, OTP and
    // onboarding screens. A lazy/fenix instance is deleted (and its
    // TextEditingControllers disposed) when the register route is removed,
    // which crashed the onboarding name field.
    Get.put(AuthController(), permanent: true);
    Get.lazyPut(() => HomeController(), fenix: true);
    Get.lazyPut(() => NotificationsController(), fenix: true);
    Get.lazyPut(() => NotificationSettingsController(), fenix: true);
    Get.lazyPut(() => ProfileController(), fenix: true);
    Get.lazyPut(() => EditePreferencesController(), fenix: true);
    Get.lazyPut(() => EditPrivacyController(), fenix: true);
    Get.lazyPut(() => BlockedMembersController(), fenix: true);
    Get.lazyPut(() => HelpSupportController(), fenix: true);
    Get.lazyPut(() => DeleteAccountController(), fenix: true);
    Get.lazyPut(() => SettingsController(), fenix: true);
    Get.lazyPut(() => SystemController(), fenix: true);
    Get.lazyPut(() => MatchController(), fenix: true);
    Get.lazyPut(() => TripsController(), fenix: true);
    Get.lazyPut(() => FriendsController(), fenix: true);
    Get.put(SavedController(), permanent: true);
    Get.lazyPut(() => ExploreListController(), fenix: true);
    Get.lazyPut(() => EventsController(), fenix: true);
    Get.lazyPut(() => CreateEventController(), fenix: true);
    Get.lazyPut(() => MessageController(), fenix: true);
    Get.lazyPut(() => CreateTripController(), fenix: true);
    Get.lazyPut(() => VerificationController(), fenix: true);
  }
}
