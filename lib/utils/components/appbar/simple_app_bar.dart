import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final Color? backgroundColor;
  final Color? titleColor;

  const SimpleAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.backgroundColor = Colors.transparent,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return AppBar(
      automaticallyImplyLeading: false,
      forceMaterialTransparency: true,
      backgroundColor: backgroundColor,
      centerTitle: true,
      elevation: 0,
      leading: showBackButton
          ? GestureDetector(
              onTap: () => context.pop(),
              child: SvgPicture.asset(
                AppSvgs.arrowLeft,
                height: w * 0.05,
                fit: BoxFit.scaleDown,
              ),
            )
          : SizedBox.shrink(),
      title: AppText(
        text: title,
        fontSize: w * 0.04,
        fontWeight: FontWeight.w700,
        color: titleColor ?? AppColors.primary,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
