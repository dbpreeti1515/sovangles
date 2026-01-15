import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:sovangels/utils/components/image_view/image_view.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/helper/date_formater.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';
import 'package:sovangels/features/profile_section/overview_section/views/widgets/reports_container.dart';

class OverviewTab extends StatelessWidget {
  final AppSizer sizer;
  const OverviewTab({super.key, required this.sizer});

  // Helper method to get verification status color
  Color _getVerificationStatusColor(String? status) {
    if (status == null || status.isEmpty) {
      return AppColors.goldenAmber2; // Yellow for not_started/default
    }

    switch (status.toLowerCase()) {
      case 'not_started':
        return AppColors.goldenAmber2;
      case 'pending':
        return AppColors.goldenAmber;
      case 'approved':
        return AppColors.green;
      case 'declined':
      case 'resubmission_required':
      case 'expired':
      case 'cancelled':
        return AppColors.red;
      default:
        return AppColors.red;
    }
  }

  Color _getVerificationStatusBgColor(String? status) {
    if (status == null || status.isEmpty) {
      return AppColors.verifYellow.withAlpha(150); // Yellow background
    }

    switch (status.toLowerCase()) {
      case 'not_started':
        return AppColors.verifYellow.withAlpha(150);
      case 'pending':
        return AppColors.goldenAmber.withAlpha(
          (.1 * 255).round(),
        ); // Golden background
      case 'approved':
        return AppColors.green.withAlpha(
          (.1 * 255).round(),
        ); // Green background
      case 'declined':
      case 'resubmission_required':
      case 'expired':
      case 'cancelled':
        return AppColors.red.withAlpha((.1 * 255).round()); // Red background
      default:
        return AppColors.red.withAlpha((.1 * 255).round()); // Red background
    }
  }

  // Helper method to get verification status border color
  Color _getVerificationStatusBorderColor(String? status) {
    if (status == null || status.isEmpty) {
      return AppColors.goldenAmber.withAlpha(50); // Yellow border
    }

    switch (status.toLowerCase()) {
      case 'not_started':
        return AppColors.goldenAmber.withAlpha(50); // Yellow border
      case 'pending':
        return AppColors.goldenAmber.withAlpha(50); // Golden border
      case 'approved':
        return AppColors.green; // Green border
      case 'declined':
      case 'resubmission_required':
      case 'expired':
      case 'cancelled':
        return AppColors.red.withAlpha(50); // Red border
      default:
        return AppColors.red.withAlpha(50); // Red border
    }
  }

  // Helper method to check if status should show verified icon
  bool _shouldShowVerifiedIcon(String? status) {
    return status?.toLowerCase() == 'approved';
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    final CurrentUserController currentUserController =
        Get.find<CurrentUserController>();
    return Obx(() {
      final user = currentUserController.userModel.value;
      final userOverview = currentUserController.userOverviewModel.value;
      if (currentUserController.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.goldenAmber),
          ),
        );
      }

