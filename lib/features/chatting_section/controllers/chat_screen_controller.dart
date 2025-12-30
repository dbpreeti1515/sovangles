import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';

import '../../../data/services/chat_service.dart';
import '../Model/chatListModel.dart';
import '../chat_request/chat_request.dart';

class ChatScreenController extends GetxController {
  // -----------------------Controllers----------------------
  final AlertController alertController = Get.put(AlertController());

  // -----------------------Variables----------------------
  final RxInt _selectedTab = 0.obs;
  late final PageController pageController;

  // -----------------------Getters----------------------
  int get selectedTab => _selectedTab.value;
  final Rxn<ChatListModel> chatListModel = Rxn<ChatListModel>();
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
  void changeTab(int index, {bool fromPage = false}) {
    _selectedTab.value = index;
    if (!fromPage) {
      debugPrint('changeTab: $index');
      if (index == 0) {
        debugPrint('animateToPage: 0');
        getChatRequest('pending');
        //  ChatService().initializeSocket();
      } else {
        debugPrint('animateToPage: 1');
        getChatRequest('active');
      }
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void getChatRequest(String status) async {
    isLoaded.value = false;
    final response = await ChatRequestRepo().getSendChatRequest(status);
    isLoaded.value = true;
    if (response['status'] == true) {
      chatListModel.value = ChatListModel.fromJson(response);
      debugPrint(
        'Chat request: ${chatListModel.value?.data?.map((e) => e.toJson()).toList()}',
      );
    } else {
      debugPrint('Error: ${response['message']}');
      chatListModel.value = null;
    }
  }

  void onPageChanged(int index) {
    changeTab(index, fromPage: true);
  }
}
