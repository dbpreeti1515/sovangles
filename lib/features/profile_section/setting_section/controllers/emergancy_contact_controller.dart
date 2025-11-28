import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'; // Ensure this is imported
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/profile_section/setting_section/models/emargency_contact_model.dart';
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

  final contacts = <EmergencyContactModel>[].obs;
  final Rxn<int> contactToEditIndex = Rxn<int>();
  static const int maxContacts = 3;
  bool get canAddContact => contacts.length < maxContacts;

  void saveContact() {
    if (fullNameController.text.isEmpty ||
        !phoneNumberController.value.isValid() ||
        relationshipController.valueSelected.value.isEmpty) {
      return;
    }

    final newContactData = EmergencyContactModel(
      name: fullNameController.text,
      phoneNumber:
          "+${phoneNumberController.value.countryCode}-${phoneNumberController.value.nsn}",
      relation: relationshipController.valueSelected.value,
    );

    if (contactToEditIndex.value != null) {
      final index = contactToEditIndex.value!;
      contacts[index] = newContactData;
      Fluttertoast.showToast(
        msg: "${newContactData.name} updated successfully.",
      );
    } else {
      if (canAddContact) {
        contacts.add(newContactData);
        Fluttertoast.showToast(
          msg: "${newContactData.name} added successfully.",
        );
      } else {
        Fluttertoast.showToast(
          msg: "Maximum of $maxContacts contacts already added.",
        );
        return;
      }
    }
    clearForm();
  }

  void prepareForEdit(EmergencyContactModel contact, int index) {
    fullNameController.text = contact.name;
    phoneNumberController.value = PhoneNumber.parse(contact.phoneNumber);
    relationshipController.valueSelected.value = contact.relation;
    contactToEditIndex.value = index;
    if (relationshipController.isOpen.value) {
      relationshipController.closeDropdown();
    }
  }

  void removeContact(int index) {
    if (index >= 0 && index < contacts.length) {
      contacts.removeAt(index);
      Fluttertoast.showToast(msg: "Contact removed successfully.");
      clearForm();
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
