import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sovangels/utils/validators/validators.dart';

class LanguageController extends GetxController {
  final GetStorage storage = GetStorage();
  var selectedLanguageIndex = 0.obs;
  var selectedLanguage = ''.obs;
  var isLoading = false.obs;
  final List<String> languages = ['English', 'French', 'Spanish'];
  final List<String> languageCodes = [
    'en',
    'fren',
    'span',
  ]; // ISO language codes
  @override
  void onInit() {
    super.onInit();
    loadSavedLanguage();
  }

  void loadSavedLanguage() {
    String savedLang = storage.read('language') ?? 'en'; // Default to English
    int index = languageCodes.indexOf(savedLang);
    if (index != -1) {
      selectedLanguageIndex.value = index;
      selectedLanguage.value = languages[index];
      Get.updateLocale(Locale(savedLang));
    }
  }

  void selectLanguage(int index, BuildContext context) {
    selectedLanguageIndex.value = index;
    String selectedLangCode = languageCodes[index];
    Locale newLocale = Locale(selectedLangCode);
    storage.write('language', selectedLangCode);
    Get.updateLocale(newLocale);
    selectedLanguage.value = languages[index];
    Validator.setLanguage(selectedLangCode);
  }
}
