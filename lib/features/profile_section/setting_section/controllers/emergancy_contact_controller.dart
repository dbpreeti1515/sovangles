import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'; // Ensure this is imported
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/features/profile_section/setting_section/models/add_emergency_contact_model.dart';
import 'package:sovangels/features/profile_section/setting_section/models/get_emargency_contact_model.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class EmerancyContactController extends GetxController {
  // --------------------------------Controllers ------------------------------
  final fullNameController = TextEditingController();
  final phoneNumberController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );
  // final phoneNumberController = TextEditingController();
  final relationshipController = DropdownController();
  final formKey = GlobalKey<FormState>();

  // ------------------------------ Variables ----------------------------------
  List<String> relationshipList(BuildContext context) => [
    AppStrings.parents(context),
    AppStrings.spouse(context),
    AppStrings.friend(context),
    AppStrings.colleague(context),
    AppStrings.others(context),
  ];

  final contacts = <GetEmergencyContactData>[].obs;
  final Rxn<int> contactToEditIndex = Rxn<int>();
  final RxBool isLoadingContacts = false.obs;
  static const int maxContacts = 3;
  bool get canAddContact => contacts.length < maxContacts;

  Map<String, dynamic> _contactBody() => {
    "name": fullNameController.text.capitalizeFirst,
    "phoneNo":
        "+${phoneNumberController.value.countryCode}${phoneNumberController.value.nsn}",
    "relationship": relationshipController.valueSelected.value,
  };

  GetEmergencyContactData _toContactData(GetEmergencyContactData contactData) {
    return GetEmergencyContactData(
      sId: contactData.sId ?? '',
      name: contactData.name ?? '',
      relationship: contactData.relationship ?? '',
      phoneNo: contactData.phoneNo ?? '',
    );
  }

  // ------------------------------ Dependency Injection ------------------------------
  late final ProfileRepo profileRepo;
  late final CurrentUserController currentUserController;

  EmerancyContactController({
    ProfileRepo? profileRepo,
    CurrentUserController? currentUserController,
  }) {
    this.profileRepo = profileRepo ?? ProfileRepo();
    this.currentUserController =
        currentUserController ?? Get.find<CurrentUserController>();
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  @override
  void onInit() {
    super.onInit();
    getEmergencyContacts();
  }

  // ------------------------------ API Calls ------------------------------
  Future<void> getEmergencyContacts() async {
    isLoadingContacts.value = true;
    try {
      final response = await profileRepo.getEmergencyContact();
      final data = GetEmergencyContactModel.fromJson(response);
      if (data.status == true && data.data != null) {
        // Convert GetEmergencyContactData to observable list
        contacts.value = data.data!.map(_toContactData).toList();
      }
    } catch (e) {
      log('Error fetching emergency contacts: $e');
    } finally {
      isLoadingContacts.value = false;
    }
  }

  Future<void> addEmergencyContact() async {
    try {
      isLoadingContacts.value = true;
      if (!canAddContact) {
        showToast("Maximum of $maxContacts contacts already added.");
        return;
      }
      final body = _contactBody();
      final response = await profileRepo.addEmergencyContact(body);
      final data = AddEmergencyContactModel.fromJson(response);
      if (data.status == true && data.data != null) {
        contacts.add(
          _toContactData(
            GetEmergencyContactData(
              sId: data.data!.sId,
              name: data.data!.name,
              relationship: data.data!.relationship,
              phoneNo: data.data!.phoneNo,
            ),
          ),
        );
        showToast(data.message ?? 'Contact added');
        clearForm();
      }
    } catch (e) {
      log('Error saving emergency contact: $e');
    } finally {
      isLoadingContacts.value = false;
    }
  }

  // for delete emergency contact
  Future<void> deleteEmergencyContact(String id) async {
    try {
      isLoadingContacts.value = true;
      final response = await profileRepo.deleteEmergencyContact(id);
      if (response['status'] == true) {
        contacts.removeWhere((contact) => contact.sId == id);
        showToast(response['message'] ?? '');
      }
    } catch (e) {
      log('Error deleting emergency contact: $e');
    } finally {
      isLoadingContacts.value = false;
    }
  }

  // for edit emergency contact
  Future<void> editEmergencyContact(String id) async {
    try {
      isLoadingContacts.value = true;
      final body = _contactBody();
      final response = await profileRepo.editEmergencyContact(id, body);
      final data = AddEmergencyContactModel.fromJson(response);
      if (data.status == true) {
        final updated = _toContactData(
          GetEmergencyContactData(
            sId: data.data?.sId,
            name: data.data?.name,
            relationship: data.data?.relationship,
            phoneNo: data.data?.phoneNo,
          ),
        );

        final indexToUpdate =
            contactToEditIndex.value ?? contacts.indexWhere((c) => c.sId == id);
        if (indexToUpdate != -1) {
          contacts[indexToUpdate] = updated;
        } else {
          await getEmergencyContacts();
        }

        contactToEditIndex.value = null;
        showToast(data.message ?? 'Contact updated');
        clearForm();
      }
    } catch (e) {
      log('Error editing emergency contact: $e');
    } finally {
      isLoadingContacts.value = false;
    }
  }

  void prepareForEdit(GetEmergencyContactData contact, int index) {
    fullNameController.text = contact.name ?? '';
    phoneNumberController.value = PhoneNumber.parse(contact.phoneNo ?? '');
    relationshipController.valueSelected.value = contact.relationship ?? '';
    contactToEditIndex.value = index;
    if (relationshipController.isOpen.value) {
      relationshipController.closeDropdown();
    }
  }

  void clearForm() {
    fullNameController.clear();
    phoneNumberController.value = PhoneNumber(
      isoCode: phoneNumberController.value.isoCode,
      nsn: '',
    );
    relationshipController.valueSelected.value = '';
    contactToEditIndex.value = null;
    if (relationshipController.isOpen.value) {
      relationshipController.closeDropdown();
    }
  }

  // ------------------------------ Validation Methods ------------------------------

  /// Normalizes phone number to format: +{countryCode}{nsn}
  String _normalizePhoneNumber(String phoneNumber) {
    // Remove any spaces, dashes, or other formatting
    String normalized = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Ensure it starts with +
    if (!normalized.startsWith('+')) {
      normalized = '+$normalized';
    }
    return normalized;
  }

  /// Gets the formatted phone number from PhoneNumber object
  String _getFormattedPhoneNumber(PhoneNumber? phoneNumber) {
    if (phoneNumber == null) return '';
    return '+${phoneNumber.countryCode}${phoneNumber.nsn}';
  }

  /// Validates if the phone number is the user's own phone number
  String? validateOwnPhoneNumber(
    PhoneNumber? phoneNumber,
    BuildContext context,
  ) {
    if (phoneNumber == null) return null;

    final userPhoneNo = currentUserController.userModel.value?.data?.phoneNo;
    if (userPhoneNo == null || userPhoneNo.isEmpty) return null;

    final enteredPhone = _getFormattedPhoneNumber(phoneNumber);
    final normalizedUserPhone = _normalizePhoneNumber(userPhoneNo);
    final normalizedEnteredPhone = _normalizePhoneNumber(enteredPhone);

    if (normalizedEnteredPhone == normalizedUserPhone) {
      return AppStrings.cannotAddYourOwnPhoneNumber(context);
    }

    return null;
  }

  /// Validates if the phone number already exists in emergency contacts
  String? validateDuplicatePhoneNumber(
    PhoneNumber? phoneNumber,
    BuildContext context,
  ) {
    if (phoneNumber == null) return null;

    final enteredPhone = _getFormattedPhoneNumber(phoneNumber);
    final normalizedEnteredPhone = _normalizePhoneNumber(enteredPhone);

    // Check if phone number already exists in contacts
    // Exclude the current contact being edited (if any)
    String? currentEditingContactId;
    if (contactToEditIndex.value != null &&
        contactToEditIndex.value! >= 0 &&
        contactToEditIndex.value! < contacts.length) {
      currentEditingContactId = contacts[contactToEditIndex.value!].sId;
    }

    for (var contact in contacts) {
      // Skip the contact being edited (by sId for robustness)
      if (currentEditingContactId != null &&
          contact.sId == currentEditingContactId) {
        continue;
      }

      final contactPhone = contact.phoneNo ?? '';
      if (contactPhone.isNotEmpty) {
        final normalizedContactPhone = _normalizePhoneNumber(contactPhone);
        if (normalizedEnteredPhone == normalizedContactPhone) {
          return AppStrings.phoneNumberAlreadyExistsInEmergencyContacts(
            context,
          );
        }
      }
    }

    return null;
  }

  /// Combined validator for phone number
  String? validateEmergencyContactPhoneNumber(
    PhoneNumber? phoneNumber,
    BuildContext context,
  ) {
    // First check if it's the user's own phone number
    final ownPhoneError = validateOwnPhoneNumber(phoneNumber, context);
    if (ownPhoneError != null) return ownPhoneError;

    // Then check for duplicates
    final duplicateError = validateDuplicatePhoneNumber(phoneNumber, context);
    if (duplicateError != null) return duplicateError;

    return null;
  }
}
