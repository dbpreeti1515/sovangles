import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/common_model/profile_model.dart';
import 'package:sovangels/features/profile_section/common_model/profile_service.dart';

class ProfileController extends GetxController {
  // Observable profile data
  final Rx<ProfileModel?> _profile = Rx<ProfileModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isUpdating = false.obs;
  final RxInt _selectedTab = 0.obs;

  // Getters
  ProfileModel? get profile => _profile.value;
  bool get isLoading => _isLoading.value;
  bool get isUpdating => _isUpdating.value;
  int get selectedTab => _selectedTab.value;

  // Profile getters
  String get userName => _profile.value?.name ?? 'User';
  String get userEmail => _profile.value?.email ?? '';
  String get userPhone => _profile.value?.phone ?? '';
  String get userBio => _profile.value?.bio ?? '';
  String get profileImage => _profile.value?.profileImage ?? '';
  bool get isVerified => _profile.value?.isVerified ?? false;
  int get trustScore => _profile.value?.trustScore ?? 0;
  int get reportsCount => _profile.value?.reportsCount ?? 0;
  int get verifiedReportsCount => _profile.value?.verifiedReportsCount ?? 0;
  int get helpfulVotes => _profile.value?.helpfulVotes ?? 0;
  String get memberSince => _profile.value?.memberSinceFormatted ?? '';
  double get trustScorePercentage =>
      _profile.value?.trustScorePercentage ?? 0.0;

  @override
  void onInit() {
    super.onInit();
    refreshProfile();
  }

  // ------------------------- Helper Functions-------------------------------

  // Change tab
  void changeTab(int index) {
    _selectedTab.value = index;
  }

  // Load profile data
  Future<void> _loadProfile() async {
    _isLoading.value = true;

    try {
      final profile = await ProfileService.fetchProfile('1');
      _profile.value = profile;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load profile: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Update profile information
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? bio,
  }) async {
    if (_profile.value == null) {
      Get.snackbar(
        'Error',
        'Profile not loaded. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _isUpdating.value = true;

    try {
      final updatedProfile = _profile.value!.copyWith(
        name: name,
        email: email,
        phone: phone,
        bio: bio,
      );

      await ProfileService.updateProfile(updatedProfile);
      _profile.value = updatedProfile;

      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.primaryColor,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isUpdating.value = false;
    }
  }

  // Verify ID
  Future<void> verifyId() async {
    if (_profile.value == null) {
      Get.snackbar(
        'Error',
        'Profile not loaded. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _isUpdating.value = true;

    try {
      final success = await ProfileService.verifyId(_profile.value!.id);

      if (success) {
        _profile.value = _profile.value!.copyWith(isVerified: true);
        Fluttertoast.showToast(msg: 'ID verification completed!');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'ID verification failed: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isUpdating.value = false;
    }
  }

  // Refresh profile data
  Future<void> refreshProfile() async {
    await _loadProfile();
  }
}
