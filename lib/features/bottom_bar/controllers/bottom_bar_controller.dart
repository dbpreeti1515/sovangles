import 'package:get/get.dart';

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
        return 'Home';
      case 1:
        return 'Routes';
      case 2:
        return 'SOS';
      case 3:
        return 'Reports';
      case 4:
        return 'Profile';
      default:
        return 'Home';
    }
  }

  // Method to check if a specific tab is selected
  bool isTabSelected(int index) {
    return _currentIndex.value == index;
  }
}
