import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/edit_profile_controller.dart';
import 'package:sovangels/utils/validators/validators.dart';

import '../../../../../utils/constants/app_sizer.dart';
import '../../../../../utils/constants/app_strings.dart';
import '../../../../../utils/components/buttons/app_button.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditProfileController());
    final appSizer = AppSizer(context);

    return Form(
      key: controller.formKey,
      child: Scaffold(
        backgroundColor: AppColors.white1,
        appBar: SimpleAppBar(
          title: AppStrings.editProfile(context),
          showBackButton: true,
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: appSizer.w(22),
                right: appSizer.w(22),
                bottom: appSizer.h(22),
                top: appSizer.h(10),
              ),
              child: AppButton(
                text: AppStrings.saveChanges(context),
                color: AppColors.goldenAmber2,
                textColor: AppColors.white,
                fontSize: appSizer.w(16),
                fontWeight: FontWeight.w600,
                borderRadius: appSizer.w(10),
                borderColor: AppColors.goldenAmber2,
                height: appSizer.h(44),
                onPressed: () {
                  if (controller.formKey.currentState!.validate()) {
                    context.pop();
                  }
                  //   if (controller.isSaving) {
                  //     controller.save();
                  //   } else {
                  //     controller.save();
                  //   }
                },
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: appSizer.w(50),
                        backgroundColor: Colors.grey.shade200,
                        child: Obx(
                          () => ClipOval(
                            child: (controller.profileImagePath.isNotEmpty)
                                ? Image.file(
                                    File(controller.profileImagePath.value),
                                    width: 200,
                                    height: 200,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    AppImagesPng.profileUser,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          AppBottomSheet.showImageSourceBottomSheet(
                            context,
                            cameraTap: () {
                              context.pop();
                              controller.pickImages(ImageSource.camera);
                            },
                            galleryTap: () {
                              context.pop();
                              controller.pickImages(ImageSource.gallery);
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(appSizer.w(6)),
                          height: appSizer.h(28),
                          width: appSizer.w(28),
                          decoration: BoxDecoration(
                            color: AppColors.goldenAmber2,
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            AppSvgs.editIcon,
                            fit: BoxFit.scaleDown,

                            colorFilter: ColorFilter.mode(
                              AppColors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _label(AppStrings.fullName(context), appSizer),
                const SizedBox(height: 8),
                AppTextfield(
                  validator: (value) => Validator.validateName(value, context),
                  hintText: 'Leslie Alexander',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: SvgPicture.asset(
                      AppSvgs.userIcon,
                      height: 20,
                      width: 20,
                    ),
                  ),
                  controller: controller.nameController,
                ),

                const SizedBox(height: 16),
                _label(AppStrings.phoneNum(context), appSizer),
                const SizedBox(height: 8),
                PhoneFormField(
                  controller: controller.phoneController,
                  validator: PhoneValidator.compose([
                    PhoneValidator.required(
                      context,
                      errorText: AppStrings.pleaseEnterValidContactNo(context),
                    ),
                    PhoneValidator.validMobile(
                      context,
                      errorText: AppStrings.pleaseEnterValidContactNo(context),
                    ),
                  ]),
                  countryButtonStyle: CountryButtonStyle(
                    flagSize: appSizer.w(22),
                    padding: EdgeInsets.only(
                      left: appSizer.w(20),
                      // right: sizer.w(12),
                    ),
                  ),
                  style: GoogleFonts.montserrat(
                    fontSize: appSizer.w(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.white,
                    hintText: AppStrings.enterPhoneNum(context),
                    hintStyle: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w500,
                      fontSize: appSizer.w(15),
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

                const SizedBox(height: 16),
                _label(AppStrings.email(context), appSizer),
                const SizedBox(height: 8),
                AppTextfield(
                  validator: (value) => Validator.validateEmail(value, context),
                  hintText: 'lesliealexander@gmail.com',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: SvgPicture.asset(
                      AppSvgs.mailIcon,
                      height: 20,
                      width: 20,
                    ),
                  ),
                  controller: controller.emailController,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, AppSizer appSizer) {
    return AppText(
      text: text,
      fontWeight: FontWeight.w600,
      color: AppColors.primary,
      fontSize: appSizer.w(16),
    );
  }
}
