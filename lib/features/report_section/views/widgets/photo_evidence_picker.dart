import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';

class PhotoEvidencePicker extends StatefulWidget {
  final AppSizer sizer;
  final Function(List<XFile>)? onImagesChanged;

  const PhotoEvidencePicker({
    super.key,
    required this.sizer,
    this.onImagesChanged,
  });

  @override
  State<PhotoEvidencePicker> createState() => _PhotoEvidencePickerState();
}

class _PhotoEvidencePickerState extends State<PhotoEvidencePicker> {
  final ImagePicker _imagePicker = ImagePicker();
  final List<XFile> _selectedImages = [];

  void _showImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(widget.sizer.w(20)),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(widget.sizer.w(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: AppText(
                    text: AppStrings.camera(context),
                    fontSize: widget.sizer.w(16),
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: AppText(
                    text: AppStrings.gallery(context),
                    fontSize: widget.sizer.w(16),
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImages.add(image);
        });
        widget.onImagesChanged?.call(_selectedImages);
      }
    } catch (e) {
      // Handle error
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
    widget.onImagesChanged?.call(_selectedImages);
  }

  @override
  Widget build(BuildContext context) {
    final imageSize = widget.sizer.w(90); // Square size for images

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.photoEvidenceOptional(context),
          fontSize: widget.sizer.w(14),
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
        SizedBox(height: widget.sizer.h(4)),
        _selectedImages.isNotEmpty
            ? Row(
                children: [
                  // Add more button
                  GestureDetector(
                    onTap: _showImageSourceBottomSheet,
                    child: Container(
                      width: imageSize,
                      height: imageSize,
                      decoration: BoxDecoration(
                        color: AppColors.grey2,
                        borderRadius: BorderRadius.circular(widget.sizer.w(12)),
                      ),
                      child: CustomPaint(
                        painter: DashedBorderPainter(
                          color: Colors.grey.shade400,
                          strokeWidth: widget.sizer.w(2),
                          dashWidth: widget.sizer.w(4),
                          dashSpace: widget.sizer.w(4),
                          radius: widget.sizer.w(6),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(AppSvgs.addPhotoIcon),
                            SizedBox(height: widget.sizer.h(6)),
                            AppText(
                              text: AppStrings.addMore(context),
                              fontSize: widget.sizer.w(12),
                              fontWeight: FontWeight.w500,
                              color: AppColors.greyText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Image previews
                  if (_selectedImages.isNotEmpty) ...[
                    SizedBox(width: widget.sizer.w(8)),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(
                            _selectedImages.length,
                            (index) => Padding(
                              padding: EdgeInsets.only(
                                right: widget.sizer.w(8),
                              ),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      widget.sizer.w(12),
                                    ),
                                    child: Image.file(
                                      File(_selectedImages[index].path),
                                      width: imageSize,
                                      height: imageSize,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  // Delete button
                                  Positioned(
                                    top: widget.sizer.w(4),
                                    right: widget.sizer.w(4),
                                    child: GestureDetector(
                                      onTap: () => _removeImage(index),
                                      child: Container(
                                        width: widget.sizer.w(20),
                                        height: widget.sizer.w(20),
                                        decoration: const BoxDecoration(
                                          color: AppColors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: widget.sizer.w(12),
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              )
            : GestureDetector(
                onTap: () {
                  _showImageSourceBottomSheet();
                },
                child: Container(
                  height: widget.sizer.h(87),
                  decoration: BoxDecoration(
                    color: AppColors.grey2,
                    borderRadius: BorderRadius.circular(widget.sizer.w(12)),
                  ),
                  child: CustomPaint(
                    painter: DashedBorderPainter(
                      color: Colors.grey.shade400,
                      strokeWidth: widget.sizer.w(2),
                      dashWidth: widget.sizer.w(4),
                      dashSpace: widget.sizer.w(4),
                      radius: widget.sizer.w(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(AppSvgs.addPhotoIcon),
                        SizedBox(width: widget.sizer.w(10)),
                        AppText(
                          text: AppStrings.addPhoto(context),
                          fontSize: widget.sizer.w(14),
                          fontWeight: FontWeight.w500,
                          color: AppColors.greyText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}
