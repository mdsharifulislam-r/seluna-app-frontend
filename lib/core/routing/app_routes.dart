import 'package:get/get.dart';
import 'package:travel_seluna_app/core/routing/auth_middleware.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/auth_welcome_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/change_password_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/forgot_password_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/login_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/otp_verification_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/register_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/reset_password_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/profile_setup_name_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/profile_setup_photos_screen.dart';
import 'package:travel_seluna_app/features/auth/presentation/screen/profile_setup_interests_screen.dart';
import 'package:travel_seluna_app/features/message/presentation/screen/message_screen.dart';
import 'package:travel_seluna_app/features/message/presentation/screen/chat_screen.dart';
import 'package:travel_seluna_app/features/notifications/presentation/screen/notification_screen.dart';
import 'package:travel_seluna_app/features/onboarding/presentation/screen/onboarding_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/profile_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/edit_profile_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/edit_photos_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/edit_preferences_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/edit_privacy_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/blocked_members_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/help_support_screen.dart';
import 'package:travel_seluna_app/features/profile/presentation/screen/delete_account_screen.dart';
import 'package:travel_seluna_app/features/notifications/presentation/screen/notification_settings_screen.dart';
import 'package:travel_seluna_app/features/settings/presentation/screen/settings_screen.dart';
import 'package:travel_seluna_app/features/splash/presentation/screen/splash_screen.dart';
import 'package:travel_seluna_app/features/system/presentation/screen/error_screen.dart';
import 'package:travel_seluna_app/features/system/presentation/screen/maintenance_screen.dart';
import 'package:travel_seluna_app/features/system/presentation/screen/no_internet_screen.dart';
import 'package:travel_seluna_app/features/system/presentation/screen/update_required_screen.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_screen.dart';
import 'package:travel_seluna_app/features/home/presentation/screen/see_all_screen.dart';
import 'package:travel_seluna_app/features/home/presentation/screen/destination_details_screen.dart';
import 'package:travel_seluna_app/features/match/presentation/screen/match_details_screen.dart';
import 'package:travel_seluna_app/features/trips/presentation/screen/trip_details_screen.dart';
import 'package:travel_seluna_app/features/trips/presentation/screen/create_trip_screen.dart';
import 'package:travel_seluna_app/features/trips/presentation/screen/trip_created_screen.dart';
import 'package:travel_seluna_app/features/trips/presentation/screen/edit_trip_screen.dart';
import 'package:travel_seluna_app/features/friends/presentation/screen/friends_screen.dart';
import 'package:travel_seluna_app/features/saved/presentation/screen/saved_screen.dart';
import 'package:travel_seluna_app/features/friends/presentation/screen/friend_details_screen.dart';
import 'package:travel_seluna_app/features/explore/presentation/screen/explore_list_screen.dart';
import 'package:travel_seluna_app/features/explore/presentation/screen/explore_details_screen.dart';
import 'package:travel_seluna_app/features/events/presentation/screen/event_details_screen.dart';
import 'package:travel_seluna_app/features/events/presentation/screen/create_event_screen.dart';
import 'package:travel_seluna_app/features/events/presentation/screen/whos_coming_screen.dart';
import 'package:travel_seluna_app/features/friends/presentation/screen/connection_requests_screen.dart';
import 'package:travel_seluna_app/features/verification/presentation/screen/verify_identity_screen.dart';
import 'package:travel_seluna_app/features/legal/presentation/screen/community_guidelines_screen.dart';
import 'package:travel_seluna_app/features/legal/presentation/screen/terms_conditions_screen.dart';
import 'package:travel_seluna_app/features/legal/presentation/screen/privacy_policy_screen.dart';

class AppRoutes {
  AppRoutes._();
  static final AppRoutes instance = AppRoutes._();
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String authWelcome = '/auth/welcome';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String otpVerification = '/auth/otp-verification';
  static const String resetPassword = '/auth/reset-password';
  static const String onboardingName = '/auth/onboarding/name';
  static const String onboardingPhotos = '/auth/onboarding/photos';
  static const String onboardingInterests = '/auth/onboarding/interests';
  static const String verifyIdentity = '/verify-identity';
  static const String mainBottomNavScreen = '/main-bottom-nav-screen';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String chat = '/chat';
  static const String editProfile = '/profile/edit';
  static const String editPhotos = '/profile/edit-photos';
  static const String editPreferences = '/profile/edit-preferences';
  static const String editPrivacy = '/profile/privacy';
  static const String notificationSettings = '/profile/notification-settings';
  static const String blockedMembers = '/profile/blocked-members';
  static const String helpSupport = '/profile/help-support';
  static const String deleteAccount = '/profile/delete-account';
  static const String noInternet = '/no-internet';
  static const String updateRequired = '/update-required';
  static const String maintenance = '/maintenance';
  static const String error = '/error';
  static const String changePassword = '/change-password-screen';
  static const String seeAll = '/home/see-all';
  static const String destinationDetails = '/home/destination-details';
  static const String matchDetails = '/match/details';
  static const String tripDetails = '/trip/details';
  static const String createTrip = '/trip/create';
  static const String tripCreatedSuccess = '/trip/created-success';
  static const String editTrip = '/trip/edit';
  static const String friends = '/friends';
  static const String saved = '/saved';
  static const String friendDetails = '/friends/details';
  static const String connectionRequests = '/friends/connection-requests';
  static const String communityGuidelines = '/legal/community-guidelines';
  static const String termsConditions = '/legal/terms-conditions';
  static const String privacyPolicy = '/legal/privacy-policy';
  static const String exploreList = '/explore/list';
  static const String exploreDetails = '/explore/details';
  static const String eventDetails = '/events/details';
  static const String createEvent = '/events/create';
  static const String whosComing = '/events/whos-coming';

