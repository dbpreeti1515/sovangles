import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';

import '../Model/chatListModel.dart';
import '../chat_request/chat_request.dart';

class ChatScreenController extends GetxController {
  // -----------------------Dependency Injection----------------------
  late final ChatRequestRepo chatRequestRepo;

  ChatScreenController({ChatRequestRepo? chatRequestRepo}) {
    this.chatRequestRepo = chatRequestRepo ?? ChatRequestRepo();
  }

  // -----------------------Controllers----------------------
  final AlertController alertController = Get.put(AlertController());

  // -----------------------Variables----------------------
  final RxInt _selectedTab = 0.obs;
  late final PageController pageController;

  // -----------------------Getters----------------------
  int get selectedTab => _selectedTab.value;
  final Rxn<ChatListModel> pendingChatListModel = Rxn<ChatListModel>();
  final Rxn<ChatListModel> activeChatListModel = Rxn<ChatListModel>();
  final isLoaded = false.obs;
  @override
  void onInit() {
    super.onInit();
    // Initialize PageController with current selectedTab value
    pageController = PageController(initialPage: _selectedTab.value);
    getChatRequest('pending');
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  // -----------------------Methods----------------------
  // Change tab and animate page view unless change came from page swipe.
  // void changeTab(int index, {bool fromPage = false}) {
  //   _selectedTab.value = index;
  //   if (!fromPage) {
  //     debugPrint('changeTab: $index');
  //     if (index == 0) {
  //       debugPrint('animateToPage: 0');
  //       getChatRequest('pending');
  //       //  ChatService().initializeSocket();
  //     } else {
  //       debugPrint('animateToPage: 1');
  //       getChatRequest('active');
  //     }
  //     pageController.animateToPage(
  //       index,
  //       duration: const Duration(milliseconds: 250),
  //       curve: Curves.easeInOut,
  //     );
  //   }
  // }
  void changeTab(int index, {bool fromPage = false}) {
    if (_selectedTab.value == index) return; // 🔑 PREVENT DUPLICATES

    _selectedTab.value = index;

    if (!fromPage) {
      getChatRequest(index == 0 ? 'pending' : 'active');
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> getChatRequest(String status, {bool showLoading = true}) async {
    if (showLoading) {
      isLoaded.value = false;
    }
    if (status == 'pending') {
      pendingChatListModel.value = null;
    } else {
      activeChatListModel.value = null;
    }
    try {

      final response = await ChatRequestRepo().getChatRequest(status);
      if (showLoading) {
        isLoaded.value = true;
      }
      if (response['status'] == true) {
        if (status == 'pending') {
          pendingChatListModel.value = ChatListModel.fromJson(response);
        } else {
          activeChatListModel.value = ChatListModel.fromJson(response);
        }
        debugPrint(
          'Chat request: ${status == 'pending' ? pendingChatListModel.value?.data?.map((e) => e.toJson()).toList() : activeChatListModel.value?.data?.map((e) => e.toJson()).toList()}',
        );
      } else {
        debugPrint('Error: ${response['message']}');
        if (status == 'pending') {
          pendingChatListModel.value = null;
        } else {
          activeChatListModel.value = null;
        }
      }
    } catch (e) {
      if (showLoading) {
        isLoaded.value = true;
      }
      debugPrint('Error fetching chat request: $e');
      // Set chatListModel to null when no chats are found or error occurs
      if (status == 'pending') {
        pendingChatListModel.value = null;
      } else {
        activeChatListModel.value = null;
      }
    }
  }

  void onPageChanged(int index) {
    changeTab(index, fromPage: true);
  }

  Future<void> refreshChats() async {
    // Refresh both pending and active chats
    // getChatRequest handles its own exceptions, so we can call them in parallel
    await Future.wait([
      getChatRequest('pending', showLoading: false),
      getChatRequest('active', showLoading: false),
    ]);
  }

  /// Refresh the currently selected tab's data
  Future<void> refreshCurrentTab() async {
    final status = _selectedTab.value == 0 ? 'pending' : 'active';
    await getChatRequest(status);
  }
}
