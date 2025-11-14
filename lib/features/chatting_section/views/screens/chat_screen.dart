import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:sovangels/features/chatting_section/widget/chat_bubble.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    return Scaffold(
      appBar: SimpleAppBar(
        title: 'Unknown User',
        showBackButton: true,
        elevation: 2,
      ),
      backgroundColor: AppColors.white1,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: sizer.h(10)),
            ChatBubble(
              message:
                  'Hey… I really need help. Someone just stole my wallet and I can’t find anyone who can help me. 😔',
              isSender: true,

              time: DateFormat('EEEE HH:mm').format(DateTime.now()),
            ),
            ChatBubble(
              message:
                  'Okay, don’t worry. First, stay calm. I’m coming. Don’t panic. Just stay where you are, I’ll reach there soon',
              isSender: false,
              time: DateFormat('EEEE HH:mm').format(DateTime.now()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.1),
                blurRadius: 3,
                offset: Offset(0, -5),
              ),
            ],
          ),
          height: sizer.h(74),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  width: sizer.w(300),
                  height: sizer.h(45),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AppTextfield(hintText: 'write your message here....'),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Container(
                    width: sizer.w(48),
                    height: sizer.h(48),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.black,
                    ),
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
    );
  }
}
