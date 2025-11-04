import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class ReportSubmittedSheet extends StatelessWidget {
  final AppSizer sizer;

  const ReportSubmittedSheet({super.key, required this.sizer});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: sizer.h(280),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: sizer.w(20),
          vertical: sizer.h(32),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Icon(CupertinoIcons.xmark_circle, size: sizer.w(24)),
                ),
              ],
            ),
            SvgPicture.asset(
              AppSvgs.tickIcon,
              width: sizer.w(52),
              height: sizer.h(52),
            ),
            SizedBox(height: sizer.h(16)),
            AppText(
              text: 'Thank you for reporting!',
              fontSize: sizer.w(20),
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: sizer.h(8)),
            AppText(
              text: 'Your input makes Sovangels stronger. Stay safe!',
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w400,
              color: AppColors.secondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showReportSubmittedBottomSheet(
  BuildContext context,
  AppSizer sizer,
) {
  bool didClose = false;
  final sheetFuture = showModalBottomSheet(
    context: context,
    isScrollControlled: false,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(16))),
    ),
    builder: (_) => ReportSubmittedSheet(sizer: sizer),
  );

  sheetFuture.whenComplete(() {
    didClose = true;
  });

  Future.delayed(const Duration(milliseconds: 1200), () {
    if (!didClose && context.canPop()) {
      context.pop();
    }
  });

  return sheetFuture;
}
