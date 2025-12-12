import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/features/profile_section/setting_section/models/update_profile_model.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class EditProfileController extends GetxController {
  // --------------------------- Controller initialization ----------------------------
  final CurrentUserController currentUserController =
      Get.find<CurrentUserController>();
  final ImagePicker imagePicker = ImagePicker();

  // ---------------------------- Form Key ----------------------------
  // final formKey = GlobalKey<FormState>();

  // ---------------------------- Text Editing Controllers ----------------------------
  final TextEditingController nameController = TextEditingController();
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );
  final TextEditingController emailController = TextEditingController();

  // ---------------------------- Rx Variables ----------------------------
  XFile? pickedImage;
  var profileImagePath = ''.obs;

  // ------------------------------Helper Function ------------------

  Future<void> pickImages(ImageSource imageSource, BuildContext context) async {
    pickedImage = await ImagePicker().pickImage(source: imageSource);

    if (pickedImage != null) {
      profileImagePath.value = pickedImage!.path;
      if (context.mounted) {
        updateProfilePicture(context);
      }
    }
  }

  // -----------------------------Repo Instance-----------------------------------
  final ProfileRepo profileRepo = ProfileRepo();

  // -----------------------------Api Calling-----------------------------------
  Future<void> updateProfile(BuildContext context) async {
    try {
      context.loaderOverlay.show();

      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "fullName": nameController.text.trim(),
        "email": emailController.text.trim(),
      };

      final response = await profileRepo.updateProfile(body);
      final model = UpdateProfileModel.fromJson(response);

      if (model.status == true) {
        // Update local user model
        currentUserController.userModel.update((user) {
          if (user != null) {
            user.data?.fullName = nameController.text.trim();
            user.data?.email = emailController.text.trim();
            user.data?.phoneNo =
                "+${phoneController.value.countryCode}${phoneController.value.nsn}";
          }
        });

        await currentUserController.getCurrentUser();

        // --- 🔥 CHECK IF PHONE VERIFICATION REQUIRED ---
        if (model.verifyPhoneNumber == true) {
          final phoneNumber =
              "+${phoneController.value.countryCode}${phoneController.value.nsn}";

          if (context.mounted) {
            context.loaderOverlay.hide();

            // Redirect to Verify New Number Screen
            context.push(
              AppConstants.verifyNewNumberRoute,
              extra: {"number": phoneNumber},
            );
          }
          return; // stop further execution
        }

        // Normal profile update success (no verification required)
        if (context.mounted) {
          context.pop();
          AppSnackBar.showSnackbar(
            context: context,
            message: response["message"] ?? '',
          );
        }
      }
    } catch (e) {
      log(e.toString());
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  // Update Profile Picture
  Future<void> updateProfilePicture(BuildContext context) async {
    try {
      context.loaderOverlay.show();
      if (pickedImage == null) {
        Fluttertoast.showToast(msg: "Please pick an image first");
        return;
      }

      final response = await profileRepo.updateProfilePicture(pickedImage!);
      if (response["status"] == true) {
        currentUserController.userModel.update((user) {
          if (user != null) {
            user.data?.profilePicture = response["data"]["profilePicture"];
          }
        });
      }
    } catch (e) {
      log(e.toString());
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  // ------------------------------ Lifecycle Methods ------------------------------

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    ever(currentUserController.userModel, (user) {
      if (user != null && user.data != null) {
        nameController.text = user.data!.fullName ?? "";
        phoneController.value = PhoneNumber.parse(user.data!.phoneNo ?? '');
        emailController.text = user.data!.email ?? "";
        profileImagePath.value = user.data!.profilePicture ?? "";
      }
    });
  }

  void _loadUserData() {
    final currentUser = currentUserController.userModel.value;
    if (currentUser != null && currentUser.data != null) {
      nameController.text = currentUser.data!.fullName ?? "";
      phoneController.value = PhoneNumber.parse(
        currentUser.data!.phoneNo ?? '',
      );
      emailController.text = currentUser.data!.email ?? "";
      profileImagePath.value = currentUser.data!.profilePicture ?? "";
    }
  }
}
