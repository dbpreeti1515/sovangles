import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/emergancy_contact_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/models/emargency_contact_model.dart';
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
  EmergencyContactModel? contactToEdit,
  int? index,
}) {
  final sizer = AppSizer(context);

  if (contactToEdit != null && index != null) {
    controller.prepareForEdit(contactToEdit, index);
  } else {
    controller.clearForm();
  }

  showDialog(
    context: context,
    barrierDismissible: true,
    useSafeArea: true,
    builder: (context) {
      return Obx(() {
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
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Updated Title based on state
                      AppText(
                        text: contactToEdit != null
                            ? AppStrings.emergencyContact(context)
                            : AppStrings.addEmergencyContact(context),
                        fontSize: sizer.w(18),
                        fontWeight: FontWeight.w500,
                        color: AppColors.shelterBlack,
                      ),
                      AppText(
                        text: AppStrings.addTrustedContact(context),
                        fontSize: sizer.w(13),
                        fontWeight: FontWeight.w400,
                        color: AppColors.greyText3,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: sizer.h(20)),

                      // Full Name Field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppText(
                          text: AppStrings.fullName(context),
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
                        hintText: AppStrings.enterFullName(context),
                        prefixIcon: SvgPicture.asset(
                          AppSvgs.userIcon,
                          fit: BoxFit.scaleDown,
                        ),
                        validator: (value) =>
                            Validator.validateName(value, context),
                      ),
                      SizedBox(height: sizer.h(12)),

                      // Phone Number Field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppText(
                          text: AppStrings.phoneNum(context),
                          fontSize: sizer.w(13),
                          fontWeight: FontWeight.w600,
                          color: AppColors.shelterBlack,
                          maxLines: 1,
                          textAlign: TextAlign.start,
                        ),
                      ),
                      SizedBox(height: sizer.h(5)),
                      PhoneFormField(
                        controller: controller.phoneNumberController,
                        validator: PhoneValidator.compose([
                          PhoneValidator.required(
                            context,
                            errorText: AppStrings.pleaseEnterValidContactNo(
                              context,
                            ),
                          ),
                          PhoneValidator.validMobile(
                            context,
                            errorText: AppStrings.pleaseEnterValidContactNo(
                              context,
                            ),
                          ),
                        ]),
                        countryButtonStyle: CountryButtonStyle(
                          flagSize: sizer.w(22),
                          padding: EdgeInsets.only(
                            left: sizer.w(20),
                            // right: sizer.w(12),
                          ),
                        ),
                        style: TextStyle(
                          fontFamily: GoogleFonts.montserrat().fontFamily,
                          fontSize: sizer.w(14),
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.white,
                          hintText: AppStrings.enterPhoneNum(context),
                          hintStyle: TextStyle(
                            fontFamily: GoogleFonts.montserrat().fontFamily,
                            fontWeight: FontWeight.w500,
                            fontSize: sizer.w(15),
                            color: AppColors.shelterGrey,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.greyBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.white2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.red),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.greyBorder),
                          ),
                        ),
                      ),
                      SizedBox(height: sizer.h(12)),
                      // Relationship Dropdown
                      CustomExpandedDropdown(
                        title: AppStrings.relationship(context),
                        controller: controller.relationshipController,
                        buttonWidth: sizer.w(322),
                        buttonHeight: sizer.h(52),
                        listOfItems: controller.relationshipList(context),
                        validator: (value) =>
                            Validator.nullValidator(value, context),
                      ),
                      SizedBox(height: sizer.h(12)),

                      // Cancel Button
                      AppButton(
                        text: AppStrings.cancel(context),
                        onPressed: () {
                          controller.clearForm();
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

                      // Save/Add Button (Text changes based on state)
                      AppButton(
                        text: controller.contactToEditIndex.value != null
                            ? AppStrings.saveChanges(context)
                            : AppStrings.addContact(context),
                        onPressed: () {
                          if (controller.formKey.currentState!.validate()) {
                            controller.saveContact();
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
          ),
        );
      }); // End of Obx
    },
  ).then((_) {
    controller.clearForm();
  });
}
