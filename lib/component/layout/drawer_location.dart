import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';
import 'package:travel_seluna_app/services/location/saved_location.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

/// Menu section showing the name of the saved current location, with a button
/// that reads the position again and replaces it.
class DrawerLocation extends StatefulWidget {
  const DrawerLocation({super.key, this.nameFor = SavedLocation.nameFor});

  final Future<String> Function(double latitude, double longitude) nameFor;

  @override
  State<DrawerLocation> createState() => _DrawerLocationState();
}

class _DrawerLocationState extends State<DrawerLocation> {
  final SharedPreferencesService _storage =
      Get.find<SharedPreferencesService>();
  final LocationService _location = Get.find<LocationService>();

  late SavedLocation? _saved = SavedLocation.read(_storage);
  LocationIssue? _issue;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Save a position by default, without opening a permission dialog.
    if (_saved == null) _refresh(byUser: false);
  }

  Future<void> _refresh({bool byUser = true}) async {
    if (_loading) return;
    _loading = true;
    _issue = null;
    if (byUser) setState(() {});

    final result = await _location.current(askPermission: byUser);
    if (result.issue == null) {
      final latitude = result.latitude!;
      final longitude = result.longitude!;
      final location = SavedLocation(
        name: await widget.nameFor(latitude, longitude),
        latitude: latitude,
        longitude: longitude,
      );
      await location.save(_storage);
      _saved = location;
      // The coordinates are not shown on screen; debug builds log them.
      if (kDebugMode) {
        debugPrint(
          '[Location] saved latitude=$latitude, longitude=$longitude, '
          'name=${location.name}',
        );
      }
    }

    if (!mounted) return;
    setState(() {
      // Only a tap on the button should show a problem.
      _issue = byUser ? result.issue : null;
      _loading = false;
    });
  }

  String get _issueText => switch (_issue!) {
        LocationIssue.denied ||
        LocationIssue.deniedForever =>
          'Location permission is off.',
        LocationIssue.serviceOff => "Your phone's location is turned off.",
        LocationIssue.unavailable => 'Could not read your position. Try again.',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final saved = _saved;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: c.surface3,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, color: c.primary, size: 20.r),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(
                      saved?.name ?? 'Current location not set',
                      color: c.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      textAlign: TextAlign.start,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_issue != null) ...[
            SizedBox(height: 8.h),
            CommonText(
              _issueText,
              color: c.red,
              fontSize: 11,
              textAlign: TextAlign.start,
              maxLines: 2,
            ),
            if (_issue != LocationIssue.unavailable)
              TextButton(
                onPressed: _issue == LocationIssue.serviceOff
                    ? _location.openLocationSettings
                    : _location.openAppSettings,
                child: Text(
                  _issue == LocationIssue.serviceOff
                      ? 'Open location settings'
                      : 'Go to app settings',
                ),
              ),
          ],
          SizedBox(height: 10.h),
          OutlinedButton.icon(
            onPressed: _loading ? null : _refresh,
            style: OutlinedButton.styleFrom(
              foregroundColor: c.primary,
              side: BorderSide(color: c.primary),
            ),
            icon: _loading
                ? SizedBox(
                    width: 14.r,
                    height: 14.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.primary,
                    ),
                  )
                : Icon(Icons.my_location_rounded, size: 16.r),
            label: const Text('Get location'),
          ),
        ],
      ),
    );
  }
}
