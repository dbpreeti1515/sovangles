import 'package:get/get.dart';

class ReportsController extends GetxController {
  // Selected tab: 0 = General Area, 1 = Metro Station
  final RxInt selectedTab = 0.obs;

  // Selected incident types
  final RxSet<String> selectedIncidentTypes = <String>{}.obs;

  // Metro station specific fields
  final RxSet<String> selectedMetroLocations = <String>{}.obs;
  final RxDouble severityLevel = 0.0.obs;

  // Form fields
  final RxString location = ''.obs;
  final RxString description = ''.obs;
  final RxString selectedImagePath = ''.obs;

  // Methods
  void changeTab(int index) {
    selectedTab.value = index;
  }

  void toggleIncidentType(String type) {
    if (selectedIncidentTypes.contains(type)) {
      // Deselect if already selected
      selectedIncidentTypes.remove(type);
    } else {
      // Clear all previous selections and select only this one
      selectedIncidentTypes.clear();
      selectedIncidentTypes.add(type);
    }
  }

  bool isIncidentTypeSelected(String type) {
    return selectedIncidentTypes.contains(type);
  }

  void toggleMetroLocation(String location) {
    if (selectedMetroLocations.contains(location)) {
      // Deselect if already selected
      selectedMetroLocations.remove(location);
    } else {
      // Clear all previous selections and select only this one
      selectedMetroLocations.clear();
      selectedMetroLocations.add(location);
    }
  }

  bool isMetroLocationSelected(String location) {
    return selectedMetroLocations.contains(location);
  }

  void setSeverityLevel(double level) {
    severityLevel.value = level;
  }

  void setLocation(String loc) {
    location.value = loc;
  }

  void setDescription(String desc) {
    description.value = desc;
  }

  void setImagePath(String? path) {
    selectedImagePath.value = path ?? '';
  }

  void submitReport() {}
}
