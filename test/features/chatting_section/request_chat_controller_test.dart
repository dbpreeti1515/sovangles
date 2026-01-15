import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/chatting_section/controllers/request_chat_controller.dart';
import 'package:sovangels/features/chatting_section/chat_request/chat_request.dart';
import 'package:sovangels/data/services/chat_service.dart';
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

class MockChatService extends Fake implements ChatService {
  String? acceptedUserId;
  String? acceptedChatRoomId;

  @override
  Future<void> acceptChat(String userId, String chatRoomId) async {
    acceptedUserId = userId;
    acceptedChatRoomId = chatRoomId;
  }
}

class TestableRequestChatController extends RequestChatController {
  TestableRequestChatController({super.repo, super.chatService});

  String? userId;
  String? navigatedRoute;

  @override
  Future<String?> getUserId() async => userId ?? 'user_1';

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
  group('RequestChatController Tests', () {
    late TestableRequestChatController controller;
    late MockChatRequestRepo mockRepo;
    late MockChatService mockService;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockChatRequestRepo();
      mockService = MockChatService();
    });

    tearDown(() {
      Get.reset();
    });

    test('fetchPendingChats updates list on success', () async {
      final mockData = [ChatDataModel(chatRoomId: 'room_1', participants: [])];
      mockRepo = MockChatRequestRepo(
        mockGetChatRequest: () async => {'status': true, 'data': mockData},
      );
      controller = TestableRequestChatController(
        repo: mockRepo,
        chatService: mockService,
      );

      await controller.fetchPendingChats();

      expect(controller.pendingChats.length, 1);
      expect(controller.pendingChats[0].chatRoomId, 'room_1');
    });

    test('acceptChat calls service and navigates', () async {
      final otherUser = Participants(userId: 'user_2', fullName: 'Other');
      final chat = ChatDataModel(
        chatRoomId: 'room_1',
        participants: [
          Participants(userId: 'user_1', fullName: 'Me'),
          otherUser,
        ],
      );
      controller = TestableRequestChatController(
        repo: mockRepo,
        chatService: mockService,
      );
      controller.userId = 'user_1';

      await controller.acceptChat(chat, MockBuildContext());

      expect(mockService.acceptedUserId, 'user_2');
      expect(mockService.acceptedChatRoomId, 'room_1');
      expect(controller.navigatedRoute, isNotNull);
    });
  });
}
