import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isSender;
  final String time;
  final String? senderName;
  // final String? senderName;
  // final String? profileImage;

  const ChatBubble({
    required this.message,
    required this.isSender,
    required this.time,
    this.senderName,
    // this.senderName,
    // this.profileImage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);

    if (isSender) {
      return Padding(
        padding: EdgeInsets.only(right: sizer.h(10), top: sizer.h(15)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(height: sizer.h(4)),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: sizer.w(12),
                      vertical: sizer.h(8),
                    ),
                    margin: EdgeInsets.symmetric(horizontal: sizer.w(8)),
                    constraints: BoxConstraints(maxWidth: sizer.w(300)),
                    decoration: BoxDecoration(
                      color: AppColors.goldenAmber,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          message,
                          style: GoogleFonts.outfit(
                            fontSize: sizer.w(16),
                            fontWeight: FontWeight.w400,
                            color: AppColors.white1,
                          ),
                        ),
                        SizedBox(height: sizer.h(10)),
                        AppText(
                          text: time,
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w500,
                          color: AppColors.white1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: EdgeInsets.only(top: sizer.h(15), left: sizer.w(10)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: sizer.h(4)),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: sizer.w(12),
                          vertical: sizer.h(8),
                        ),
                        margin: EdgeInsets.symmetric(horizontal: sizer.w(8)),
                        constraints: BoxConstraints(maxWidth: sizer.w(300)),
                        decoration: BoxDecoration(
                          color: AppColors.greyChatBubble,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message,
                              style: GoogleFonts.outfit(
                                fontSize: sizer.w(16),
                                fontWeight: FontWeight.w400,
                                color: AppColors.blackChatBubble,
                              ),
                            ),
                            SizedBox(height: sizer.h(10)),
                            AppText(
                              text: time,
                              fontSize: sizer.w(12),
                              fontWeight: FontWeight.w500,
                              color: AppColors.grey1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }
  }
}
