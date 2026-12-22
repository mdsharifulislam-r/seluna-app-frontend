abstract final class ApiEndpoint {
  // ─── AUTH & ONBOARDING ────────────────────────
  static const String register = '/user';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendOtp = '/auth/resend-otp';
  static String completeOnboarding([String? userId]) =>
      userId != null && userId.isNotEmpty
          ? '/user/complete-onboarding/$userId'
          : '/user/complete-onboarding';
  static const String login = '/auth/login';
  static const String forgetPassword = '/auth/forget-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';
  static const String disclaimer = '/disclaimer';

  // ─── IDENTITY VERIFICATION (VERIFF) ───────────
  static const String verificationStatus = '/verification/status';
  static const String verificationSession = '/verification/session';
  static const String verificationManualReview = '/verification/manual-review';

  // ─── USER & PROFILE ───────────────────────────
  static const String profile = '/user/profile';
  static const String profileGallery = '/user/profile/gallery';
  static const String deleteAccount = '/user/profile';
  static const String notificationSettings = '/user/notification-settings';
  static const String friends = '/user/friends';
  static const String blockedMembers = '/user/blocked-members';
  static String toggleBlock(String userId) => '/user/block/$userId';
  static String userDetails(String userId) => '/user/details/$userId';
  static const String matchUsers = '/user/match-users';
  static String matchAction(String userId) => '/user/match-action/$userId';
  static const String connectionRequests = '/user/connection-requests';
  static String respondConnectionRequest(String requestId) =>
      '/user/connection-requests/$requestId';
  static const String recommendedPlaces = '/user/recommended-places';
  static const String trendingDestinations = '/user/trending-destinations';
  static const String popularEvents = '/user/popular-events';
  static const String recentTravelers = '/user/recent-travelers';

  // ─── TRIPS ─────────────────────────────────────
  static const String myTrips = '/trip';
  static const String discoverTrips = '/trip/discover';
  static const String createTrip = '/trip';
  static String tripDetails(String id) => '/trip/$id';
  static String updateTrip(String id) => '/trip/$id';
  static String deleteTrip(String id) => '/trip/$id';

  // ─── EVENTS ────────────────────────────────────
  static const String discoverEvents = '/event/discover';
  static const String goingEvents = '/event/going';
  static const String myEvents = '/event';
  static const String createEvent = '/event';
  static String eventDetails(String id) => '/event/$id';
  static String updateEvent(String id) => '/event/$id';
  static String deleteEvent(String id) => '/event/$id';
  static String joinEvent(String id) => '/event/join/$id';
  static String leaveEvent(String id) => '/event/leave/$id';
  static String eventAttendees(String id) => '/event/join-members/$id';

  // ─── CHAT & MESSAGES ───────────────────────────
  static const String chatList = '/chat';
  static String openChat(String otherUserId) => '/chat/$otherUserId';
  static String chatDetails(String id) => '/chat/$id';
  static String deleteChat(String id) => '/chat/$id';
  static const String unreadChatCount = '/chat/unread-counts';
  static const String sendMessage = '/message';
  static String messageHistory(String chatId) => '/message/$chatId';

  // ─── PLACES & EXPLORE ──────────────────────────
  static const String placeFilters = '/place/filters';
  static const String places = '/place';
  static String placeDetails(String placeId) => '/place/$placeId';
  static const String placePhoto = '/place/photo';
  static const String deals = '/deal';
  static String dealDetails(String id) => '/deal/$id';

  // ─── NOTIFICATIONS ─────────────────────────────
  static const String notifications = '/notification';
  static String readNotification(String id) => '/notification/$id';

  // ─── SUBSCRIPTIONS ─────────────────────────────
  static const String plans = '/plan';
  static const String subscription = '/subscription';
  static const String stripeCheckout = '/subscription/stripe';
}
