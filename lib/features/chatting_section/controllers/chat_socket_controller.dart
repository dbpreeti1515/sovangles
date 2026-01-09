import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:go_router/go_router.dart';

import '../../../data/services/chat_service.dart';
import '../../../utils/routes/app_constants.dart';
import 'chat_screen_controller.dart';

class ChatSocketController extends GetxController {
  final ChatService socket;

  ChatSocketController({ChatService? socket})
    : socket = socket ?? ChatService.instance;

  @override
  void onInit() {
    super.onInit();

    socket.onChatStarted = _onChatStarted;
  }

  @visibleForTesting
  void refreshChatLists() {
    Get.put(ChatScreenController()).refreshChats();
  }

  @visibleForTesting
  void pushRoute(BuildContext context, String route, {Object? extra}) {
    context.push(route, extra: extra);
  }

  @visibleForTesting
  BuildContext? getContext() => Get.context;

  void _onChatStarted(String chatRoomId) {
    // 1️⃣ Refresh chat lists
    refreshChatLists();

    // 2️⃣ Navigate to chat detail
    final context = getContext();
    if (context != null) {
      pushRoute(
        context,
        AppConstants.chatScreenRoute,
        extra: {'chatId': chatRoomId},
      );
    }
  }
}
