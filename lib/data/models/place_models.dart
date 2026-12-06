import 'package:travel_seluna_app/utils/constants/api_constants.dart';

class PlacePhoto {
  final String name;
  final String url;
  final String thumbnail;
  final int? width;
  final int? height;

  PlacePhoto(this.name, this.url, this.thumbnail, this.width, this.height);

  String get resolvedUrl => ApiConstants.resolveMediaUrl(url) ?? url;
  String get resolvedThumbnail =>
      ApiConstants.resolveMediaUrl(thumbnail) ?? thumbnail;

  factory PlacePhoto.fromJson(Map<String, dynamic> j) => PlacePhoto(
        j['name'] as String? ?? '',
        j['url'] as String? ?? '',
        j['thumbnail'] as String? ?? '',
        (j['width'] as num?)?.toInt(),
        (j['height'] as num?)?.toInt(),
      );
}

class PlaceItem {
  final String id;
  final String name;
  final String type;
  final String? primaryType;
  final String? address;
  final String? city;
  final String? priceLevel;
  final String? priceLabel;
  final String? image;
  final String? googleMapsUri;
  final double lat;
  final double lng;
  final double? distanceKm;
  final double? rating;
  final int reviewCount;
  final bool? openNow;
  final List<PlacePhoto> photos;
  final Map<String, bool?> amenities;
  final List<String> facilities;

  PlaceItem({
    required this.id,
    required this.name,
    required this.type,
    this.primaryType,
    this.address,
    this.city,
    this.priceLevel,
    this.priceLabel,
    this.image,
    this.googleMapsUri,
    required this.lat,
    required this.lng,
    this.distanceKm,
    this.rating,
    required this.reviewCount,
    this.openNow,
    required this.photos,
    required this.amenities,
    required this.facilities,
  });

  String? get resolvedImageUrl => ApiConstants.resolveMediaUrl(image);

  factory PlaceItem.fromJson(Map<String, dynamic> j) {
    final loc = j['location'] is Map<String, dynamic>
        ? j['location'] as Map<String, dynamic>
        : <String, dynamic>{};

    return PlaceItem(
      id: (j['id'] ?? j['_id'] ?? '') as String,
      name: j['name'] as String? ?? '',
      type: j['type'] as String? ?? '',
      primaryType: j['primary_type'] as String?,
      address: j['address'] as String?,
      city: j['city'] as String?,
      priceLevel: j['price_level'] as String?,
      priceLabel: j['price_label'] as String?,
      image: j['image'] as String?,
      googleMapsUri: j['google_maps_uri'] as String?,
      lat: (loc['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (loc['lng'] as num?)?.toDouble() ?? 0.0,
      distanceKm: (j['distance_km'] as num?)?.toDouble(),
      rating: (j['rating'] as num?)?.toDouble(),
      reviewCount: (j['review_count'] as num?)?.toInt() ?? 0,
      openNow: j['open_now'] as bool?,
      photos: ((j['photos'] as List?) ?? const [])
          .map((e) => PlacePhoto.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      amenities: (j['amenities'] is Map)
          ? Map<String, bool?>.from(
              (j['amenities'] as Map).map(
                (k, v) => MapEntry('$k', v as bool?),
              ),
            )
          : const {},
      facilities: (j['facilities'] as List?)?.map((e) => '$e').toList() ?? [],
    );
  }
}

class PlaceListResult {
  final List<PlaceItem> places;
  final String? nextPageToken;

  PlaceListResult(this.places, this.nextPageToken);

  factory PlaceListResult.fromJson(Map<String, dynamic> j) => PlaceListResult(
        ((j['places'] ?? j['data']) as List?)
                ?.map((e) => PlaceItem.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
        j['nextPageToken'] as String?,
      );
}

class PlaceFilterItem {
  final String key;
  final String label;

  PlaceFilterItem({required this.key, required this.label});

  factory PlaceFilterItem.fromJson(Map<String, dynamic> j) => PlaceFilterItem(
        key: j['key'] as String? ?? '',
        label: j['label'] as String? ?? '',
      );
}

class PlaceFilters {
  final List<PlaceFilterItem> types;
  final List<PlaceFilterItem> amenities;
  final List<PlaceFilterItem> priceLevels;
  final List<double> ratings;
  final List<PlaceFilterItem> sort;

  PlaceFilters({
    required this.types,
    required this.amenities,
    required this.priceLevels,
    required this.ratings,
    required this.sort,
  });

  factory PlaceFilters.fromJson(Map<String, dynamic> j) => PlaceFilters(
        types: ((j['types'] as List?) ?? [])
            .map((e) => PlaceFilterItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        amenities: ((j['amenities'] as List?) ?? [])
            .map((e) => PlaceFilterItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        priceLevels: ((j['price_levels'] as List?) ?? [])
            .map((e) => PlaceFilterItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        ratings: ((j['ratings'] as List?) ?? [])
            .map((e) => (e as num).toDouble())
            .toList(),
        sort: ((j['sort'] as List?) ?? [])
            .map((e) => PlaceFilterItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
