import 'dart:developer';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';

class CmsController extends GetxController {
  RxString cmsPrivacyHtmlData = ''.obs;
  RxString cmsTermAndConditionHtmlData = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    privacyPolicy();
    termAndCondition();
  }

  final ProfileRepo profileRepo = ProfileRepo();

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