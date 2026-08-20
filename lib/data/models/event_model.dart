class EventModel {
  final String id;
  final String title;
  final String location;
  final String date;
  final String? timeRange;
  final String? fullAddress;
  final String description;
  final String imageUrl;
  final List<AttendeeModel> attendees;
  final int attendeeCount;
  final int? maxAttendees;
  final List<String> languages;
  final String category;
  final bool isBookmarked;
  final bool isMyEvent;
  final String? hostName;
  final String? hostImageUrl;

  EventModel({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    this.timeRange,
    this.fullAddress,
    required this.description,
    required this.imageUrl,
    required this.attendees,
    required this.attendeeCount,
    this.maxAttendees,
    this.languages = const [],
    required this.category,
    this.isBookmarked = false,
    this.isMyEvent = false,
    this.hostName,
    this.hostImageUrl,
  });

  EventModel copyWith({
    String? id,
    String? title,
    String? location,
    String? date,
    String? timeRange,
    String? fullAddress,
    String? description,
    String? imageUrl,
    List<AttendeeModel>? attendees,
    int? attendeeCount,
    int? maxAttendees,
    List<String>? languages,
    String? category,
    bool? isBookmarked,
    bool? isMyEvent,
    String? hostName,
    String? hostImageUrl,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      date: date ?? this.date,
      timeRange: timeRange ?? this.timeRange,
      fullAddress: fullAddress ?? this.fullAddress,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      attendees: attendees ?? this.attendees,
      attendeeCount: attendeeCount ?? this.attendeeCount,
      maxAttendees: maxAttendees ?? this.maxAttendees,
      languages: languages ?? this.languages,
      category: category ?? this.category,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isMyEvent: isMyEvent ?? this.isMyEvent,
      hostName: hostName ?? this.hostName,
      hostImageUrl: hostImageUrl ?? this.hostImageUrl,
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
