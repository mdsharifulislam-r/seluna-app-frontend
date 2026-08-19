class PlaceModel {
  final String id;
  final String name;
  final String location;
  final String? fullAddress;
  final String? distance;
  final double rating;
  final int? reviewCount;
  final String price;
  final String imageUrl;
  final List<String> gallery;
  final String? description;
  final String? openingHours;
  final String? phone;
  final String? website;
  final List<String> facilities;
  final List<ReviewModel> reviews;
  final bool isBookmarked;
  final String category;

  PlaceModel({
    required this.id,
    required this.name,
    required this.location,
    this.fullAddress,
    this.distance,
    required this.rating,
    this.reviewCount,
    required this.price,
    required this.imageUrl,
    this.gallery = const [],
    this.description,
    this.openingHours,
    this.phone,
    this.website,
    this.facilities = const [],
    this.reviews = const [],
    this.isBookmarked = false,
    required this.category,
  });

  PlaceModel copyWith({
    String? id,
    String? name,
    String? location,
    String? fullAddress,
    String? distance,
    double? rating,
    int? reviewCount,
    String? price,
    String? imageUrl,
    List<String>? gallery,
    String? description,
    String? openingHours,
    String? phone,
    String? website,
    List<String>? facilities,
    List<ReviewModel>? reviews,
    bool? isBookmarked,
    String? category,
  }) {
    return PlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      fullAddress: fullAddress ?? this.fullAddress,
      distance: distance ?? this.distance,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      gallery: gallery ?? this.gallery,
      description: description ?? this.description,
      openingHours: openingHours ?? this.openingHours,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      facilities: facilities ?? this.facilities,
      reviews: reviews ?? this.reviews,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      category: category ?? this.category,
    );
  }
}

class ReviewModel {
  final String userName;
  final String? userImageUrl;
  final double rating;
  final DateTime date;
  final String comment;
  final List<String> photos;

  ReviewModel({
    required this.userName,
    this.userImageUrl,
    required this.rating,
    required this.date,
    required this.comment,
    this.photos = const [],
  });
}
