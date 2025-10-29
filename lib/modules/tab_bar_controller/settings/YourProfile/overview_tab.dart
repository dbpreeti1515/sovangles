import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/appImage_png.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/controllers/profile_controller.dart';

class OverviewTab extends StatelessWidget {
  final AppSizer sizer;
  final ProfileController controller;

  const OverviewTab({super.key, required this.sizer, required this.controller});

  @override
  Widget build(BuildContext context) {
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
}
