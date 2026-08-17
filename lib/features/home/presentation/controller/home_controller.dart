import 'package:get/get.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class HomeController extends BaseController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isSwitchOn = false.obs;

  void changeTab(int index) => selectedIndex.value = index;
  void toggleSwitch(bool val) => isSwitchOn.value = val;
}
