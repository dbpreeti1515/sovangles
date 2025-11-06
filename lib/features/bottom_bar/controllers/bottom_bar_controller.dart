import 'package:get/get.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class BottomBarController extends GetxController {
  // Observable variable for current tab index
  final RxInt _currentIndex = 0.obs;

  // Getter for current index
  int get currentIndex => _currentIndex.value;

  // Method to change tab
  void changeTab(int index) {
    if (index >= 0 && index <= 4) {
      _currentIndex.value = index;
    }
  }

  // Method to get current tab name
  String get currentTabName {
    switch (_currentIndex.value) {
      case 0:
        return AppStrings.home;
      case 1:
        return AppStrings.routes;
      case 2:
        return AppStrings.sos;
      case 3:
        return AppStrings.reports;
      case 4:
        return AppStrings.profile;
      default:
        return AppStrings.home;
    }
  }

  // Method to check if a specific tab is selected
  bool isTabSelected(int index) {
    return _currentIndex.value == index;
  }
}
