import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/authentication/views/widgets/identity_form.dart';
import 'package:sovangels/features/authentication/controllers/residence_controller.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/components/text/app_text.dart';

class ResidenceScreen extends StatelessWidget {
  final String origin;
  ResidenceScreen({super.key, required this.origin});
  final ResidenceController residenceController = Get.put(
    ResidenceController(),
  );
  final ProfileController profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: SimpleAppBar(
        title: (origin == "Auth_FLow")
            ? AppStrings.residenceId(context)
            : AppStrings.verifyId(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(appSizer.w(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              (origin == "Auth_FLow")
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          text: AppStrings.verifyYourIdentity(context),
                          fontWeight: FontWeight.w700,
                          fontSize: appSizer.w(20),
                          color: AppColors.primary,
                        ),
                        SizedBox(height: appSizer.h(5)),
                        AppText(
                          text: AppStrings.residenceDesc(context),
                          fontSize: appSizer.w(14),
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey1,
                        ),
                        SizedBox(height: appSizer.h(24)),
                        AppText(
                          text: AppStrings.whatMethod(context),
                          fontSize: appSizer.w(14),
                          fontWeight: FontWeight.w500,
                          color: AppColors.lightBlack,
                        ),
                      ],
                    )
                  : AppText(
                      text: AppStrings.whatMethod(context),
                      fontSize: appSizer.w(14),
                      fontWeight: FontWeight.w500,
                      color: AppColors.lightBlack,
                    ),
              SizedBox(height: appSizer.h(12)),
              SizedBox(
                height: appSizer.w(275),
                child: ListView.separated(
                  separatorBuilder: (context, index) =>
                      SizedBox(height: appSizer.h(16)),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: residenceController.iconList.length,
                  itemBuilder: (context, index) {
                    return Obx(() {
                      final isSelected =
                          residenceController.selectedIndex.value == index;

                      return GestureDetector(
                        onTap: () {
                          residenceController.selectedIndex.value = index;
                          residenceController.selectMethod(
                            IdentityMethod.values[index],
                          );
                        },
                        child: Container(
                          height: appSizer.w(80.44),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(
                              appSizer.w(8.11),
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.white2,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: appSizer.w(16.22),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      residenceController.iconList[index],
                                      width: appSizer.w(48),
                                    ),
                                    SizedBox(width: appSizer.w(16)),
                                    SizedBox(
                                      width: appSizer.w(233),
                                      child: Text(
                                        residenceController.nameList(
                                          context,
                                        )[index],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.roboto(
                                          fontSize: appSizer.w(15),
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: Icon(
                                    isSelected
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.grey1,
                                    size: appSizer.w(24),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
              SizedBox(height: appSizer.h(20)),
              Obx(() {
                switch (residenceController.selectedMethod.value) {
                  case IdentityMethod.passport:
                    return PassportForm(
                      residenceController: residenceController,
                    );
                  case IdentityMethod.driversLicense:
                    return DrivingLicenseForm(
                      residenceController: residenceController,
                    );
                  case IdentityMethod.residenceId:
                    return ResidencePermitForm(
                      residenceController: residenceController,
                    );
                }
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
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
                      ? () {
                          context.go(AppConstants.locationAccesRoute);
                        }
                      : () async {
                          await profileController.verifyId();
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
                          context.go(AppConstants.bottomBarRoute);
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
