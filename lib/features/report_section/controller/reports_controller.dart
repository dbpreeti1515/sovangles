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

  final RxList<XFile> selectedImages = <XFile>[].obs;
  final RxString selectedImagePath = ''.obs;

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

  void setLocation(String loc) {
    location.value = loc;
  }

  // ---------------------------- Image Picker ------------------------------
  Future<void> pickImages(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        // Camera picks ONE image
        final XFile? image = await imagePicker.pickImage(
          source: ImageSource.camera,
        );
        if (image != null) {
          selectedImages.add(image);
          selectedImagePath.value = image.path;
        }
      } else {
        final List<XFile> images = await imagePicker.pickMultiImage();

        if (images.isNotEmpty) {
          selectedImages.addAll(images);
          selectedImagePath.value = images.first.path; // store first image
        }
      }
    } catch (e) {
      print("Image pick error: $e");
    }
  }

  // Remove specific image
  void removeImage(int index) {
    selectedImages.removeAt(index);
  }

  void submitReport() {}
}
