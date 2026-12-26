import 'dart:convert';

import 'package:geocoding/geocoding.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

/// The position the user last fetched from the menu. Only one is kept.
class SavedLocation {
  const SavedLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  /// Cleared with the other "profile_" values when the user signs out.
  static const String storageKey = 'profile_current_location';

  final String name;
  final double latitude;
  final double longitude;

  static SavedLocation? read(SharedPreferencesService storage) {
    final raw = storage.getString(storageKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return SavedLocation(
        name: j['name'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Replaces whatever was saved before.
  Future<void> save(SharedPreferencesService storage) => storage.setString(
        storageKey,
        jsonEncode({
          'name': name,
          'latitude': latitude,
          'longitude': longitude,
        }),
      );

  /// Joins address parts without repeats. Some phones already give the whole
  /// address as the street.
  static String shortAddress(Iterable<String?> parts) {
    final kept = <String>[];
    for (final part in parts) {
      for (final piece in (part ?? '').split(',')) {
        final text = piece.trim();
        if (text.isEmpty) continue;
        final lower = text.toLowerCase();
        if (kept.any((k) => k.toLowerCase().contains(lower))) continue;
        kept.add(text);
      }
    }
    return kept.join(', ');
  }

  /// A short address for the position, or a fallback when the phone cannot
  /// name it (for example without internet).
  static Future<String> nameFor(double latitude, double longitude) async {
    try {
      final marks = await Geocoding()
          .placemarkFromCoordinates(latitude, longitude)
          .timeout(const Duration(seconds: 8));
      final p = marks.first;
      final address = shortAddress([
        p.street,
        p.subLocality,
        p.locality,
        p.country,
      ]);
      if (address.isNotEmpty) return address;
    } catch (_) {
      // Fall through to the generic name.
    }
    return 'Location name not available';
  }
}
