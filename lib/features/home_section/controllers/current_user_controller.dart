import 'dart:developer';

import 'package:get/get.dart';
import 'package:sovangels/features/common/controllers/incident_type_controller.dart';
import 'package:sovangels/features/home_section/models/user_model.dart';
import 'package:sovangels/features/home_section/models/user_overview_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';

class CurrentUserController extends GetxController {
  // ******************* Dependency Injection *******************
  final IncidentTypeController incidentTypeController = Get.put(
    IncidentTypeController(),
  );
  // ------------------- Repository -------------------
  final HomeRepo userRepo = HomeRepo();
  var userModel = Rxn<UserModel>();
  var userOverviewModel = Rxn<UserOverviewData>();
  final RxBool isLoading = false.obs;

  // ------------------- Get Current User Api Call -------------------
  Future<void> getCurrentUser() async {
    try {
      isLoading.value = true;
      final response = await userRepo.getUserProfile();
      if (response['data'] != null) {
        userModel.value = UserModel.fromJson(response);
        log("........... Current user: ${userModel.value?.data?.toJson()}");
        log("........... Current user: ${userModel.value?.data?.toJson()}");
        log("........... Current user's id: ${userModel.value?.data?.sId}");
      } else {
        throw Exception('Failed to load user data');
      }
    } catch (e) {
      log('Error fetching user data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getProfileOverview() async {
    try {
      final response = await userRepo.getProfileOverview();
      final model = UserOverviewModel.fromJson(response);

      if (model.status == true) {
        userOverviewModel.value = model.data;
        log("........... User overview: ${userOverviewModel.value?.toJson()}");
      } else {
        throw Exception('Failed to load user overview data');
      }
    } catch (e) {
      log('Error fetching user overview data: $e');
    }
  }
  // Future<void> updateUserCurrentLocation() async {
  //   try {
  //     final body = {
  //       "latitude": latitude.value,
  //       "longitude": longitude.value,
  //     };
  //       final response = await userRepo.updateUserCurrentLocation(latitude, longitude);
  //       if (response['status'] == true) {
  //         log("........... User current location: ${response['data']}");
  //       } else {
  //         throw Exception('Failed to load user current location data');
  //       }
  //   } catch (e) {
  //     log('Error fetching user current location: $e');
  //   }
  // }

  // ------------------- Initialize -------------------
  @override
  void onInit() {
    super.onInit();
    getCurrentUser();
    getProfileOverview();
  }
}
