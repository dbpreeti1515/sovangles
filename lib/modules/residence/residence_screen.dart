import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/utils/app_button.dart';
import 'package:sovangels/core/utils/app_textfield.dart';
import 'package:sovangels/modules/residence/residence_controller.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_svgs.dart';
import '../../core/utils/app_text.dart';

class ResidenceScreen extends StatelessWidget {
  ResidenceScreen({super.key});

  final ResidenceController residenceController = ResidenceController();

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final height = MediaQuery.of(context).size.height;
    double h(double inputHeight) => height * (inputHeight / 1377);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: SvgPicture.asset(AppSvgs.arrow_left),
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
                                    Text(
                                      residenceController.nameList[index],
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: appSizer.w(16),
                                        fontWeight: FontWeight.w600,
                                        fontFamily:
                                            GoogleFonts.roboto().fontFamily,
                                      ),
                                    ),
                                  ],
                                ),
                                Icon(
                                  isSelected
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.grey1,
                                  size: appSizer.w(24),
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
              AppText(
                text: AppStrings.passportNum,
                fontSize: appSizer.w(13),
                fontWeight: FontWeight.w600,
                color: AppColors.shelterBlack,
              ),
              SizedBox(height: h(5)),
              AppTextfield(hintText: AppStrings.eg),
              SizedBox(height: h(10)),
              AppText(
                text: AppStrings.countryOfIssue,
                fontSize: appSizer.w(13),
                fontWeight: FontWeight.w600,
                color: AppColors.shelterBlack,
              ),
              SizedBox(height: h(5)),
              AppTextfield(
                readOnly: true,
                hintText: AppStrings.selectCountry,
                suffixIcon: Icon(Icons.keyboard_arrow_down),
              ),
              SizedBox(height: h(10)),
              AppText(
                text: AppStrings.expiryDate,
                fontSize: appSizer.w(13),
                fontWeight: FontWeight.w600,
                color: AppColors.shelterBlack,
              ),
              SizedBox(height: h(5)),
              AppTextfield(),
              SizedBox(height: h(10)),
              AppText(
                text: AppStrings.uploadPassport,
                fontSize: appSizer.w(13),
                fontWeight: FontWeight.w600,
                color: AppColors.shelterBlack,
              ),
              SizedBox(height: h(9)),
              GestureDetector(
                onTap: () {},
                child: SvgPicture.asset(
                  AppSvgs.uploads,
                  width: appSizer.w(362),
                ),
              ),
              SizedBox(height: h(250)),
            ],
          ),
        ),
      ),
      bottomSheet: BottomSheet(
        onClosing: () {},
        builder: (context) => SizedBox(
          height: appSizer.h(131),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: appSizer.w(22)),
            child: Center(
              child: Column(
                children: [
                  SizedBox(height: h(12)),
                  AppButton(
                    onPressed: () {
                      context.push(AppConstants.tabBarRoute);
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
      ),
    );
  }
}
