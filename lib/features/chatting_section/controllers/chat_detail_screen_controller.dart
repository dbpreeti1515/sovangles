import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../../data/data sources/local/user_prefrence.dart';
import '../../../data/services/chat_service.dart';
import '../../../utils/components/snackbar/app_snackbar.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/helper/context_helper.dart';
import '../../sos_section/controllers/sos_controller.dart';
import '../../sos_section/views/widgets/emergency_snackbar.dart';
import '../chat_request/chat_request.dart';

class ChatDetailScreenController extends GetxController {
  final String chatId;

  ChatDetailScreenController(this.chatId);
  final ChatRequestRepo _repo = ChatRequestRepo();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final ChatService socket = ChatService.instance;

  RxList<ChatMessage> messages = <ChatMessage>[].obs;
  RxBool isLoading = false.obs;
  RxBool canSend = false.obs;

  late String myUserId;
  late String token;

  @override
  void onInit() {
    super.onInit();
    messageController.addListener(() {
      _updateCanSend();
    });
    _initialize();
    _bindSocket();
    final sos = Get.find<SosController>();
    sos.suppressSnackBar.value = true;
    rootScaffoldMessengerKey.currentState?.clearSnackBars();
  }

  Future<void> _initialize() async {
    myUserId = await UserPreferences().getUserId() ?? '';
    token = await UserPreferences().getToken() ?? '';

    log(
      "🔵 ChatDetailScreen: Initializing with chatId=$chatId, userId=$myUserId",
    );

    // Initialize socket if not already initialized
    if (myUserId.isNotEmpty) {
      // Check if socket needs initialization
      if (!socket.isSocketConnected()) {
        log("🔵 ChatDetailScreen: Socket not connected, initializing...");
        socket.initializeSocket(myUserId);
        // Wait for connection before joining room
        await socket.waitUntilConnected();
        log("🔵 ChatDetailScreen: Socket connected, ready to join room");
      } else {
        log("🔵 ChatDetailScreen: Socket already connected");
      }

      // Join the chat room when screen opens
      if (chatId.isNotEmpty) {
        if (socket.isSocketConnected()) {
          log("🔵 ChatDetailScreen: Joining chat room: $chatId");
          socket.joinChatRoom(chatId);
          // Give server a moment to process the join
          await Future.delayed(const Duration(milliseconds: 300));
          log(
            "🔵 ChatDetailScreen: After join, chatRoomId=${socket.chatRoomId}",
          );
          // Update canSend after joining room
          _updateCanSend();
        } else {
          log("🔵 ChatDetailScreen: Socket not connected, waiting...");
          // If socket not connected yet, wait and then join
          socket.waitUntilConnected().then((_) async {
            if (socket.isSocketConnected() && chatId.isNotEmpty) {
              log(
                "🔵 ChatDetailScreen: Socket connected, joining room: $chatId",
              );
              socket.joinChatRoom(chatId);
              // Give server a moment to process the join
              await Future.delayed(const Duration(milliseconds: 300));
              log(
                "🔵 ChatDetailScreen: After join, chatRoomId=${socket.chatRoomId}",
              );
              // Update canSend after joining room
              _updateCanSend();
            }
          });
        }
      } else {
        log("⚠️ ChatDetailScreen: chatId is empty!");
      }
    } else {
      log("⚠️ ChatDetailScreen: userId is empty!");
    }

    // await fetchChatMessages();
  }

  /// 🔹 GET Chat Messages API
  // Future<void> fetchChatMessages() async {
  //   try {
  //     isLoading.value = true;
  //
  //     final response = await _repo.getChatMessages(
  //       chatId: chatId,
  //     );
  //
  //     final List list = response['data'] ?? [];
  //
  //     messages.assignAll(
  //       list.map((e) => ChatMessage.fromJson(e, myUserId)).toList(),
  //     );
  //
  //     _scrollToBottom();
  //   } catch (e) {
  //     log("ℹ️ No messages found for chatId=$chatId");
  //     messages.clear();
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  void _bindSocket() {
    // Listen for when chat room is joined
    socket.onChatStarted = (chatRoomId) {
      log(
        "🔵 ChatDetailScreen: Chat started event received, roomId=$chatRoomId",
      );
      if (chatRoomId == chatId) {
        // Chat room joined successfully, can now send messages
        // Update canSend manually to ensure UI updates
        _updateCanSend();
        log("✅ ChatDetailScreen: Chat room confirmed, ready to send messages");
      }
    };

    // Listen for incoming messages
    socket.onMessageReceived = (message, fromUserId) {
      log("🔵 ChatDetailScreen: Message received: $message from $fromUserId");
      messages.add(
        ChatMessage(
          text: message,
          isMe: fromUserId == myUserId,
          time: DateTime.now(),
        ),
      );
      _scrollToBottom();
    };
  }

