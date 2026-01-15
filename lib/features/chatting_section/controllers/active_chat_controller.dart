import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/routes/app_constants.dart';
import '../Model/chat_list_model.dart';
import '../chat_request/chat_request.dart';

class ActiveChatController extends GetxController {
  final ChatRequestRepo _repo;

  ActiveChatController({ChatRequestRepo? repo})
    : _repo = repo ?? ChatRequestRepo();

  RxList<ChatDataModel> activeChats = <ChatDataModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchActiveChats();
  }

  Future<void> fetchActiveChats() async {
    try {
      isLoading.value = true;
      final response = await _repo.getChatRequest('active');
      activeChats.assignAll(response['data'] ?? []);
    } catch (e) {
      activeChats.clear();
    } finally {
      isLoading.value = false;
    }
  }

  @visibleForTesting
  void pushRoute(BuildContext context, String route, {Object? extra}) {
    context.push(route, extra: extra);
  }

  void openChat(ChatDataModel chat, BuildContext context) {
    pushRoute(
      context,
      AppConstants.chatScreenRoute,
      extra: {'chatId': chat.chatRoomId},
    );
  }
}
