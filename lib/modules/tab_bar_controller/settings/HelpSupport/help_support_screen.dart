import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/constants/app_image_png.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/core/utils/app_textfield.dart';
import 'package:sovangels/core/utils/app_button.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/HelpSupport/help_support_controller.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HelpSupportController());
    final sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: AppText(
          text: 'Help Support',
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: sizer.w(16),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(sizer.w(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Illustration Section
              Center(
                child: Container(
                  height: sizer.h(280),
                  child: Image.asset(AppImagesPng.helpSupport),
                ),
              ),

              SizedBox(height: sizer.h(5)),

              // How can we help you section
              Center(
                child: AppText(
                  text: 'How can we help you?',
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                  fontSize: sizer.w(18),
                ),
              ),

              SizedBox(height: sizer.h(16)),

              // Email support section
              GestureDetector(
                onTap: controller.openEmailSupport,
                child: Row(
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
              ),

              SizedBox(height: sizer.h(20)),

              // Write Us section
              AppText(
                text: 'Write Us :',
                fontWeight: FontWeight.w600,
                color: AppColors.black,
                fontSize: sizer.w(20),
              ),

              SizedBox(height: sizer.h(12)),

              // Query input field
              AppTextfield(
                hintText: 'Have any query?',
                controller: controller.queryController,
                maxLines: 3,
                height: sizer.h(120),
              ),

              SizedBox(height: sizer.h(30)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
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
            left: sizer.w(22),
            right: sizer.w(22),
            bottom: sizer.h(22),
            top: sizer.h(10),
          ),
          child: Obx(
            () => AppButton(
              text: controller.isSubmitting ? 'Submitting...' : 'Save',
              color: AppColors.goldenAmber2,
              textColor: AppColors.white,
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w600,
              borderRadius: sizer.w(10),
              borderColor: AppColors.goldenAmber2,
              height: sizer.h(44),
              onPressed: controller.isSubmitting
                  ? null
                  : () {
                      controller.submitQuery();
                    },
            ),
          ),
        ),
      ),
    );
  }
}
