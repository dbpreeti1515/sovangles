import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:go_router/go_router.dart';
import '../../../data/data sources/local/user_prefrence.dart';
import '../../../data/services/chat_service.dart';
import '../../../utils/routes/app_constants.dart';
import '../Model/chat_list_model.dart';
import '../chat_request/chat_request.dart';

class RequestChatController extends GetxController {
  final ChatRequestRepo _repo;
  final ChatService chatService;

  RequestChatController({ChatRequestRepo? repo, ChatService? chatService})
    : _repo = repo ?? ChatRequestRepo(),
      chatService = chatService ?? ChatService.instance;

  RxList<ChatDataModel> pendingChats = <ChatDataModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPendingChats();
  }

  Future<void> fetchPendingChats() async {
    try {
      isLoading.value = true;
      final response = await _repo.getChatRequest('pending');
      pendingChats.assignAll(response['data'] ?? []);
    } catch (e) {
      pendingChats.clear();
    } finally {
      isLoading.value = false;
    }
  }

  @visibleForTesting
  Future<String?> getUserId() => UserPreferences().getUserId();

  @visibleForTesting
  void pushRoute(BuildContext context, String route, {Object? extra}) {
    context.push(route, extra: extra);
  }

  /// ✅ ACCEPT CHAT (socket + navigation)
  Future<void> acceptChat(ChatDataModel chat, BuildContext context) async {
    final userId = await getUserId();
    final otherUser = chat.participants.firstWhere((u) => u.userId != userId);

    chatService.acceptChat(otherUser.userId!, chat.chatRoomId!);

    if (context.mounted) {
      pushRoute(
        context,
        AppConstants.chatScreenRoute,
        extra: {'chatId': chat.chatRoomId},
      );
    }
  }
}
