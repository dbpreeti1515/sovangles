import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/cms_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  TermsAndConditionsScreen({super.key});
  final CmsController controller = Get.put(CmsController());

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(width, height * 0.065),
        child: SimpleAppBar(title: AppStrings.termsAndConditionss(context)),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        } else if (controller.cmsTermAndConditionHtmlData.value.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Lottie.asset(AppJsonImage.noData, width: width * 0.6),
                AppText(
                  text: AppStrings.termsAndConditionsNotFound(context),
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                ),
                SizedBox(height: height * 0.01),
                GestureDetector(
                  onTap: () {
                    controller.termAndCondition();
                  },
                  child: AppText(
                    text: AppStrings.retry(context),
                    fontSize: width * 0.040,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldenAmber,
                  ),
                ),
              ],
            ),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          child: Html(data: controller.cmsTermAndConditionHtmlData.value),
        );
      }),
    );
  }
}
