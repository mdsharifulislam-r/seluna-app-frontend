import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/features/notifications/presentation/controller/notification_settings_controller.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

class _Repo extends ProfileRepository {
  Map<String, dynamic>? sent;

  @override
  Future<UserProfile> getProfile() async => throw Exception('offline');

  @override
  Future<NotificationSettings> updateNotificationSettings(
    Map<String, dynamic> settings,
  ) async {
    sent = settings;
    return NotificationSettings.fromJson(settings);
  }
}

void main() {
  late _Repo repo;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
  });

  setUp(() async {
    Get.testMode = true;
    await SharedPreferencesService.instance.clear();

    Get.put<SharedPreferencesService>(SharedPreferencesService.instance);
    repo = _Repo();
    Get.put<ProfileRepository>(repo);
  });

  tearDown(Get.reset);

  test('a saved switch is sent and kept in shared preferences', () async {
    final c = Get.put(NotificationSettingsController());

    c.toggleMessages(false);
    await Future<void>.delayed(Duration.zero);

    expect(repo.sent?['messages'], isFalse);
    expect(SharedPreferencesService.instance.getBool('notif_settings_messages'),
        isFalse);
  });

  test('signing out forgets the cached settings', () async {
    final storage = SharedPreferencesService.instance;
    await storage.setBool('notif_settings_messages', false);
    await storage.setString('profile_photos', 'http://x/a.jpg');

    await storage.clearUser();

    expect(storage.getBool('notif_settings_messages'), isNull);
    expect(storage.getString('profile_photos'), isNull);
  });
}
