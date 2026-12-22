import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

class _Repo extends ProfileRepository {
  _Repo(this.verified);
  final bool verified;

  @override
  Future<UserProfile> getProfile() async => UserProfile.fromJson({
        '_id': 'u1',
        'identity_verified': verified,
        'date_of_birth': '1997-04-12T00:00:00.000Z',
      });
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
  });

  tearDown(Get.reset);

  for (final verified in [true, false]) {
    test('date of birth locked after verification: $verified', () async {
      Get.testMode = true;
      Get.put<SharedPreferencesService>(SharedPreferencesService.instance);
      Get.put<ProfileRepository>(_Repo(verified));

      final controller = Get.put(ProfileController());
      await controller.fetchRemoteProfile();

      expect(controller.isDobLocked, verified);
      expect(controller.dobController.text, '1997-04-12');
    });
  }
}
