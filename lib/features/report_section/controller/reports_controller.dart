import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

enum ReportCategory { general, metro, createIncident }

class ReportsController extends GetxController {
  // ---------------------------- Dependency Injection ------------------------------
  final ImagePicker imagePicker = ImagePicker();

  // --------------------------- Rx Variables ------------------------------
  final RxInt selectedTab = 0.obs;
  late final PageController pageController;
  final RxSet<String> selectedIncidentTypes =
      <String>{}.obs; // Selected incident types

  final RxSet<String> selectedMetroLocations =
      <String>{}.obs; // Metro station specific fields
  final RxDouble severityLevel = 0.0.obs;

  final RxString location = ''.obs;
  final RxString description = ''.obs;

  final RxList<XFile> selectedGeneralAreaImages =
      <XFile>[].obs; // Image list for General Area Incident
  final RxList<XFile> selectedMetroStationImages =
      <XFile>[].obs; // Image List for Metro Station
  final RxList<XFile> selectedCreateIncidentImages =
      <XFile>[].obs; // Image List for Create Incident Report

  final RxString selectedGeneralAreaImagePath = ''.obs;
  final RxString selectedMetroStationImagePath = ''.obs;
  final RxString selectedCreateIncidentImagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize PageController with current selectedTab value
    pageController = PageController(initialPage: selectedTab.value);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  // --------------------------- Methods ------------------------------

  // Change tab and animate page view unless change came from page swipe.
  void changeTab(int index, {bool fromPage = false}) {
    selectedTab.value = index;
    location.value = '';
    if (!fromPage) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void onPageChanged(int index) {
    changeTab(index, fromPage: true);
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
  Future<void> pickImages(
    ImageSource source, {
    required ReportCategory category,
  }) async {
    try {
      RxList<XFile> targetList;
      RxString targetPath;

      switch (category) {
        case ReportCategory.metro:
          targetList = selectedMetroStationImages;
          targetPath = selectedMetroStationImagePath;
          break;
        case ReportCategory.createIncident:
          targetList = selectedCreateIncidentImages;
          targetPath = selectedCreateIncidentImagePath;
          break;
        case ReportCategory.general:
          targetList = selectedGeneralAreaImages;
          targetPath = selectedGeneralAreaImagePath;
          break;
      }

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
      log("Image pick error: $e");
    }
  }

  // Remove specific image
  void removeImage(int index, {required ReportCategory category}) {
    switch (category) {
      case ReportCategory.metro:
        selectedMetroStationImages.removeAt(index);
        break;
      case ReportCategory.createIncident:
        selectedCreateIncidentImages.removeAt(index);
        break;
      case ReportCategory.general:
        selectedGeneralAreaImages.removeAt(index);
        break;
    }
  }

  void submitReport() {}
}
