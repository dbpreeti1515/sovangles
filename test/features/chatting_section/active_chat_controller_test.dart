import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/chatting_section/controllers/active_chat_controller.dart';
import 'package:sovangels/features/chatting_section/chat_request/chat_request.dart';
import 'package:sovangels/features/chatting_section/Model/chat_list_model.dart';
import 'package:flutter/material.dart';

class MockChatRequestRepo extends Fake implements ChatRequestRepo {
  final Future<Map<String, dynamic>> Function()? mockGetChatRequest;
  MockChatRequestRepo({this.mockGetChatRequest});

  @override
  Future<Map<String, dynamic>> getChatRequest(String type) async {
    if (mockGetChatRequest != null) return mockGetChatRequest!();
    return {'status': true, 'data': <ChatDataModel>[]};
  }
}

class TestableActiveChatController extends ActiveChatController {
  TestableActiveChatController({super.repo});

  String? navigatedRoute;

  @override
  void pushRoute(BuildContext context, String route, {Object? extra}) {
    navigatedRoute = route;
  }
}

class MockBuildContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  group('ActiveChatController Tests', () {
    late TestableActiveChatController controller;
    late MockChatRequestRepo mockRepo;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockChatRequestRepo();
    });

    tearDown(() {
      Get.reset();
    });

    test('fetchActiveChats updates list on success', () async {
      final mockData = [
        ChatDataModel(chatRoomId: 'active_1', participants: []),
      ];
      mockRepo = MockChatRequestRepo(
        mockGetChatRequest: () async => {'status': true, 'data': mockData},
      );
      controller = TestableActiveChatController(repo: mockRepo);

      await controller.fetchActiveChats();

      expect(controller.activeChats.length, 1);
      expect(controller.activeChats[0].chatRoomId, 'active_1');
    });

    test('openChat navigates to chat screen', () {
      final chat = ChatDataModel(chatRoomId: 'active_1', participants: []);
      controller = TestableActiveChatController(repo: mockRepo);

      controller.openChat(chat, MockBuildContext());

      expect(controller.navigatedRoute, isNotNull);
    });
  });
}
