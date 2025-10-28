import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/appImage_png.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/controllers/profile_controller.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_svgs.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controller
    final ProfileController controller = Get.put(ProfileController());
    AppSizer sizer = AppSizer(context);

    // Set up navigation callbacks
    controller.setNavigationCallbacks(
      onLogoutCallback: () {
        // Handle logout navigation here
        // For now, just show a message
        Get.snackbar(
          'Navigation',
          'Logout navigation should be handled by parent widget',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      onDeleteAccountCallback: () {
        // Handle delete account navigation here
        // For now, just show a message
        Get.snackbar(
          'Navigation',
          'Delete account navigation should be handled by parent widget',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          Positioned(
            top: sizer.h(0),
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(sizer.w(20)),
                  bottomRight: Radius.circular(sizer.w(20)),
                ),
                border: Border(
                  bottom: BorderSide(
                    width: 1,
                    color: AppColors.grey1.withOpacity(0.3),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                sizer.w(21),
                sizer.h(12),
                sizer.w(21),
                sizer.h(12),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: sizer.h(55), bottom: sizer.h(12)),
                child: Column(
                  children: [
                    // Title
                    AppText(
                      text: AppStrings.yourProfile,
                      color: AppColors.primary,
                      fontSize: sizer.w(20),
                      fontWeight: FontWeight.w400,
                    ),
                    const SizedBox(height: 20), // gap: 20px
                    // Subtitle
                    AppText(
                      text: AppStrings.trackYourContributionsAndSafetyImpact,
                      color: AppColors.grey1,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w400,
                    ),
                    const SizedBox(height: 20), // gap: 20px
                    // Tab buttons
                    Obx(
                      () => Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.settingTabBarColor,
                          borderRadius: BorderRadius.circular(sizer.w(20)),
                        ),
                        child: Row(
                          spacing: sizer.w(20),
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.changeTab(0),
                                child: Container(
                                  height: sizer.h(40),
                                  decoration: BoxDecoration(
                                    color: controller.selectedTab == 0
                                        ? AppColors.goldenAmber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sizer.h(20),
                                    ),
                                  ),
                                  child: Center(
                                    child: AppText(
                                      text: AppStrings.overview,
                                      color: controller.selectedTab == 0
                                          ? AppColors.white
                                          : AppColors.black,
                                      fontWeight: controller.selectedTab == 0
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      fontSize: controller.selectedTab == 0
                                          ? sizer.w(16)
                                          : sizer.w(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.changeTab(1),
                                child: Container(
                                  height: sizer.h(40),
                                  decoration: BoxDecoration(
                                    color: controller.selectedTab == 1
                                        ? AppColors.goldenAmber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sizer.h(20),
                                    ),
                                  ),
                                  child: Center(
                                    child: AppText(
                                      text: AppStrings.settings,
                                      color: controller.selectedTab == 1
                                          ? AppColors.white
                                          : AppColors.black,
                                      fontWeight: controller.selectedTab == 1
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      fontSize: controller.selectedTab == 1
                                          ? sizer.w(16)
                                          : sizer.w(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Body content positioned below the custom AppBar
          Positioned(
            top: sizer.h(230),
            left: 0,
            right: 0,
            bottom: 0,
            child: Obx(
              () => controller.selectedTab == 0
                  ? _buildOverviewTab(sizer, controller)
                  : _buildSettingsTab(sizer, controller, context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(AppSizer sizer, ProfileController controller) {
    return Obx(() {
      if (controller.isLoading) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.goldenAmber),
          ),
        );
      }

      if (controller.profile == null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off, size: 80, color: AppColors.grey1),
              const SizedBox(height: 16),
              const Text(
                'No Profile Data',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Unable to load profile information',
                style: TextStyle(fontSize: 16, color: AppColors.grey1),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => controller.refreshProfile(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldenAmber,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Card
            Card(
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(sizer.w(14)),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: sizer.w(21),
                  right: sizer.w(21),
                  top: sizer.h(12),
                  bottom: sizer.h(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: sizer.w(15),
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Image.asset(
                          AppImagesPng.profileUser,
                          width: sizer.w(64),
                          height: sizer.w(64),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  AppText(
                                    text: controller.userName,
                                    fontSize: sizer.w(18),
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.black,
                                  ),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: controller.isVerified
                                          ? Colors.green
                                          : const Color.fromARGB(
                                              255,
                                              248,
                                              225,
                                              75,
                                            ).withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      spacing: sizer.w(4),
                                      children: [
                                        controller.isVerified
                                            ? Image.asset(
                                                AppImagesPng.notVerified,
                                                width: sizer.w(16),
                                                height: sizer.h(16),
                                                fit: BoxFit.contain,
                                              )
                                            : Image.asset(
                                                AppImagesPng.verified,
                                                width: sizer.w(16),
                                                height: sizer.h(16),
                                                fit: BoxFit.contain,
                                              ),
                                        AppText(
                                          text: controller.isVerified
                                              ? 'Verified'
                                              : 'Not Verified',
                                          fontSize: sizer.w(12),
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.goldenAmber2,
                                        ),
                                        const SizedBox(width: 4),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              AppText(
                                text: 'Member since ${controller.memberSince}',
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w400,
                                color: AppColors.grey1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Trust Score Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trust Score',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${controller.trustScore}/100',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: controller.trustScorePercentage,
                          backgroundColor: AppColors.white2,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.goldenAmber,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your trust score affects the weight of your reports and reviews',
                    style: TextStyle(color: AppColors.grey1, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Verify ID Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Obx(
                    () => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: controller.isVerified
                            ? Colors.green
                            : AppColors.goldenAmber,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: InkWell(
                        onTap: controller.isVerified
                            ? null
                            : () => controller.verifyId(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              controller.isVerified
                                  ? 'ID Verified'
                                  : 'Verify ID',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (!controller.isVerified) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: AppColors.white,
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.isVerified
                        ? 'Your ID has been verified successfully'
                        : 'Your ID is not Verified Please Verify Your ID',
                    style: const TextStyle(
                      color: AppColors.grey1,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Activity Statistics
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.warning,
                            color: Colors.orange,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${controller.reportsCount}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const Text(
                          'Reports',
                          style: TextStyle(
                            color: AppColors.grey1,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${controller.verifiedReportsCount} verified',
                          style: const TextStyle(
                            color: AppColors.grey1,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.thumb_up,
                            color: Colors.green,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${controller.helpfulVotes}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const Text(
                          'Helpful Votes',
                          style: TextStyle(
                            color: AppColors.grey1,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'from community',
                          style: TextStyle(
                            color: AppColors.grey1,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // App Branding
            Center(
              child: Column(
                children: [
                  const Text(
                    'SOVANGELS',
                    style: TextStyle(
                      color: AppColors.grey1,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Find Your Safest Route',
                    style: TextStyle(color: AppColors.grey1, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  const Icon(Icons.flight, color: AppColors.grey1, size: 20),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSettingsTab(
    AppSizer sizer,
    ProfileController controller,
    BuildContext context,
  ) {
    AppSizer sizer = AppSizer(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(sizer.w(20)),
      child: Column(
        children: [
          // Account Setting Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: 'Account Setting',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ],
          ),
          SizedBox(height: sizer.h(8)),
          Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: EdgeInsets.all(sizer.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    icon: Icons.person,
                    title: 'Profile Information',
                    onTap: () => _showProfileEditDialog(controller),
                    context: context,
                  ),

                  _buildSettingItem(
                    icon: Icons.lock,
                    title: 'Change Passwords',
                    onTap: () => _showChangePasswordDialog(controller),
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Help & Feedback Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: 'Help & Feedback',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ],
          ),
          SizedBox(height: sizer.h(8)),
          Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: EdgeInsets.all(sizer.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    icon: Icons.help_outline,
                    title: 'Help Support',
                    onTap: () => _showHelpSupport(),
                    context: context,
                  ),
                  _buildSettingItem(
                    icon: Icons.description,
                    title: 'Terms and Conditions',
                    onTap: () => _showTermsAndConditions(),
                    context: context,
                  ),

                  _buildSettingItem(
                    icon: Icons.security,
                    title: 'Privacy Policy',
                    onTap: () => _showPrivacyPolicy(),
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Setting Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: 'Setting',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ],
          ),
          SizedBox(height: sizer.h(8)),
          Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: EdgeInsets.all(sizer.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    icon: Icons.logout,
                    title: 'Notification',
                    onTap: () => _showLogoutDialog(controller),
                    context: context,
                  ),

                  _buildSettingItem(
                    icon: Icons.logout,
                    title: 'Log Out',
                    onTap: () => _showLogoutDialog(controller),
                    context: context,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        text: 'Delete Account',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required String title,
    required VoidCallback onTap,
    IconData? icon,
    Color? textColor,
    Widget? trailing,
    required BuildContext context,
  }) {
    AppSizer sizer = AppSizer(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: sizer.h(16)),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor ?? AppColors.grey1, size: 20),
              SizedBox(width: sizer.w(16)),
            ],
            Expanded(
              child: AppText(
                text: title,
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w500,
                color: textColor ?? AppColors.black,
              ),
            ),
            if (trailing != null)
              trailing
            else if (icon != null)
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.black,
                size: sizer.w(16),
              ),
          ],
        ),
      ),
    );
  }

  void _showProfileEditDialog(ProfileController controller) {
    if (!controller.isProfileLoaded) {
      Get.snackbar(
        'Error',
        'Profile not loaded. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final nameController = TextEditingController(text: controller.userName);
    final emailController = TextEditingController(text: controller.userEmail);
    final phoneController = TextEditingController(text: controller.userPhone);
    final bioController = TextEditingController(text: controller.userBio);

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: bioController,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              controller.updateProfile(
                name: nameController.text,
                email: emailController.text,
                phone: phoneController.text,
                bio: bioController.text,
              );
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(ProfileController controller) {
    Get.snackbar(
      'Info',
      'Change password functionality will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showHelpSupport() {
    Get.snackbar(
      'Info',
      'Help support functionality will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showTermsAndConditions() {
    Get.snackbar(
      'Info',
      'Terms and conditions functionality will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showPrivacyPolicy() {
    Get.snackbar(
      'Info',
      'Privacy policy functionality will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showLogoutDialog(ProfileController controller) {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Clear profile data
                controller.clearProfile();
                // Show logout success message
                Get.snackbar(
                  'Logged Out',
                  'You have been successfully logged out.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Get.theme.primaryColor,
                  colorText: Get.theme.colorScheme.onPrimary,
                );
                // Call navigation callback if provided
                controller.onLogout?.call();
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog(ProfileController controller) {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text(
            'This action cannot be undone. All your data will be permanently deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Clear profile data
                controller.clearProfile();
                // Show account deleted message
                Get.snackbar(
                  'Account Deleted',
                  'Your account has been deleted.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                // Call navigation callback if provided
                controller.onDeleteAccount?.call();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
