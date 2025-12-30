import 'package:flutter/material.dart';
import 'package:get/get.dart';


import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/data sources/local/user_prefrence.dart';
import '../chat_request/chat_request.dart';


class ChatDetailScreenController extends GetxController {
  final String chatId;

  ChatDetailScreenController(this.chatId);
  final ChatRequestRepo _repo = ChatRequestRepo();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  RxList<ChatMessage> messages = <ChatMessage>[].obs;
  RxBool isLoading = false.obs;


  late String myUserId;
  late String token;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    myUserId = await UserPreferences().getUserId() ?? '';
    token = await UserPreferences().getToken() ?? '';



    await fetchChatMessages();
  }

  /// 🔹 GET Chat Messages API
  Future<void> fetchChatMessages() async {
    try {
      isLoading.value = true;

      final response = await _repo.getChatMessages(
        chatId: chatId,
      );

      final List list = response['data'] ?? [];

      messages.assignAll(
        list.map((e) => ChatMessage.fromJson(e, myUserId)).toList(),
      );

      _scrollToBottom();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load messages',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 Send Message (UI only for now)
  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    messages.add(
      ChatMessage(
        text: text,
        isMe: true,
        time: DateTime.now(),
      ),
    );

    messageController.clear();
    _scrollToBottom();

    // TODO: call SEND MESSAGE API / socket emit
  }

  void _scrollToBottom() {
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

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}


class ChatMessage {
  final String text;
  final bool isMe;
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.isMe,
    required this.time,
  });

  factory ChatMessage.fromJson(
      Map<String, dynamic> json,
      String myUserId,
      ) {
    return ChatMessage(
      text: json['message'] ?? '',
      isMe: json['senderId'] == myUserId,
      time: DateTime.parse(json['createdAt']),
    );
  }
}
