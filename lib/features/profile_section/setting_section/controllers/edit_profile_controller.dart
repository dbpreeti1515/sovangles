import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';

class EditProfileController extends GetxController {
  // --------------------------- Controller initialization ----------------------------
  late final ProfileController profileController;
  final ImagePicker imagePicker = ImagePicker();

  // ---------------------------- Form Key ----------------------------
  final formKey = GlobalKey<FormState>();

  // ---------------------------- Text Editing Controllers ----------------------------
  final TextEditingController nameController = TextEditingController();
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );
  final TextEditingController emailController = TextEditingController();

  // ---------------------------- Rx Variables ----------------------------
  final RxBool isSaving = false.obs;
  XFile? pickedImage;
  var profileImagePath = ''.obs;

  // ------------------------------Helper Function ------------------

  Future<void> pickImages(ImageSource imageSource) async {
    pickedImage = await ImagePicker().pickImage(source: imageSource);

    if (pickedImage != null) {
      profileImagePath.value = pickedImage!.path;
    }
  }

  @override
  void onInit() {
    super.onInit();
    profileController = Get.find<ProfileController>();
    nameController.text = profileController.profile.value?.name ?? '';
    phoneController.value = PhoneNumber.parse(
      profileController.profile.value?.phone ?? '',
    );
    emailController.text = profileController.profile.value?.email ?? '';
  }

  Future<void> save() async {
    if (isSaving.value) return;
    isSaving.value = true;
    await profileController.updateProfile(
      name: nameController.text.trim(),
      phone: phoneController.value.nsn.trim(),
      email: emailController.text.trim(),
    );
    isSaving.value = false;
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
