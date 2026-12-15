import 'package:travel_seluna_app/utils/constants/api_constants.dart';

class UserMini {
  final String id;
  final String? name;
  final String? image;
  final String? email;
  final bool verified;
  final bool onboardingComplete;
  final bool identityVerified;
  final String verificationStatus;
  final bool verificationRequired;

  UserMini({
    required this.id,
    this.name,
    this.image,
    this.email,
    this.verified = false,
    this.onboardingComplete = false,
    this.identityVerified = false,
    this.verificationStatus = 'none',
    this.verificationRequired = false,
  });

  String? get resolvedImageUrl => ApiConstants.resolveMediaUrl(image);

  factory UserMini.fromJson(Map<String, dynamic> j) => UserMini(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        name: j['name'] as String?,
        image: (j['image'] ?? j['profileImage']) as String?,
        email: j['email'] as String?,
        verified: j['verified'] == true,
        onboardingComplete:
            j['onboardingComplete'] == true || j['is_onboarding_completed'] == true,
        identityVerified:
            j['identityVerified'] == true || j['identity_verified'] == true,
        verificationStatus:
            (j['verificationStatus'] ?? j['verification_status'] ?? 'none')
                .toString(),
        verificationRequired:
            j['verificationRequired'] == true || j['verification_required'] == true,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        if (name != null) 'name': name,
        if (image != null) 'image': image,
        if (email != null) 'email': email,
        'verified': verified,
        'onboardingComplete': onboardingComplete,
        'identityVerified': identityVerified,
        'verificationStatus': verificationStatus,
        'verificationRequired': verificationRequired,
      };
}

class NotificationSettings {
  final bool all;
  final bool matches;
  final bool messages;
  final bool events;
  final bool offerAndUpdates;
  final bool emailNotifications;

