import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/features/authentication/controllers/signup_controller.dart';

class CreatePasswordScreen extends StatelessWidget {
  CreatePasswordScreen({super.key});

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final SignUpController signUpController = Get.find<SignUpController>();

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: GestureDetector(
          onTap: () => context.pop(),
          child: SvgPicture.asset(AppSvgs.arrowLeft),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: appSizer.w(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: appSizer.h(25)),
                AppText(
                  text: 'Create Password',
                  fontWeight: FontWeight.w700,
                  fontSize: appSizer.w(20),
                  color: AppColors.primary,
                ),
                SizedBox(height: appSizer.h(5)),
                AppText(
                  maxLines: 4,
                  text: AppStrings.changePasswordDesc,
                  fontSize: appSizer.w(14),
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey1,
                ),
                SizedBox(height: appSizer.h(21)),
                AppText(
                  text: 'New Password',
                  fontSize: appSizer.w(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.shelterBlack,
                ),
                SizedBox(height: appSizer.h(5)),
                Obx(
                  () => AppTextfield(
                    controller: confirmPasswordController,
                    hintText: 'Create New Password',
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: signUpController.obscurePassword.value,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(
                        top: appSizer.h(16),
                        bottom: appSizer.h(16),
                        left: appSizer.w(20),
                        right: appSizer.w(12),
                      ),
                      child: SvgPicture.asset(
                        AppSvgs.lockIcon,
                        width: appSizer.w(20),
                      ),
                    ),
                    suffixIcon: GestureDetector(
                      onTap: () => signUpController.togglePasswordVisibility(),
                      child: Icon(
                        signUpController.obscurePassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.grey1,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: appSizer.h(16)),
                AppText(
                  text: 'New Password',
                  fontSize: appSizer.w(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.shelterBlack,
                ),
                SizedBox(height: appSizer.h(5)),
                Obx(
                  () => AppTextfield(
                    controller: passwordController,
                    hintText: 'Create New Password',
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: signUpController.obscurePassword.value,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(
                        top: appSizer.h(16),
                        bottom: appSizer.h(16),
                        left: appSizer.w(20),
                        right: appSizer.w(12),
                      ),
                      child: SvgPicture.asset(
                        AppSvgs.lockIcon,
                        width: appSizer.w(20),
                      ),
                    ),
                    suffixIcon: GestureDetector(
                      onTap: () => signUpController.togglePasswordVisibility(),
                      child: Icon(
                        signUpController.obscurePassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.grey1,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: appSizer.h(302)),
                AppButton(
                  borderRadius: appSizer.w(10),
                  color: AppColors.goldenAmber2,
                  textColor: AppColors.white,
                  fontWeight: FontWeight.w700,
                  height: appSizer.h(44),
                  onPressed: () {
                    context.go(AppConstants.locationAccesRoute);
                  },
                  text: 'Change Password',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
