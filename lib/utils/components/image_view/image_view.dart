import 'package:flutter/material.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:sovangels/utils/constants/app_colors.dart';

class ImageView {
  static void showImageView({
    required BuildContext context,
    required String image,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withAlpha(200),
      builder: (_) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              // Full screen image
              SizedBox.expand(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: CacheImage(
                    image: image,
                    fit: BoxFit.contain, // ✅ MOST IMPORTANT
                  ),
                ),
              ),

              // Close button
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                right: 16,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.white,
                    size: 25,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
