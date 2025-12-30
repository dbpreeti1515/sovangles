import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_detail_screen_controller.dart';
import 'package:sovangels/features/chatting_section/views/widget/chat_bubble.dart';
import 'package:sovangels/features/chatting_section/views/widget/report_bottom_sheet.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/custom_alert_popup.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

enum ChatMenuAction { report, block }

class ChatDetailScreen extends StatelessWidget {

  final String chatId;

   ChatDetailScreen({super.key, required this.chatId});


  @override
  Widget build(BuildContext context) {
    final ChatDetailScreenController controller = Get.put(
      ChatDetailScreenController(chatId),
    );
    AppSizer sizer = AppSizer(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: SimpleAppBar(
        title: 'Chat with Support',
        showBackButton: true,
        centerTitle: false,
        showShadow: true,
        actions: [
          PopupMenuButton<ChatMenuAction>(
            padding: EdgeInsets.only(right: sizer.w(15)),
            color: AppColors.white,
            icon: Icon(Icons.more_vert),
            onSelected: (ChatMenuAction action) {
              switch (action) {
                case ChatMenuAction.report:
                  ReportBottomSheet.showReportBottomSheet(
                    context,
                    title: AppStrings.report(context),
                    onReportTap: (reason) {},
                  );
                  break;
                case ChatMenuAction.block:
                  CustomAlertPopup.showCustomAlertPopup(
                    context: context,
                    icon: Icons.block,
                    title: AppStrings.blockUser(context),
                    description: AppStrings.areYouSureYouWantToBlockThisUser(
                      context,
                    ),
                    onTapText: AppStrings.yes(context),
                    onTap: () {
                      Fluttertoast.showToast(
                        msg: AppStrings.userBlockedSuccessfully(context),
                      );
                      context.pop();
                    },
                  );
                  break;
              }
            },
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<ChatMenuAction>>[
                  PopupMenuItem<ChatMenuAction>(
                    value: ChatMenuAction.report,
                    child: Row(
                      children: [
                        Icon(Icons.report_gmailerrorred, size: 20),
                        SizedBox(width: sizer.w(5)),
                        AppText(
                          text: AppStrings.report(context),
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w400,
                          color: AppColors.black,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<ChatMenuAction>(
                    value: ChatMenuAction.block,
                    child: Row(
                      children: [
                        Icon(Icons.block, size: 20),
                        SizedBox(width: sizer.w(5)),
                        AppText(
                          text: AppStrings.block(context),
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w400,
                          color: AppColors.black,
                        ),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      backgroundColor: AppColors.white1,
      body: Column(
        children: [
          // CHAT LIST
          Expanded(
            child: Obx(
              () => ListView.separated(
                separatorBuilder: (context, index) =>
                    SizedBox(height: sizer.h(10)),
                controller: controller.scrollController,
                padding: EdgeInsets.only(bottom: sizer.h(20)),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final msg = controller.messages[index];
                  return ChatBubble(
                    message: msg.text,
                    isSender: msg.isMe,
                    time: DateFormat('EEEE HH:mm').format(msg.time),
                    profileImage: msg.isMe
                        ? 'https://static.vecteezy.com/system/resources/thumbnails/057/936/076/small/confident-businessman-smiling-with-arms-crossed-conveying-professionalism-and-success-photo.jpg'
                        : "https://img.freepik.com/premium-photo/handsome-man-suit-working-desk_274222-7320.jpg?semt=ais_hybrid&w=740&q=80",
                  );
                },
              ),
            ),
          ),
          // INPUT BAR
          SafeArea(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(sizer.w(10)),
                  topRight: Radius.circular(sizer.w(10)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.1),
                    blurRadius: 5,
                    offset: const Offset(0, -.5),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(10),
                vertical: sizer.h(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextfield(
                      controller: controller.messageController,
                      fillColor: AppColors.greyBorder,
                      hintText: 'Write your message here...',
                    ),
                  ),
                  SizedBox(width: sizer.w(18)),
                  GestureDetector(
                    onTap: () {
                    //  controller.sendMessage(controller.messageController);
                    },
                    child: CircleAvatar(
                      backgroundColor: AppColors.black,
                      radius: sizer.w(24),
                      child: SvgPicture.asset(
                        AppSvgs.sendIcon,
                        width: sizer.w(22),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
