import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatMessage {
  final String text;
  final bool isMe;
  final DateTime time;

  ChatMessage({required this.text, required this.isMe, required this.time});
}

class ChatDetailScreenController extends GetxController {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  RxList<ChatMessage> messages = <ChatMessage>[
    ChatMessage(
      text: 'Hello 👋 How can I help you today?',
      isMe: false,
      time: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    ChatMessage(
      text: 'Feel free to share your problem.',
      isMe: false, // received message
      time: DateTime.now().subtract(const Duration(minutes: 4)),
    ),
  ].obs;

  void sendMessage(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    messages.add(ChatMessage(text: text, isMe: true, time: DateTime.now()));

    controller.clear();

    // Auto scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
