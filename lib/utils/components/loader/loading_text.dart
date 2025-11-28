import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class LoadingDotsController extends GetxController {
  RxInt dots = 0.obs;
  Timer? timer;

  @override
  void onInit() {
    super.onInit();
    timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      dots.value = (dots.value + 1) % 4;
    });
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}

class LoadingDots extends StatelessWidget {
  final String text;
  final double? fontSize;
  final Color? textColor;
  LoadingDots({
    super.key,
    this.text = "Loading",
    this.fontSize,
    this.textColor,
  }) {
    Get.put(LoadingDotsController(), tag: text);
  }

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    final LoadingDotsController controller = Get.find<LoadingDotsController>(
      tag: text,
    );

    return Obx(() {
      return AppText(
        text: "$text${"." * controller.dots.value}",
        fontSize: fontSize ?? sizer.w(14),
        fontWeight: FontWeight.w500,
        color: textColor ?? AppColors.goldenAmber,
      );
    });
  }
}
