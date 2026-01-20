import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_screen_controller.dart';
import 'package:sovangels/features/chatting_section/views/widget/chat_card.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/loader/animation_refresh_indicator.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

import '../../../../data/data sources/local/user_prefrence.dart';
import '../../../../data/services/chat_service.dart';
import '../../Model/chat_list_model.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatScreenController controller = Get.put(ChatScreenController());
  String loggedInUserId = '';

  @override
  void initState() {
    super.initState();
    _loadUserId();
    controller.getChatRequest('pending');
  }

  Future<void> _loadUserId() async {
    final userId = await UserPreferences().getUserId();
    if (mounted) {
      setState(() {
        loggedInUserId = userId ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    final chatService = ChatService.instance;

    // Sync PageView with selectedTab when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Use a small delay to ensure PageView is fully attached
      Future.delayed(const Duration(milliseconds: 10), () {
        if (controller.pageController.hasClients) {
          final currentPage = controller.pageController.page?.round() ?? 0;
          if (currentPage != controller.selectedTab) {
            controller.pageController.jumpToPage(controller.selectedTab);
          }
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              sizer.w(21),
              sizer.h(12),
              sizer.w(21),
              sizer.h(12),
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(sizer.w(20)),
                bottomRight: Radius.circular(sizer.w(20)),
              ),
              border: Border(
                bottom: BorderSide(
                  width: 1,
                  color: AppColors.grey1.withAlpha((0.3 * 255).round()),
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.1 * 255).round()),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(top: sizer.h(55), bottom: sizer.h(12)),
              child: Column(
                children: [
                  // Title
                  AppText(
                    text: AppStrings.chat(context),
                    color: AppColors.black1,
                    fontSize: sizer.w(20),
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(height: sizer.h(5)),
                  // Subtitle
                  AppText(
                    text: AppStrings.chatWithTheUserWhomYouTrust(context),
                    color: AppColors.grey1,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(height: sizer.h(20)),
                  // Tab buttons
                  Obx(() {
                    final mq = MediaQuery.of(context).size;
                    return Container(
                      height: sizer.h(38),
                      padding: EdgeInsets.all(sizer.w(3)),
                      decoration: BoxDecoration(
                        color: AppColors.settingTabBarColor,
                        borderRadius: BorderRadius.circular(sizer.w(13)),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Sliding highlight
                          AnimatedAlign(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            alignment: controller.selectedTab == 0
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: Container(
                              width:
                                  (mq.width - sizer.w(42)) /
                                  2, // matches each Expanded
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.goldenAmber,
                                borderRadius: BorderRadius.circular(
                                  sizer.h(13),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            spacing: sizer.w(20),
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => controller.changeTab(0),
                                  child: Container(
                                    color: Colors.transparent,
                                    child: Center(
                                      child: AppText(
                                        text: AppStrings.requestChat(context),
                                        color: controller.selectedTab == 0
                                            ? AppColors.white
                                            : AppColors.black,
                                        fontWeight: controller.selectedTab == 0
                                            ? FontWeight.w500
                                            : FontWeight.w400,
                                        fontSize: sizer.w(14),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => controller.changeTab(1),
                                  child: Container(
                                    color: Colors.transparent,
                                    child: Center(
                                      child: AppText(
                                        text: AppStrings.acceptdChat(context),
                                        color: controller.selectedTab == 1
                                            ? AppColors.white
                                            : AppColors.black1,
                                        fontWeight: controller.selectedTab == 1
                                            ? FontWeight.w500
                                            : FontWeight.w400,
                                        fontSize: sizer.w(14),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          // PageView for swipeable tabs
          Expanded(
            child: PageView(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              children: [
                // Request Chat Tab (Page 0)
                Obx(() {
                  if (!controller.isLoaded.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.goldenAmber,
                        ),
                      ),
                    );
                  }

                  final hasData =
                      controller.pendingChatListModel.value?.data.isNotEmpty ==
                      true;

                  if (!hasData) {
                    return LottiePullToRefresh(
                      onRefresh: () async {
                        await controller.refreshChats();
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: sizer.h(600),
                          child: Center(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Lottie.asset(
                                  AppJsonImage.noMesseges,
                                  width: sizer.w(200),
                                  height: sizer.h(200),
                                ),
                                AppText(
                                  text: AppStrings.noRequestsFound(context),
                                  fontSize: sizer.w(16),
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.grey1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return LottiePullToRefresh(
                    onRefresh: () async {
                      await controller.refreshChats();
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: sizer.w(10)),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: sizer.h(5)),
                      itemCount:
                          controller.pendingChatListModel.value?.data.length ??
                          0,
                      itemBuilder: (context, index) {
                        final participants = controller
                            .pendingChatListModel
                            .value
                            ?.data[index]
                            .participants;

                        Participants? appointedUser;
                        if (participants != null && participants.isNotEmpty) {
                          try {
                            appointedUser = participants.firstWhere((user) {
                              final userId =
                                  user.userId?.toString().trim() ?? '';
                              final loggedId = loggedInUserId.toString().trim();
                              return userId.isNotEmpty && userId != loggedId;
                            });
                          } catch (e, stackTrace) {
                            // If no matching user found, use first participant
                            log('error $e and $stackTrace }');
                            appointedUser = participants.first;
                          }
                        }

                        final ChatDataModel? chatIndex =
                            controller.pendingChatListModel.value?.data[index];
                        return ChatTile(
                          participant: appointedUser,
                          isRequestList: true,
                          buttonText:
                              chatIndex?.requestorId ==
                                  loggedInUserId.toString()
                              ? AppStrings.pending(context)
                              : AppStrings.acceptChat(context),
                          message:
                              controller
                                  .pendingChatListModel
                                  .value
                                  ?.data[index]
                                  .lastMessage ??
                              '',
                          onTap:
                              chatIndex?.requestorId ==
                                  loggedInUserId.toString()
                              ? () {}
                              : () {
                                  if (appointedUser?.userId != null &&
                                      chatIndex?.chatRoomId != null) {
                                    chatService.acceptChat(
                                      appointedUser!.userId!,
                                      chatIndex!.chatRoomId!,
                                    );
                                    context.push(
                                      AppConstants.chatScreenRoute,
                                      extra: {
                                        'chatId': chatIndex.chatRoomId!,
                                        'appointedUser': appointedUser,
                                      },
                                    );
                                  }
                                },
                        );
                      },
                    ),
                  );
                }),
                // Accepted Chat Tab (Page 1)
                Obx(() {
                  if (!controller.isLoaded.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.goldenAmber,
                        ),
                      ),
                    );
                  }

                  final hasData =
                      controller.activeChatListModel.value?.data.isNotEmpty ==
                      true;

                  if (!hasData) {
                    return LottiePullToRefresh(
                      onRefresh: () async {
                        await controller.refreshChats();
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: sizer.h(600),
                          child: Center(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Lottie.asset(
                                  AppJsonImage.noMesseges,
                                  width: sizer.w(200),
                                  height: sizer.h(200),
                                ),
                                AppText(
                                  text: AppStrings.noRequestsFound(context),
                                  fontSize: sizer.w(16),
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.grey1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return LottiePullToRefresh(
                    onRefresh: () async {
                      await controller.refreshChats();
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: sizer.w(10),
                        vertical: sizer.h(8),
                      ),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: sizer.h(5)),
                      itemCount:
                          controller.activeChatListModel.value?.data.length ??
                          0,
                      itemBuilder: (context, index) {
                        final ChatDataModel? acceptedChatIndex =
                            controller.activeChatListModel.value?.data[index];
                        final participants = controller
                            .activeChatListModel
                            .value
                            ?.data[index]
                            .participants;

                        Participants? appointedUser;
                        if (participants != null && participants.isNotEmpty) {
                          try {
                            appointedUser = participants.firstWhere((user) {
                              final userId =
                                  user.userId?.toString().trim() ?? '';
                              final loggedId = loggedInUserId.toString().trim();
                              return userId.isNotEmpty && userId != loggedId;
                            });
                          } catch (e) {
                            // If no matching user found, use first participant
                            appointedUser = participants.first;
                          }
                        }

                        return ChatTile(
                          participant: appointedUser,
                          message: acceptedChatIndex?.lastMessage ?? '',
                          buttonText: AppStrings.acceptChat(context),
                          onTap: () {
                            if (acceptedChatIndex?.chatRoomId != null) {
                              context
                                  .push(
                                    AppConstants.chatScreenRoute,
                                    extra: {
                                      'chatId': acceptedChatIndex!.chatRoomId!,
                                      'appointedUser': appointedUser,
                                    },
                                  )
                                  .then((_) {
                                    // Refresh the current tab when navigating back
                                    if (mounted) {
                                      controller.refreshCurrentTab();
                                    }
                                  });
                            }
                          },
                          isRequestList: false,
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