  void _updateCanSend() {
    canSend.value =
        messageController.text.trim().isNotEmpty &&
        socket.isSocketConnected() &&
        socket.chatRoomId != null;
    log(
      "🔵 ChatDetailScreen: Updated canSend=${canSend.value}, textNotEmpty=${messageController.text.trim().isNotEmpty}, connected=${socket.isSocketConnected()}, roomId=${socket.chatRoomId}",
    );
  }

  /// 🔹 Send Message (UI only for now)
  void sendMessage() async {
    final text = messageController.text.trim();

    // 1️⃣ Empty check
    if (text.isEmpty) return;

    log("🔵 ChatDetailScreen: Attempting to send message: $text");
    log("🔵 ChatDetailScreen: Socket connected: ${socket.isSocketConnected()}");
    log("🔵 ChatDetailScreen: Chat room ID: ${socket.chatRoomId}");
    log("🔵 ChatDetailScreen: Expected chatId: $chatId");

    // 2️⃣ Socket connected?
    if (!socket.isSocketConnected()) {
      log("⚠️ ChatDetailScreen: Socket not connected, trying to reconnect...");
      // Try to initialize socket if not connected
      if (myUserId.isNotEmpty) {
        socket.initializeSocket(myUserId);
        await socket.waitUntilConnected();
        // Try joining room again
        if (chatId.isNotEmpty) {
          socket.joinChatRoom(chatId);
        }
      }
      Fluttertoast.showToast(msg: "Connecting… please wait");
      return;
    }

    // 3️⃣ Chat room ready?
    if (socket.chatRoomId == null || socket.chatRoomId != chatId) {
      log(
        "⚠️ ChatDetailScreen: Chat room not set correctly. Current: ${socket.chatRoomId}, Expected: $chatId",
      );
      // Try to join the room again
      if (chatId.isNotEmpty) {
        log("🔵 ChatDetailScreen: Attempting to join room again: $chatId");
        socket.joinChatRoom(chatId);
        // Wait a bit for the join to complete
        await Future.delayed(const Duration(milliseconds: 500));
        if (socket.chatRoomId == null) {
          Fluttertoast.showToast(msg: "Chat not ready yet. Please wait...");
          return;
        }
      } else {
        Fluttertoast.showToast(msg: "Chat not ready yet");
        return;
      }
    }

    // 4️⃣ Clear input immediately (UX)
    messageController.clear();

    // 5️⃣ Send message
    log("🔵 ChatDetailScreen: Sending message to room: ${socket.chatRoomId}");
    final sent = socket.sendMessage(text);

    if (!sent) {
      log("⚠️ ChatDetailScreen: Message send failed, queued");
      Fluttertoast.showToast(msg: "Message queued, will send shortly");
    } else {
      log("✅ ChatDetailScreen: Message sent successfully");
    }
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
    final sos = Get.find<SosController>();
    sos.suppressSnackBar.value = false;

    if (sos.isSnackBarActive.value) {
      emergencySnackBar(title: 'Alert Sent Successfully');
    }

    super.onClose();
  }
}

class ChatMessage {
  final String text;
  final bool isMe;
  final DateTime time;

  ChatMessage({required this.text, required this.isMe, required this.time});

  factory ChatMessage.fromJson(Map<String, dynamic> json, String myUserId) {
    return ChatMessage(
      text: json['message'] ?? '',
      isMe: json['senderId'] == myUserId,
      time: DateTime.parse(json['createdAt']),
    );
  }
}
