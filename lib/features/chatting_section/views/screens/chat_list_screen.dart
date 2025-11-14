import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/chatting_section/widget/accepted_chat.dart';
import 'package:sovangels/features/chatting_section/widget/request_chat.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    final ProfileController controller = Get.put(ProfileController());
    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          Positioned(
            top: sizer.h(0),
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(sizer.w(20)),
                  bottomRight: Radius.circular(sizer.w(20)),
                ),
                border: Border(
                  bottom: BorderSide(
                    width: 1,
                    color: AppColors.grey1.withOpacity(0.3),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                sizer.w(21),
                sizer.h(12),
                sizer.w(21),
                sizer.h(12),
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

                    Obx(
                      () => Container(
                        height: sizer.h(38),
                        padding: EdgeInsets.all(sizer.w(3)),
                        decoration: BoxDecoration(
                          color: AppColors.settingTabBarColor,
                          borderRadius: BorderRadius.circular(sizer.w(13)),
                        ),
                        child: Row(
                          spacing: sizer.w(20),
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.changeTab(0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: controller.selectedTab == 0
                                        ? AppColors.goldenAmber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sizer.h(13),
                                    ),
                                  ),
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
                                  decoration: BoxDecoration(
                                    color: controller.selectedTab == 1
                                        ? AppColors.goldenAmber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sizer.h(13),
                                    ),
                                  ),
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
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: sizer.h(240),
            left: 0,
            right: 0,
            bottom: 0,
            child: Obx(
              () => controller.selectedTab == 0
                  ? ListView.separated(
                      itemBuilder: (context, index) => RequestChat(),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: sizer.h(15)),
                      itemCount: 3,
                    )
                  : ListView.separated(
                      itemBuilder: (context, index) => AcceptedChat(),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: sizer.h(15)),
                      itemCount: 1,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
