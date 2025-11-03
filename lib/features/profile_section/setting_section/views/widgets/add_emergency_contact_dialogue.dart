import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/emergancy_contact_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/validators/validators.dart';

void showAddEmergencyContactDialogue(
  BuildContext context, {
  required EmerancyContactController controller,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      final sizer = AppSizer(context);
      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(sizer.w(20)),
        ),
        child: SizedBox(
          width: sizer.w(362),
          child: Form(
            key: controller.formKey,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sizer.h(20),
                vertical: sizer.h(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppText(
                    text: AppStrings.addEmergencyContact,
                    fontSize: sizer.w(18),
                    fontWeight: FontWeight.w500,
                    color: AppColors.shelterBlack,
                  ),
                  AppText(
                    text: AppStrings.addTrustedContact,
                    fontSize: sizer.w(13),
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyText3,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: sizer.h(20)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      text: AppStrings.fullName,
                      fontSize: sizer.w(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.shelterBlack,
                      maxLines: 1,
                      textAlign: TextAlign.start,
                    ),
                  ),
                  SizedBox(height: sizer.h(5)),
                  AppTextfield(
                    controller: controller.fullNameController,
                    hintText: AppStrings.enterFullName,
                    prefixIcon: SvgPicture.asset(
                      AppSvgs.userIcon,
                      fit: BoxFit.scaleDown,
                    ),
                    validator: Validator.validateName,
                  ),
                  SizedBox(height: sizer.h(12)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      text: AppStrings.phoneNum,
                      fontSize: sizer.w(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.shelterBlack,
                      maxLines: 1,
                      textAlign: TextAlign.start,
                    ),
                  ),
                  SizedBox(height: sizer.h(5)),
                  AppTextfield(
                    controller: controller.phoneNumberController,
                    hintText: AppStrings.enterPhoneNum,
                    prefixIcon: SvgPicture.asset(
                      AppSvgs.callIcon,
                      fit: BoxFit.scaleDown,
                    ),
                    validator: Validator.validateContactNo,
                  ),
                  SizedBox(height: sizer.h(12)),
                  CustomExpandedDropdown(
                    title: AppStrings.relationship,
                    controller: controller.relationshipController,
                    buttonWidth: sizer.w(322),
                    buttonHeight: sizer.h(52),
                    listOfItems: controller.relationshipList,
                    validator: Validator.nullValidator,
                  ),
                  SizedBox(height: sizer.h(12)),
                  AppButton(
                    text: AppStrings.cancel,
                    onPressed: () {
                      context.pop();
                    },
                    height: sizer.h(44),
                    width: sizer.w(358),
                    textColor: AppColors.black,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    borderRadius: sizer.w(10),
                    borderColor: AppColors.greyBorder,
                    color: AppColors.white,
                  ),
                  SizedBox(height: sizer.h(12)),
                  AppButton(
                    text: AppStrings.addContact,
                    onPressed: () {
                      if (controller.formKey.currentState!.validate()) {
                        controller.addContact();
                        context.pop();
                      }
                    },
                    height: sizer.h(40),
                    width: sizer.w(358),
                    textColor: AppColors.white,
                    borderRadius: sizer.w(10),
                    color: AppColors.goldenAmber,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
