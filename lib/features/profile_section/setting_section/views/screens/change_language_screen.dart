import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/custom_alert_popup.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class ChangeLanguageScreen extends StatelessWidget {
  ChangeLanguageScreen({super.key});
  final LanguageController controller = Get.put(LanguageController());
  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    return Scaffold(
      appBar: SimpleAppBar(
        title: AppStrings.changeLanguage(context),
        showBackButton: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizer.w(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.selectLanguage(context),
                fontSize: sizer.w(16),
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: sizer.h(20)),
              Column(
                children: List.generate(
                  controller.languages.length,
                  (index) => _languageTile(
                    controller.languages[index],
                    index,
                    context,
                  ),
                ),
              ),
              // const Spacer(),
              //
              // MyButton(
              //   text: AppText.save_changes(context),
              //   onTap: () => context.pop(), // Can be updated to reload screen if needed
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageTile(String label, int index, BuildContext context) {
    return Obx(() {
      AppSizer sizer = AppSizer(context);
      final isSelected = controller.selectedLanguageIndex.value == index;
      return ListTile(
        title: AppText(
          text: label,
          fontSize: sizer.w(15),
          fontWeight: FontWeight.w500,
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: AppColors.goldenAmber)
            : null,
        onTap: () {
          // controller.selectLanguage(index, context);
          CustomAlertPopup.showCustomAlertPopup(
            icon: Icons.language,
            context: context,
            title: AppStrings.changeLanguage(context),
            description: AppStrings.areYouSureYouWantToChangeLanguage(context),
            onTapText: AppStrings.yes(context),
            onTap: () {
              controller.selectLanguage(index, context);
              context.pop();
              AppSnackBar.showSnackbar(
                context: context,
                message: AppStrings.languageChangedSuccessfully(context),
              );
              context.pop();
            },
          );
        },
      );
    });
  }

  //------------------------------- Widget to build the list of languages--------------------------
  // Widget _buildLanguageList(BuildContext context) {
  //   return Obx(
  //     () => Column(
  //       children: List.generate(controller.languages.length, (index) {
  //         return _buildLanguageRow(
  //           controller.languages[index],
  //           index == controller.selectedLanguageIndex.value,
  //           () {
  //             // Call method to select language
  //             controller.selectLanguage(index, context);
  //             // Use Future.microtask to update locale safely
  //             Future.microtask(() {
  //               Get.updateLocale(Locale(controller.languageCodes[index]));
  //             });
  //             print("Locale updated to: ${controller.languageCodes[index]}");
  //           },
  //           context,
  //         );
  //       }),
  //     ),
  //   );
  // }

  // --------------------------------Reusable widget for each language row-----------------------------------
  // Widget _buildLanguageRow(
  //   String languageName,
  //   bool isSelected,
  //   VoidCallback onTap,
  //   BuildContext context,
  // ) {
  //   AppSizer sizer = AppSizer(context);
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(
  //         vertical: sizer.h(10),
  //         horizontal: sizer.w(30),
  //       ),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         children: [
  //           isSelected
  //               ? Icon(
  //                   Icons.check_circle,
  //                   color: AppColors.goldenAmber,
  //                   size: sizer.w(20),
  //                 )
  //               : Icon(
  //                   Icons.circle_outlined,
  //                   color: AppColors.goldenAmber,
  //                   size: sizer.w(20),
  //                 ),
  //           SizedBox(width: sizer.w(20)),
  //           AppText(
  //             text: languageName,
  //             fontSize: sizer.w(12),
  //             fontWeight: FontWeight.w500,
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
