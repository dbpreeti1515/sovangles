import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final bool centerTitle;
  final VoidCallback? leadingTap;
  final bool showShadow;
  final List<Widget>? actions;
  final String? imageUrl;
  const SimpleAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.leadingTap,
    this.showShadow = false,
    this.centerTitle = true,
    this.actions,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Container(
      decoration: showShadow
          ? BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(sizer.w(20)),
                bottomRight: Radius.circular(sizer.w(20)),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withAlpha((0.2 * 255).round()),
                  blurRadius: 4,
                  spreadRadius: 1,
                  offset: Offset(0, 1),
                ),
              ],
            )
          : null,
      child: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: centerTitle,
        scrolledUnderElevation: 0.0,
        titleSpacing: 0,
        backgroundColor: Colors.transparent,
        title: imageUrl != null && imageUrl!.isNotEmpty
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: sizer.w(32),
                    height: sizer.w(32),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary,
                        width: sizer.w(1),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(sizer.w(100)),
                      child:
                          (imageUrl != null &&
                              imageUrl!.isNotEmpty &&
                              imageUrl!.trim().isNotEmpty)
                          ? CacheImage(
                              image: imageUrl!,
                              width: sizer.w(32),
                              height: sizer.w(32),
                              fit: BoxFit.cover,
                              errorWidget: Center(
                                child: Image.asset(
                                  AppImagesPng.profileUser,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            )
                          : Image.asset(
                              AppImagesPng.profileUser,
                              width: sizer.w(32),
                              height: sizer.w(32),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  SizedBox(width: sizer.w(8)),
                  Flexible(
                    child: AppText(
                      text: title,
                      fontSize: sizer.w(16),
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      maxLines: 1,
                    ),
                  ),
                ],
              )
            : AppText(
                text: title,
                fontSize: sizer.w(16),
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                maxLines: 1,
              ),
        leading: showBackButton
            ? GestureDetector(
                onTap: leadingTap ?? () => context.pop(),
                child: SvgPicture.asset(
                  AppSvgs.arrowLeft,
                  fit: BoxFit.scaleDown,
                  colorFilter: ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
              )
            : SizedBox.shrink(),
        actions: actions,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
