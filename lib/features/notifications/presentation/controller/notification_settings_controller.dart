import 'package:get/get.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class NotificationSettingsController extends BaseController {
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();

  // Settings states
  final RxBool allNotifications = true.obs;
  final RxBool matches = true.obs;
  final RxBool messages = true.obs;
  final RxBool events = true.obs;
  final RxBool offersUpdates = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    allNotifications.value = _storage.getBool('notif_settings_all') ?? true;
    matches.value = _storage.getBool('notif_settings_matches') ?? true;
    messages.value = _storage.getBool('notif_settings_messages') ?? true;
    events.value = _storage.getBool('notif_settings_events') ?? true;
    offersUpdates.value = _storage.getBool('notif_settings_offers') ?? true;
  }

  void toggleAllNotifications(bool val) {
    allNotifications.value = val;
    _storage.setBool('notif_settings_all', val);

    // If turn off all, disable all subclasses
    matches.value = val;
    messages.value = val;
    events.value = val;
    offersUpdates.value = val;

    _storage.setBool('notif_settings_matches', val);
    _storage.setBool('notif_settings_messages', val);
    _storage.setBool('notif_settings_events', val);
    _storage.setBool('notif_settings_offers', val);
  }

  void toggleMatches(bool val) {
    matches.value = val;
    _storage.setBool('notif_settings_matches', val);
    _checkAllNotificationsState();
  }

  void toggleMessages(bool val) {
    messages.value = val;
    _storage.setBool('notif_settings_messages', val);
    _checkAllNotificationsState();
  }

  void toggleEvents(bool val) {
    events.value = val;
    _storage.setBool('notif_settings_events', val);
    _checkAllNotificationsState();
  }

  void toggleOffersUpdates(bool val) {
    offersUpdates.value = val;
    _storage.setBool('notif_settings_offers', val);
    _checkAllNotificationsState();
  }

  void _checkAllNotificationsState() {
    // If any subclass is enabled, enable allNotifications, otherwise if all subclasses are disabled, disable allNotifications
    final anyEnabled = matches.value || messages.value || events.value || offersUpdates.value;
    if (anyEnabled != allNotifications.value) {
      allNotifications.value = anyEnabled;
      _storage.setBool('notif_settings_all', anyEnabled);
    }
  }
}
