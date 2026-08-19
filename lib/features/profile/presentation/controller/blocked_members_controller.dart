import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class BlockedMember {
  final String name;
  final String location;
  final String avatar;

  BlockedMember({
    required this.name,
    required this.location,
    required this.avatar,
  });
}

class BlockedMembersController extends BaseController {
  final RxList<BlockedMember> blockedMembersList = <BlockedMember>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadBlockedMembers();
  }

  void _loadBlockedMembers() {
    // Populate with mock data matching the screenshot
    blockedMembersList.assignAll([
      BlockedMember(
        name: 'Nazmul',
        location: 'Dhaka ,Bangladesh',
        avatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      ),
      BlockedMember(
        name: 'Sudikul',
        location: 'Barishal,Bangladesh',
        avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      ),
      BlockedMember(
        name: 'Mahmud',
        location: 'Mumbai, India',
        avatar: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400',
      ),
      BlockedMember(
        name: 'lisa',
        location: 'Rome, Italy',
        avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      ),
      BlockedMember(
        name: ' Andersson',
        location: 'Stockholm, Sweden',
        avatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      ),
    ]);
  }

  void unblockMember(int index) {
    if (index >= 0 && index < blockedMembersList.length) {
      final member = blockedMembersList[index];
      blockedMembersList.removeAt(index);

      CommonSnackbar.showSuccess(
        title: "Success",
        message: "${member.name} has been unblocked",
      );
    }
  }
}
