import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/features/authentication/controllers/location_access_controller.dart';
import 'package:flutter/material.dart';

class TestableLocationAccessController extends LocationAccessController {
  bool? locationServiceEnabled;
  PermissionStatus? permissionStatus;
  String? toastMsg;
  String? navigatedRoute;
  bool settingsOpened = false;

  @override
  Future<bool> isLocationServiceEnabled() async =>
      locationServiceEnabled ?? true;

  @override
  Future<PermissionStatus> requestPermission() async =>
      permissionStatus ?? PermissionStatus.granted;

  @override
  void showToast(String msg) => toastMsg = msg;

  @override
  void goRoute(BuildContext context, String route) => navigatedRoute = route;

  @override
  Future<bool> openSettings() async {
    settingsOpened = true;
    return true;
  }
}

class MockBuildContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  group('LocationAccessController Tests', () {
    late TestableLocationAccessController controller;

    setUp(() {
      Get.testMode = true;
      controller = TestableLocationAccessController();
    });

    tearDown(() {
      Get.reset();
    });

    test('requestLocationPermission handles disabled service', () async {
      controller.locationServiceEnabled = false;
      await controller.requestLocationPermission(MockBuildContext());
      expect(controller.toastMsg, isNotNull);
      expect(controller.isLoading.value, isFalse);
    });

    test('requestLocationPermission handles granted permission', () async {
      controller.permissionStatus = PermissionStatus.granted;
      await controller.requestLocationPermission(MockBuildContext());
      expect(controller.navigatedRoute, isNotNull);
    });

    test(
      'requestLocationPermission handles permanently denied permission',
      () async {
        controller.permissionStatus = PermissionStatus.permanentlyDenied;
        await controller.requestLocationPermission(MockBuildContext());
        expect(controller.toastMsg, isNotNull);
        expect(controller.settingsOpened, isTrue);
      },
    );

    test('requestLocationPermission handles denied permission', () async {
      controller.permissionStatus = PermissionStatus.denied;
      await controller.requestLocationPermission(MockBuildContext());
      expect(controller.toastMsg, isNotNull);
    });
  });
}
