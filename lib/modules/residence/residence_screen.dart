import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_svgs.dart';
import '../../core/utils/app_text.dart';

class ResidenceScreen extends StatelessWidget {
  const ResidenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: SvgPicture.asset(AppSvgs.arrow_left),
            ),
            AppText(
              text: AppStrings.residenceId,
              fontSize: w * 0.0398,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
            const SizedBox(width: 24),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(w * 0.0497),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.verifyYourIdentity,
                fontWeight: FontWeight.w700,
                fontSize: w * 0.0497,
                color: AppColors.primary,
              ),
              SizedBox(height: h * 0.00572),
              AppText(
                text: AppStrings.residenceDesc,
                fontSize: w * 0.0348,
                fontWeight: FontWeight.w500,
                color: AppColors.grey1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
