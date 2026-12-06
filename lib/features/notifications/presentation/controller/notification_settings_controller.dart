import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class NotificationSettingsController extends BaseController {
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();

  // Settings states
  final RxBool allNotifications = true.obs;
  final RxBool matches = true.obs;
  final RxBool messages = true.obs;
  final RxBool events = true.obs;
  final RxBool offersUpdates = true.obs;
  final RxBool emailNotifications = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _fetchRemoteSettings();
  }

  void _loadSettings() {
    allNotifications.value = _storage.getBool('notif_settings_all') ?? true;
    matches.value = _storage.getBool('notif_settings_matches') ?? true;
    messages.value = _storage.getBool('notif_settings_messages') ?? true;
    events.value = _storage.getBool('notif_settings_events') ?? true;
    offersUpdates.value = _storage.getBool('notif_settings_offers') ?? true;
    emailNotifications.value = _storage.getBool('notif_settings_email') ?? true;
  }

  Future<void> _fetchRemoteSettings() async {
    try {
      final profile = await _profileRepository.getProfile();
      final ns = profile.notificationSettings;
      allNotifications.value = ns.all;
      matches.value = ns.matches;
      messages.value = ns.messages;
      events.value = ns.events;
      offersUpdates.value = ns.offerAndUpdates;
      emailNotifications.value = ns.emailNotifications;

      _storage.setBool('notif_settings_all', ns.all);
      _storage.setBool('notif_settings_matches', ns.matches);
      _storage.setBool('notif_settings_messages', ns.messages);
      _storage.setBool('notif_settings_events', ns.events);
      _storage.setBool('notif_settings_offers', ns.offerAndUpdates);
      _storage.setBool('notif_settings_email', ns.emailNotifications);
    } catch (e) {
      debugPrint('Failed to fetch remote notification settings: $e');
    }
  }

  Future<void> _syncRemoteSettings() async {
    try {
      await _profileRepository.updateNotificationSettings({
        'all_notifications': allNotifications.value,
        'matches': matches.value,
        'messages': messages.value,
        'events': events.value,
        'offer_and_updates': offersUpdates.value,
        'email_notifications': emailNotifications.value,
      });
    } catch (e) {
      debugPrint('Failed to sync notification settings remotely: $e');
    }
  }

  void toggleAllNotifications(bool val) {
    allNotifications.value = val;
    _storage.setBool('notif_settings_all', val);

    matches.value = val;
    messages.value = val;
    events.value = val;
    offersUpdates.value = val;

    _storage.setBool('notif_settings_matches', val);
    _storage.setBool('notif_settings_messages', val);
    _storage.setBool('notif_settings_events', val);
    _storage.setBool('notif_settings_offers', val);

    _syncRemoteSettings();
  }

  void toggleMatches(bool val) {
    matches.value = val;
    _storage.setBool('notif_settings_matches', val);
    _checkAllNotificationsState();
    _syncRemoteSettings();
  }

  void toggleMessages(bool val) {
    messages.value = val;
    _storage.setBool('notif_settings_messages', val);
    _checkAllNotificationsState();
    _syncRemoteSettings();
  }

  void toggleEvents(bool val) {
    events.value = val;
    _storage.setBool('notif_settings_events', val);
    _checkAllNotificationsState();
    _syncRemoteSettings();
  }

  void toggleOffersUpdates(bool val) {
    offersUpdates.value = val;
    _storage.setBool('notif_settings_offers', val);
    _checkAllNotificationsState();
    _syncRemoteSettings();
  }

  void toggleEmailNotifications(bool val) {
    emailNotifications.value = val;
    _storage.setBool('notif_settings_email', val);
    _syncRemoteSettings();
  }

  void _checkAllNotificationsState() {
    final anyEnabled = matches.value ||
        messages.value ||
        events.value ||
        offersUpdates.value;
    if (anyEnabled != allNotifications.value) {
      allNotifications.value = anyEnabled;
      _storage.setBool('notif_settings_all', anyEnabled);
    }
  }
}
