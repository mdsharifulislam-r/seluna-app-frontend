import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';

class EventModel {
  final String id;
  final String title;
  final String location;
  final String date;
  final String? timeRange;
  final String? startTime;
  final String? endTime;
  final String? city;
  final String? country;
  final String? fullAddress;
  final String? meetingPoint;
  final String description;
  final String imageUrl;
  final List<AttendeeModel> attendees;
  final int attendeeCount;
  final int? maxAttendees;
  final int minAge;
  final Object maxAge; // int or 'any'
  final List<String> languages;
  final String category;
  final bool isPaid;
  final bool openToJoin;
  final String status;
  final bool isBookmarked;
  final bool isMyEvent;
  final bool? isJoined;
  final String? hostName;
  final String? hostImageUrl;
  final String? authorId;
  final UserMini? author;

  EventModel({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    this.timeRange,
    this.startTime,
    this.endTime,
    this.city,
    this.country,
    this.fullAddress,
    this.meetingPoint,
    required this.description,
    required this.imageUrl,
    required this.attendees,
    required this.attendeeCount,
    this.maxAttendees,
    this.minAge = 18,
    this.maxAge = 'any',
    this.languages = const [],
    required this.category,
    this.isPaid = false,
    this.openToJoin = true,
    this.status = 'active',
    this.isBookmarked = false,
    this.isMyEvent = false,
    this.isJoined,
    this.hostName,
    this.hostImageUrl,
    this.authorId,
    this.author,
  });

  String get resolvedImageUrl =>
      ApiConstants.resolveMediaUrl(imageUrl) ?? imageUrl;

  factory EventModel.fromBackendJson(Map<String, dynamic> j, {String? currentUserId}) {
    final authorObj = j['author'] is Map<String, dynamic>
        ? UserMini.fromJson(j['author'] as Map<String, dynamic>)
        : null;
    final authorIdStr = j['author'] is String
        ? j['author'] as String
        : authorObj?.id;

    final isMyEvent = currentUserId != null &&
        authorIdStr != null &&
        authorIdStr == currentUserId;

    final joinedList = (j['joined_users'] ?? j['going_users'] ?? j['attendees']) as List?;
    final attendees = joinedList
            ?.map((e) {
              final m = Map<String, dynamic>.from(e as Map);
              return AttendeeModel(
                id: (m['_id'] ?? m['id'] ?? '') as String,
                name: m['name'] as String? ?? '',
                location: m['city'] as String? ?? '',
                imageUrl: ApiConstants.resolveMediaUrl(m['image'] as String?) ?? '',
              );
            })
            .toList() ??
        [];

    final rawDate = j['date']?.toString() ?? '';
    final formattedDate = rawDate.contains('T')
        ? rawDate.split('T').first
        : rawDate;

    final sTime = j['startTime'] as String? ?? '';
    final eTime = j['endTime'] as String? ?? '';
    final timeRangeStr = sTime.isNotEmpty && eTime.isNotEmpty
        ? '$sTime – $eTime'
        : (sTime.isNotEmpty ? sTime : null);

    final rawCover = j['cover_image'] as String? ?? '';
    final resolvedCover = ApiConstants.resolveMediaUrl(rawCover) ??
        'https://images.unsplash.com/photo-1517457373958-b7bdd4587205?auto=format&fit=crop&q=80&w=800';

    final cityStr = j['city'] as String? ?? '';
    final countryStr = j['country'] as String? ?? '';
    final loc = cityStr.isNotEmpty && countryStr.isNotEmpty
        ? '$cityStr, $countryStr'
        : (cityStr.isNotEmpty ? cityStr : countryStr);

    return EventModel(
      id: (j['_id'] ?? j['id'] ?? '') as String,
      title: j['title'] as String? ?? '',
      location: loc,
      date: formattedDate,
      timeRange: timeRangeStr,
      startTime: sTime,
      endTime: eTime,
      city: cityStr,
      country: countryStr,
      meetingPoint: j['meeting_point'] as String?,
      description: (j['about'] ?? j['description']) as String? ?? '',
      imageUrl: resolvedCover,
      attendees: attendees,
      attendeeCount: (j['total_joined'] as num?)?.toInt() ?? attendees.length,
      maxAttendees: (j['max_joiners'] as num?)?.toInt(),
      minAge: (j['min_age'] as num?)?.toInt() ?? 18,
      maxAge: (j['max_age'] as Object?) ?? 'any',
      languages: (j['languages'] as List?)?.map((e) => '$e').toList() ?? [],
      category: j['category'] as String? ?? 'COFFEE',
      isPaid: j['is_paid'] == true,
      openToJoin: j['open_to_join'] != false,
      status: j['status'] as String? ?? 'active',
      isBookmarked: j['is_bookmarked'] == true,
      isMyEvent: isMyEvent,
      isJoined: j['is_joined'] as bool?,
      hostName: authorObj?.name,
      hostImageUrl: authorObj?.resolvedImageUrl,
      authorId: authorIdStr,
      author: authorObj,
    );
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? location,
    String? date,
    String? timeRange,
    String? startTime,
    String? endTime,
    String? city,
    String? country,
    String? fullAddress,
    String? meetingPoint,
    String? description,
    String? imageUrl,
    List<AttendeeModel>? attendees,
    int? attendeeCount,
    int? maxAttendees,
    int? minAge,
    Object? maxAge,
    List<String>? languages,
    String? category,
    bool? isPaid,
    bool? openToJoin,
    String? status,
    bool? isBookmarked,
    bool? isMyEvent,
    bool? isJoined,
    String? hostName,
    String? hostImageUrl,
    String? authorId,
    UserMini? author,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      date: date ?? this.date,
      timeRange: timeRange ?? this.timeRange,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      city: city ?? this.city,
      country: country ?? this.country,
      fullAddress: fullAddress ?? this.fullAddress,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      attendees: attendees ?? this.attendees,
      attendeeCount: attendeeCount ?? this.attendeeCount,
      maxAttendees: maxAttendees ?? this.maxAttendees,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      languages: languages ?? this.languages,
      category: category ?? this.category,
      isPaid: isPaid ?? this.isPaid,
      openToJoin: openToJoin ?? this.openToJoin,
      status: status ?? this.status,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isMyEvent: isMyEvent ?? this.isMyEvent,
      isJoined: isJoined ?? this.isJoined,
      hostName: hostName ?? this.hostName,
      hostImageUrl: hostImageUrl ?? this.hostImageUrl,
      authorId: authorId ?? this.authorId,
      author: author ?? this.author,
    );
  }
}

class AttendeeModel {
  final String id;
  final String name;
  final String location;
  final String imageUrl;

  AttendeeModel({
    required this.id,
    required this.name,
    required this.location,
    required this.imageUrl,
  });
}
