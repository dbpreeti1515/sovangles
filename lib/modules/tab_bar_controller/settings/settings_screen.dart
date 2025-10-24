import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/controllers/profile_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controller
    final ProfileController controller = Get.put(ProfileController());
    AppSizer sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Your Profile',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Column(
            children: [
              const Text(
                'Track your contributions and safety impact',
                style: TextStyle(color: AppColors.grey1, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.changeTab(0),
                        child: Container(
                          height: 40,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: controller.selectedTab == 0
                                ? AppColors.goldenAmber
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              'Overview',
                              style: TextStyle(
                                color: controller.selectedTab == 0
                                    ? AppColors.white
                                    : AppColors.grey1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.changeTab(1),
                        child: Container(
                          height: 40,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: controller.selectedTab == 1
                                ? AppColors.goldenAmber
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              'Settings',
                              style: TextStyle(
                                color: controller.selectedTab == 1
                                    ? AppColors.white
                                    : AppColors.grey1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      body: Obx(
        () => controller.selectedTab == 0
            ? _buildOverviewTab(sizer, controller)
            : _buildSettingsTab(sizer, controller),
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
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.grey1,
                    backgroundImage: controller.profileImage.isNotEmpty
                        ? NetworkImage(controller.profileImage)
                        : null,
                    child: controller.profileImage.isEmpty
                        ? const Icon(
                            Icons.person,
                            color: AppColors.white,
                            size: 30,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              controller.userName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: controller.isVerified
                                    ? Colors.green
                                    : AppColors.goldenAmber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                controller.isVerified
                                    ? 'Verified'
                                    : 'Not Verified',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Member since ${controller.memberSince}',
                          style: const TextStyle(
                            color: AppColors.grey1,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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

  Widget _buildSettingsTab(AppSizer sizer, ProfileController controller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Account Setting Section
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
                  'Account Setting',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                _buildSettingItem(
                  icon: Icons.person,
                  title: 'Profile Information',
                  onTap: () => _showProfileEditDialog(controller),
                ),
                const Divider(height: 1),
                _buildSettingItem(
                  icon: Icons.lock,
                  title: 'Change Passwords',
                  onTap: () => _showChangePasswordDialog(controller),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Help & Feedback Section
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
                  'Help & Feedback',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                _buildSettingItem(
                  icon: Icons.help_outline,
                  title: 'Help Support',
                  onTap: () => _showHelpSupport(),
                ),
                const Divider(height: 1),
                _buildSettingItem(
                  icon: Icons.description,
                  title: 'Terms and Conditions',
                  onTap: () => _showTermsAndConditions(),
                ),
                const Divider(height: 1),
                _buildSettingItem(
                  icon: Icons.security,
                  title: 'Privacy Policy',
                  onTap: () => _showPrivacyPolicy(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Setting Section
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
                  'Setting',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                 Obx(
                   () => _buildSettingItem(
                     icon: Icons.notifications,
                     title: 'Notification',
                     onTap: () => controller.toggleSetting('notifications'),
                     trailing: controller.isProfileLoaded
                         ? Switch(
                             value: controller.getSetting('notifications'),
                             onChanged: (value) =>
                                 controller.toggleSetting('notifications'),
                             activeColor: AppColors.goldenAmber,
                           )
                         : const SizedBox(
                             width: 20,
                             height: 20,
                             child: CircularProgressIndicator(strokeWidth: 2),
                           ),
                   ),
                 ),
                const Divider(height: 1),
                _buildSettingItem(
                  icon: Icons.logout,
                  title: 'Log Out',
                  onTap: () => controller.logout(),
                ),
                const Divider(height: 1),
                _buildSettingItem(
                  icon: null,
                  title: 'Delete Account',
                  textColor: Colors.red,
                  onTap: () => controller.deleteAccount(),
                ),
              ],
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
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor ?? AppColors.grey1, size: 20),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor ?? AppColors.primary,
                  fontWeight: textColor == Colors.red
                      ? FontWeight.w500
                      : FontWeight.normal,
                ),
              ),
            ),
            if (trailing != null)
              trailing
            else if (icon != null)
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.grey1,
                size: 16,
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
}