      if (currentUserController.userModel.value == null) {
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
                onPressed: () => currentUserController.getCurrentUser(),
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
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(mq.width * 0.025),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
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
                        GestureDetector(
                          onTap: () {
                            ImageView.showImageView(
                              context: context,
                              image: user?.data?.profilePicture ?? '',
                            );
                          },
                          child: Container(
                            height: sizer.h(60),
                            width: sizer.w(62),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: sizer.w(1),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(sizer.w(100)),
                              child: CacheImage(
                                image: user?.data?.profilePicture ?? '',
                                // width: sizer.w(25),
                                // height: sizer.h(25),
                                fit: BoxFit.cover,
                                errorWidget: Center(
                                  child: Image.asset(
                                    AppImagesPng.profileUser,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: sizer.w(125),
                                    child: AppText(
                                      text: user?.data?.fullName ?? '',
                                      fontSize: sizer.w(18),
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.shelterBlack,
                                      maxLines: 2,
                                    ),
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final verificationStatus = userOverview
                                          ?.identityVerification
                                          ?.status;
                                      final statusText = currentUserController
                                          .getIdentityVerificationStatusText();
                                      final statusColor =
                                          _getVerificationStatusColor(
                                            verificationStatus,
                                          );
                                      final bgColor =
                                          _getVerificationStatusBgColor(
                                            verificationStatus,
                                          );
                                      final borderColor =
                                          _getVerificationStatusBorderColor(
                                            verificationStatus,
                                          );
                                      final showVerifiedIcon =
                                          _shouldShowVerifiedIcon(
                                            verificationStatus,
                                          );

                                      return Container(
                                        height: sizer.h(21),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: sizer.w(8),
                                        ),
                                        decoration: BoxDecoration(
                                          color: bgColor,
                                          borderRadius: BorderRadius.circular(
                                            sizer.w(15),
                                          ),
                                          border: Border.all(
                                            color: borderColor,
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          spacing: sizer.w(4),
                                          children: [
                                            showVerifiedIcon
                                                ? Image.asset(
                                                    AppImagesPng.verified,
                                                    width: sizer.w(14),
                                                    height: sizer.h(14),
                                                    color: statusColor,
                                                    fit: BoxFit.contain,
                                                  )
                                                : Image.asset(
                                                    AppImagesPng.notVerified,
                                                    width: sizer.w(14),
                                                    height: sizer.h(14),
                                                    fit: BoxFit.contain,
                                                    colorBlendMode:
                                                        BlendMode.srcIn,
                                                  ),
                                            AppText(
                                              text: statusText,
                                              fontSize: sizer.w(12),
                                              fontWeight: FontWeight.w400,
                                              color: statusColor,
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: sizer.h(5)),
                              AppText(
                                text:
                                    'Member since ${DateFormater.formatMemberSince(userOverview?.joiningDate ?? DateTime.now().toString())}',
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w400,
                                color: AppColors.grey1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: mq.height * 0.01),
                    Row(
                      children: [
                        AppText(
                          text: AppStrings.userLevel(context),
                          fontSize: mq.width * 0.032,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black1,
                        ),
                        Spacer(),
                        AppText(
                          text:
                              '${userOverview?.totalScore ?? 0}/${userOverview?.maxPoints ?? 100}',
                          fontSize: mq.width * 0.032,
                          fontWeight: FontWeight.w400,
                          color: AppColors.green,
                        ),
                        SizedBox(width: mq.width * 0.03),
                        Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(
                            horizontal: mq.width * 0.02,
                            vertical: mq.height * 0.005,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green.withAlpha(
                              (.1 * 255).round(),
                            ),
                            borderRadius: BorderRadius.circular(
                              mq.width * 0.015,
                            ),
                            border: Border.all(
                              color: AppColors.green,
                              width: 1,
                            ),
                          ),
                          child: AppText(
                            text:
                                "${userOverview?.trust?.capitalizeFirst ?? ''} Trust",
                            fontSize: mq.width * 0.032,
                            fontWeight: FontWeight.w400,
                            color: AppColors.green,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: mq.height * 0.02),
                    LinearProgressIndicator(
                      minHeight: mq.width * .02,
                      value:
                          (double.parse(
                            userOverview?.totalScore.toString() ?? '0.0',
                          ) /
                          100.0),
                      backgroundColor: AppColors.white2,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.black,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    SizedBox(height: mq.height * 0.02),
                    AppText(
                      text:
                          AppStrings.yourTrustScoreAffectsTheWeightOfYourReportsAndReviews(
                            context,
                          ),
                      fontSize: mq.width * 0.032,
                      fontWeight: FontWeight.w400,
                      color: AppColors.grey1,
                    ),
                  ],
                ),
              ),
            ),

            // Trust Score Section
            SizedBox(height: mq.height * 0.02),
            currentUserController.identityVerified
                ? SizedBox.shrink()
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: mq.width * 0.02),
                    child: GestureDetector(
                      onTap: () {
                        // final verificationStatus = userOverview
                        //     ?.identityVerification
                        //     ?.status
                        //     ?.toLowerCase();

                        // if (verificationStatus == 'pending') {
                        //   final reason =
                        //       userOverview?.identityVerification?.reason;
                        //   final message = reason != null && reason.isNotEmpty
                        //       ? reason
                        //       : AppStrings.yourIdIsNotVerifiedPleaseVerifyYourId(
                        //           context,
                        //         );
                        //   Fluttertoast.showToast(
                        //     msg: message,
                        //     toastLength: Toast.LENGTH_SHORT,
                        //     gravity: ToastGravity.BOTTOM,
                        //   );
                        // } else {
                        context.push(
                          AppConstants.verifyIdScreen,
                          extra: "Profile_Flow",
                        );
                        // }
                      },
                      child: Container(
                        height: mq.height * 0.05,
                        decoration: BoxDecoration(
                          color: AppColors.grey2,
                          borderRadius: BorderRadius.circular(mq.width * 0.015),
                        ),
                        child: CustomPaint(
                          painter: DashedBorderPainter(
                            color: Colors.grey.shade400,
                            strokeWidth: mq.width * 0.005,
                            dashWidth: mq.width * 0.01,
                            dashSpace: mq.width * 0.01,
                            radius: mq.width * 0.015,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: mq.width * 0.04,
                                ),
                                child: AppText(
                                  text: AppStrings.verifyId(context),
                                  fontSize: mq.width * 0.032,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.grey1,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: mq.width * 0.04,
                                ),
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
            SizedBox(height: mq.height * 0.01),
            currentUserController.identityVerified
                ? SizedBox.shrink()
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: mq.width * 0.02),
                    child: AppText(
                      text:
                          userOverview?.identityVerification?.reason ??
                          AppStrings.yourIdIsNotVerifiedPleaseVerifyYourId(
                            context,
                          ),
                      fontSize: mq.width * 0.032,
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyText,
                    ),
                  ),

            SizedBox(height: mq.height * 0.02),

            // Activity Statistics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ReportsContainer(
                  icon: Icons.thumb_up_alt_outlined,
                  iconColor: Colors.green,
                  title: AppStrings.helpfulVotes(context),
                  value: '${userOverview?.totalVotes ?? 0}',
                  description: AppStrings.fromCommunity(context),
                ),
                ReportsContainer(
                  icon: Icons.warning_amber_sharp,
                  iconColor: Colors.orange,
                  title: AppStrings.reports(context),
                  value: '${userOverview?.totalReports ?? 0}',
                  description:
                      '${userOverview?.totalReports ?? 0} ${AppStrings.verified(context)}',
                ),
              ],
            ),
            SizedBox(height: mq.height * 0.02),

            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                AppImagesPng.bottomImage,
                width: mq.width * .8,
                height: mq.width * 0.2,
              ),
            ),
            SizedBox(height: mq.height * 0.04),
          ],
        ),
      );
    });
  }
}
