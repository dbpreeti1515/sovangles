import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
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
                    // TODO: Save profile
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
                        radius: 44,
                        backgroundColor: Colors.grey.shade200,
                        child: const Icon(
                          Icons.person,
                          size: 44,
                          color: AppColors.grey1,
                        ),
                      ),
                      Container(
                        height: 28,
                        width: 28,
                        decoration: BoxDecoration(
                          color: AppColors.goldenAmber,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 16,
                          color: Colors.white,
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
                AppTextfield(
                  validator: (value) =>
                      Validator.validateContactNo(value, context),
                  hintText: '(684) 555-0102',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: SvgPicture.asset(
                      AppSvgs.callIcon,
                      height: 20,
                      width: 20,
                    ),
                  ),
                  controller: controller.phoneController,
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
