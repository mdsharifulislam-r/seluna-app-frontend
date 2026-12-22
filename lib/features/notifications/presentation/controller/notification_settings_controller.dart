import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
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

  /// Last values the server is known to hold.
  late List<bool> _confirmed;
  bool _saving = false;

  Map<String, RxBool> get _values => {
        'notif_settings_all': allNotifications,
        'notif_settings_matches': matches,
        'notif_settings_messages': messages,
        'notif_settings_events': events,
        'notif_settings_offers': offersUpdates,
        'notif_settings_email': emailNotifications,
      };

  List<bool> get _current => _values.values.map((v) => v.value).toList();

  @override
  void onInit() {
    super.onInit();
    _values.forEach((key, v) => v.value = _storage.getBool(key) ?? true);
    _confirmed = _current;
    _fetchRemoteSettings();
  }

  void _apply(List<bool> values) {
    var i = 0;
    _values.forEach((key, v) {
      v.value = values[i++];
      _storage.setBool(key, v.value);
    });
  }

  Future<void> _fetchRemoteSettings() async {
    try {
      final ns = (await _profileRepository.getProfile()).notificationSettings;
      // Do not overwrite a switch the user is changing right now.
      if (_saving) return;
      _apply([
        ns.all,
        ns.matches,
        ns.messages,
        ns.events,
        ns.offerAndUpdates,
        ns.emailNotifications,
      ]);
      _confirmed = _current;
    } catch (e) {
      debugPrint('Failed to fetch remote notification settings: $e');
    }
  }

  Future<void> _save() async {
    if (_saving) return; // the running loop picks up the newer values
    _saving = true;
    try {
      var sent = <bool>[];
      do {
        sent = _current;
        await _profileRepository.updateNotificationSettings({
          'all_notifications': sent[0],
          'matches': sent[1],
          'messages': sent[2],
          'events': sent[3],
          'offer_and_updates': sent[4],
          'email_notifications': sent[5],
        });
        _confirmed = sent;
      } while (sent.join() != _current.join());
    } catch (e) {
      // Show what is really saved instead of pretending it worked.
      _apply(_confirmed);
      CommonSnackbar.showError(
        title: 'Setting not saved',
        message: e is ApiException
            ? e.toString()
            : 'Please check your connection and try again.',
      );
    } finally {
      _saving = false;
    }
  }

  void _set(RxBool target, bool val) {
    target.value = val;
    if (target != emailNotifications) {
      allNotifications.value =
          matches.value || messages.value || events.value || offersUpdates.value;
    }
    _apply(_current);
    _save();
  }

  void toggleAllNotifications(bool val) {
    _apply([val, val, val, val, val, emailNotifications.value]);
    _save();
  }

  void toggleMatches(bool val) => _set(matches, val);
  void toggleMessages(bool val) => _set(messages, val);
  void toggleEvents(bool val) => _set(events, val);
  void toggleOffersUpdates(bool val) => _set(offersUpdates, val);
  void toggleEmailNotifications(bool val) => _set(emailNotifications, val);
}
