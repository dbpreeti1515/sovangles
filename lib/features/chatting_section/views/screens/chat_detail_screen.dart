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
  ChatDetailScreen({super.key});
  final ChatDetailScreenController controller = Get.put(
    ChatDetailScreenController(),
  );

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: SimpleAppBar(
        title: 'Unknown User',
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
                      // AppSnackBar.showSnackbar(
                      //   context: context,
                      //   message: 'User blocked successfully',
                      // );
                      Fluttertoast.showToast(msg: 'User blocked successfully');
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
      body: Stack(
        children: [
          SingleChildScrollView(
            reverse: true,
            child: Column(
              children: [
                SizedBox(height: sizer.h(10)),
                ChatBubble(
                  message:
                      'Hey… I really need help. Someone just stole my wallet and I can’t find anyone who can help me. 😔',
                  isSender: true,
                  time: DateFormat('EEEE HH:mm').format(DateTime.now()),
                  profileImage:
                      "https://people.com/thmb/oiFF3GVAhN_G6Jinldcn7rkTHw4=/1500x0/filters:no_upscale():max_bytes(150000):strip_icc():focal(959x345:961x347)/chris-evans-2-2000-7973e8b1e82648aeb47203ba0fedf2d6.jpg",
                ),
                SizedBox(height: sizer.h(10)),

                ChatBubble(
                  message:
                      'Okay, don’t worry. First, stay calm. I’m coming. Don’t panic. Just stay where you are, I’ll reach there soon',
                  isSender: false,
                  time: DateFormat('EEEE HH:mm').format(DateTime.now()),
                  profileImage:
                      'https://i.pinimg.com/736x/d4/a2/66/d4a2668bdcc2f9ac1e10e9d6af60a08e.jpg',
                ),
                SizedBox(height: sizer.h(10)),

                ChatBubble(
                  message: 'Thank you… please come fast.',
                  isSender: true,
                  time: DateFormat('EEEE HH:mm').format(DateTime.now()),
                  profileImage:
                      "https://people.com/thmb/oiFF3GVAhN_G6Jinldcn7rkTHw4=/1500x0/filters:no_upscale():max_bytes(150000):strip_icc():focal(959x345:961x347)/chris-evans-2-2000-7973e8b1e82648aeb47203ba0fedf2d6.jpg",
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sizer.w(10)),
                    topRight: Radius.circular(sizer.w(10)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withAlpha((0.1 * 255).round()),
                      blurRadius: 3,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: sizer.w(10),
                  vertical: sizer.h(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                        controller.messageController.clear();
                      },
                      child: CircleAvatar(
                        backgroundColor: AppColors.black,
                        radius: sizer.w(24),
                        child: Center(
                          child: SvgPicture.asset(
                            AppSvgs.sendIcon,
                            width: sizer.w(24),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
