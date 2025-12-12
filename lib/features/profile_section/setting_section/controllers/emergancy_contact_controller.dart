import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'; // Ensure this is imported
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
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
    "name": fullNameController.text,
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

  // ------------------------------ Repositories ------------------------------
  final ProfileRepo profileRepo = ProfileRepo();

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
        Fluttertoast.showToast(
          msg: "Maximum of $maxContacts contacts already added.",
        );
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
        Fluttertoast.showToast(msg: data.message ?? 'Contact added');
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
        Fluttertoast.showToast(msg: response['message'] ?? '');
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
        Fluttertoast.showToast(msg: data.message ?? 'Contact updated');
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
}
