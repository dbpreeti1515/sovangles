import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_screen_controller.dart';
import 'package:sovangels/features/chatting_section/chat_request/chat_request.dart';

// Fakes
class MockChatRequestRepo extends Fake implements ChatRequestRepo {
  final Future<Map<String, dynamic>> Function(String)? mockGetChatRequest;

  MockChatRequestRepo({this.mockGetChatRequest});

  @override
  Future<Map<String, dynamic>> getChatRequest(String status) async {
    if (mockGetChatRequest != null) {
      return mockGetChatRequest!(status);
    }
    return {'status': false, 'message': 'Mock Not Set'};
  }
}

void main() {
  group('ChatScreenController Tests', () {
    late ChatScreenController controller;
    late MockChatRequestRepo mockRepo;

    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial state is correct', () {
      controller = ChatScreenController();
      expect(controller.selectedTab, 0);
      expect(controller.isLoaded.value, isFalse);
    });

    test('getChatRequest updates pending chats on success', () async {
      mockRepo = MockChatRequestRepo(
        mockGetChatRequest: (status) async {
          return {
            'status': true,
            'message': 'Success',
            'data': [
              {'chatRoomId': 'room1', 'fullName': 'User 1'},
            ],
          };
        },
      );

      controller = ChatScreenController(chatRequestRepo: mockRepo);
      await controller.getChatRequest('pending');

      expect(controller.pendingChatListModel.value, isNotNull);
      expect(controller.isLoaded.value, isTrue);
    });

    test('getChatRequest updates active chats on success', () async {
      mockRepo = MockChatRequestRepo(
        mockGetChatRequest: (status) async {
          return {
            'status': true,
            'message': 'Success',
            'data': [
              {'chatRoomId': 'room2', 'fullName': 'User 2'},
            ],
          };
        },
      );

      controller = ChatScreenController(chatRequestRepo: mockRepo);
      await controller.getChatRequest('active');

      expect(controller.activeChatListModel.value, isNotNull);
      expect(controller.isLoaded.value, isTrue);
    });

    test('refreshChats fetches both pending and active', () async {
      int callCount = 0;
      mockRepo = MockChatRequestRepo(
        mockGetChatRequest: (status) async {
          callCount++;
          return {'status': true, 'data': []};
        },
      );

      controller = ChatScreenController(chatRequestRepo: mockRepo);
      await controller.refreshChats();

      expect(
        callCount,
        greaterThanOrEqualTo(2),
      ); // Should call for both pending and active
    });

    test('onPageChanged triggers changeTab with fromPage true', () {
      mockRepo = MockChatRequestRepo(
        mockGetChatRequest: (status) async {
          return {'status': true, 'data': []};
        },
      );

      controller = ChatScreenController(chatRequestRepo: mockRepo);
      controller.onInit();

      // onPageChanged should update tab without calling API again
      controller.onPageChanged(1);
      expect(controller.selectedTab, 1);
    });
  });
}
