import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ReportsController extends GetxController {
  // ---------------------------- Dependency Injection ------------------------------
  final ImagePicker imagePicker = ImagePicker();

  // --------------------------- Rx Variables ------------------------------
  final RxInt selectedTab = 0.obs;
  final RxSet<String> selectedIncidentTypes =
      <String>{}.obs; // Selected incident types

  final RxSet<String> selectedMetroLocations =
      <String>{}.obs; // Metro station specific fields
  final RxDouble severityLevel = 0.0.obs;

  final RxString location = ''.obs;
  final RxString description = ''.obs;

  final RxList<XFile> selectedGeneralAreaImages = <XFile>[].obs;
  final RxList<XFile> selectedMetroStationImages = <XFile>[].obs;
  final RxString selectedGeneralAreaImagePath = ''.obs;
  final RxString selectedMetroStationImagePath = ''.obs;

  // --------------------------- Methods ------------------------------

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void toggleIncidentType(String type) {
    if (selectedIncidentTypes.contains(type)) {
      selectedIncidentTypes.remove(type);
    } else {
      selectedIncidentTypes.clear();
      selectedIncidentTypes.add(type);
    }
  }

  bool isIncidentTypeSelected(String type) {
    return selectedIncidentTypes.contains(type);
  }

  void toggleMetroLocation(String location) {
    if (selectedMetroLocations.contains(location)) {
      selectedMetroLocations.remove(location);
    } else {
      selectedMetroLocations.clear();
      selectedMetroLocations.add(location);
    }
  }

  bool isMetroLocationSelected(String location) {
    return selectedMetroLocations.contains(location);
  }

  void setLocation(String loc) {
    location.value = loc;
  }

  // ---------------------------- Image Picker ------------------------------
  Future<void> pickImages(ImageSource source, {required bool isMetro}) async {
    try {
      final targetList = isMetro
          ? selectedMetroStationImages
          : selectedGeneralAreaImages;

      final targetPath = isMetro
          ? selectedMetroStationImagePath
          : selectedGeneralAreaImagePath;

      if (source == ImageSource.camera) {
        final XFile? image = await imagePicker.pickImage(
          source: ImageSource.camera,
        );
        if (image != null) {
          targetList.add(image);
          targetPath.value = image.path;
        }
      } else {
        final List<XFile> images = await imagePicker.pickMultiImage();

        if (images.isNotEmpty) {
          targetList.addAll(images);
          targetPath.value = images.first.path;
        }
      }
    } catch (e) {
      print("Image pick error: $e");
    }
  }

  // Remove specific image
  void removeImage(int index, {required bool isMetro}) {
    if (isMetro) {
      selectedMetroStationImages.removeAt(index);
    } else {
      selectedGeneralAreaImages.removeAt(index);
    }
  }

  void submitReport() {}
}
