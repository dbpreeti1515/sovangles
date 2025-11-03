import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';

class EmerancyContactController extends GetxController {
  // --------------------------------Controllers ------------------------------
  final fullNameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final relationshipController = DropdownController();
  final formKey = GlobalKey<FormState>();
  // ------------------------------ Variables ----------------------------------
  final List<String> relationshipList = [
    'Parents',
    'Spouse',
    'Friend',
    'Colleague',
    'Other',
  ];

  // List of added contacts
  final contacts = <Map<String, String>>[].obs;

  void addContact() {
    if (fullNameController.text.isNotEmpty &&
        phoneNumberController.text.isNotEmpty &&
        relationshipController.valueSelected.value.isNotEmpty) {
      contacts.add({
        "name": fullNameController.text,
        "phone": phoneNumberController.text,
        "relationship": relationshipController.valueSelected.value,
      });

      // Clear fields
      fullNameController.clear();
      phoneNumberController.clear();
      relationshipController.valueSelected.value = '';
    }
  }

  void removeContact(int index) {
    contacts.removeAt(index);
  }
}
