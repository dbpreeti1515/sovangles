import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/components/text/app_text.dart';

class VerifyIdScreen extends StatelessWidget {
  final String origin;
  VerifyIdScreen({super.key, required this.origin});

  final ProfileController profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: SimpleAppBar(
        title: AppStrings.verifyId(context),
        showBackButton: origin == "Auth_FLow" ? false : true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(appSizer.w(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.verifyYourIdentity(context),
                fontWeight: FontWeight.w700,
                fontSize: appSizer.w(20),
                color: AppColors.primary,
              ),
              SizedBox(height: appSizer.h(10)),
              AppText(
                text: AppStrings.residenceDesc(context),
                fontSize: appSizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.grey1,
              ),

              Container(
                // color: Colors.amber,
                alignment: Alignment.center,
                height: AppSizer.height * 0.55,
                child: Center(
                  child: SvgPicture.asset(
                    AppSvgs.verifyId,
                    height: appSizer.w(280),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(appSizer.w(20)),
            topRight: Radius.circular(appSizer.w(20)),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlpha((0.1 * 255).round()),
              blurRadius: 10,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(25),
            vertical: appSizer.w(15),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: appSizer.h(12)),
                AppButton(
                  borderRadius: 10,
                  borderColor: AppColors.goldenAmber2,
                  color: AppColors.goldenAmber2,
                  textColor: AppColors.white,
                  fontSize: appSizer.w(14),
                  fontWeight: FontWeight.w700,
                  height: appSizer.h(44),
                  onPressed: origin == "Auth_FLow"
                      ? () async {
                          await profileController.startVerificationFlow(
                            context,
                          );
                          if (context.mounted) {
                            context.go(AppConstants.locationAccesRoute);
                          }
                        }
                      : () async {
                          await profileController.startVerificationFlow(
                            context,
                          );
                          if (context.mounted) {
                            context.go(AppConstants.bottomBarRoute, extra: 4);
                          }
                        },
                  text: AppStrings.verify(context),
                ),
                SizedBox(height: appSizer.h(12)),
                origin == "Auth_FLow"
                    ? GestureDetector(
                        onTap: () {
                          context.go(AppConstants.locationAccesRoute);
                        },
                        child: AppText(
                          text: AppStrings.skipForNow(context),
                          color: AppColors.goldenAmber,
                          fontWeight: FontWeight.w600,
                          fontSize: appSizer.w(14),
                        ),
                      )
                    : SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
