import 'package:geolocator/geolocator.dart';

/// Why the current position could not be read.
enum LocationIssue { serviceOff, denied, deniedForever, unavailable }

class LocationResult {
  const LocationResult.at(double this.latitude, double this.longitude)
      : issue = null;
  const LocationResult.failed(LocationIssue this.issue)
      : latitude = null,
        longitude = null;

  final double? latitude;
  final double? longitude;
  final LocationIssue? issue;
}

class LocationService {
  /// The system allows one permission dialog at a time, so callers share it.
  static Future<LocationPermission>? _asking;

  Future<LocationPermission> _permission({required bool ask}) async {
    final current = await Geolocator.checkPermission();
    if (!ask || current != LocationPermission.denied) return current;
    return _asking ??= Geolocator.requestPermission().whenComplete(() {
      _asking = null;
    });
  }

  /// Shows the permission dialog when the app opens, if not answered yet.
  Future<void> askOnLaunch() async {
    try {
      await _permission(ask: true);
    } catch (_) {
      // No location support here; the screens that need it say so.
    }
  }

  /// Reads where the phone is right now.
  Future<LocationResult> current({bool askPermission = true}) async {
    try {
      final permission = await _permission(ask: askPermission);
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult.failed(LocationIssue.deniedForever);
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult.failed(LocationIssue.denied);
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(LocationIssue.serviceOff);
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }
      if (position == null) {
        return const LocationResult.failed(LocationIssue.unavailable);
      }
      return LocationResult.at(position.latitude, position.longitude);
    } catch (_) {
      return const LocationResult.failed(LocationIssue.unavailable);
    }
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
