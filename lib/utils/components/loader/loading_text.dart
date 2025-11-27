import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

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

  LoadingDots({super.key, this.text = "Loading", this.fontSize}) {
    Get.put(LoadingDotsController(), tag: text);
  }

  @override
  Widget build(BuildContext context) {
    final LoadingDotsController controller = Get.find<LoadingDotsController>(
      tag: text,
    );

    return Obx(() {
      return AppText(
        text: "$text${"." * controller.dots.value}",
        fontSize: fontSize ?? 16,
        fontWeight: FontWeight.w600,
      );
    });
  }
}
