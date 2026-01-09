import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';

void main() {
  group('DropdownController Tests', () {
    late DropdownController controller;

    setUp(() {
      Get.testMode = true;
      controller = DropdownController();
    });

    tearDown(() {
      Get.reset();
    });

    test('toggleDropdown changes isOpen state', () {
      expect(controller.isOpen.value, isFalse);
      controller.toggleDropdown();
      expect(controller.isOpen.value, isTrue);
      controller.toggleDropdown();
      expect(controller.isOpen.value, isFalse);
    });

    test('closeDropdown sets isOpen to false', () {
      controller.isOpen.value = true;
      controller.closeDropdown();
      expect(controller.isOpen.value, isFalse);
    });

    test('selectOption updates current selection and button states', () {
      controller.initializeButtonStates(['A', 'B', 'C']);
      controller.selectOption('B');
      expect(controller.valueSelected.value, 'B');
      expect(controller.isSelected('B'), isTrue);
      expect(controller.isSelected('A'), isFalse);
    });

    test('initializeButtonStates clears and sets new states', () {
      controller.initializeButtonStates(['X', 'Y']);
      expect(controller.buttonStates.containsKey('X'), isTrue);
      expect(controller.buttonStates['X'], isFalse);
    });
  });
}
