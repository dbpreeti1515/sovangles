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

  // Method to check if a specific tab is selected
  bool isTabSelected(int index) {
    return _currentIndex.value == index;
  }
}