  /// Routes that may be opened without a session.
  static const Set<String> _publicRoutes = {
    splash,
    onboarding,
    authWelcome,
    login,
    register,
    forgotPassword,
    otpVerification,
    resetPassword,
    onboardingName,
    onboardingPhotos,
    onboardingInterests,
    noInternet,
    updateRequired,
    maintenance,
    error,
    communityGuidelines,
    termsConditions,
    privacyPolicy,
  };

  /// All pages; everything not in [_publicRoutes] is behind [AuthMiddleware].
  List<GetPage<dynamic>> get routes => _pages
      .map(
        (p) => _publicRoutes.contains(p.name)
            ? p
            : p.copy(middlewares: [AuthMiddleware()]),
      )
      .toList();

  final List<GetPage<dynamic>> _pages = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: onboarding, page: () => const OnboardingScreen()),
    GetPage(name: authWelcome, page: () => const AuthWelcomeScreen()),
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: register, page: () => const RegisterScreen()),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordScreen()),
    GetPage(name: otpVerification, page: () => const OtpVerificationScreen()),
    GetPage(name: resetPassword, page: () => const ResetPasswordScreen()),
    GetPage(name: onboardingName, page: () => const ProfileSetupNameScreen()),
    GetPage(name: onboardingPhotos, page: () => const ProfileSetupPhotosScreen()),
    GetPage(name: onboardingInterests, page: () => const ProfileSetupInterestsScreen()),
    GetPage(name: verifyIdentity, page: () => const VerifyIdentityScreen()),
    GetPage(name: mainBottomNavScreen, page: () => const MainBottomNavScreen()),
    GetPage(name: notifications, page: () => const NotificationScreen()),
    GetPage(name: settings, page: () => const SettingsScreen()),
    GetPage(name: profile, page: () => const ProfileScreen()),
    GetPage(name: chat, page: () => const ChatScreen()),
    GetPage(name: editProfile, page: () => const EditProfileScreen()),
    GetPage(name: editPhotos, page: () => const EditPhotosScreen()),
    GetPage(name: editPreferences, page: () => const EditPreferencesScreen()),
    GetPage(name: editPrivacy, page: () => const EditPrivacyScreen()),
    GetPage(name: notificationSettings, page: () => const NotificationSettingsScreen()),
    GetPage(name: blockedMembers, page: () => const BlockedMembersScreen()),
    GetPage(name: helpSupport, page: () => const HelpSupportScreen()),
    GetPage(name: deleteAccount, page: () => const DeleteAccountScreen()),
    GetPage(name: noInternet, page: () => const NoInternetScreen()),
    GetPage(name: updateRequired, page: () => const UpdateRequiredScreen()),
    GetPage(name: maintenance, page: () => const MaintenanceScreen()),
    GetPage(name: error, page: () => const ErrorScreen()),
    GetPage(name: changePassword, page: () => const ChangePasswordScreen()),
    GetPage(name: seeAll, page: () => const SeeAllScreen()),
    GetPage(name: destinationDetails, page: () => const DestinationDetailsScreen()),
    GetPage(name: matchDetails, page: () => const MatchDetailsScreen()),
    GetPage(name: tripDetails, page: () => const TripDetailsScreen()),
    GetPage(name: createTrip, page: () => const CreateTripScreen()),
    GetPage(name: tripCreatedSuccess, page: () => const TripCreatedScreen()),
    GetPage(name: editTrip, page: () => const EditTripScreen()),
    GetPage(name: friends, page: () => const FriendsScreen()),
    GetPage(name: saved, page: () => const SavedScreen()),
    GetPage(name: friendDetails, page: () => const FriendDetailsScreen()),
    GetPage(name: connectionRequests, page: () => const ConnectionRequestsScreen()),
    GetPage(name: communityGuidelines, page: () => const CommunityGuidelinesScreen()),
    GetPage(name: termsConditions, page: () => const TermsConditionsScreen()),
    GetPage(name: privacyPolicy, page: () => const PrivacyPolicyScreen()),
    GetPage(name: exploreList, page: () => const ExploreListScreen()),
    GetPage(name: exploreDetails, page: () => const ExploreDetailsScreen()),
    GetPage(name: eventDetails, page: () => const EventDetailsScreen()),
    GetPage(name: whosComing, page: () => const WhosComingScreen()),
    GetPage(name: createEvent, page: () => const CreateEventScreen()),
  ];

  final unknownRoute = GetPage(
    name: error,
    page: () => const ErrorScreen(
      title: 'Page not found',
      message: 'The route you opened is not registered in this app.',
    ),
  );
}
