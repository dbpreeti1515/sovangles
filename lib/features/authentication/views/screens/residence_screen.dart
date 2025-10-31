import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/authentication/views/widgets/identity_form.dart';
import 'package:sovangels/features/authentication/controllers/residence_controller.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/constants/app_svgs.dart';
import '../../../../utils/components/text/app_text.dart';

class ResidenceScreen extends StatelessWidget {
  ResidenceScreen({super.key});

  final ResidenceController residenceController = ResidenceController();

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final height = MediaQuery.of(context).size.height;
    double h(double inputHeight) => height * (inputHeight / 1377);
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        forceMaterialTransparency: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: SvgPicture.asset(AppSvgs.arrowLeft),
            ),
            AppText(
              text: AppStrings.residenceId,
              fontSize: appSizer.w(16),
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
            const SizedBox(width: 24),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(appSizer.w(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.verifyYourIdentity,
                fontWeight: FontWeight.w700,
                fontSize: appSizer.w(20),
                color: AppColors.primary,
              ),
              SizedBox(height: h(5)),
              AppText(
                text: AppStrings.residenceDesc,
                fontSize: appSizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.grey1,
              ),
              SizedBox(height: h(24)),
              AppText(
                text: AppStrings.whatMethod,
                fontSize: appSizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.lightBlack,
              ),
              SizedBox(height: h(12)),
              SizedBox(
                height: appSizer.w(273.33),
                child: ListView.separated(
                  separatorBuilder: (context, index) => SizedBox(height: h(16)),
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
                            border: Border.all(color: AppColors.white2),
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
                                      width: w * 0.58,
                                      child: Text(
                                        residenceController.nameList[index],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.roboto(
                                          fontSize: w * 0.037,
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
              SizedBox(height: h(20)),
              Obx(() {
                switch (residenceController.selectedMethod.value) {
                  case IdentityMethod.passport:
                    return PassportForm();
                  case IdentityMethod.driversLicense:
                    return DrivingLicenseForm();
                  case IdentityMethod.residenceId:
                    return ResidencePermitForm();
                }
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: appSizer.h(131),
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
          padding: EdgeInsets.symmetric(horizontal: appSizer.w(22)),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: h(12)),
                AppButton(
                  borderRadius: 10,
                  borderColor: AppColors.goldenAmber2,
                  color: AppColors.goldenAmber2,
                  textColor: AppColors.white,
                  fontSize: w * 0.0348,
                  fontWeight: FontWeight.w700,
                  height: appSizer.h(44),
                  onPressed: () {
                    context.push(AppConstants.locationAccesRoute);
                  },
                  text: AppStrings.verify,
                ),
                SizedBox(height: h(12)),
                AppText(
                  text: AppStrings.skipForNow,
                  color: AppColors.goldenAmber,
                  fontWeight: FontWeight.w600,
                  fontSize: appSizer.w(14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
