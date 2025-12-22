import 'dart:developer';

import 'package:get/get.dart';
import 'package:sovangels/features/common/controllers/incident_type_controller.dart';
import 'package:sovangels/features/home_section/models/user_model.dart';
import 'package:sovangels/features/home_section/models/user_overview_model.dart';
import 'package:sovangels/features/home_section/repository/user_repo.dart';

class CurrentUserController extends GetxController {
  // ******************* Dependency Injection *******************
  final IncidentTypeController incidentTypeController = Get.put(
    IncidentTypeController(),
  );
  // ------------------- Repository -------------------
  final UserRepo userRepo = UserRepo();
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

  // ------------------- Initialize -------------------
  @override
  void onInit() {
    super.onInit();
    getCurrentUser();
    getProfileOverview();
  }
}
