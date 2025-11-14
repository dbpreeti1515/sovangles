import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';

class ChatScreenController extends GetxController {
  // -----------------------Controllers----------------------
  final AlertController alertController = Get.put(AlertController());

  // -----------------------Variables----------------------
  final RxInt _selectedTab = 0.obs;

  // -----------------------Getters----------------------
  int get selectedTab => _selectedTab.value;

  // -----------------------Methods----------------------
  void changeTab(int index) {
    _selectedTab.value = index;
  }
}
