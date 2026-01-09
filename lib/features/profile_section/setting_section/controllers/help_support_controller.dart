import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/utils/components/dialogue/app_dialogue.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class HelpSupportController extends GetxController {
  // ------------------------------ Controllers ------------------------------
  final TextEditingController messegeController = TextEditingController();

  // ------------------------------ Rx Variables ------------------------------
  final RxBool isSubmitting = false.obs;

  // ------------------------------ Dependency Injection ------------------------------
  late final ProfileRepo profileRepo;

  HelpSupportController({ProfileRepo? profileRepo}) {
    this.profileRepo = profileRepo ?? ProfileRepo();
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  @visibleForTesting
  void showSuccessDialog(BuildContext context, VoidCallback onTap) {
    AppDialogue.helpAndSupportDialog(context, onTap: onTap);
  }

  // ------------------------------ API Calls ------------------------------
  Future<void> submitQuery(BuildContext context) async {
    try {
      isSubmitting.value = true;
      final body = {"message": messegeController.text};
      final response = await profileRepo.helpAndSupport(body);
      if (response['status'] == true) {
        if (context.mounted) {

          AppDialogue.helpAndSupportDialog(
            context,
            title: AppStrings.thankYouForReachingOut(context),
            description:
                AppStrings.weHaveReceivedYourMessageAndWillGetBackToYouSoonYourFeedbackIsImportantToUs(
                  context,
                ),
            onTap: () {
              final BottomBarController bottomController = Get.find();
              bottomController.changeTab(0);
              context.go(AppConstants.bottomBarRoute);
              messegeController.clear();
            },
          );
        }
      } else {
        if (context.mounted) {
          showToast(response['message'] ?? 'Error');
        }
      }
    } catch (e) {
      log('Error submitting query: $e');
      if (context.mounted) {}
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    messegeController.dispose();
    super.onClose();
  }
}
