import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/chatting_section/controllers/chat_screen_controller.dart';
import 'package:sovangels/features/chatting_section/views/widget/chat_card.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    final ChatScreenController controller = Get.put(ChatScreenController());

    // Sync PageView with selectedTab when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Use a small delay to ensure PageView is fully attached
      Future.delayed(const Duration(milliseconds: 10), () {
        if (controller.pageController.hasClients) {
          final currentPage = controller.pageController.page?.round() ?? 0;
          if (currentPage != controller.selectedTab) {
            controller.pageController.jumpToPage(controller.selectedTab);
          }
        }
      });
    });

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
                    color: AppColors.grey1.withAlpha((0.3 * 255).round()),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withAlpha((0.1 * 255).round()),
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

                    Obx(() {
                      final mq = MediaQuery.of(context).size;
                      return Container(
                        height: sizer.h(38),
                        padding: EdgeInsets.all(sizer.w(3)),
                        decoration: BoxDecoration(
                          color: AppColors.settingTabBarColor,
                          borderRadius: BorderRadius.circular(sizer.w(13)),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Sliding highlight
                            AnimatedAlign(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              alignment: controller.selectedTab == 0
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Container(
                                width:
                                    (mq.width - sizer.w(42)) /
                                    2, // matches each Expanded
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.goldenAmber,
                                  borderRadius: BorderRadius.circular(
                                    sizer.h(13),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              spacing: sizer.w(20),
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => controller.changeTab(0),
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Center(
                                        child: AppText(
                                          text: AppStrings.requestChat(context),
                                          color: controller.selectedTab == 0
                                              ? AppColors.white
                                              : AppColors.black,
                                          fontWeight:
                                              controller.selectedTab == 0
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
                                      color: Colors.transparent,
                                      child: Center(
                                        child: AppText(
                                          text: AppStrings.acceptdChat(context),
                                          color: controller.selectedTab == 1
                                              ? AppColors.white
                                              : AppColors.black1,
                                          fontWeight:
                                              controller.selectedTab == 1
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
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: sizer.h(180),
            left: 0,
            right: 0,
            bottom: 0,
            child: PageView(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              children: [
                // Request Chat Tab (Page 0)
                Obx(() {
                  return controller.alertController.isButtonTapped(0)
                      ? ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: sizer.w(21),
                            vertical: sizer.h(20),
                          ),
                          separatorBuilder: (context, index) =>
                              SizedBox(height: sizer.h(15)),
                          itemCount: 3,
                          itemBuilder: (context, index) => ChatTile(
                            imageUrl:
                                "https://people.com/thmb/oiFF3GVAhN_G6Jinldcn7rkTHw4=/1500x0/filters:no_upscale():max_bytes(150000):strip_icc():focal(959x345:961x347)/chris-evans-2-2000-7973e8b1e82648aeb47203ba0fedf2d6.jpg",
                            name: 'Brooklyn Simmons',
                            message: 'Trust 80%',
                            onTap: () {
                              context.push(AppConstants.chatScreenRoute);
                            },
                          ),
                        )
                      : Center(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Lottie.asset(
                                AppJsonImage.noMesseges,
                                width: sizer.w(200),
                                height: sizer.h(200),
                              ),
                              AppText(
                                text: AppStrings.noRequestsFound(context),
                                fontSize: sizer.w(16),
                                fontWeight: FontWeight.w500,
                                color: AppColors.grey1,
                              ),
                            ],
                          ),
                        );
                }),
                // Accepted Chat Tab (Page 1)
                Obx(() {
                  return controller.alertController.isButtonTapped(0)
                      ? ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: sizer.w(21),
                            vertical: sizer.h(20),
                          ),
                          separatorBuilder: (context, index) =>
                              SizedBox(height: sizer.h(15)),
                          itemCount: 1,
                          itemBuilder: (context, index) => ChatTile(
                            imageUrl:
                                "https://people.com/thmb/oiFF3GVAhN_G6Jinldcn7rkTHw4=/1500x0/filters:no_upscale():max_bytes(150000):strip_icc():focal(959x345:961x347)/chris-evans-2-2000-7973e8b1e82648aeb47203ba0fedf2d6.jpg",
                            name: 'Brooklyn Simmons',
                            message: 'Trust 80%',
                            onTap: () {
                              context.push(AppConstants.chatScreenRoute);
                            },
                          ),
                        )
                      : Center(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Lottie.asset(
                                AppJsonImage.noMesseges,
                                width: sizer.w(200),
                                height: sizer.h(200),
                              ),
                              AppText(
                                text: AppStrings.noRequestsFound(context),
                                fontSize: sizer.w(16),
                                fontWeight: FontWeight.w500,
                                color: AppColors.grey1,
                              ),
                            ],
                          ),
                        );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
