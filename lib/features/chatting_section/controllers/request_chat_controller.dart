import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:go_router/go_router.dart';

import '../../../data/data sources/local/user_prefrence.dart';
import '../../../data/services/chat_service.dart';
import '../../../utils/routes/app_constants.dart';
import '../Model/chatListModel.dart';
import '../chat_request/chat_request.dart';

class RequestChatController extends GetxController {
  final ChatRequestRepo _repo = ChatRequestRepo();
  final ChatService chatService = ChatService.instance;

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

  /// ✅ ACCEPT CHAT (socket + navigation)
  void acceptChat(ChatDataModel chat, BuildContext context) {
    final otherUser = chat.participants
        ?.firstWhere((u) => u.userId != UserPreferences().getUserId());

    if (otherUser == null) return;

    chatService.acceptChat(otherUser.userId!, chat.chatRoomId!);

    context.push(
      AppConstants.chatScreenRoute,
      extra: {'chatId': chat.chatRoomId},
    );
  }
}
