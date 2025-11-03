import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/emergancy_contact_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/add_emergency_contact_dialogue.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class EmergencyContactScreen extends StatelessWidget {
  EmergencyContactScreen({super.key});
  final EmerancyContactController controller = Get.put(
    EmerancyContactController(),
  );
  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Scaffold(
      appBar: SimpleAppBar(
        title: AppStrings.emergencyContacts,
        leadingTap: () => context.pop(),
      ),
      body: Padding(
        padding: EdgeInsets.all(sizer.w(15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              text: AppStrings.emergencyContact,
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w700,
              color: AppColors.shelterBlack,
            ),
            SizedBox(height: sizer.h(5)),
            AppText(
              text: AppStrings.emergencyContactDescription,
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w400,
              color: AppColors.greyText2,
              maxLines: 2,
            ),
            SizedBox(height: sizer.h(20)),
            Container(
              alignment: Alignment.centerLeft,
              width: double.infinity,
              padding: EdgeInsets.all(sizer.w(20)),
              decoration: BoxDecoration(
                color: AppColors.blueContainer,
                borderRadius: BorderRadius.circular(sizer.w(10)),
                border: Border.all(
                  width: sizer.w(1.5),
                  color: AppColors.blueBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppSvgs.shieldIcon,
                        width: sizer.w(20),
                        height: sizer.h(20),
                        colorFilter: ColorFilter.mode(
                          AppColors.blueText1,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: sizer.w(10)),
                      AppText(
                        text: AppStrings.howEmergencyContactsWork,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w600,
                        color: AppColors.blueText,
                      ),
                    ],
                  ),
                  SizedBox(height: sizer.h(10)),
                  AppText(
                    text: AppStrings.instantlyNotified,
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w400,
                    color: AppColors.blueText4,
                    maxLines: 2,
                  ),
                  AppText(
                    text: AppStrings.receiveYourRealTimeLocation,
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w400,
                    color: AppColors.blueText4,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            SizedBox(height: sizer.h(20)),
            Align(
              alignment: Alignment.center,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    AppSvgs.infoIcon,
                    width: sizer.w(30),
                    height: sizer.h(30),
                  ),
                  SizedBox(width: sizer.w(10)),
                  AppText(
                    text: AppStrings.noEmergencyContactsAdded,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyText2,
                    maxLines: 1,
                  ),
                  AppText(
                    text: AppStrings.addUpTo3TrustedContactsForEmergencies,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyText2,
                    maxLines: 2,
                  ),
                  SizedBox(height: sizer.h(20)),
                  ReusableButton(
                    buttonColor: AppColors.black,
                    text: AppStrings.addContacts,
                    onTap: () {
                      showAddEmergencyContactDialogue(
                        context,
                        controller: EmerancyContactController(),
                      );
                    },
                    height: sizer.h(44),
                    width: sizer.w(180),
                    textColor: AppColors.white,
                    borderRadius: sizer.w(10),
                    iconImage: SvgPicture.asset(
                      AppSvgs.userAddIcon,
                      width: sizer.w(20),
                      height: sizer.h(20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(15),
            vertical: sizer.h(20),
          ),
          child: AppButton(
            text: AppStrings.saveChanges,
            onPressed: () {
              context.pop();
            },
            height: sizer.h(44),
            width: sizer.w(358),
            textColor: AppColors.white,
            borderRadius: sizer.w(10),
            color: AppColors.goldenAmber,
          ),
        ),
      ),
    );
  }
}
