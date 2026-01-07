import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/string_extensions.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

import '../../Model/chatListModel.dart';

class ChatTile extends StatelessWidget {

  final double? padding;
  final bool? isRequestList;
  final Participants? participant;
  final String? message;

  final void Function()? onTap;
  const ChatTile({
    super.key,
    this.message,
    this.onTap,
    this.padding,
    this.isRequestList,
    this.participant,
  });

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: padding ?? sizer.w(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              minLeadingWidth: 0,
              horizontalTitleGap: sizer.w(5),
              leading: CircleAvatar(
                radius: sizer.w(40),
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    participant?.profilePicture?.url?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.person, size: sizer.w(15));
                    },
                  ),
                ),
              ),
              title: AppText(
                text: participant?.fullName != null && participant!.fullName!.isNotEmpty
                    ? participant!.fullName![0].toUpperCase() + participant!.fullName!.substring(1)
                    : 'User',
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w600,
                maxLines: 1,
              ),
              subtitle:  AppText(
                text: (message != null && message!.trim().isNotEmpty)
                    ? message!
                    : 'Trust ${participant?.trustScorePercent ?? 0}%',
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w400,
                color: AppColors.green,
              ),
              trailing: isRequestList!
                  ? Container(
                      width: sizer.w(95),
                      alignment: Alignment.center,
                      height: sizer.h(35),
                      padding: EdgeInsets.symmetric(horizontal: sizer.w(5)),
                      decoration: BoxDecoration(
                        color: AppColors.goldenAmber2,
                        borderRadius: BorderRadius.circular(sizer.w(1)),
                      ),
                      child: Center(
                        child: AppText(
                          text: AppStrings.acceptChat(context),
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w400,
                          color: AppColors.white,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
