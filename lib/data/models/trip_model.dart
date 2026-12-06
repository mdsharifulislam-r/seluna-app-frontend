import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';

class Trip {
  final String id;
  final String name;
  final String description;
  final String city;
  final String country;
  final String status;
  final String? coverImage;
  final bool isPublic;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String> travelType;
  final List<String> lookingFor;
  final String? userId;
  final UserMini? user;

  Trip({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.country,
    required this.status,
    this.coverImage,
    required this.isPublic,
    this.startDate,
    this.endDate,
    required this.travelType,
    required this.lookingFor,
    this.userId,
    this.user,
  });

  String? get resolvedCoverImageUrl => ApiConstants.resolveMediaUrl(coverImage);

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        city: j['city'] as String? ?? '',
        country: j['country'] as String? ?? '',
        status: j['status'] as String? ?? 'active',
        coverImage: j['cover_image'] as String?,
        isPublic: j['is_public'] == true,
        startDate: j['start_date'] != null
            ? DateTime.tryParse(j['start_date'].toString())
            : null,
        endDate: j['end_date'] != null
            ? DateTime.tryParse(j['end_date'].toString())
            : null,
        travelType: (j['travel_type'] as List?)?.map((e) => '$e').toList() ?? [],
        lookingFor: (j['looking_for'] as List?)?.map((e) => '$e').toList() ?? [],
        userId: j['user'] is String ? j['user'] as String : null,
        user: j['user'] is Map<String, dynamic>
            ? UserMini.fromJson(j['user'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'description': description,
        'city': city,
        'country': country,
        'status': status,
        if (coverImage != null) 'cover_image': coverImage,
        'is_public': isPublic,
        if (startDate != null) 'start_date': startDate!.toIso8601String(),
        if (endDate != null) 'end_date': endDate!.toIso8601String(),
        'travel_type': travelType,
        'looking_for': lookingFor,
      };
}

/// Helper to build multipart entries for POST /trip and PUT /trip/:id
List<MapEntry<String, String>> tripFields({
  required String name,
  required String description,
  required String city,
  required String country,
  required String startDate,
  required String endDate,
  required List<String> travelType,
  required List<String> lookingFor,
  required bool isPublic,
}) =>
    [
      MapEntry('name', name),
      MapEntry('description', description),
      MapEntry('city', city),
      MapEntry('country', country),
      MapEntry('start_date', startDate),
      MapEntry('end_date', endDate),
      MapEntry('is_public', '$isPublic'),
      ...travelType.map((v) => MapEntry('travel_type[]', v)),
      ...lookingFor.map((v) => MapEntry('looking_for[]', v)),
    ];
