import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/chatting_section/Model/chatMessagesModel.dart';

import '../../../data/data sources/local/user_prefrence.dart';
import '../../../data/services/chat_service.dart';
import '../../../utils/components/snackbar/app_snackbar.dart';
import '../../sos_section/controllers/sos_controller.dart';
import '../../sos_section/views/widgets/emergency_snackbar.dart';
import '../chat_request/chat_request.dart';

class ChatDetailScreenController extends GetxController {
  final String chatId;

  ChatDetailScreenController(this.chatId);
  final ChatRequestRepo _repo = ChatRequestRepo();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode messageFocusNode = FocusNode();
  final ChatService socket = ChatService.instance;

  RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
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
    messageFocusNode.addListener(() {
      if (messageFocusNode.hasFocus) {
        // Scroll to bottom when keyboard appears
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollToBottom();
        });
      }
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
    await fetchChatMessages();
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
  }

  /// 🔹 GET Chat Messages API
  Future<void> fetchChatMessages() async {
    try {
      isLoading.value = true;

      final response = await _repo.getChatMessages(chatId);

      if (response.status == true && response.data != null) {
        // Update isMe for each message based on current user
        final updatedMessages = response.data!.map((msg) {
          msg.isMe = msg.sender?.sId == myUserId;
          return msg;
        }).toList();

        messages.assignAll(updatedMessages);
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
      } else {
        messages.clear();
      }

      _scrollToBottom();
    } catch (e) {
      log("ℹ️ No messages found for chatId=$chatId, error: $e");
      messages.clear();
    } finally {
      isLoading.value = false;
    }
  }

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
    socket.onMessageReceived = (message, fromUserId ) {
      log("🔵 ChatDetailScreen: Message received: $message from $fromUserId");
      messages.add(
        ChatMessageModel.fromSocketMessage(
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

  /// 🔹 Send Message
  Future<void> sendMessage() async {
    final text = messageController.text.trim();

    // Validate input
    if (text.isEmpty) return;

    log("🔵 ChatDetailScreen: Attempting to send message: $text");

    // Ensure socket is connected
    if (!socket.isSocketConnected()) {
      log("⚠️ Socket not connected, trying to reconnect...");
      if (myUserId.isNotEmpty) {
        socket.initializeSocket(myUserId);
        await socket.waitUntilConnected();
        if (chatId.isNotEmpty) {
          socket.joinChatRoom(chatId);
        }
      }
      Fluttertoast.showToast(msg: "Connecting… please wait");
      return;
    }

    // Ensure we're in the correct chat room
    if (socket.chatRoomId == null || socket.chatRoomId != chatId) {
      log("⚠️ Chat room not set correctly. Joining room: $chatId");
      if (chatId.isNotEmpty) {
        socket.joinChatRoom(chatId);
        await Future.delayed(const Duration(milliseconds: 500));
        if (socket.chatRoomId == null || socket.chatRoomId != chatId) {
          Fluttertoast.showToast(msg: "Chat not ready yet. Please wait...");
          return;
        }
      } else {
        Fluttertoast.showToast(msg: "Chat not ready yet");
        return;
      }
    }

    // Clear input immediately for better UX
    messageController.clear();
    _updateCanSend();

    // Optimistically add message to UI (will be confirmed by socket response)
    final optimisticMessage = ChatMessageModel.fromSocketMessage(
      text: text,
      isMe: true,
      time: DateTime.now(),
    );
    messages.add(optimisticMessage);
    _scrollToBottom();

    // Send message via socket service
    final sent = socket.sendMessage(text, chatId);

    if (!sent) {
      // Remove optimistic message if send failed
      messages.remove(optimisticMessage);
      Fluttertoast.showToast(msg: "Message queued, will send shortly");
      log("⚠️ Message queued for later");
    } else {
      log("✅ Message sent successfully");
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
    messageFocusNode.dispose();
    final sos = Get.find<SosController>();
    sos.suppressSnackBar.value = false;

    if (sos.isSnackBarActive.value) {
      emergencySnackBar(title: 'Alert Sent Successfully');
    }

    super.onClose();
  }
}
