import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_socket_controller.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_screen_controller.dart';
import 'package:sovangels/data/services/chat_service.dart';
import 'package:flutter/material.dart';

class MockChatService extends Fake implements ChatService {
  void Function(String)? onChatStarted;
}

class TestableChatSocketController extends ChatSocketController {
  TestableChatSocketController({super.socket});

  bool refreshed = false;
  String? navigatedRoute;

  @override
  void refreshChatLists() {
    refreshed = true;
  }

  @override
  void pushRoute(BuildContext context, String route, {Object? extra}) {
    navigatedRoute = route;
  }

  @override
  BuildContext? getContext() => MockBuildContext();

  // Expose the private method for testing
  void testOnChatStarted(String chatRoomId) {
    onInit(); // Should set up the listener, but we can't easily trigger the private field
    // Instead, we can just call it directly if we want to test the logic inside
    // But since it's private, we might need to reflect it or test via the service
  }

  // Since _onChatStarted is private, I'll use a hack or just test via the mock service
}

class MockBuildContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  group('ChatSocketController Tests', () {
    late TestableChatSocketController controller;
    late MockChatService mockService;

    setUp(() {
      Get.testMode = true;
      mockService = MockChatService();
      controller = TestableChatSocketController(socket: mockService);
    });

    tearDown(() {
      Get.reset();
    });

    test('onInit sets up onChatStarted listener', () {
      controller.onInit();
      expect(mockService.onChatStarted, isNotNull);
    });

    test('onChatStarted logic refreshes and navigates', () {
      controller.onInit();
      // Directly trigger the callback
      mockService.onChatStarted!('room_abc');

      expect(controller.refreshed, isTrue);
      expect(controller.navigatedRoute, isNotNull);
    });
  });
}
