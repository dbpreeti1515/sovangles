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
import 'package:sovangels/utils/constants/app_svgs.dart';

import '../../Model/chatListModel.dart';
import '../../Model/chatMessagesModel.dart';

enum ChatMenuAction { report, block }

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  Participants? appointedUser;

  ChatDetailScreen({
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
          // CHAT LIST
          Expanded(
            child: Obx(() {
              return ListView.separated(
                separatorBuilder: (context, index) =>
                    SizedBox(height: sizer.h(10)),
                controller: controller.scrollController,
                padding: EdgeInsets.only(bottom: sizer.h(20), top: sizer.h(10)),
                reverse: false,
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final ChatMessageModel msg = controller.messages[index];
                  return ChatBubble(
                    message: msg.message ?? '',
                    isSender: msg.isMe ?? false,
                    time: DateFormat(
                      'EEEE HH:mm',
                    ).format(msg.time ?? DateTime.now()),
                  );
                },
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
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: AppTextfield(
                controller: controller.messageController,
                focusNode: controller.messageFocusNode,
                hintText: 'Write your message here...',
              ),
            ),
            SizedBox(width: sizer.w(12)),
            GestureDetector(
              onTap: () {
                controller.sendMessage();
              },
              child: CircleAvatar(
                backgroundColor: AppColors.black,
                child: SvgPicture.asset(AppSvgs.sendIcon),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


  // actions: [
        //   PopupMenuButton<ChatMenuAction>(
        //     padding: EdgeInsets.only(right: sizer.w(15)),
        //     color: AppColors.white,
        //     icon: Icon(Icons.more_vert),
        //     onSelected: (ChatMenuAction action) {
        //       switch (action) {
        //         case ChatMenuAction.report:
        //           ReportBottomSheet.showReportBottomSheet(
        //             context,
        //             title: AppStrings.report(context),
        //             onReportTap: (reason) {},
        //           );
        //           break;
        //         case ChatMenuAction.block:
        //           CustomAlertPopup.showCustomAlertPopup(
        //             context: context,
        //             icon: Icons.block,
        //             title: AppStrings.blockUser(context),
        //             description: AppStrings.areYouSureYouWantToBlockThisUser(
        //               context,
        //             ),
        //             onTapText: AppStrings.yes(context),
        //             onTap: () {
        //               Fluttertoast.showToast(
        //                 msg: AppStrings.userBlockedSuccessfully(context),
        //               );
        //               context.pop();
        //             },
        //           );
        //           break;
        //       }
        //     },
        //     itemBuilder: (BuildContext context) =>
        //         <PopupMenuEntry<ChatMenuAction>>[
        //           PopupMenuItem<ChatMenuAction>(
        //             value: ChatMenuAction.report,
        //             child: Row(
        //               children: [
        //                 Icon(Icons.report_gmailerrorred, size: 20),
        //                 SizedBox(width: sizer.w(5)),
        //                 AppText(
        //                   text: AppStrings.report(context),
        //                   fontSize: sizer.w(12),
        //                   fontWeight: FontWeight.w400,
        //                   color: AppColors.black,
        //                 ),
        //               ],
        //             ),
        //           ),
        //           PopupMenuItem<ChatMenuAction>(
        //             value: ChatMenuAction.block,
        //             child: Row(
        //               children: [
        //                 Icon(Icons.block, size: 20),
        //                 SizedBox(width: sizer.w(5)),
        //                 AppText(
        //                   text: AppStrings.block(context),
        //                   fontSize: sizer.w(12),
        //                   fontWeight: FontWeight.w400,
        //                   color: AppColors.black,
        //                 ),
        //               ],
        //             ),
        //           ),
        //         ],
        //   ),
        // ],