  NotificationSettings({
    this.all = true,
    this.matches = true,
    this.messages = true,
    this.events = true,
    this.offerAndUpdates = true,
    this.emailNotifications = true,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic>? j) =>
      NotificationSettings(
        all: (j?['all_notifications'] as bool?) ??
            (j?['push_notifications'] as bool?) ??
            true,
        matches: (j?['matches'] as bool?) ??
            (j?['match_alerts'] as bool?) ??
            true,
        messages: (j?['messages'] as bool?) ?? true,
        events: (j?['events'] as bool?) ?? true,
        offerAndUpdates: (j?['offer_and_updates'] as bool?) ?? true,
        emailNotifications: (j?['email_notifications'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => {
        'all_notifications': all,
        'matches': matches,
        'messages': messages,
        'events': events,
        'offer_and_updates': offerAndUpdates,
        'email_notifications': emailNotifications,
      };
}

class UserProfile {
  final String id;
  final String email;
  final String role;
  final String image;
  final String locationVisibility;
  final String? name;
  final String? bio;
  final String? city;
  final String? country;
  final String? contact;
  final int? age;
  final DateTime? dateOfBirth;
  final List<String> gallery;
  final List<String> interests;
  final List<String> languages;
  final List<String> travelStyles;
  final bool verified;
  final bool identityVerified;
  final bool ageVerified;
  final String verificationStatus;
  final bool isOnboardingCompleted;
  final bool showMyAge;
  final bool showUpcomingTrips;
  final bool allowMatchSuggestions;
  final bool allowAllEventsInvitations;
  final NotificationSettings notificationSettings;
  final Map<String, dynamic>? subscription;

  UserProfile({
    required this.id,
    required this.email,
    required this.role,
    required this.image,
    required this.locationVisibility,
    this.name,
    this.bio,
    this.city,
    this.country,
    this.contact,
    this.age,
    this.dateOfBirth,
    required this.gallery,
    required this.interests,
    required this.languages,
    required this.travelStyles,
    required this.verified,
    this.identityVerified = false,
    this.ageVerified = false,
    this.verificationStatus = 'none',
    required this.isOnboardingCompleted,
    required this.showMyAge,
    required this.showUpcomingTrips,
    required this.allowMatchSuggestions,
    required this.allowAllEventsInvitations,
    required this.notificationSettings,
    this.subscription,
  });

  String? get resolvedImageUrl => ApiConstants.resolveMediaUrl(image);
  List<String> get resolvedGalleryUrls => gallery
      .map((g) => ApiConstants.resolveMediaUrl(g) ?? g)
      .toList();

  static List<String> _ls(dynamic v) =>
      (v as List?)?.map((e) => '$e').toList() ?? <String>[];

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        email: j['email'] as String? ?? '',
        role: j['role'] as String? ?? 'USER',
        image: j['image'] as String? ?? '',
        locationVisibility: j['location_visibility'] as String? ?? 'Show exact city',
        name: j['name'] as String?,
        bio: j['bio'] as String?,
        city: j['city'] as String?,
        country: j['country'] as String?,
        contact: j['contact'] as String?,
        age: (j['age'] as num?)?.toInt(),
        dateOfBirth: j['date_of_birth'] != null
            ? DateTime.tryParse(j['date_of_birth'].toString())
            : null,
        gallery: _ls(j['gallery']),
        interests: _ls(j['interests']),
        languages: _ls(j['languages']),
        travelStyles: _ls(j['travel_styles']),
        verified: j['verified'] == true,
        identityVerified:
            j['identity_verified'] == true || j['identityVerified'] == true,
        ageVerified: j['age_verified'] == true || j['ageVerified'] == true,
        verificationStatus:
            (j['verification_status'] ?? j['verificationStatus'] ?? 'none')
                .toString(),
        isOnboardingCompleted: j['is_onboarding_completed'] == true,
        showMyAge: (j['show_my_age'] as bool?) ?? true,
        showUpcomingTrips: (j['show_up_coming_trips'] as bool?) ?? true,
        allowMatchSuggestions: (j['allow_match_suggestions'] as bool?) ?? true,
        allowAllEventsInvitations: (j['allow_all_events_invitations'] as bool?) ?? true,
        notificationSettings: NotificationSettings.fromJson(
            j['notifications_settings'] is Map<String, dynamic>
                ? j['notifications_settings'] as Map<String, dynamic>
                : (j['notifications_settings'] is Map
                    ? Map<String, dynamic>.from(j['notifications_settings'] as Map)
                    : null)),
        subscription: j['subscription'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(j['subscription'] as Map)
            : null,
      );

  Map<String, dynamic> privacyPayload() => {
        'location_visibility': locationVisibility,
        'show_my_age': showMyAge,
        'show_up_coming_trips': showUpcomingTrips,
        'allow_match_suggestions': allowMatchSuggestions,
        'allow_all_events_invitations': allowAllEventsInvitations,
        'notifications_settings': notificationSettings.toJson(),
      };
}

class MatchCard {
  final String id;
  final String? name;
  final String? image;
  final String? bio;
  final String? city;
  final String? country;
  final String? travelingCity;
  final String? travelingCountry;
  final int? age;
  final List<String> interests;
  final List<String> languages;
  final bool identityVerified;

  MatchCard({
    required this.id,
    this.name,
    this.image,
    this.bio,
    this.city,
    this.country,
    this.travelingCity,
    this.travelingCountry,
    this.age,
    required this.interests,
    required this.languages,
    this.identityVerified = false,
  });

  String? get resolvedImageUrl => ApiConstants.resolveMediaUrl(image);

  factory MatchCard.fromJson(Map<String, dynamic> j) => MatchCard(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        name: j['name'] as String?,
        image: j['image'] as String?,
        bio: j['bio'] as String?,
        city: j['city'] as String?,
        country: j['country'] as String?,
        travelingCity: j['traveling_city'] as String?,
        travelingCountry: j['traveling_country'] as String?,
        age: (j['age'] as num?)?.toInt(),
        interests: UserProfile._ls(j['interests']),
        languages: UserProfile._ls(j['languages']),
        identityVerified:
            j['identity_verified'] == true || j['identityVerified'] == true,
      );
}

class ConnectionRequest {
  final String id;
  final UserMini from;
  final int? age;
  final String? city;
  final String? country;

  ConnectionRequest({
    required this.id,
    required this.from,
    this.age,
    this.city,
    this.country,
  });

  factory ConnectionRequest.fromJson(Map<String, dynamic> j) {
    final u = j['user'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(j['user'] as Map)
        : <String, dynamic>{};
    return ConnectionRequest(
      id: (j['_id'] ?? j['id'] ?? '') as String,
      from: UserMini.fromJson(u),
      age: (u['age'] as num?)?.toInt(),
      city: u['city'] as String?,
      country: u['country'] as String?,
    );
  }
}

class FriendItem {
  final String id;
  final String friendId;
  final String name;
  final String? image;
  final int? age;
  final String? city;
  final String? country;
  final DateTime? createdAt;
  final bool identityVerified;

  FriendItem({
    required this.id,
    required this.friendId,
    required this.name,
    this.image,
    this.age,
    this.city,
    this.country,
    this.createdAt,
    this.identityVerified = false,
  });

  String? get resolvedImageUrl => ApiConstants.resolveMediaUrl(image);

  String get location {
    final c = city ?? '';
    final co = country ?? '';
    if (c.isNotEmpty && co.isNotEmpty) return '$c, $co';
    if (c.isNotEmpty) return c;
    if (co.isNotEmpty) return co;
    return 'Worldwide';
  }

  String get avatar =>
      resolvedImageUrl ??
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200';

  factory FriendItem.fromJson(Map<String, dynamic> j) {
    final f = j['friend'] is Map ? (j['friend'] as Map) : <String, dynamic>{};
    return FriendItem(
      id: (j['_id'] ?? '') as String,
      friendId: (f['_id'] ?? '') as String,
      name: (f['name'] ?? 'Friend') as String,
      image: f['image'] as String?,
      age: (f['age'] as num?)?.toInt(),
      city: f['city'] as String?,
      country: f['country'] as String?,
      createdAt: j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      identityVerified:
          f['identity_verified'] == true || f['identityVerified'] == true,
    );
  }
}

class BlockedMemberItem {
  final String id;
  final String blockedUserId;
  final String name;
  final String? image;
  final int? age;
  final String? city;
  final String? country;
  final String? chatId;
  final DateTime? createdAt;
  final bool identityVerified;

  BlockedMemberItem({
    required this.id,
    required this.blockedUserId,
    required this.name,
    this.image,
    this.age,
    this.city,
    this.country,
    this.chatId,
    this.createdAt,
    this.identityVerified = false,
  });

  String? get resolvedImageUrl => ApiConstants.resolveMediaUrl(image);

  String get location {
    final c = city ?? '';
    final co = country ?? '';
    if (c.isNotEmpty && co.isNotEmpty) return '$c, $co';
    if (c.isNotEmpty) return c;
    if (co.isNotEmpty) return co;
    return 'Worldwide';
  }

  String get avatar =>
      resolvedImageUrl ??
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400';

  factory BlockedMemberItem.fromJson(Map<String, dynamic> j) {
    final b = j['blocked'] is Map ? (j['blocked'] as Map) : <String, dynamic>{};
    return BlockedMemberItem(
      id: (j['_id'] ?? '') as String,
      blockedUserId: (b['_id'] ?? '') as String,
      name: (b['name'] ?? 'Blocked User') as String,
      image: b['image'] as String?,
      age: (b['age'] as num?)?.toInt(),
      city: b['city'] as String?,
      country: b['country'] as String?,
      chatId: j['chatId'] as String?,
      createdAt: j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      identityVerified:
          b['identity_verified'] == true || b['identityVerified'] == true,
    );
  }
}

class MatchActionResult {
  final bool isMatch;
  final String? chatId;
  final UserMini? matchedUser;

  MatchActionResult({
    required this.isMatch,
    this.chatId,
    this.matchedUser,
  });

  factory MatchActionResult.fromJson(Map<String, dynamic> j) => MatchActionResult(
        isMatch: j['is_match'] == true,
        chatId: j['chat_id'] as String?,
        matchedUser: j['matched_user'] is Map<String, dynamic>
            ? UserMini.fromJson(j['matched_user'] as Map<String, dynamic>)
            : null,
      );
}
