import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_detail_screen_controller.dart';
import 'package:sovangels/features/chatting_section/views/widget/chat_bubble.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/loader/animation_refresh_indicator.dart';

import '../../Model/chat_list_model.dart';
import '../../Model/chat_messages_model.dart';

enum ChatMenuAction { report, block }

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final Participants? appointedUser;

  const ChatDetailScreen({
    super.key,
    required this.chatId,
    required this.appointedUser,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  late final ChatDetailScreenController controller;

  @override
  void initState() {
    super.initState();
    // Check if controller already exists (when coming back to screen)
    if (Get.isRegistered<ChatDetailScreenController>(tag: widget.chatId)) {
      controller = Get.find<ChatDetailScreenController>(tag: widget.chatId);
      // Refresh messages when coming back to the screen
      controller.fetchChatMessages();
    } else {
      // Initialize new controller
      controller = Get.put(
        ChatDetailScreenController(chatId: widget.chatId),
        tag: widget.chatId,
      );
    }
  }

  @override
  void dispose() {
    // GetX will handle controller disposal automatically via onClose()
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);

    //  return Obx(() {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: SimpleAppBar(
        title: widget.appointedUser?.fullName ?? '',
        showBackButton: true,
        centerTitle: false,
        showShadow: true,
        imageUrl: widget.appointedUser?.profilePicture?.url ?? '',
      ),
      backgroundColor: AppColors.white1,
      body: Column(
        children: [
          // Chat ended banner
          Obx(() {
            if (controller.isChatEnded.value ||
                controller.isSosCancelled.value) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: sizer.w(16),
                  vertical: sizer.h(12),
                ),
                color: controller.isSosCancelled.value
                    ? Colors.red.shade50
                    : Colors.orange.shade50,
                child: Row(
                  children: [
                    Icon(
                      controller.isSosCancelled.value
                          ? Icons.cancel_outlined
                          : Icons.info_outline,
                      color: controller.isSosCancelled.value
                          ? Colors.red
                          : Colors.orange,
                      size: sizer.w(20),
                    ),
                    SizedBox(width: sizer.w(10)),
                    Expanded(
                      child: Text(
                        controller.chatEndedMessage.value.isNotEmpty
                            ? controller.chatEndedMessage.value
                            : (controller.isSosCancelled.value
                                  ? AppStrings.sosHasBeenCancelled(context)
                                  : AppStrings.chatHasEnded(context)),
                        style: TextStyle(
                          color: controller.isSosCancelled.value
                              ? Colors.red.shade700
                              : Colors.orange.shade700,
                          fontSize: sizer.w(14),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          // CHAT LIST
          Expanded(
            child: Obx(() {
              return LottiePullToRefresh(
                onRefresh: () async {
                  await controller.fetchChatMessages();
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  separatorBuilder: (context, index) =>
                      SizedBox(height: sizer.h(10)),
                  controller: controller.scrollController,
                  padding: EdgeInsets.only(
                    bottom: sizer.h(20),
                    top: sizer.h(10),
                  ),
                  reverse: false,
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final ChatMessageModel msg = controller.messages[index];
                    return ChatBubble(
                      message: msg.message ?? '',
                      isSender: msg.isMe ?? false,
                      time: DateFormat(
                        'EE HH:mm',
                      ).format(msg.time ?? DateTime.now()),
                    );
                  },
                ),
              );
            }),
          ),
          // INPUT BAR
          _ChatInputBar(controller),
        ],
      ),
    );
    //  });
  }
}

class _ChatInputBar extends StatelessWidget {
  final ChatDetailScreenController controller;
  const _ChatInputBar(this.controller);

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sizer.w(10),
        vertical: sizer.h(12),
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .1),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        child: Obx(() {
          final isDisabled =
              controller.isChatEnded.value || controller.isSosCancelled.value;

          return Row(
            children: [
              Expanded(
                child: AppTextfield(
                  controller: controller.messageController,
                  focusNode: controller.messageFocusNode,
                  hintText: isDisabled
                      ? AppStrings.chatHasEnded(context)
                      : AppStrings.writeYourMessageHere(context),
                  readOnly: isDisabled,
                ),
              ),
              SizedBox(width: sizer.w(12)),
              GestureDetector(
                onTap: isDisabled
                    ? null
                    : () {
                        controller.sendMessage();
                      },
                child: CircleAvatar(
                  backgroundColor: isDisabled ? Colors.grey : AppColors.black,
                  child: SvgPicture.asset(
                    AppSvgs.sendIcon,
                    colorFilter: ColorFilter.mode(
                      isDisabled ? Colors.white70 : Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
