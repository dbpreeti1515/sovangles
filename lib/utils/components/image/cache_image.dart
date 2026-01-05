import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';

class CacheImage extends StatelessWidget {
  const CacheImage({
    super.key,
    required this.image,
    this.isNetworkImage = true,
    this.width = 56,
    this.height = 56,
    this.fit = BoxFit.cover,
    this.onDoubleTap,
    this.errorWidget,
    this.emptyImage,
    this.emptyWidget,
    this.progressIndicatorBuilder,
    this.color,
  });

  final BoxFit? fit;
  final String image;
  final bool isNetworkImage;
  final double width;
  final double height;
  final VoidCallback? onDoubleTap;
  final Widget? errorWidget;
  final String? emptyImage;
  final Widget? emptyWidget;
  final ProgressIndicatorBuilder? progressIndicatorBuilder;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    // Handle empty or invalid URLs
    final bool isValidUrl = image.isNotEmpty && 
        image.trim().isNotEmpty && 
        (image.startsWith('http://') || image.startsWith('https://'));
    
    return GestureDetector(
      onDoubleTap: onDoubleTap ?? () {},
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: (isNetworkImage && isValidUrl)
            ? CachedNetworkImage(
                height: height,
                fit: fit,
                imageUrl: image,
                filterQuality: FilterQuality.high,
                color: color,
                progressIndicatorBuilder:
                    progressIndicatorBuilder ??
                    (context, url, progress) => Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[400]!,
                      child: Container(
                        width: width,
                        height: height,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          // borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                errorListener: (value) => const Icon(Icons.error),
                errorWidget: (_, __, ___) => errorWidget ?? Icon(Icons.error),
                // const Icon(Icons.error),
              )
            : emptyWidget ??
                  Image(
                    fit: fit,
                    image: AssetImage(emptyImage ?? AppImagesPng.profileUser),
                    height: height,
                  ),
      ),
    );
  }
}
