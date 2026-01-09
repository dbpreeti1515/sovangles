import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:flutter/material.dart';

class MockGetStorage extends Fake implements GetStorage {
  final Map<String, dynamic> _storage = {};
  @override
  T? read<T>(String key) => _storage[key] as T?;
  @override
  Future<void> write(String key, dynamic value) async => _storage[key] = value;
}

void main() {
  group('LanguageController Tests', () {
    late LanguageController controller;
    late MockGetStorage mockStorage;

    setUp(() {
      Get.testMode = true;
      mockStorage = MockGetStorage();
    });

    tearDown(() {
      Get.reset();
    });

    test('loadSavedLanguage sets default if nothing saved', () {
      controller = LanguageController(storage: mockStorage);
      controller.loadSavedLanguage();
      expect(controller.selectedLanguageIndex.value, 0); // en
      expect(controller.appLocale.value.languageCode, 'en');
    });

    test('selectLanguage updates storage and locale', () {
      controller = LanguageController(storage: mockStorage);
      // We need to provide a context for Validator.setLanguage if it uses it,
      // but the controller just passes code.
      controller.selectLanguage(1, MockBuildContext()); // fr

      expect(controller.selectedLanguageIndex.value, 1);
      expect(mockStorage.read('language'), 'fr');
      expect(controller.appLocale.value.languageCode, 'fr');
    });
  });
}

class MockBuildContext extends Fake implements BuildContext {}
