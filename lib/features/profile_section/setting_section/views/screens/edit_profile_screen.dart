import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:sovangels/utils/components/textfields/phone_field.dart';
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
    final formKey = GlobalKey<FormState>();

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          Get.delete<EditProfileController>();
        }
      },
      child: Form(
        key: formKey,
        child: GestureDetector(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            backgroundColor: AppColors.white1,
            appBar: SimpleAppBar(
              title: AppStrings.editProfile(context),
              showBackButton: true,
            ),
            bottomNavigationBar: Container(
              width: appSizer.w(402),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((.2 * 255).round()),
                    blurRadius: 5,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(
                horizontal: appSizer.w(22),
                vertical: appSizer.h(22),
              ),
              child: SafeArea(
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
                    if (formKey.currentState!.validate()) {
                      controller.updateProfile(context);
                    }
                  },
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(appSizer.w(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: appSizer.w(8)),
                      Center(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: appSizer.w(1),
                                ),
                              ),
                              child: Obx(
                                () => GestureDetector(
                                  onTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    AppBottomSheet.showImageSourceBottomSheet(
                                      context,
                                      cameraTap: () {
                                        context.pop();
                                        controller.pickImages(
                                          ImageSource.camera,
                                          context,
                                        );
                                      },
                                      galleryTap: () {
                                        context.pop();
                                        controller.pickImages(
                                          ImageSource.gallery,
                                          context,
                                        );
                                      },
                                    );
                                    // if (controller.profileImagePath.isEmpty) {
                                    //   return;
                                    // }

                                    // ImageView.showImageView(
                                    //   context: context,
                                    //   image: controller.profileImagePath.value,
                                    // );
                                  },
                                  child: ClipOval(
                                    child:
                                        (controller.profileImagePath.isNotEmpty)
                                        ? CacheImage(
                                            image: controller
                                                .profileImagePath
                                                .value,
                                            width: appSizer.w(102),
                                            height: appSizer.h(100),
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
                            ),
                            InkWell(
                              onTap: () {
                                AppBottomSheet.showImageSourceBottomSheet(
                                  context,
                                  cameraTap: () {
                                    context.pop();
                                    controller.pickImages(
                                      ImageSource.camera,
                                      context,
                                    );
                                  },
                                  galleryTap: () {
                                    context.pop();
                                    controller.pickImages(
                                      ImageSource.gallery,
                                      context,
                                    );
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

                      SizedBox(height: appSizer.h(24)),
                      _label(AppStrings.fullName(context), appSizer),
                      SizedBox(height: appSizer.h(8)),
                      AppTextfield(
                        validator: (value) =>
                            Validator.validateName(value, context),
                        hintText: AppStrings.enterFullName(context),
                        textCapitalization: TextCapitalization.words,
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: appSizer.w(12),
                            vertical: appSizer.h(12),
                          ),
                          child: SvgPicture.asset(
                            AppSvgs.userIcon,
                            height: appSizer.h(20),
                            width: appSizer.w(20),
                          ),
                        ),
                        controller: controller.nameController,
                      ),

                      SizedBox(height: appSizer.h(16)),
                      _label(AppStrings.phoneNum(context), appSizer),
                      SizedBox(height: appSizer.h(8)),
                      PhoneInputField(
                        controller: controller.phoneController,
                        hintText: AppStrings.enterPhoneNum(context),
                      ),

                      SizedBox(height: appSizer.h(16)),
                      _label(AppStrings.email(context), appSizer),
                      SizedBox(height: appSizer.h(8)),
                      AppTextfield(
                        validator: (value) =>
                            Validator.validateEmail(value, context),
                        hintText: AppStrings.enterEmail(context),
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: appSizer.w(12),
                            vertical: appSizer.h(12),
                          ),
                          child: SvgPicture.asset(
                            AppSvgs.mailIcon,
                            height: appSizer.h(20),
                            width: appSizer.w(20),
                          ),
                        ),
                        controller: controller.emailController,
                      ),
                    ],
                  ),
                ),
              ),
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
