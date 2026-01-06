import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';

class PhotoEvidencePicker extends StatelessWidget {
  final AppSizer sizer;
  final dynamic controller;
  final RxList<XFile> selectedImages;

  const PhotoEvidencePicker({
    super.key,
    required this.sizer,
    required this.controller,
    required this.selectedImages,
  });

  void _chooseSource(BuildContext context) {
    AppBottomSheet.showImageSourceBottomSheet(
      context,
      cameraTap: () {
        Navigator.pop(context);
        controller.pickImages(ImageSource.camera, context);
      },
      galleryTap: () {
        Navigator.pop(context);
        controller.pickImages(ImageSource.gallery, context);
      },
    );
  }

  void _onAddTap(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();

    if (selectedImages.length >= 3) {
      Fluttertoast.showToast(
        msg: AppStrings.maxImageLimitReached(context),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    _chooseSource(context);
  }

  @override
  Widget build(BuildContext context) {
    final double imageSize = sizer.w(90);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.photoEvidenceOptional(context),
          fontSize: sizer.w(14),
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
        SizedBox(height: sizer.h(4)),

        Obx(() {
          final bool limitReached = selectedImages.length >= 3;

          return selectedImages.isNotEmpty
              ? Row(
                  children: [
                    /// ➕ ADD MORE
                    GestureDetector(
                      onTap: () => _onAddTap(context),
                      child: Opacity(
                        opacity: limitReached ? 0.5 : 1,
                        child: Container(
                          width: imageSize,
                          height: imageSize,
                          decoration: BoxDecoration(
                            color: AppColors.grey2,
                            borderRadius: BorderRadius.circular(sizer.w(12)),
                          ),
                          child: CustomPaint(
                            painter: DashedBorderPainter(
                              color: Colors.grey.shade400,
                              strokeWidth: sizer.w(2),
                              dashWidth: sizer.w(4),
                              dashSpace: sizer.w(4),
                              radius: sizer.w(6),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(AppSvgs.addPhotoIcon),
                                SizedBox(height: sizer.h(6)),
                                AppText(
                                  text: AppStrings.addMore(context),
                                  fontSize: sizer.w(12),
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.greyText,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: sizer.w(8)),

                    /// 📸 Selected Images
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(selectedImages.length, (
                            index,
                          ) {
                            return Padding(
                              padding: EdgeInsets.only(right: sizer.w(8)),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      sizer.w(12),
                                    ),
                                    child: Image.file(
                                      File(selectedImages[index].path),
                                      width: imageSize,
                                      height: imageSize,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: sizer.w(4),
                                    right: sizer.w(4),
                                    child: GestureDetector(
                                      onTap: () =>
                                          controller.removeImage(index),
                                      child: Container(
                                        width: sizer.w(20),
                                        height: sizer.w(20),
                                        decoration: const BoxDecoration(
                                          color: AppColors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: sizer.w(12),
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                )
              : GestureDetector(
                  onTap: () => _onAddTap(context),
                  child: Container(
                    height: sizer.h(87),
                    decoration: BoxDecoration(
                      color: AppColors.grey2,
                      borderRadius: BorderRadius.circular(sizer.w(12)),
                    ),
                    child: CustomPaint(
                      painter: DashedBorderPainter(
                        color: Colors.grey.shade400,
                        strokeWidth: sizer.w(2),
                        dashWidth: sizer.w(4),
                        dashSpace: sizer.w(4),
                        radius: sizer.w(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(AppSvgs.addPhotoIcon),
                          SizedBox(width: sizer.w(10)),
                          AppText(
                            text: AppStrings.addPhoto(context),
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.greyText,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
        }),
      ],
    );
  }
}
