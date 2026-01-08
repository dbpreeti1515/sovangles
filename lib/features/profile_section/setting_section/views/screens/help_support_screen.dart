import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/help_support_controller.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/validators/validators.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final controller = Get.put(HelpSupportController());
    final sizer = AppSizer(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.messegeController.clear();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white1,
        appBar: SimpleAppBar(
          title: AppStrings.helpSupport(context),
          showBackButton: true,
        ),
        body: Obx(
          () => controller.isSubmitting.value
              ? Center(
                  child: CircularProgressIndicator(
                    color: AppColors.goldenAmber,
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: sizer.w(22),
                        vertical: sizer.h(30),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Illustration Section
                          Center(
                            child: SizedBox(
                              height: sizer.h(280),
                              child: Image.asset(AppImagesPng.helpSupport),
                            ),
                          ),

                          SizedBox(height: sizer.h(5)),

                          // How can we help you section
                          Center(
                            child: AppText(
                              text: AppStrings.howCanWeHelpYou(context),
                              fontWeight: FontWeight.w700,
                              color: AppColors.black,
                              fontSize: sizer.w(18),
                            ),
                          ),

                          SizedBox(height: sizer.h(16)),

                          // Email support section
                          Row(
                            children: [
                              Image.asset(
                                AppImagesPng.emailSupport,
                                height: sizer.h(32),
                                width: sizer.w(32),
                              ),

                              SizedBox(width: sizer.w(12)),
                              AppText(
                                text: 'support@sovangel.com',
                                fontWeight: FontWeight.w500,
                                color: AppColors.black,
                                fontSize: sizer.w(14),
                              ),
                            ],
                          ),

                          SizedBox(height: sizer.h(20)),

                          // Write Us section
                          AppText(
                            text: AppStrings.writeUs(context),
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                            fontSize: sizer.w(20),
                          ),

                          SizedBox(height: sizer.h(12)),

                          // Query input field
                          Form(
                            key: formKey,
                            child: AppTextfield(
                              hintText: AppStrings.haveAnyQuery(context),
                              controller: controller.messegeController,
                              maxLines: 3,
                              height: sizer.h(120),
                              validator: (value) =>
                                  Validator.validateQuery(value, context),
                            ),
                          ),

                          SizedBox(height: sizer.h(30)),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        bottomNavigationBar: Container(
          width: sizer.w(402),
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
            horizontal: sizer.w(22),
            vertical: sizer.h(22),
          ),
          child: SafeArea(
            child: AppButton(
              text: AppStrings.submit(context),
              color: AppColors.goldenAmber2,
              textColor: AppColors.white,
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w600,
              borderRadius: sizer.w(10),
              borderColor: AppColors.goldenAmber2,
              onPressed: () {
                // controller.submitQuery(context);
                if (formKey.currentState!.validate()) {
                  controller.submitQuery(context);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
