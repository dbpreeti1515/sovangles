import 'dart:developer';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/common_model/profile_model.dart';
import 'package:sovangels/features/profile_section/common_model/profile_service.dart';

class ProfileController extends GetxController {
  // Observable profile data
  final Rx<ProfileModel?> profile = Rx<ProfileModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxInt selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshProfile();
  }

  // ------------------------- Helper Functions-------------------------------

  // Change tab
  void changeTab(int index) {
    selectedTab.value = index;
  }

  // Load profile data
  Future<void> _loadProfile() async {
    isLoading.value = true;

    try {
      final profile = await ProfileService.fetchProfile('1');
      this.profile.value = profile;
    } catch (e) {
      // log error
      log('Failed to load profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Update profile information
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? bio,
  }) async {
    if (profile.value == null) {
      // log error
      log('Profile not loaded');
      return;
    }

    isUpdating.value = true;

    try {
      final updatedProfile = profile.value!.copyWith(
        name: name,
        email: email,
        phone: phone,
        bio: bio,
      );

      await ProfileService.updateProfile(updatedProfile);
      profile.value = updatedProfile;
      // log success
      log('Profile updated successfully');
    } catch (e) {
      // log error
      log(e.toString());
    } finally {
      isUpdating.value = false;
    }
  }

  // Verify ID
  Future<void> verifyId() async {
    profile.value = profile.value?.copyWith(isVerified: true);

    if (profile.value == null) {
      // log error
      log('Profile not loaded');
      return;
    }

    isUpdating.value = true;

    try {
      final success = await ProfileService.verifyId(profile.value!.id);

      if (success) {
        profile.value = profile.value!.copyWith(isVerified: true);
        Fluttertoast.showToast(msg: 'ID verification completed!');
      }
    } catch (e) {
      // log error
      log(e.toString());
    } finally {
      isUpdating.value = false;
    }
  }

  // Refresh profile data
  Future<void> refreshProfile() async {
    await _loadProfile();
  }
}
