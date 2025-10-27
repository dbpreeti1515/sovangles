import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/models/profile_model.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/services/profile_service.dart';

class ProfileController extends GetxController {
  // Observable profile data
  final Rx<ProfileModel?> _profile = Rx<ProfileModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isUpdating = false.obs;
  final RxInt _selectedTab = 0.obs; // 0 for Overview, 1 for Settings
  final RxBool _isEditingProfile = false.obs;

  // Getters
  ProfileModel? get profile => _profile.value;
  bool get isLoading => _isLoading.value;
  bool get isUpdating => _isUpdating.value;
  int get selectedTab => _selectedTab.value;
  bool get isEditingProfile => _isEditingProfile.value;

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
    _loadProfile();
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

  // Change tab
  void changeTab(int index) {
    _selectedTab.value = index;
  }

  // Toggle profile editing
  void toggleEditing() {
    _isEditingProfile.value = !_isEditingProfile.value;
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

      _isEditingProfile.value = false;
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

  // Update profile image
  Future<void> updateProfileImage(String imagePath) async {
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
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      _profile.value = _profile.value!.copyWith(profileImage: imagePath);

      Get.snackbar(
        'Success',
        'Profile image updated!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile image: $e',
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
        Get.snackbar(
          'Success',
          'ID verification completed!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.primaryColor,
          colorText: Get.theme.colorScheme.onPrimary,
        );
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

  // Update settings
  Future<void> updateSettings(Map<String, dynamic> newSettings) async {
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
      final success = await ProfileService.updateSettings(
        _profile.value!.id,
        newSettings,
      );

      if (success) {
        final updatedSettings = Map<String, dynamic>.from(
          _profile.value!.settings,
        );
        updatedSettings.addAll(newSettings);
        _profile.value = _profile.value!.copyWith(settings: updatedSettings);

        Get.snackbar(
          'Success',
          'Settings updated!',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update settings: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isUpdating.value = false;
    }
  }

  // Logout
  void logout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              // Clear profile data
              _profile.value = null;
              // Navigate to login screen
              Get.offAllNamed('/login');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  // Delete account
  void deleteAccount() {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This action cannot be undone. All your data will be permanently deleted.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              // Clear profile data
              _profile.value = null;
              // Navigate to login screen
              Get.offAllNamed('/login');
              Get.snackbar(
                'Account Deleted',
                'Your account has been deleted.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Refresh profile data
  Future<void> refreshProfile() async {
    await _loadProfile();
  }

  // Check if profile is loaded
  bool get isProfileLoaded => _profile.value != null;

  // Get setting value
  bool getSetting(String key, {bool defaultValue = false}) {
    return _profile.value?.settings[key] ?? defaultValue;
  }

  // Toggle setting
  Future<void> toggleSetting(String key) async {
    if (!isProfileLoaded) {
      Get.snackbar(
        'Error',
        'Profile not loaded. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    final currentValue = getSetting(key);
    await updateSettings({key: !currentValue});
  }
}
