import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';

class CmsController extends GetxController {
  RxString cmsPrivacyHtmlData = ''.obs;
  RxString cmsTermAndConditionHtmlData = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    privacyPolicy();
    termAndCondition();

    // Listen to language changes and reload content
    _listenToLanguageChanges();
  }

  void _listenToLanguageChanges() {
    // Check if LanguageController is registered
    if (Get.isRegistered<LanguageController>()) {
      final languageController = Get.find<LanguageController>();

      // Listen to language changes and reload CMS content
      ever(languageController.appLocale, (Locale locale) {
        log(
          "Language changed to: ${locale.languageCode}, reloading CMS content",
        );
        privacyPolicy();
        termAndCondition();
      });
    }
  }

  late final ProfileRepo profileRepo;

  CmsController({ProfileRepo? profileRepo}) {
    this.profileRepo = profileRepo ?? ProfileRepo();
  }

  Future<void> privacyPolicy() async {
    isLoading.value = true;

    try {
      final response = await profileRepo.getPrivacyPolicy();
      // final model = CMSModel.fromJson(response);

      if (response["status"] == true && response["data"] != null) {
        cmsPrivacyHtmlData.value = response["data"]["content"]!;
      }
    } catch (e, stackTrace) {
      log("************************${e.toString()} ${stackTrace.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> termAndCondition() async {
    isLoading.value = true;

    try {
      final response = await profileRepo.getTermAndCondition();
      // final model = CMSModel.fromJson(response);

      if (response["status"] == true && response["data"] != null) {
        cmsTermAndConditionHtmlData.value = response["data"]["content"]!;
      }
    } catch (e, stackTrace) {
      log("************************${e.toString()} ${stackTrace.toString()}");
    } finally {
      isLoading.value = false;
    }
  }
}
