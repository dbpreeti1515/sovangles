import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/authentication/controllers/residence_controller.dart';
import 'package:flutter/material.dart';

void main() {
  group('ResidenceController Tests', () {
    late ResidenceController controller;

    setUp(() {
      Get.testMode = true;
      controller = ResidenceController();
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial state is correct', () {
      expect(controller.selectedIndex.value, 0);
      expect(controller.selectedMethod.value, IdentityMethod.passport);
    });

    test('selectMethod updates selectedMethod', () {
      controller.selectMethod(IdentityMethod.driversLicense);
      expect(controller.selectedMethod.value, IdentityMethod.driversLicense);

      controller.selectMethod(IdentityMethod.residenceId);
      expect(controller.selectedMethod.value, IdentityMethod.residenceId);
    });

    test('selection remains same if same method is selected', () {
      controller.selectMethod(IdentityMethod.passport);
      expect(controller.selectedMethod.value, IdentityMethod.passport);
    });
  });
}
