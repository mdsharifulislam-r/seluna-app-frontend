import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class BlockedMembersController extends BaseController {
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();
  final RxList<BlockedMemberItem> blockedMembersList = <BlockedMemberItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadBlockedMembers();
  }

  Future<void> _loadBlockedMembers() async {
    try {
      await runWithLoading(() async {
        final list = await _profileRepository.getBlockedMembers();
        blockedMembersList.assignAll(list);
      });
    } catch (e) {
      // Empty state will display gracefully
    }
  }

  Future<void> unblockMember(int index) async {
    if (index >= 0 && index < blockedMembersList.length) {
      final member = blockedMembersList[index];
      try {
        await _profileRepository.toggleBlockUser(member.blockedUserId);
        blockedMembersList.removeAt(index);

        CommonSnackbar.showSuccess(
          title: "Success",
          message: "${member.name} has been unblocked",
        );
      } catch (e) {
        CommonSnackbar.showError(
          title: "Unblock Failed",
          message: e.toString(),
        );
      }
    }
  }
}
