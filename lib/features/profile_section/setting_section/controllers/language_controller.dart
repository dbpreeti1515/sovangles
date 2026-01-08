import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sovangels/utils/validators/validators.dart';

class LanguageController extends GetxController {
  late final GetStorage storage;

  LanguageController({GetStorage? storage}) {
    this.storage = storage ?? GetStorage();
  }
  var selectedLanguageIndex = 0.obs;
  var selectedLanguage = ''.obs;
  var isLoading = false.obs;
  final List<String> languages = ['English', 'Français', 'Español'];
  final List<String> languageCodes = ['en', 'fr', 'es'];
  @override
  void onInit() {
    super.onInit();
    loadSavedLanguage();
  }

  void loadSavedLanguage() {
    String savedLang = storage.read('language') ?? 'en';
    int index = languageCodes.indexOf(savedLang);
    if (index != -1) {
      selectedLanguageIndex.value = index;
      selectedLanguage.value = languages[index];
      appLocale.value = Locale(savedLang);
      Get.updateLocale(appLocale.value);
    }
  }

  var appLocale = const Locale('en').obs;

  void selectLanguage(int index, BuildContext context) {
    selectedLanguageIndex.value = index;
    String selectedLangCode = languageCodes[index];
    Locale newLocale = Locale(selectedLangCode);
    storage.write('language', selectedLangCode);
    appLocale.value = newLocale;
    Get.updateLocale(newLocale);
    selectedLanguage.value = languages[index];
    Validator.setLanguage(selectedLangCode);
  }
}
