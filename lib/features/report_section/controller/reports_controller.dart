import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/features/common/controllers/incident_type_controller.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/report_section/models/create_report_model.dart';
import 'package:sovangels/features/report_section/repository/report_repo.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class ReportsController extends GetxController {
  // ******************* Dependency Injection *******************
  // Make BottomBarController optional to handle deep link scenarios
  BottomBarController? get bottomBarController {
    if (Get.isRegistered<BottomBarController>()) {
      return Get.find<BottomBarController>();
    }
    return null;
  }

  final MapController mapController = Get.put(MapController());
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
  Future<void> pickImages(ImageSource source, BuildContext context) async {
    try {
      RxList<XFile> targetList = selectedAreaImages;
      RxString targetPath = selectedAreaImagePath;

      const int maxImages = 3;

      // 🚫 Already reached limit
      if (targetList.length >= maxImages) {
        Fluttertoast.showToast(
          msg: AppStrings.maxImageLimitReached(context),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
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
        int remainingSlots = maxImages - targetList.length;

        final List<XFile> images = await imagePicker.pickMultiImage();

        if (images.isEmpty) return;

        if (images.length > remainingSlots) {
          targetList.addAll(images.take(remainingSlots));
          Fluttertoast.showToast(
            msg: AppStrings.maxImageLimitReached(context),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        } else {
          targetList.addAll(images);
        }

        // ✅ Update path to last added image
        targetPath.value = targetList.isNotEmpty ? targetList.last.path : '';
      }
    } catch (e) {
      log("Image pick error: $e");
      Fluttertoast.showToast(
        msg: "Failed to pick image. Please try again.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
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

      final Map<String, String> body = {
        'category': 'general',
        'lng': locationLng.value.toString(),
        'lat': locationLat.value.toString(),
        'description': descriptionController.text,
      };

      // ✅ Snapshot incident types
      final incidentTypes = List<String>.from(selectedIncidentTypes);
      for (int i = 0; i < incidentTypes.length; i++) {
        body['incidentType[$i]'] = incidentTypes[i];
      }

      // ✅ Snapshot images
      final files = {'photoEvidence': List<XFile>.from(selectedAreaImages)};

      log('BODY => $body');
      log('FILES => ${files['photoEvidence']?.map((e) => e.path).toList()}');

      final response = await reportRepo.addReport(body, files);
      final model = CreateReportModel.fromJson(response);

      if (model.status == true) {
        AppBottomSheet.showCustomBottomSheet(
          context,
          imageUrl: AppSvgs.tickIcon,
          title: AppStrings.thankYouForReporting(context),
          message: AppStrings.yourInputMakesSovangelsStrongerStaySafe(context),
          isButtons: false,

          // ✅ Cleanup AFTER sheet closes
          onAutoDismissed: () {
            bottomBarController?.changeTab(0);
            clearControllers();
          },
        );
      } else {
        Fluttertoast.showToast(msg: model.message ?? '');
      }
    } catch (e, st) {
      log("❌ Error creating incident report: $e");
      log("❌ Stack trace: $st");
      Fluttertoast.showToast(
        msg: e.toString().replaceAll('Error during communication', '').trim(),
      );
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  // create incident report for map screen
  Future<void> createMapIncidentReport({
    required BuildContext context,
    String? lat,
    String? lng,
    required String category,
    required RoutePointHit selectedHit,
  }) async {
    try {
      context.loaderOverlay.show();

      final Map<String, String> body = {
        'category': category,
        'lng': lat ?? locationLng.value.toString(),
        'lat': lng ?? locationLat.value.toString(),
        'description': descriptionController.text,
      };

      // ✅ Snapshot incident types
      final incidentTypes = List<String>.from(selectedIncidentTypes);
      for (int i = 0; i < incidentTypes.length; i++) {
        body['incidentType[$i]'] = incidentTypes[i];
      }

      // ✅ Snapshot images
      final files = {'photoEvidence': List<XFile>.from(selectedAreaImages)};

      final response = await reportRepo.addReport(body, files);
      final model = CreateReportModel.fromJson(response);

      if (model.status == true) {
        // Map updates are safe immediately
        mapController.markRouteIncident(selectedHit);
        mapController.addMarker(selectedHit.point);

        AppBottomSheet.showCustomBottomSheet(
          context,
          imageUrl: AppSvgs.tickIcon,
          title: AppStrings.thankYouForReporting(context),
          message: AppStrings.yourInputMakesSovangelsStrongerStaySafe(context),
          isButtons: false,

          // ✅ Cleanup only after sheet closes
          onAutoDismissed: () {
            clearControllers();
          },
        );
      } else {
        Fluttertoast.showToast(msg: model.message ?? '');
      }
    } catch (e, st) {
      log("❌ Error creating incident report: $e");
      log("❌ Stack trace: $st");
      Fluttertoast.showToast(
        msg: e.toString().replaceAll('Error during communication', '').trim(),
      );
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  String _mapMetroLocationToBackendFormat(String localizedLocation) {
    // Normalize the input (trim whitespace)
    final normalized = localizedLocation.trim();

    if (normalized == 'Platform' ||
        normalized == 'Plataforma' ||
        normalized == 'Plateforme') {
      return 'Platform';
    } else if (normalized == 'Entrance / Exit' ||
        normalized == 'Entrance/Exit' ||
        normalized == 'Entrada / Salida' ||
        normalized == 'Entrée / Sortie') {
      return 'Entrance/Exit';
    } else if (normalized == 'Inside the Train' ||
        normalized == 'Dentro del tren' ||
        normalized == 'À l\'intérieur du train') {
      return 'Inside the Train';
    } else if (normalized == 'Stairs' ||
        normalized == 'Escaleras' ||
        normalized == 'Escaliers') {
      return 'Stairs';
    }

    return localizedLocation;
  }

  Future<void> createMetroIncidentReport({
    required BuildContext context,
  }) async {
    try {
      context.loaderOverlay.show();

      // Convert localized strings to backend-expected English format
      final List<String> backendFormattedLocations = selectedMetroLocations
          .map((localized) => _mapMetroLocationToBackendFormat(localized))
          .toList();

      final String incidentArea = backendFormattedLocations.join(', ');

      final Map<String, String> body = {
        'category': 'metro',
        'incidentArea': incidentArea,
        'lng': locationLng.value.toString(),
        'lat': locationLat.value.toString(),
        'description': descriptionController.text,
      };

      /// ✅ Snapshot incident types
      final incidentTypes = List<String>.from(selectedIncidentTypes);

      for (int i = 0; i < incidentTypes.length; i++) {
        body['incidentType[$i]'] = incidentTypes[i];
      }

      /// ✅ Snapshot files
      final Map<String, List<XFile>> files = {
        'photoEvidence': List<XFile>.from(selectedAreaImages),
      };

      log('BODY => $body');
      log('FILES => ${files['photoEvidence']?.map((e) => e.path).toList()}');

      final response = await reportRepo.addReport(body, files);
      final model = CreateReportModel.fromJson(response);

      if (model.status == true) {
        AppBottomSheet.showCustomBottomSheet(
          context,
          imageUrl: AppSvgs.tickIcon,
          title: AppStrings.thankYouForReporting(context),
          message: AppStrings.yourInputMakesSovangelsStrongerStaySafe(context),
          isButtons: false,

          /// ✅ Navigate ONLY after sheet is closed
          onAutoDismissed: () {
            bottomBarController?.changeTab(0);
            clearControllers();
          },
        );
      } else {
        Fluttertoast.showToast(msg: model.message ?? '');
      }
    } catch (e, st) {
      log("❌ Error creating incident report: $e");
      log("❌ Stack trace: $st");
      Fluttertoast.showToast(
        msg: e.toString().replaceAll('Error during communication', '').trim(),
      );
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

    return null;
  }
}
