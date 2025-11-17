import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? leadingTap;
  final double elevation;
  const SimpleAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.leadingTap,
    this.elevation = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(sizer.w(20)),
          bottomRight: Radius.circular(sizer.w(20)),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            spreadRadius: 3,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: AppBar(
        elevation: elevation,
        automaticallyImplyLeading: false,
        centerTitle: true,
        scrolledUnderElevation: 0.0,
        backgroundColor: Colors.transparent,
        title: AppText(
          text: title,
          fontSize: sizer.w(16),
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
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
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
