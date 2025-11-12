import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'; // Ensure this is imported
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/setting_section/models/emargency_contact_model.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class EmerancyContactController extends GetxController {
  // --------------------------------Controllers ------------------------------
  final fullNameController = TextEditingController();
  final phoneNumberController = TextEditingController();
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

  // String get dialogTitle => contactToEditIndex.value != null
  //     ? AppStrings.emergencyContact(context)
  //     : AppStrings.addEmergencyContact(context);

  // ------------------------------ Core Logic ---------------------------------

  /// Saves or updates a contact based on the current form state and edit index.

  void saveContact() {
    if (fullNameController.text.isEmpty ||
        phoneNumberController.text.isEmpty ||
        relationshipController.valueSelected.value.isEmpty) {
      return;
    }

    final newContactData = EmergencyContactModel(
      name: fullNameController.text,
      phoneNumber: phoneNumberController.text,
      relation: relationshipController.valueSelected.value,
    );

    if (contactToEditIndex.value != null) {
      // Update the existing contact at the tracked index.
      final index = contactToEditIndex.value!;
      contacts[index] = newContactData;
      Fluttertoast.showToast(
        msg: "${newContactData.name} updated successfully.",
      );
    } else {
      // Add a new contact if the limit is not reached.
      if (canAddContact) {
        contacts.add(newContactData);
        Fluttertoast.showToast(
          msg: "${newContactData.name} added successfully.",
        );
      } else {
        Fluttertoast.showToast(
          msg: "Maximum of $maxContacts contacts already added.",
        );
        return; // Do not clear the form if adding failed due to limit
      }
    }
    clearForm();
  }

  /// Sets up the form fields for editing a specific contact.
  void prepareForEdit(EmergencyContactModel contact, int index) {
    fullNameController.text = contact.name;
    phoneNumberController.text = contact.phoneNumber;
    relationshipController.valueSelected.value = contact.relation;
    contactToEditIndex.value = index;
    if (relationshipController.isOpen.value) {
      relationshipController.closeDropdown();
    }
  }

  /// Removes a contact from the list.
  void removeContact(int index) {
    if (index >= 0 && index < contacts.length) {
      contacts.removeAt(index);
      Fluttertoast.showToast(msg: "Contact removed successfully.");
      clearForm();
    }
  }

  /// Clears form fields and resets the edit state.
  void clearForm() {
    fullNameController.clear();
    phoneNumberController.clear();
    relationshipController.valueSelected.value = '';
    contactToEditIndex.value = null; // Reset edit state
    // Important: Force close dropdown state when closing the dialog
    if (relationshipController.isOpen.value) {
      relationshipController.closeDropdown();
    }
  }

  // @override
  // void onInit() {
  //   super.onInit();
  //   relationshipController.initializeButtonStates(relationshipList(context));
  // }
}
