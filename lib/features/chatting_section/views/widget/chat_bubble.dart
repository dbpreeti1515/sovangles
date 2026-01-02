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
                // ---------------- Sender Name (COMMENTED) ----------------
                // Padding(
                //   padding: EdgeInsets.only(right: sizer.w(8)),
                //   child: AppText(
                //     text: 'You',
                //     fontSize: sizer.w(14),
                //     fontWeight: FontWeight.w500,
                //     color: AppColors.greyText2,
                //   ),
                // ),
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


            // ---------------- Sender Profile Image (COMMENTED) ----------------
            // CircleAvatar(
            //   radius: sizer.w(22),
            //   backgroundColor: Colors.transparent,
            //   child: ClipOval(
            //     child: Image.network(
            //       profileImage ?? '',
            //       fit: BoxFit.cover,
            //       width: double.infinity,
            //       height: double.infinity,
            //       errorBuilder: (context, error, stackTrace) {
            //         return Container(
            //           color: AppColors.greyBorder,
            //           alignment: Alignment.center,
            //           child: Icon(
            //             Icons.person,
            //             size: sizer.w(22),
            //             color: AppColors.black,
            //           ),
            //         );
            //       },
            //     ),
            //   ),
            // ),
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
                Padding(
                  padding: EdgeInsets.only(left: sizer.w(8)),
                  child: AppText(
                    text: senderName ?? 'Unknown User',
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.greyText2,
                  ),
                ),
            // ---------------- Receiver Profile Image (COMMENTED) ----------------
            // CircleAvatar(
            //   radius: sizer.w(22),
            //   backgroundColor: Colors.transparent,
            //   child: ClipOval(
            //     child: Image.network(
            //       profileImage ?? '',
            //       fit: BoxFit.cover,
            //       width: double.infinity,
            //       height: double.infinity,
            //       errorBuilder: (context, error, stackTrace) {
            //         return Container(
            //           color: AppColors.greyBorder,
            //           alignment: Alignment.center,
            //           child: Icon(
            //             Icons.person,
            //             size: sizer.w(22),
            //             color: AppColors.black,
            //           ),
            //         );
            //       },
            //     ),
            //   ),
            // ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------- Receiver Name (COMMENTED) ----------------
                // Padding(
                //   padding: EdgeInsets.only(left: sizer.w(8)),
                //   child: AppText(
                //     text: senderName ?? 'Unknown User',
                //     fontSize: sizer.w(14),
                //     fontWeight: FontWeight.w500,
                //     color: AppColors.greyText2,
                //   ),
                // ),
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
                      crossAxisAlignment: CrossAxisAlignment.end,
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
      );
    }
  }
}
