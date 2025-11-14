import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class RequestChat extends StatelessWidget {
  const RequestChat({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    return GestureDetector(
      onTap: () {
        context.push(AppConstants.chatScreenRoute);
      },
      child: SizedBox(
        height: sizer.h(60),
        child: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(
                'https://randomuser.me/api/portraits/men/31.jpg',
              ),
              radius: sizer.w(40),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                  text: 'Brooklyn Simmons',
                  fontSize: sizer.w(14),
                  fontWeight: FontWeight.w500,
                ),
                AppText(
                  text: 'Trust 87%',
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w400,
                  color: AppColors.green,
                ),
              ],
            ),
            Spacer(),
            Container(
              width: sizer.w(90),
              height: sizer.h(30),
              decoration: BoxDecoration(
                color: AppColors.goldenAmber2,
                borderRadius: BorderRadius.circular(sizer.w(5)),
              ),
              child: Center(
                child: AppText(
                  text: 'Start Chat',
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w400,
                  color: AppColors.white,
                ),
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }
}
