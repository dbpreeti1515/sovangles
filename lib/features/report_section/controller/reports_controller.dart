import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/features/common/controllers/incident_type_controller.dart';
import 'package:sovangels/features/report_section/repository/report_repo.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

// enum ReportCategory { general, metro, createIncident }

class ReportsController extends GetxController {
  // ******************* Dependency Injection *******************
  final IncidentTypeController incidentTypeController = Get.put(
    IncidentTypeController(),
  );
  // ---------------------------- Dependency Injection ------------------------------
  final ImagePicker imagePicker = ImagePicker();

  // *************************** Text Editing Controllers ***************************
  final TextEditingController descriptionController = TextEditingController();

  // --------------------------- Rx Variables ------------------------------
  final RxInt selectedTab = 0.obs;
  late final PageController pageController;
  final RxList<String> selectedIncidentTypes =
      <String>[].obs; // Selected incident types (multiple selections allowed)

  final RxSet<String> selectedMetroLocations =
      <String>{}.obs; // Metro station specific fields

  final RxString location = ''.obs;
  final RxDouble locationLat = 0.0.obs;
  final RxDouble locationLng = 0.0.obs;

  final RxList<XFile> selectedAreaImages =
      <XFile>[].obs; // Image list for General Area Incident

  final RxString selectedAreaImagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: selectedTab.value);
  }

  @override
  void onClose() {
    pageController.dispose();
    log('pageController disposed');
    super.onClose();
  }

  // Change tab and animate page view unless change came from page swipe.
  void changeTab(int index, {bool fromPage = false}) {
    selectedTab.value = index;
    if (!fromPage) {
      clearControllers();
      location.value = '';
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void onPageChanged(int index) {
    clearControllers();
    changeTab(index, fromPage: true);
  }

  void toggleIncidentType(String type) {
    if (selectedIncidentTypes.contains(type)) {
      selectedIncidentTypes.remove(type);
    } else {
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

  void setLocation(String loc, {double? lat, double? lng}) {
    location.value = loc;
    if (lat != null) locationLat.value = lat;
    if (lng != null) locationLng.value = lng;
    log('location*********************************: $loc');
    log('lat: ${locationLat.value}, lng: ${locationLng.value}');
  }

  // ---------------------------- Image Picker ------------------------------
  Future<void> pickImages(ImageSource source) async {
    try {
      RxList<XFile> targetList;
      RxString targetPath;
      targetList = selectedAreaImages;
      targetPath = selectedAreaImagePath;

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
  void removeImage(int index) {
    selectedAreaImages.removeAt(index);
  }

  // ***************************** Dependency Injection *****************************
  final ReportRepo reportRepo = ReportRepo();

  // ---------------------------- Api Calls ------------------------------

  Future<void> createGeneralIncidentReport({
    required BuildContext context,
  }) async {
    try {
      context.loaderOverlay.show();

      /// ✅ BODY (MATCH BACKEND EXACTLY)
      final Map<String, String> body = {
        'category': 'general',
        'location[coordinates][0]': locationLng.value.toString(),
        'location[coordinates][1]': locationLat.value.toString(),
        'description': descriptionController.text,
      };

      /// ✅ incidentType ARRAY
      for (int i = 0; i < selectedIncidentTypes.length; i++) {
        body['incidentType[$i]'] = selectedIncidentTypes[i];
        log('incidentType[$i] => ${selectedIncidentTypes[i]}');
      }

      /// ✅ FILES (MULTIPLE FILES UNDER ONE KEY)
      final Map<String, List<XFile>> files = {
        'photoEvidence': selectedAreaImages,
      };

      log('BODY => $body');
      log('FILES => ${selectedAreaImages.map((e) => e.path).toList()}');

      final response = await reportRepo.addReport(body, files);

      if (response['status'] == true) {
        final bottomBarController = Get.find<BottomBarController>();
        Fluttertoast.showToast(msg: response['message']);
        Future.delayed(const Duration(seconds: 1), () {
          bottomBarController.changeTab(0);
        });
      }
    } catch (e, st) {
      log("❌ Error creating incident report: $e");
      log("❌ Stack trace: $st");
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  Future<void> createMetroIncidentReport({
    required BuildContext context,
  }) async {
    try {
      context.loaderOverlay.show();
      final String incidentArea = selectedMetroLocations.join(
        ', ',
      ); // "Platform" or "Platform, Gate 2"
      final Map<String, String> body = {
        'category': 'metro',
        'incidentArea': incidentArea,
        'location[coordinates][0]': locationLng.value.toString(),
        'location[coordinates][1]': locationLat.value.toString(),
        'description': descriptionController.text,
      };

      /// ✅ incidentType ARRAY
      for (int i = 0; i < selectedIncidentTypes.length; i++) {
        body['incidentType[$i]'] = selectedIncidentTypes[i];
      }

      /// ✅ FILES (MULTIPLE FILES UNDER ONE KEY)
      final Map<String, List<XFile>> files = {
        'photoEvidence': selectedAreaImages,
      };

      log('BODY => $body');
      log('FILES => ${selectedAreaImages.map((e) => e.path).toList()}');

      final response = await reportRepo.addReport(body, files);

      if (response['status'] == true) {
        final bottomBarController = Get.find<BottomBarController>();
        Fluttertoast.showToast(msg: response['message']);
        Future.delayed(const Duration(seconds: 1), () {
          bottomBarController.changeTab(0);
        });
      }
    } catch (e, st) {
      log("❌ Error creating incident report: $e");
      log("❌ Stack trace: $st");
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  // create incident report for map screen
  Future<bool> createMapIncidentReport({
    required BuildContext context,
    String? lat,
    String? lng,
  }) async {
    try {
      context.loaderOverlay.show();

      final Map<String, String> body = {
        'category': 'general',
        'location[coordinates][0]': lat ?? locationLng.value.toString(),
        'location[coordinates][1]': lng ?? locationLat.value.toString(),
        'description': descriptionController.text,
      };

      for (int i = 0; i < selectedIncidentTypes.length; i++) {
        body['incidentType[$i]'] = selectedIncidentTypes[i];
      }

      final Map<String, List<XFile>> files = {
        'photoEvidence': selectedAreaImages,
      };

      final response = await reportRepo.addReport(body, files);

      /// ✅ SHOW BACKEND MESSAGE (SUCCESS OR FAILURE)
      final String message =
          response['message']?.toString() ?? "Something went wrong";

      Fluttertoast.showToast(msg: message);

      if (response['status'] == true) {
        return true;
      }

      return false;
    } catch (e, st) {
      log("❌ Error creating incident report: $e");
      log("❌ Stack trace: $st");

      Fluttertoast.showToast(msg: "Unable to submit report. Please try again.");

      return false;
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  // ************************************ Clear Controllers ************************************
  void clearControllers() {
    selectedIncidentTypes.clear();
    selectedMetroLocations.clear();
    location.value = '';
    locationLat.value = 0.0;
    locationLng.value = 0.0;
    descriptionController.clear();
    selectedAreaImages.clear();
  }

  // ---------------------------- Validate Metro Incident Form ------------------------------
  String? validateMetroIncidentForm(BuildContext context) {
    if (locationLat.value == 0 || locationLng.value == 0) {
      return AppStrings.pleaseSelectLocation(context);
    }

    if (selectedMetroLocations.isEmpty) {
      return AppStrings.pleaseSelectIncidentArea(context);
    }

    if (selectedIncidentTypes.isEmpty) {
      return AppStrings.pleaseSelectIncidentType(context);
    }
    if (descriptionController.text.trim().isEmpty) {
      return AppStrings.pleaseEnterDescription(context);
    }
    if (selectedAreaImages.isEmpty) {
      return AppStrings.pleaseSelectPhotoEvidence(context);
    }

    return null; // ✅ VALID
  }

  String? validateGeneralIncidentForm(
    BuildContext context, {
    bool isMap = false,
  }) {
    if (locationLat.value == 0 || locationLng.value == 0) {
      return isMap ? AppStrings.pleaseSelectLocation(context) : null;
    }
    if (descriptionController.text.trim().isEmpty) {
      return AppStrings.pleaseEnterDescription(context);
    }
    if (selectedIncidentTypes.isEmpty) {
      return AppStrings.pleaseSelectIncidentType(context);
    }
    if (descriptionController.text.trim().isEmpty) {
      return AppStrings.pleaseEnterDescription(context);
    }
    if (selectedAreaImages.isEmpty) {
      return AppStrings.pleaseSelectPhotoEvidence(context);
    }

    return null;
  }
}
