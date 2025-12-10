import 'dart:developer';

import 'package:get/get.dart';
import 'package:sovangels/features/home_section/models/user_model.dart';
import 'package:sovangels/features/home_section/repository/user_repo.dart';

class CurrentUserController extends GetxController {
  // ------------------- Repository -------------------
  final UserRepo userRepo = UserRepo();
  var userModel = Rxn<UserModel>();
  final RxBool isLoading = false.obs;

  // ------------------- Get Current User Api Call -------------------
  Future<void> getCurrentUser() async {
    try {
      isLoading.value = true;
      final response = await userRepo.getUserProfile();
      if (response['data'] != null) {
        userModel.value = UserModel.fromJson(response);
        log("........... Current user: ${userModel.value?.data?.toJson()}");
        print("........... Current user: ${userModel.value?.data?.toJson()}");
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

  // ------------------- Initialize -------------------
  @override
  void onInit() {
    super.onInit();
    getCurrentUser();
  }
}
